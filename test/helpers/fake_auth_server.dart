import 'dart:async';

import 'package:ar_makeup_app/features/auth/domain/app_user.dart';
import 'package:ar_makeup_app/features/auth/domain/auth_server.dart';

/// [IAuthServer] en memoria con las reglas del servidor de la web: email y
/// DNI únicos, refresh que rota (reusar uno viejo revoca la sesión) y
/// contraseña pedida para cambiarla o borrar la cuenta.
final class FakeAuthServer implements IAuthServer {
  FakeAuthServer({this.now});

  DateTime Function()? now;

  /// Si no es null, todo pedido falla con este error (sin red, caído...).
  AuthServerError? failAll;

  /// Si no es null, refresh espera a este completer (para probar pedidos
  /// concurrentes).
  Completer<void>? refreshGate;

  final Map<String, FakeServerAccount> accounts = {};
  final Map<String, String> _accessOwner = {};
  final Map<String, String> _refreshOwner = {};
  final Set<String> _usedRefresh = {};
  final List<String> calls = [];
  int _seq = 0;

  int get refreshCount => calls.where((c) => c == 'refresh').length;

  DateTime _now() => (now ?? DateTime.now)();

  /// Una cuenta ya creada en el servidor (por ejemplo, desde la web).
  void seed({
    required String id,
    required String email,
    required String password,
    DateTime? premiumUntil,
    String name = 'Ana',
  }) {
    accounts[id] = FakeServerAccount(
      RemoteAccount(id: id, email: email, name: name, birthDate: DateTime(1990, 5, 4), premiumUntil: premiumUntil),
      password,
    );
  }

  /// Revoca el access vigente (como si venciera antes de tiempo).
  void revokeAccess() => _accessOwner.clear();

  /// Revoca toda sesión (refresh incluido).
  void revokeAll() {
    _accessOwner.clear();
    _refreshOwner.clear();
  }

  void setPremium(String id, DateTime? until) {
    final a = accounts[id];
    if (a == null) return;
    a.account = RemoteAccount(
      id: a.account.id,
      email: a.account.email,
      name: a.account.name,
      birthDate: a.account.birthDate,
      skinType: a.account.skinType,
      preferences: a.account.preferences,
      premiumUntil: until,
    );
  }

  SessionTokens _issue(String userId) {
    _seq++;
    final access = 'ga_$_seq';
    final refresh = 'gr_$_seq';
    _accessOwner[access] = userId;
    _refreshOwner[refresh] = userId;
    return SessionTokens.fromServer(accessToken: access, refreshToken: refresh, expiresIn: 3600, now: _now());
  }

  void _check(String call) {
    calls.add(call);
    final fail = failAll;
    if (fail != null) throw AuthServerException(fail);
  }

  FakeServerAccount _owner(String accessToken) {
    final id = _accessOwner[accessToken];
    final account = id == null ? null : accounts[id];
    if (account == null) throw const AuthServerException(AuthServerError.sessionExpired);
    return account;
  }

  @override
  Future<AuthSession> register(RegisterRequest request) async {
    _check('register');
    lastRegisterPolicyVersion = request.policyVersion;
    final email = AuthRules.normalizeEmail(request.email);
    if (accounts.values.any((a) => a.account.email == email)) throw const AuthServerException(AuthServerError.emailTaken);
    if (accounts.containsKey(request.id)) throw const AuthServerException(AuthServerError.idTaken);
    final p = request.profile;
    final account = RemoteAccount(
      id: request.id,
      email: email,
      name: p.name,
      birthDate: request.birthDate,
      skinType: p.skinType,
      preferences: p.preferences,
    );
    accounts[request.id] = FakeServerAccount(account, request.password);
    return AuthSession(account, _issue(request.id));
  }

  @override
  Future<AuthSession> login({required String email, required String password}) async {
    _check('login');
    final normalized = AuthRules.normalizeEmail(email);
    final match = accounts.values.where((a) => a.account.email == normalized && a.password == password);
    if (match.isEmpty) throw const AuthServerException(AuthServerError.invalidCredentials);
    return AuthSession(match.first.account, _issue(match.first.account.id));
  }

  @override
  Future<SessionTokens> refresh(String refreshToken) async {
    _check('refresh');
    final gate = refreshGate;
    if (gate != null) await gate.future;
    if (_usedRefresh.contains(refreshToken)) {
      // Reuso: el servidor revoca toda la sesión.
      revokeAll();
      throw const AuthServerException(AuthServerError.sessionExpired);
    }
    final userId = _refreshOwner.remove(refreshToken);
    if (userId == null) throw const AuthServerException(AuthServerError.sessionExpired);
    _usedRefresh.add(refreshToken);
    return _issue(userId);
  }

  @override
  Future<void> logout(String refreshToken) async {
    _check('logout');
    _refreshOwner.remove(refreshToken);
  }

  @override
  Future<RemoteAccount> fetchAccount(String accessToken) async {
    _check('fetchAccount');
    return _owner(accessToken).account;
  }

  @override
  Future<RemoteAccount> updateAccount(String accessToken, UserProfile profile) async {
    _check('updateAccount');
    final a = _owner(accessToken);
    a.account = RemoteAccount(
      id: a.account.id,
      email: a.account.email,
      name: profile.name,
      birthDate: a.account.birthDate,
      skinType: profile.skinType,
      preferences: profile.preferences,
      premiumUntil: a.account.premiumUntil,
    );
    return a.account;
  }

  @override
  Future<SessionTokens> changePassword(String accessToken, {required String current, required String next}) async {
    _check('changePassword');
    final a = _owner(accessToken);
    if (a.password != current) throw const AuthServerException(AuthServerError.invalidCredentials);
    a.password = next;
    return _issue(a.account.id);
  }

  @override
  Future<void> deleteAccount(String accessToken, {required String password}) async {
    _check('deleteAccount');
    final a = _owner(accessToken);
    if (a.password != password) throw const AuthServerException(AuthServerError.invalidCredentials);
    accounts.remove(a.account.id);
  }

  /// policyVersion del último registro (prueba del consentimiento).
  String? lastRegisterPolicyVersion;

  /// Códigos de recuperación "mandados por mail", por email.
  final Map<String, String> resetCodes = {};

  /// Idioma pedido en el último "olvidé mi contraseña".
  String? lastResetLocale;

  @override
  Future<void> requestPasswordReset({required String email, required String locale}) async {
    _check('requestPasswordReset');
    lastResetLocale = locale;
    final exists = accounts.values.any((a) => a.account.email == email);
    // Como el servidor: responde igual si la cuenta no existe.
    if (exists) resetCodes[email] = (123456 + _seq++).toString().padLeft(6, '0').substring(0, 6);
  }

  @override
  Future<void> resetPassword({required String email, required String code, required String newPassword}) async {
    _check('resetPassword');
    final expected = resetCodes[email];
    final account = accounts.values.where((a) => a.account.email == email).firstOrNull;
    if (expected == null || account == null || expected != code) {
      throw const AuthServerException(AuthServerError.invalidCode);
    }
    resetCodes.remove(email);
    account.password = newPassword;
    revokeAll();
  }
}

final class FakeServerAccount {
  FakeServerAccount(this.account, this.password);

  RemoteAccount account;
  String password;
}
