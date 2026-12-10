import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../shared/data/local_db/app_database.dart';
import '../../../shared/data/local_db/ids.dart';
import '../../../shared/data/local_db/json_columns.dart';
import '../domain/app_user.dart';
import '../domain/auth_server.dart';
import '../domain/dni.dart';
import '../domain/identity_registry.dart';
import '../../legal/domain/legal_info.dart';
import '../domain/password_hasher.dart';

/// [IAuthRepository] sobre la base local: cuentas con contraseña hasheada
/// ([PasswordHasher]) y una sesión abierta por dispositivo. El DNI es único en
/// la base (índice) y entre teléfonos ([IIdentityRegistry]).
///
/// Con servidor, es el espejo local de la cuenta del servidor
/// (ServerAuthRepository usa los métodos de la sección "Espejo").
final class DriftAuthRepository implements IAuthRepository {
  DriftAuthRepository(
    this._db, {
    this._identity = const LocalOnlyIdentityRegistry(),
    this._hasher = const PasswordHasher(),
    this._clock = DateTime.now,
    this._allowLocalAdmin = LocalAdminPolicy.enabled,
  });

  final AppDatabase _db;
  final IIdentityRegistry _identity;
  final PasswordHasher _hasher;
  final DateTime Function() _clock;

  /// false en builds de tienda: nadie es admin, aunque la fila diga que sí
  /// (una base creada con un build interno no da privilegios en uno público).
  final bool _allowLocalAdmin;

  AppUser? _current;

  @override
  AppUser? get currentUser => _current;

  JoinedSelectStatement<HasResultSet, dynamic> _sessionUser() =>
      _db.select(_db.sessions).join([innerJoin(_db.users, _db.users.id.equalsExp(_db.sessions.userId))]);

  @override
  Stream<AppUser?> watchCurrentUser() => _sessionUser().watchSingleOrNull().map((row) {
        final user = row == null ? null : _toUser(row.readTable(_db.users));
        _current = user;
        return user;
      });

  @override
  Future<AppUser?> restoreSession() async {
    final row = await _sessionUser().getSingleOrNull();
    return _current = row == null ? null : _toUser(row.readTable(_db.users));
  }

  @override
  Future<AuthFailure?> signUp({required String email, required String password, required UserProfile profile}) async {
    final normalized = AuthRules.normalizeEmail(email);
    if (!AuthRules.isValidEmail(normalized)) return AuthFailure.invalidEmail;
    if (!AuthRules.isStrongEnough(password)) return AuthFailure.weakPassword;
    final dni = _parseDni(profile.dni);
    if (dni == null) return AuthFailure.invalidDni;
    if (profile.birthDate == null) return AuthFailure.missingBirthDate;
    if (await _findByEmail(normalized) != null) return AuthFailure.emailInUse;
    if (await _findByDni(dni.digits) != null) return AuthFailure.dniTaken;

    // Fuera de la transacción: corre en otro isolate y tarda.
    final hash = await _hasher.hash(password);
    final now = _clock().millisecondsSinceEpoch;
    final id = newId();
    final claimFailure = _claimFailure(await _identity.claim(userId: id, dni: dni));
    if (claimFailure != null) return claimFailure;
    final AuthFailure? failure;
    try {
      failure = await _db.transaction(() async {
        if (await _findByEmail(normalized) != null) return AuthFailure.emailInUse;
        if (await _findByDni(dni.digits) != null) return AuthFailure.dniTaken;
      // Sin servidor que lo decida, la primera cuenta del dispositivo es admin
      // (solo en builds internos: LocalAdminPolicy).
        final isFirst = _allowLocalAdmin && (await (_db.select(_db.users)..limit(1)).get()).isEmpty;
        await _db.into(_db.users).insert(UsersCompanion.insert(
              id: id,
              email: normalized,
              passwordHash: hash.hash,
              passwordSalt: hash.salt,
              passwordIterations: hash.iterations,
              name: profile.name,
              birthDate: Value(_date(profile.birthDate)),
              age: Value(profile.age),
              dni: Value(dni.digits),
              skinType: Value(profile.skinType),
              skinTone: Value(profile.skinTone),
              preferences: Value(jsonEncode(profile.preferences)),
              photoPath: Value(profile.photoPath),
              isAdmin: Value(isFirst),
              createdAt: now,
              updatedAt: now,
            ));
        await _openSession(id);
        return null;
      });
    } catch (_) {
      // La cuenta no se creó: el DNI no queda reservado a nombre de nadie.
      await _identity.release(id);
      rethrow;
    }
    if (failure != null) {
      await _identity.release(id);
      return failure;
    }
    await restoreSession();
    return null;
  }

