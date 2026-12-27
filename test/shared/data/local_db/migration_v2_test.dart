import 'dart:io';

import 'package:ar_makeup_app/shared/data/local_db/app_database.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import '../../../helpers/old_schema.dart';

void main() {
  test('una base v1 (sin DNI) pasa a v2 sin perder cuentas y con el DNI único', () async {
    final dir = Directory.systemTemp.createTempSync('makeup_db_v1');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/makeup_ar.sqlite');

    // Una v2 con una cuenta, a la que se le saca lo de la v2: queda como v1.
    final v2 = AppDatabase(NativeDatabase(file));
    await v2.into(v2.users).insert(UsersCompanion.insert(
          id: 'ana',
          email: 'ana@mail.com',
          passwordHash: 'h',
          passwordSalt: 's',
          passwordIterations: 1,
          name: 'Ana',
          createdAt: 1,
          updatedAt: 1,
        ));
    await v2.close();
    dropV5Schema(sqlite3.open(file.path))
      ..execute('DROP INDEX users_dni')
      ..execute('ALTER TABLE users DROP COLUMN dni')
      ..execute('PRAGMA user_version = 1')
      ..close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final users = await db.select(db.users).get();
    expect(users.single.id, 'ana');
    expect(users.single.dni, isNull);

    await (db.update(db.users)..where((u) => u.id.equals('ana'))).write(const UsersCompanion(dni: Value('30123456')));
    await expectLater(
      db.into(db.users).insert(UsersCompanion.insert(
            id: 'otra',
            email: 'otra@mail.com',
            passwordHash: 'h',
            passwordSalt: 's',
            passwordIterations: 1,
            name: 'Otra',
            dni: const Value('30123456'),
            createdAt: 1,
            updatedAt: 1,
          )),
      throwsA(isA<SqliteException>()),
    );
    // Varias cuentas viejas sin DNI no chocan con el índice (NULL se repite).
    await db.into(db.users).insert(UsersCompanion.insert(
          id: 'bea',
          email: 'bea@mail.com',
          passwordHash: 'h',
          passwordSalt: 's',
          passwordIterations: 1,
          name: 'Bea',
          createdAt: 1,
          updatedAt: 1,
        ));
    final version = await db.customSelect('PRAGMA user_version').getSingle();
    // Sigue de largo hasta la versión actual (v3 solo cambia datos).
    expect(version.data.values.single, db.schemaVersion);
  });
}
