import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../shared/data/local_db/ids.dart';
import '../domain/app_user.dart';
import '../domain/auth_server.dart';
import '../domain/dni.dart';
import 'drift_auth_repository.dart';
import 'server_session.dart';

/// Cuentas en el servidor (la web de Glamur), con la base local como espejo
/// para trabajar sin red y para el resto de la app (guardados, Mis looks).
///
/// - La contraseña, el DNI y el VIP los decide el servidor.
/// - Iniciar sesión necesita red; una sesión abierta sigue sin red (los
///   tokens se guardan en el Keystore/Keychain y se refrescan solos).
/// - Una cuenta local de antes del servidor se migra al iniciar sesión, con
///   el mismo id ([IAccountMigration]).
/// - Una sesión local sin tokens (app actualizada desde la versión solo local)
///   se cierra al arrancar: hay que entrar una vez ([sessionWasReset]).
final class ServerAuthRepository implements IAuthRepository, IAccountMigration {
  ServerAuthRepository({
    required this._local,
    required this._server,
    required this._session,
  }) {
    _expiredSub = _session.expired.listen((_) => unawaited(_onExpired()));
  }

  final DriftAuthRepository _local;
  final IAuthServer _server;
  final ServerSession _session;
  late final StreamSubscription<void> _expiredSub;

  bool _sessionWasReset = false;

  /// La sesión se cerró sola (venció, la revocó el servidor o era de la
  /// versión solo local). El login lo explica una vez y lo apaga.
  bool get sessionWasReset => _sessionWasReset;

  void acknowledgeSessionReset() => _sessionWasReset = false;

  @override
  AppUser? get currentUser => _local.currentUser?.asServerAccount();

  @override
  Stream<AppUser?> watchCurrentUser() => _local.watchCurrentUser().map((u) => u?.asServerAccount());

  @override
  Future<AppUser?> restoreSession() async {
    await _session.load();
    final user = await _local.restoreSession();
    if (user != null && !_session.hasTokens) {
      await _local.signOut();
      _sessionWasReset = true;
      return null;
    }
    return user?.asServerAccount();
  }

  @override
  Future<AuthFailure?> signUp({required String email, required String password, required UserProfile profile}) async {
    if (!AuthRules.isValidEmail(email)) return AuthFailure.invalidEmail;
    if (!AuthRules.isStrongEnough(password)) return AuthFailure.weakPassword;
    final raw = profile.dni;
    final dni = raw == null ? null : Dni.tryParse(raw);
    if (dni == null) return AuthFailure.invalidDni;
    final birthDate = profile.birthDate;
    if (birthDate == null) return AuthFailure.missingBirthDate;
    // Una cuenta local de antes del servidor con ese email: que entre con
    // ella (se migra) en lugar de crear otra.
    final conflict = await _local.localConflict(email: email, dni: dni.digits);
    if (conflict != null) return conflict;
    return _register(
      RegisterRequest(id: newId(), email: email, password: password, profile: profile, dni: dni.digits, birthDate: birthDate),
      emailTaken: AuthFailure.emailInUse,
    );
  }

  @override
  Future<AuthFailure?> completeIdentity({required String dni, required DateTime birthDate}) =>
      // Las cuentas del servidor nunca la necesitan (AppUser.onServer); queda
      // por la interfaz.
      _local.completeIdentity(dni: dni, birthDate: birthDate);

  @override
  Future<AuthFailure?> signIn({required String email, required String password}) async {
    try {
      final session = await _server.login(email: email, password: password);
      await _open(session);
      return null;
    } on AuthServerException catch (e) {
      if (e.error != AuthServerError.invalidCredentials) return failureFor(e.error);
    }
    // El servidor no la conoce: ¿es una cuenta local de antes del servidor?
    final needs = await needsFor(email: email, password: password);
    if (needs == null) return AuthFailure.wrongCredentials;
    if (needs.newPassword || needs.identity) return AuthFailure.migrationRequired;
    return migrate(email: email, password: password);
  }

  @override
  Future<MigrationNeeds?> needsFor({required String email, required String password}) async {
    final user = await _local.verifyLocalCredentials(email: email, password: password);
    if (user == null) return null;
    return MigrationNeeds(newPassword: !AuthRules.isStrongEnough(password), identity: user.needsIdentity);
  }

