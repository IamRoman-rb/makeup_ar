import 'dart:io';

import 'package:ar_makeup_app/shared/data/local_db/app_database.dart';
import 'package:ar_makeup_app/shared/data/local_db/database_cipher.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

const _key = '000102030405060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e1f';
const _otherKey = 'ff0102030405060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e1f';

UsersCompanion _user(String id) => UsersCompanion.insert(
      updatedAt: 1,
      id: id,
      email: '$id@ejemplo.com',
      passwordHash: 'h',
      passwordSalt: 's',
      passwordIterations: 1,
      name: 'Nombre secreto $id',
      createdAt: 1,
    );

bool _isPlain(File file) => String.fromCharCodes(file.readAsBytesSync().take(15)) == 'SQLite format 3';

bool _contains(File file, String text) => String.fromCharCodes(file.readAsBytesSync()).contains(text);

void main() {
  late Directory dir;
  late File file;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('makeup_db_cipher');
    file = File('${dir.path}/makeup_ar.sqlite');
  });

  tearDown(() => dir.deleteSync(recursive: true));

  AppDatabase openWith(String? key) =>
      AppDatabase(NativeDatabase(file, setup: key == null ? null : DatabaseCipher.setup(key)));

  test('una base nueva queda cifrada y se vuelve a abrir con la misma clave', () async {
    final db = openWith(_key);
    await db.into(db.users).insert(_user('ana'));
    await db.close();

    expect(_isPlain(file), isFalse);
    expect(_contains(file, 'Nombre secreto'), isFalse);

    final again = openWith(_key);
    final users = await again.select(again.users).get();
    expect(users.single.name, 'Nombre secreto ana');
    await again.close();
  });

  test('una base vieja en claro se cifra en el lugar sin perder datos', () async {
    final plain = openWith(null);
    await plain.into(plain.users).insert(_user('beto'));
    await plain.close();
    expect(_isPlain(file), isTrue);

    final db = openWith(_key);
    expect((await db.select(db.users).get()).single.id, 'beto');
    await db.close();

    expect(_isPlain(file), isFalse);
    expect(_contains(file, 'Nombre secreto'), isFalse);
  });

  test('otra clave no abre la base: DatabaseKeyMismatch', () async {
    final db = openWith(_key);
    await db.into(db.users).insert(_user('caro'));
    await db.close();

    final wrong = openWith(_otherKey);
    await expectLater(wrong.select(wrong.users).get(), throwsA(isA<DatabaseKeyMismatch>()));
    await wrong.close();
  });

  test('sin clave, SQLite no puede leer la base cifrada', () async {
    final db = openWith(_key);
    await db.into(db.users).insert(_user('dani'));
    await db.close();

    final noKey = AppDatabase(NativeDatabase(file));
    await expectLater(noKey.select(noKey.users).get(), throwsA(isA<SqliteException>()));
    await noKey.close();
  });

  test('la clave tiene que ser de 32 bytes en hexadecimal', () {
    expect(DatabaseCipher.isValidKey(_key), isTrue);
    expect(DatabaseCipher.isValidKey(_key.toUpperCase()), isFalse);
    expect(DatabaseCipher.isValidKey(_key.substring(2)), isFalse);
    expect(() => DatabaseCipher.setup("x' ; DROP"), throwsArgumentError);
  });

  test('con la base en otro isolate (como drift_flutter), el error llega con el marcador', () async {
    final db = openWith(_key);
    await db.into(db.users).insert(_user('fede'));
    await db.close();

    final wrong = AppDatabase(NativeDatabase.createInBackground(file, setup: DatabaseCipher.setup(_otherKey)));
    Object? error;
    try {
      await wrong.select(wrong.users).get();
    } catch (e) {
      error = e;
    }
    expect('$error', contains(DatabaseKeyMismatch.marker));
    await wrong.close().catchError((Object _) {});
  });

  test('las bases de los tests (en memoria) siguen andando sin clave', () async {
    final db = AppDatabase(NativeDatabase.memory());
    await db.into(db.users).insert(_user('eli'));
    expect(await db.select(db.users).get(), hasLength(1));
    await db.close();
  });
}
