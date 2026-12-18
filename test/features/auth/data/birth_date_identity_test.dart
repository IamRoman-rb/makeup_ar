import 'package:ar_makeup_app/features/auth/data/drift_auth_repository.dart';
import 'package:ar_makeup_app/features/auth/domain/app_user.dart';
import 'package:ar_makeup_app/features/auth/domain/password_hasher.dart';
import 'package:ar_makeup_app/shared/data/local_db/app_database.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// La única identidad que pide la cuenta es la fecha de nacimiento (para la
/// edad mínima). El DNI ya no se pide (docs/compliance/LEGAL_MATRIX.md).
void main() {
  late AppDatabase db;
  late DriftAuthRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = DriftAuthRepository(db, hasher: const PasswordHasher(iterations: 1), clock: () => DateTime(2026, 11, 2));
  });
  tearDown(() => db.close());

  test('sin fecha de nacimiento no hay cuenta', () async {
    expect(await repo.signUp(email: 'a@mail.com', password: 'secreta1234', profile: const UserProfile(name: 'A')),
        AuthFailure.missingBirthDate);
    expect(await db.select(db.users).get(), isEmpty);
  });

  test('el registro no guarda DNI y el tono de piel es opcional', () async {
    final profile = UserProfile(name: 'Ana', birthDate: DateTime(1996, 3, 9));
    expect(await repo.signUp(email: 'ana@mail.com', password: 'secreta1234', profile: profile), isNull);
    final row = (await db.select(db.users).get()).single;
    expect(row.dni, isNull);
    expect(row.skinTone, SkinTone.unset);
    expect(repo.currentUser?.needsIdentity, isFalse);
  });

  test('una cuenta local sin fecha la completa al entrar', () async {
    await repo.signUp(
        email: 'ana@mail.com', password: 'secreta1234', profile: UserProfile(name: 'Ana', birthDate: DateTime(1996, 3, 9)));
    final id = repo.currentUser?.id ?? '';
    await (db.update(db.users)..where((u) => u.id.equals(id))).write(const UsersCompanion(birthDate: Value(null)));
    await repo.restoreSession();
    expect(repo.currentUser?.needsIdentity, isTrue);

    expect(await repo.completeIdentity(birthDate: DateTime(1996, 3, 9)), isNull);
    expect(repo.currentUser?.needsIdentity, isFalse);
    expect(repo.currentUser?.profile.age, 30);
  });
}
