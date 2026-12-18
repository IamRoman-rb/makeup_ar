import 'dart:io';

import 'package:ar_makeup_app/features/auth/data/account_deletion.dart';
import 'package:ar_makeup_app/features/auth/data/drift_auth_repository.dart';
import 'package:ar_makeup_app/features/auth/data/profile_photo_store.dart';
import 'package:ar_makeup_app/features/auth/data/secure_session_token_store.dart';
import 'package:ar_makeup_app/features/auth/data/server_auth_repository.dart';
import 'package:ar_makeup_app/features/auth/data/server_session.dart';
import 'package:ar_makeup_app/features/auth/domain/app_user.dart';
import 'package:ar_makeup_app/features/auth/domain/auth_server.dart';
import 'package:ar_makeup_app/features/auth/domain/password_hasher.dart';
import 'package:ar_makeup_app/shared/data/local_db/app_database.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_auth_server.dart';

final _profile = UserProfile(name: 'Ana', birthDate: DateTime(1990, 5, 4), skinTone: 'Medium');

void main() {
  late AppDatabase db;
  late FakeAuthServer server;
  late MemorySessionTokenStore store;
  late DriftAuthRepository local;
  late ServerSession session;
  late ServerAuthRepository repo;

  ServerAuthRepository build() {
    session = ServerSession(server, store);
    return ServerAuthRepository(local: local, server: server, session: session);
  }

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    server = FakeAuthServer();
    store = MemorySessionTokenStore();
    local = DriftAuthRepository(db, hasher: const PasswordHasher(iterations: 1), allowLocalAdmin: false);
    repo = build();
  });

  tearDown(() async {
    await repo.dispose();
    await session.dispose();
    await db.close();
  });

  group('registro', () {
    test('crea la cuenta en el servidor, guarda los tokens y el espejo local', () async {
      expect(await repo.signUp(email: 'Ana@Mail.com ', password: 'secreta1234', profile: _profile), isNull);
      final user = repo.currentUser;
      expect(user?.email, 'ana@mail.com');
      expect(user?.onServer, isTrue);
      expect(user?.needsIdentity, isFalse);
      expect(server.accounts[user?.id], isNotNull);
      expect(store.current, isNotNull);
      // La contraseña vive en el servidor: el espejo no la tiene. Sin DNI; el
      // tono de piel elegido queda solo en el teléfono.
      final row = await db.select(db.users).getSingle();
      expect((row.passwordIterations, row.passwordHash, row.dni, row.skinTone), (0, '', null, _profile.skinTone));
    });

    test('regla de contraseña del servidor y errores del servidor', () async {
      expect(await repo.signUp(email: 'ana@mail.com', password: 'cortita1', profile: _profile), AuthFailure.weakPassword);
      expect(await repo.signUp(email: 'ana@mail.com', password: 'sololetrasaaaa', profile: _profile), AuthFailure.weakPassword);
      server.seed(id: 'otra-0001', email: 'ana@mail.com', password: 'otra123456');
      expect(await repo.signUp(email: 'ana@mail.com', password: 'secreta1234', profile: _profile), AuthFailure.emailInUse);
      server.failAll = AuthServerError.offline;
      expect(await repo.signUp(email: 'dani@mail.com', password: 'secreta1234', profile: _profile), AuthFailure.offline);
      expect(repo.currentUser, isNull);
      expect(store.current, isNull);
    });
  });

  group('login', () {
    test('cuenta del servidor (por ejemplo, creada en la web) en un teléfono nuevo', () async {
      final until = DateTime.utc(2027, 1, 10);
      server.seed(id: 'web-0001', email: 'ana@mail.com', password: 'secreta1234', premiumUntil: until);
      expect(await repo.signIn(email: 'ana@mail.com', password: 'secreta1234'), isNull);
      final user = repo.currentUser;
      expect(user?.id, 'web-0001');
      expect(user?.premiumUntil?.millisecondsSinceEpoch, until.millisecondsSinceEpoch);
      expect(user?.needsIdentity, isFalse);
      // El servidor no tiene el tono de piel: en un teléfono nuevo queda sin definir.
      expect(user?.profile.skinTone, SkinTone.unset);
    });

    test('contraseña mala; sin red no entra (la sesión necesita al servidor)', () async {
      server.seed(id: 'web-0001', email: 'ana@mail.com', password: 'secreta1234');
      expect(await repo.signIn(email: 'ana@mail.com', password: 'mala1234567'), AuthFailure.wrongCredentials);
      server.failAll = AuthServerError.offline;
      expect(await repo.signIn(email: 'ana@mail.com', password: 'secreta1234'), AuthFailure.offline);
      expect(repo.currentUser, isNull);
    });

    test('la sesión sobrevive a un reinicio; una sesión local sin tokens se cierra una vez', () async {
      expect(await repo.signUp(email: 'ana@mail.com', password: 'secreta1234', profile: _profile), isNull);
      await repo.dispose();
      repo = build();
      expect((await repo.restoreSession())?.email, 'ana@mail.com');
      expect(repo.sessionWasReset, isFalse);

      // App actualizada desde la versión solo local: hay sesión pero no tokens.
      await store.clear();
      await repo.dispose();
      repo = build();
      expect(await repo.restoreSession(), isNull);
      expect(repo.sessionWasReset, isTrue);
      repo.acknowledgeSessionReset();
      expect(repo.sessionWasReset, isFalse);
    });

    test('si el servidor revoca la sesión, se cierra también en el teléfono', () async {
      expect(await repo.signUp(email: 'ana@mail.com', password: 'secreta1234', profile: _profile), isNull);
      server.revokeAll();
      await repo.syncAccount();
      await pumpEventQueue();
      expect(repo.currentUser, isNull);
      expect(repo.sessionWasReset, isTrue);
      expect(store.current, isNull);
    });
  });

  group('migración de cuentas locales', () {
    Future<String> localAccount() async {
      expect(await local.signUp(email: 'ana@mail.com', password: 'secreta1234', profile: _profile), isNull);
      final id = local.currentUser?.id ?? '';
      await local.signOut();
      return id;
    }

    test('el registro manda la versión de términos y privacidad que aceptó', () async {
      expect(
        await repo.signUp(email: 'ana@mail.com', password: 'secreta1234', profile: _profile, policyVersion: 'v1.0 - 2026-12-15'),
        isNull,
      );
      expect(server.lastRegisterPolicyVersion, 'v1.0 - 2026-12-15');
    });

    test('contraseña que ya cumple: migra sola al entrar, con el mismo id', () async {
      final id = await localAccount();
      expect(await repo.signIn(email: 'ana@mail.com', password: 'secreta1234'), isNull);
      expect(repo.currentUser?.id, id);
      expect(server.accounts[id], isNotNull);
      expect(server.lastRegisterPolicyVersion, isNull, reason: 'la migración no inventa una aceptación: la pide el aviso');
      expect(store.current, isNotNull);
      // Ya no hay contraseña local: la próxima vez entra por el servidor.
      expect((await db.select(db.users).getSingle()).passwordIterations, 0);
    });

    test('contraseña vieja corta: pide una nueva y migra con ella', () async {
      // Cuenta de antes de la regla nueva (6 caracteres): se escribe directo.
      final id = await localAccount();
      await _setLocalPassword(db, id, 'abc123');

      expect(await repo.signIn(email: 'ana@mail.com', password: 'abc123'), AuthFailure.migrationRequired);
      final needs = await repo.needsFor(email: 'ana@mail.com', password: 'abc123');
      expect((needs?.newPassword, needs?.identity), (true, false));
      expect(await repo.migrate(email: 'ana@mail.com', password: 'abc123', newPassword: 'corta'), AuthFailure.weakPassword);
      expect(await repo.migrate(email: 'ana@mail.com', password: 'abc123', newPassword: 'nueva12345'), isNull);
      expect(repo.currentUser?.id, id);
      expect(server.accounts[id]?.password, 'nueva12345');
    });

    test('cuenta local sin fecha de nacimiento: la pide antes de migrar', () async {
      final id = await localAccount();
      await (db.update(db.users)..where((u) => u.id.equals(id))).write(const UsersCompanion(birthDate: Value(null)));
      expect(await repo.signIn(email: 'ana@mail.com', password: 'secreta1234'), AuthFailure.migrationRequired);
      final needs = await repo.needsFor(email: 'ana@mail.com', password: 'secreta1234');
      expect((needs?.newPassword, needs?.identity), (false, true));
      expect(await repo.migrate(email: 'ana@mail.com', password: 'secreta1234'), AuthFailure.missingBirthDate);
      expect(
        await repo.migrate(email: 'ana@mail.com', password: 'secreta1234', birthDate: DateTime(1991, 2, 3)),
        isNull,
      );
      expect(repo.currentUser?.profile.birthDate, DateTime(1991, 2, 3));
    });

    test('el email ya es de otra cuenta del servidor: contraseña incorrecta', () async {
      await localAccount();
      server.seed(id: 'web-0001', email: 'ana@mail.com', password: 'otra123456');
      expect(await repo.signIn(email: 'ana@mail.com', password: 'secreta1234'), AuthFailure.wrongCredentials);
      expect(repo.currentUser, isNull);
    });

    test('contraseña local mala: no hay migración', () async {
      await localAccount();
      expect(await repo.signIn(email: 'ana@mail.com', password: 'mala1234567'), AuthFailure.wrongCredentials);
      expect(await repo.needsFor(email: 'ana@mail.com', password: 'mala1234567'), isNull);
    });

    test('registrarse con el email de una cuenta local: que entre con ella', () async {
      await localAccount();
      expect(await repo.signUp(email: 'ana@mail.com', password: 'secreta1234', profile: _profile), AuthFailure.emailInUse);
    });
  });

  group('VIP y cuenta', () {
    test('syncAccount trae el VIP comprado fuera de la app', () async {
      expect(await repo.signUp(email: 'ana@mail.com', password: 'secreta1234', profile: _profile), isNull);
      final id = repo.currentUser?.id ?? '';
      expect(repo.currentUser?.isPremiumAt(DateTime.now()), isFalse);
      final until = DateTime.now().add(const Duration(days: 30)).toUtc();
      server.setPremium(id, until);
      await repo.syncAccount();
      expect(repo.currentUser?.premiumUntil?.millisecondsSinceEpoch, until.millisecondsSinceEpoch);
      expect(repo.currentUser?.isPremiumAt(DateTime.now()), isTrue);
      // Sin red no cambia nada ni lanza.
      server.failAll = AuthServerError.offline;
      await repo.syncAccount();
      expect(repo.currentUser?.isPremiumAt(DateTime.now()), isTrue);
    });

    test('perfil: se guarda en el teléfono y se sube al servidor, salvo el tono de piel', () async {
      expect(await repo.signUp(email: 'ana@mail.com', password: 'secreta1234', profile: _profile), isNull);
      final id = repo.currentUser?.id ?? '';
      const edited = UserProfile(name: 'Ana María', skinType: 'Dry', skinTone: 'Tan', preferences: ['Natural']);
      expect(await repo.updateProfile(edited), isNull);
      expect(repo.currentUser?.profile.name, 'Ana María');
      expect(server.accounts[id]?.account.name, 'Ana María');
      // Al traer la cuenta del servidor no se pierde el tono local.
      await repo.syncAccount();
      expect(repo.currentUser?.profile.skinTone, 'Tan');
    });

    test('cambiar la contraseña: la verifica el servidor y entrega tokens nuevos', () async {
      expect(await repo.signUp(email: 'ana@mail.com', password: 'secreta1234', profile: _profile), isNull);
      final before = store.current?.accessToken;
      expect(await repo.changePassword(current: 'mala1234567', next: 'nueva12345'), AuthFailure.wrongCredentials);
      expect(await repo.changePassword(current: 'secreta1234', next: 'corta'), AuthFailure.weakPassword);
      expect(await repo.changePassword(current: 'secreta1234', next: 'nueva12345'), isNull);
      expect(store.current?.accessToken, isNot(before));
      expect(server.accounts[repo.currentUser?.id]?.password, 'nueva12345');
    });

    test('cerrar sesión: borra los tokens y avisa al servidor', () async {
      expect(await repo.signUp(email: 'ana@mail.com', password: 'secreta1234', profile: _profile), isNull);
      await repo.signOut();
      expect(repo.currentUser, isNull);
      expect(store.current, isNull);
      expect(server.calls, contains('logout'));
    });
  });

  group('borrar la cuenta', () {
    late Directory root;

    setUp(() => root = Directory.systemTemp.createTempSync('server_auth_delete'));
    tearDown(() => root.deleteSync(recursive: true));

    AccountDeletion deletion() =>
        AccountDeletion(auth: repo, photos: ProfilePhotoStore(baseDirectory: () async => root));

    test('pide la contraseña al servidor; mala o sin red no borra nada', () async {
      expect(await repo.signUp(email: 'ana@mail.com', password: 'secreta1234', profile: _profile), isNull);
      final id = repo.currentUser?.id ?? '';
      expect(await deletion().run(), AccountDeletionResult.wrongPassword);
      expect(await deletion().run(password: 'mala1234567'), AccountDeletionResult.wrongPassword);
      server.failAll = AuthServerError.offline;
      expect(await deletion().run(password: 'secreta1234'), AccountDeletionResult.offline);
      expect(server.accounts, contains(id));
      expect(await db.select(db.users).get(), hasLength(1));

      server.failAll = null;
      expect(await deletion().run(password: 'secreta1234'), AccountDeletionResult.deleted);
      expect(server.accounts, isNot(contains(id)));
      expect(await db.select(db.users).get(), isEmpty);
      expect(store.current, isNull);
    });
  });
}

/// Contraseña local de antes de la regla nueva (el repositorio ya no deja
/// ponerla): se escribe el hash directo en la fila.
Future<void> _setLocalPassword(AppDatabase db, String userId, String password) async {
  final hash = await const PasswordHasher(iterations: 1).hash(password);
  await (db.update(db.users)..where((u) => u.id.equals(userId))).write(UsersCompanion(
    passwordHash: Value(hash.hash),
    passwordSalt: Value(hash.salt),
    passwordIterations: Value(hash.iterations),
  ));
}
