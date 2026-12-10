import 'package:ar_makeup_app/features/auth/data/drift_auth_repository.dart';
import 'package:ar_makeup_app/features/auth/domain/app_user.dart';
import 'package:ar_makeup_app/features/auth/domain/dni.dart';
import 'package:ar_makeup_app/features/auth/domain/identity_registry.dart';
import 'package:ar_makeup_app/features/auth/domain/password_hasher.dart';
import 'package:ar_makeup_app/shared/data/local_db/app_database.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// Registro del servidor en memoria: un DNI por cuenta.
final class _FakeRegistry implements IIdentityRegistry {
  DniClaim? forced;
  final Map<String, String> owners = {}; // dni → userId
  final List<String> released = [];

  @override
  Future<DniClaim> claim({required String userId, required Dni dni}) async {
    final f = forced;
    if (f != null) return f;
    final owner = owners[dni.digits];
    if (owner != null && owner != userId) return DniClaim.taken;
    owners[dni.digits] = userId;
    return DniClaim.ok;
  }

  @override
  Future<void> release(String userId) async {
    released.add(userId);
    owners.removeWhere((_, owner) => owner == userId);
  }
}

UserProfile _person(String dni) => UserProfile(name: 'Ana', birthDate: DateTime(1996, 3, 9), dni: dni);

void main() {
  late AppDatabase db;
  late _FakeRegistry registry;
  late DriftAuthRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    registry = _FakeRegistry();
    repo = DriftAuthRepository(db,
        identity: registry, hasher: const PasswordHasher(iterations: 1), clock: () => DateTime(2026, 11, 2));
  });
  tearDown(() => db.close());

  test('el registro guarda el DNI normalizado y lo reserva en el servidor', () async {
    expect(await repo.signUp(email: 'ana@mail.com', password: 'secreta1234', profile: _person('30.123.456')), isNull);
    final user = repo.currentUser;
    expect(user?.profile.dni, '30123456');
    expect(user?.needsIdentity, isFalse);
    expect(registry.owners['30123456'], user?.id);
  });

  test('sin DNI válido o sin fecha no hay cuenta', () async {
    expect(await repo.signUp(email: 'a@mail.com', password: 'secreta1234', profile: const UserProfile(name: 'A')),
        AuthFailure.invalidDni);
    expect(await repo.signUp(email: 'a@mail.com', password: 'secreta1234', profile: _person('12AB')), AuthFailure.invalidDni);
    expect(
        await repo.signUp(
            email: 'a@mail.com', password: 'secreta1234', profile: const UserProfile(name: 'A', dni: '30123456')),
        AuthFailure.missingBirthDate);
    expect(registry.owners, isEmpty);
  });

  test('DNI repetido en el teléfono: dniTaken sin preguntar al servidor', () async {
    await repo.signUp(email: 'ana@mail.com', password: 'secreta1234', profile: _person('30123456'));
    await repo.signOut();
    registry.forced = DniClaim.ok; // aunque el servidor dijera que sí
    expect(await repo.signUp(email: 'bea@mail.com', password: 'secreta1234', profile: _person('30.123.456')),
        AuthFailure.dniTaken);
  });

  test('el servidor decide entre teléfonos: taken, offline, unavailable', () async {
    for (final (claim, failure) in [
      (DniClaim.taken, AuthFailure.dniTaken),
      (DniClaim.offline, AuthFailure.identityOffline),
      (DniClaim.unavailable, AuthFailure.identityUnavailable),
    ]) {
      registry.forced = claim;
      expect(await repo.signUp(email: 'ana@mail.com', password: 'secreta1234', profile: _person('30123456')), failure);
      expect(repo.currentUser, isNull);
    }
    expect(await db.select(db.users).get(), isEmpty);
  });

  test('la base rechaza dos cuentas con el mismo DNI (índice único)', () async {
    await repo.signUp(email: 'ana@mail.com', password: 'secreta1234', profile: _person('30123456'));
    final row = (await db.select(db.users).get()).single;
    await expectLater(
      db.into(db.users).insert(UsersCompanion.insert(
            id: 'otra',
            email: 'otra@mail.com',
            passwordHash: row.passwordHash,
            passwordSalt: row.passwordSalt,
            passwordIterations: 1,
            name: 'Otra',
            dni: const Value('30123456'),
            createdAt: 1,
            updatedAt: 1,
          )),
      throwsA(isA<SqliteException>()),
    );
  });

  test('borrar la cuenta libera el DNI en el servidor', () async {
    await repo.signUp(email: 'ana@mail.com', password: 'secreta1234', profile: _person('30123456'));
    final id = repo.currentUser?.id;
    await repo.deleteAccount();
    expect(registry.released, [id]);
    expect(registry.owners, isEmpty);
  });

  group('cuentas de antes del DNI', () {
    Future<void> legacyAccount() async {
      await repo.signUp(email: 'ana@mail.com', password: 'secreta1234', profile: _person('30123456'));
      final id = repo.currentUser?.id ?? '';
      // Como quedó una cuenta creada antes de la versión 2.
      await (db.update(db.users)..where((u) => u.id.equals(id)))
          .write(const UsersCompanion(dni: Value(null), birthDate: Value(null)));
      registry.owners.clear();
      await repo.restoreSession();
    }

    test('piden completar DNI y fecha, y quedan guardados y reservados', () async {
      await legacyAccount();
      expect(repo.currentUser?.needsIdentity, isTrue);
      expect(await repo.completeIdentity(dni: '30.123.456', birthDate: DateTime(1996, 3, 9)), isNull);
      final user = repo.currentUser;
      expect(user?.needsIdentity, isFalse);
      expect(user?.profile.dni, '30123456');
      expect(user?.profile.age, 30);
      expect(registry.owners['30123456'], user?.id);
    });

    test('completar con un DNI de otra persona falla', () async {
      await legacyAccount();
      registry.owners['31222333'] = 'otra-cuenta';
      expect(await repo.completeIdentity(dni: '31222333', birthDate: DateTime(1996, 3, 9)), AuthFailure.dniTaken);
      expect(repo.currentUser?.profile.dni, isNull);
    });

    test('si ya tenía DNI, completar solo agrega la fecha y no lo cambia', () async {
      await repo.signUp(email: 'ana@mail.com', password: 'secreta1234', profile: _person('30123456'));
      final id = repo.currentUser?.id ?? '';
      await (db.update(db.users)..where((u) => u.id.equals(id))).write(const UsersCompanion(birthDate: Value(null)));
      await repo.restoreSession();
      expect(await repo.completeIdentity(dni: '99999999', birthDate: DateTime(2000, 1, 1)), isNull);
      expect(repo.currentUser?.profile.dni, '30123456');
      expect(repo.currentUser?.profile.birthDate, DateTime(2000, 1, 1));
    });
  });

  test('editar el perfil no toca el DNI', () async {
    await repo.signUp(email: 'ana@mail.com', password: 'secreta1234', profile: _person('30123456'));
    await repo.updateProfile(UserProfile(name: 'Ana María', birthDate: DateTime(1996, 3, 9), dni: '11111111'));
    expect(repo.currentUser?.profile.dni, '30123456');
    expect(repo.currentUser?.profile.name, 'Ana María');
  });
}
