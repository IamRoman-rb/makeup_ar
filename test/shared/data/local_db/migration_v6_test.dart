import 'dart:io';

import 'package:ar_makeup_app/shared/data/local_db/app_database.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  test('v5 → v6 borra el DNI guardado y conserva la cuenta y el tono de piel', () async {
    final dir = Directory.systemTemp.createTempSync('makeup_db_v5');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/makeup_ar.sqlite');

    // La v6 no cambia tablas: una base con DNI y user_version 5 es una v5.
    final v5 = AppDatabase(NativeDatabase(file));
    await v5.into(v5.users).insert(UsersCompanion.insert(
          id: 'ana',
          email: 'ana@mail.com',
          passwordHash: 'h',
          passwordSalt: 's',
          passwordIterations: 1,
          name: 'Ana',
          dni: const Value('30123456'),
          skinTone: const Value('Medium'),
          createdAt: 1,
          updatedAt: 1,
        ));
    await v5.close();
    sqlite3.open(file.path)
      ..execute('PRAGMA user_version = 5')
      ..close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final user = (await db.select(db.users).get()).single;
    expect(user.id, 'ana');
    expect(user.dni, isNull);
    expect(user.skinTone, 'Medium');
  });
}