  @override
  Future<AuthFailure?> completeIdentity({required String dni, required DateTime birthDate}) async {
    final user = _current;
    if (user == null) return AuthFailure.notSignedIn;
    final row = await _findById(user.id);
    if (row == null) return AuthFailure.notSignedIn;
    final age = AgePolicy.ageAt(birthDate, _clock());
    // Una vez puesto, el DNI no cambia: solo se completa la fecha.
    if (row.dni != null) {
      await _writeIdentity(user.id, dni: row.dni, birthDate: birthDate, age: age);
      return null;
    }
    final parsed = Dni.tryParse(dni);
    if (parsed == null) return AuthFailure.invalidDni;
    final other = await _findByDni(parsed.digits);
    if (other != null && other.id != user.id) return AuthFailure.dniTaken;
    final claimFailure = _claimFailure(await _identity.claim(userId: user.id, dni: parsed));
    if (claimFailure != null) return claimFailure;
    await _writeIdentity(user.id, dni: parsed.digits, birthDate: birthDate, age: age);
    return null;
  }

  Future<void> _writeIdentity(String userId, {required String? dni, required DateTime birthDate, required int age}) async {
    await (_db.update(_db.users)..where((u) => u.id.equals(userId))).write(UsersCompanion(
      dni: Value(dni),
      birthDate: Value(_date(birthDate)),
      age: Value(age),
      updatedAt: Value(_clock().millisecondsSinceEpoch),
      dirty: const Value(true),
    ));
    await restoreSession();
  }

  static Dni? _parseDni(String? raw) => raw == null ? null : Dni.tryParse(raw);

  static AuthFailure? _claimFailure(DniClaim claim) => switch (claim) {
        DniClaim.ok => null,
        DniClaim.taken => AuthFailure.dniTaken,
        DniClaim.offline => AuthFailure.identityOffline,
        DniClaim.unavailable => AuthFailure.identityUnavailable,
      };

  @override
  Future<AuthFailure?> signIn({required String email, required String password}) async {
    final row = await _findByEmail(AuthRules.normalizeEmail(email));
    // Iteraciones 0: espejo de una cuenta del servidor, sin contraseña local.
    if (row == null || row.passwordIterations == 0 || !await _hasher.verify(password, _storedHash(row))) {
      return AuthFailure.wrongCredentials;
    }
    // Iteraciones viejas: se rehace el hash con las actuales (ya sabemos la contraseña).
    if (row.passwordIterations != _hasher.iterations) await _storePassword(row.id, password);
    await _openSession(row.id);
    await restoreSession();
    return null;
  }

  @override
  Future<void> signOut() async {
    await _db.delete(_db.sessions).go();
    _current = null;
  }

  @override
  Future<AuthFailure?> changePassword({required String current, required String next}) async {
    final user = _current;
    if (user == null) return AuthFailure.notSignedIn;
    final row = await _findById(user.id);
    if (row == null) return AuthFailure.notSignedIn;
    if (!await _hasher.verify(current, _storedHash(row))) return AuthFailure.wrongCredentials;
    if (!AuthRules.isStrongEnough(next)) return AuthFailure.weakPassword;
    await _storePassword(row.id, next);
    return null;
  }

