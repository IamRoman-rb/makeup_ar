import 'dart:io';

import 'package:ar_makeup_app/features/ar/domain/recipe_presets.dart';
import 'package:ar_makeup_app/features/catalog/data/catalog_seed.dart';
import 'package:ar_makeup_app/features/catalog/data/drift_catalog_repository.dart';
import 'package:ar_makeup_app/shared/data/local_db/app_database.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import '../../../helpers/old_schema.dart';

void main() {
  test('una base v4 pasa a v5 sin perder datos: columnas del catálogo del servidor y sync_state', () async {
    final dir = Directory.systemTemp.createTempSync('makeup_db_v4');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/makeup_ar.sqlite');

    final old = AppDatabase(NativeDatabase(file), seed: CatalogSeed.insertPresets);
    final id = CatalogSeed.idFor(RecipePresets.all.first.id);
    await old.into(old.users).insert(UsersCompanion.insert(
          id: 'ana',
          email: 'ana@mail.com',
          passwordHash: 'h',
          passwordSalt: 's',
          passwordIterations: 1,
          name: 'Ana',
          createdAt: 1,
          updatedAt: 1,
        ));
    await old.into(old.savedLooks).insert(SavedLooksCompanion.insert(userId: 'ana', lookId: id, createdAt: 1, updatedAt: 1));
    final before = await old.select(old.looks).get();
    await old.close();
    dropV5Schema(sqlite3.open(file.path))
      ..execute('PRAGMA user_version = 4')
      ..close();

    final db = AppDatabase(NativeDatabase(file), presetSync: CatalogSeed.syncPresets);
    addTearDown(db.close);
    final rows = await db.select(db.looks).get();
    expect(rows.map((r) => (r.id, r.steps, r.recipe)), before.map((r) => (r.id, r.steps, r.recipe)));
    for (final row in rows) {
      expect((row.remoteVersion, row.vipOnly, row.nameI18n), (null, false, null), reason: row.id);
    }
    expect(await db.select(db.syncState).get(), isEmpty);
    expect((await db.select(db.savedLooks).get()).map((s) => s.lookId), [id]);
    final look = await DriftCatalogRepository(db).look(id);
    expect(look?.vipOnly, isFalse);
    expect(look?.names, isEmpty);
    expect((await db.customSelect('PRAGMA user_version').getSingle()).data.values.single, db.schemaVersion);
  });
}
