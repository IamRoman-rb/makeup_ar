import 'dart:io';

import 'package:ar_makeup_app/features/ar/domain/recipe_presets.dart';
import 'package:ar_makeup_app/features/catalog/data/catalog_seed.dart';
import 'package:ar_makeup_app/shared/data/local_db/app_database.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  test('v6 → v7 siembra los presets que faltan (delineados y Azul hielo) sin tocar los guardados', () async {
    final dir = Directory.systemTemp.createTempSync('makeup_db_v6');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/makeup_ar.sqlite');

    // Como quedó una base v6 del build 10: sembrada con los 11 looks de antes.
    final missing = [for (final p in RecipePresets.all) if (p.id.startsWith('liner_') || p.id == 'cocktail_icy_blue') CatalogSeed.idFor(p.id)];
    expect(missing, hasLength(7));
    final old = AppDatabase(NativeDatabase(file), seed: CatalogSeed.insertPresets);
    await (old.delete(old.looks)..where((t) => t.id.isIn(missing))).go();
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
    final saved = CatalogSeed.idFor('day_champagne');
    await old.into(old.savedLooks).insert(SavedLooksCompanion.insert(userId: 'ana', lookId: saved, createdAt: 1, updatedAt: 1));
    await old.close();
    sqlite3.open(file.path)
      ..execute('PRAGMA user_version = 6')
      ..close();

    final db = AppDatabase(NativeDatabase(file), presetSync: CatalogSeed.syncPresets);
    addTearDown(db.close);
    final ids = (await db.select(db.looks).get()).map((r) => r.id).toSet();
    expect(ids, containsAll(missing));
    expect(ids, hasLength(RecipePresets.all.length));
    expect((await db.select(db.savedLooks).get()).map((s) => s.lookId), [saved]);
    expect((await db.customSelect('PRAGMA user_version').getSingle()).data.values.single, db.schemaVersion);
  });
}