  @override
  Future<AuthFailure?> updateProfile(UserProfile profile) async {
    final user = _current;
    if (user == null) return AuthFailure.notSignedIn;
    await (_db.update(_db.users)..where((u) => u.id.equals(user.id))).write(UsersCompanion(
      name: Value(profile.name),
      birthDate: Value(_date(profile.birthDate)),
      age: Value(profile.age),
      skinType: Value(profile.skinType),
      skinTone: Value(profile.skinTone),
      preferences: Value(jsonEncode(profile.preferences)),
      photoPath: Value(profile.photoPath),
      updatedAt: Value(_clock().millisecondsSinceEpoch),
      dirty: const Value(true),
    ));
    await restoreSession();
    return null;
  }

  @override
  Future<void> setPremiumUntil(DateTime? until) async {
    final user = _current;
    if (user == null) return;
    // Sin cambios no se escribe: refreshVip corre en cada arranque y una
    // escritura igual marcaría la fila dirty y redibujaría el catálogo.
    if (user.premiumUntil?.millisecondsSinceEpoch == until?.millisecondsSinceEpoch) return;
    await (_db.update(_db.users)..where((u) => u.id.equals(user.id))).write(UsersCompanion(
      premiumUntil: Value(until?.millisecondsSinceEpoch),
      updatedAt: Value(_clock().millisecondsSinceEpoch),
      dirty: const Value(true),
    ));
    await restoreSession();
  }

  /// Sin servidor no hay nada que sincronizar.
  @override
  Future<void> syncAccount() async {}

  /// [password] no se usa: sin servidor, quien tiene el teléfono abierto en
  /// la sesión ya es la dueña de la cuenta (y la app puede pedir el bloqueo
  /// del teléfono).
  @override
  Future<void> deleteAccount({String? password}) async {
    final user = _current;
    if (user == null) return;
    final now = _clock().millisecondsSinceEpoch;
    await _db.transaction(() async {
      // Borradores del Studio: no tienen clave foránea, se borran de verdad
      // (no con lápida: son datos de la persona).
      await (_db.delete(_db.lookDrafts)..where((d) => d.createdBy.equals(user.id))).go();
      // Los looks publicados son contenido del catálogo: quedan, sin autor.
      await (_db.update(_db.looks)..where((l) => l.createdBy.equals(user.id))).write(LooksCompanion(
        createdBy: const Value(null),
        updatedAt: Value(now),
        dirty: const Value(true),
      ));
      // La sesión, los guardados y Mis looks se borran en cascada.
      await (_db.delete(_db.users)..where((u) => u.id.equals(user.id))).go();
    });
    _current = null;
    // Después de borrar: sin red, la cuenta se borra igual (el DNI queda
    // reservado en el servidor hasta que se libere a mano).
    await _identity.release(user.id);
  }

  // ------------------------------------------------------------ Espejo

  /// La cuenta local con ese email y contraseña (de antes del servidor), o
  /// null. No abre sesión.
  Future<AppUser?> verifyLocalCredentials({required String email, required String password}) async {
    final row = await _findByEmail(AuthRules.normalizeEmail(email));
    if (row == null || row.passwordIterations == 0) return null;
    if (!await _hasher.verify(password, _storedHash(row))) return null;
    return _toUser(row);
  }

  /// Otra cuenta de este teléfono (distinta de [exceptId]) ya usa el email o el DNI.
  Future<AuthFailure?> localConflict({required String email, String? dni, String? exceptId}) async {
    final byEmail = await _findByEmail(AuthRules.normalizeEmail(email));
    if (byEmail != null && byEmail.id != exceptId) return AuthFailure.emailInUse;
    if (dni != null) {
      final byDni = await _findByDni(dni);
      if (byDni != null && byDni.id != exceptId) return AuthFailure.dniTaken;
    }
    return null;
  }