  @override
  Future<AuthFailure?> migrate({
    required String email,
    required String password,
    String? newPassword,
    String? dni,
    DateTime? birthDate,
  }) async {
    final user = await _local.verifyLocalCredentials(email: email, password: password);
    if (user == null) return AuthFailure.wrongCredentials;
    final serverPassword = newPassword ?? password;
    if (!AuthRules.isStrongEnough(serverPassword)) return AuthFailure.weakPassword;
    final existingDni = user.profile.dni;
    final parsedDni = existingDni != null ? Dni.tryParse(existingDni) : (dni == null ? null : Dni.tryParse(dni));
    if (parsedDni == null) return AuthFailure.invalidDni;
    final birth = user.profile.birthDate ?? birthDate;
    if (birth == null) return AuthFailure.missingBirthDate;
    final conflict = await _local.localConflict(email: user.email, dni: parsedDni.digits, exceptId: user.id);
    if (conflict != null) return conflict;
    return _register(
      RegisterRequest(
        id: user.id,
        email: user.email,
        password: serverPassword,
        profile: user.profile,
        dni: parsedDni.digits,
        birthDate: birth,
      ),
      // Ya hay una cuenta del servidor con ese email (o ese id): la contraseña
      // del servidor es otra.
      emailTaken: AuthFailure.wrongCredentials,
    );
  }

  Future<AuthFailure?> _register(RegisterRequest request, {required AuthFailure emailTaken}) async {
    final AuthSession session;
    try {
      session = await _server.register(request);
    } on AuthServerException catch (e) {
      return switch (e.error) {
        AuthServerError.emailTaken || AuthServerError.idTaken => emailTaken,
        _ => failureFor(e.error),
      };
    }
    await _open(session, dni: request.dni);
    return null;
  }

  Future<void> _open(AuthSession session, {String? dni}) async {
    await _session.start(session.tokens);
    await _local.mirrorServerAccount(session.account, dni: dni);
    _sessionWasReset = false;
  }

  @override
  Future<void> signOut() async {
    final refresh = _session.refreshToken;
    await _session.clear();
    await _local.signOut();
    if (refresh == null) return;
    try {
      await _server.logout(refresh);
    } on AuthServerException catch (e) {
      // Sin red: el refresh vence solo a los 30 días.
      debugPrint('makeup_auth: logout sin confirmar (${e.error.name})');
    }
  }

  @override
  Future<AuthFailure?> changePassword({required String current, required String next}) async {
    if (currentUser == null) return AuthFailure.notSignedIn;
    if (!AuthRules.isStrongEnough(next)) return AuthFailure.weakPassword;
    try {
      final tokens = await _session.authorized((access) => _server.changePassword(access, current: current, next: next));
      // El servidor cierra las otras sesiones y entrega tokens nuevos.
      await _session.start(tokens);
      return null;
    } on AuthServerException catch (e) {
      return failureFor(e.error);
    }
  }

  @override
  Future<AuthFailure?> updateProfile(UserProfile profile) async {
    final failure = await _local.updateProfile(profile);
    if (failure != null) return failure;
    try {
      await _session.authorized((access) => _server.updateAccount(access, profile));
    } on AuthServerException catch (e) {
      // Queda guardado en el teléfono; el servidor se pone al día la próxima
      // vez que se edite (la sincronización completa es la fase C).
      debugPrint('makeup_auth: perfil sin subir (${e.error.name})');
    }
    return null;
  }

  @override
  Future<void> setPremiumUntil(DateTime? until) => _local.setPremiumUntil(until);

  @override
  Future<void> syncAccount() async {
    final user = currentUser;
    if (user == null || !_session.hasTokens) return;
    try {
      final account = await _session.authorized(_server.fetchAccount);
      // Pudo cerrarse la sesión (o cambiar de cuenta) mientras esperaba.
      if (currentUser?.id != account.id) return;
      await _local.mirrorServerAccount(account, openSession: false);
    } on AuthServerException catch (e) {
      debugPrint('makeup_auth: cuenta sin actualizar (${e.error.name})');
    }
  }

  @override
  Future<void> deleteAccount({String? password}) async {
    if (currentUser == null) return;
    if (password == null || password.isEmpty) throw const AuthFailureException(AuthFailure.wrongCredentials);
    try {
      await _session.authorized((access) => _server.deleteAccount(access, password: password));
    } on AuthServerException catch (e) {
      throw AuthFailureException(failureFor(e.error));
    }
    await _session.clear();
    await _local.deleteAccount();
  }

  Future<void> _onExpired() async {
    if (_local.currentUser == null) return;
    await _local.signOut();
    _sessionWasReset = true;
  }

  static AuthFailure failureFor(AuthServerError error) => switch (error) {
        AuthServerError.invalidCredentials || AuthServerError.idTaken => AuthFailure.wrongCredentials,
        AuthServerError.sessionExpired => AuthFailure.sessionExpired,
        AuthServerError.emailTaken => AuthFailure.emailInUse,
        AuthServerError.dniTaken => AuthFailure.dniTaken,
        AuthServerError.tooYoung => AuthFailure.tooYoung,
        AuthServerError.rateLimited => AuthFailure.rateLimited,
        AuthServerError.offline => AuthFailure.offline,
        AuthServerError.invalid || AuthServerError.unavailable || AuthServerError.unknown => AuthFailure.unavailable,
      };

  @visibleForTesting
  Future<void> dispose() => _expiredSub.cancel();
}