  /// Guarda la cuenta del servidor en la base (crea o actualiza la fila con
  /// el mismo id) y, con [openSession], abre la sesión local.
  ///
  /// La contraseña vive en el servidor: la fila queda sin hash local
  /// (iteraciones 0, que [verifyLocalCredentials] nunca acepta). [dni] solo
  /// se conoce al registrar o migrar; si no viene, se conserva el que hubiera.
  /// Una fila vieja de este teléfono con el mismo email y otro id es un
  /// espejo obsoleto de esa misma persona: se borra.
  Future<void> mirrorServerAccount(RemoteAccount account, {String? dni, bool openSession = true}) async {
    final now = _clock().millisecondsSinceEpoch;
    final email = AuthRules.normalizeEmail(account.email);
    final premium = account.premiumUntil?.millisecondsSinceEpoch;
    await _db.transaction(() async {
      final stale = await _findByEmail(email);
      if (stale != null && stale.id != account.id) {
        await (_db.delete(_db.users)..where((u) => u.id.equals(stale.id))).go();
      }
      final existing = await _findById(account.id);
      final birth = account.birthDate;
      if (existing == null) {
        await _db.into(_db.users).insert(UsersCompanion.insert(
              id: account.id,
              email: email,
              passwordHash: '',
              passwordSalt: '',
              passwordIterations: 0,
              name: account.name,
              birthDate: Value(birth == null ? null : formatIsoDate(birth)),
              age: Value(birth == null ? 0 : AgePolicy.ageAt(birth, _clock())),
              dni: Value(dni),
              skinType: Value(account.skinType),
              skinTone: Value(account.skinTone),
              preferences: Value(jsonEncode(account.preferences)),
              premiumUntil: Value(premium),
              createdAt: now,
              updatedAt: now,
              dirty: const Value(false),
            ));
      } else {
        await (_db.update(_db.users)..where((u) => u.id.equals(account.id))).write(UsersCompanion(
          email: Value(email),
          passwordHash: const Value(''),
          passwordSalt: const Value(''),
          passwordIterations: const Value(0),
          name: Value(account.name),
          birthDate: Value(birth == null ? existing.birthDate : formatIsoDate(birth)),
          age: Value(birth == null ? existing.age : AgePolicy.ageAt(birth, _clock())),
          dni: Value(dni ?? existing.dni),
          skinType: Value(account.skinType),
          skinTone: Value(account.skinTone),
          preferences: Value(jsonEncode(account.preferences)),
          premiumUntil: Value(premium),
          updatedAt: Value(now),
          dirty: const Value(false),
        ));
      }
      if (openSession) await _openSession(account.id);
    });
    await restoreSession();
  }

  Future<UserRow?> _findByEmail(String email) =>
      (_db.select(_db.users)..where((u) => u.email.equals(email))).getSingleOrNull();

  Future<UserRow?> _findByDni(String digits) =>
      (_db.select(_db.users)..where((u) => u.dni.equals(digits))).getSingleOrNull();

  Future<UserRow?> _findById(String id) => (_db.select(_db.users)..where((u) => u.id.equals(id))).getSingleOrNull();

  Future<void> _openSession(String userId) =>
      _db.into(_db.sessions).insertOnConflictUpdate(SessionsCompanion.insert(userId: userId));

  Future<void> _storePassword(String userId, String password) async {
    final hash = await _hasher.hash(password);
    await (_db.update(_db.users)..where((u) => u.id.equals(userId))).write(UsersCompanion(
      passwordHash: Value(hash.hash),
      passwordSalt: Value(hash.salt),
      passwordIterations: Value(hash.iterations),
      updatedAt: Value(_clock().millisecondsSinceEpoch),
      dirty: const Value(true),
    ));
  }

  static PasswordHash _storedHash(UserRow row) =>
      PasswordHash(hash: row.passwordHash, salt: row.passwordSalt, iterations: row.passwordIterations);

  static String? _date(DateTime? date) => date == null ? null : formatIsoDate(date);

  AppUser _toUser(UserRow row) {
    final premiumUntil = row.premiumUntil;
    return AppUser(
      id: row.id,
      email: row.email,
      isAdmin: _allowLocalAdmin && row.isAdmin,
      premiumUntil: premiumUntil == null ? null : DateTime.fromMillisecondsSinceEpoch(premiumUntil),
      profile: UserProfile(
        name: row.name,
        birthDate: parseIsoDate(row.birthDate),
        age: row.age,
        skinType: row.skinType,
        skinTone: row.skinTone,
        preferences: decodeStringList(row.preferences),
        photoPath: row.photoPath,
        dni: row.dni,
      ),
    );
  }
}
