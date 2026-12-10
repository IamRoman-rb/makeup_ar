import 'dart:io';

import 'package:ar_makeup_app/features/ar/domain/recipe_presets.dart';
import 'package:ar_makeup_app/features/catalog/data/catalog_seed.dart';
import 'package:ar_makeup_app/shared/data/local_db/app_database.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

LooksCompanion _look(String id, {String category = 'Lips'}) =>
    LooksCompanion.insert(id: id, name: id, category: category, createdAt: 1, updatedAt: 1);

void main() {
  test('una base v2 con los presets viejos pasa a v3 con los filtros por ocasión', () async {
    final dir = Directory.systemTemp.createTempSync('makeup_db_v2');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/makeup_ar.sqlite');

    // Una base con dos presets viejos, uno guardado, y un look de un admin.
    final old = AppDatabase(NativeDatabase(file));
    await old
        .into(old.users)
        .insert(
          UsersCompanion.insert(
            id: 'ana',
            email: 'ana@mail.com',
            passwordHash: 'h',
            passwordSalt: 's',
            passwordIterations: 1,
            name: 'Ana',
            createdAt: 1,
            updatedAt: 1,
          ),
        );
    await old.into(old.looks).insert(_look('preset-classic_red'));
    await old.into(old.looks).insert(_look('preset-natural'));
    await old.into(old.looks).insert(_look('tutorial-de-admin', category: 'Eyes'));
    await old
        .into(old.savedLooks)
        .insert(SavedLooksCompanion.insert(userId: 'ana', lookId: 'preset-classic_red', createdAt: 1, updatedAt: 1));
    await old
        .into(old.savedLooks)
        .insert(SavedLooksCompanion.insert(userId: 'ana', lookId: 'tutorial-de-admin', createdAt: 1, updatedAt: 1));
    await old.close();
    sqlite3.open(file.path)
      ..execute('PRAGMA user_version = 2')
      ..close();

    final db = AppDatabase(NativeDatabase(file), presetSync: CatalogSeed.syncPresets);
    addTearDown(db.close);
    final looks = {for (final row in await db.select(db.looks).get()) row.id: row};
    final presetIds = {for (final preset in RecipePresets.all) CatalogSeed.idFor(preset.id)};
    expect(looks.keys.toSet(), {...presetIds, 'tutorial-de-admin'});
    for (final preset in RecipePresets.all) {
      expect(looks[CatalogSeed.idFor(preset.id)]?.category, preset.category);
    }
    // Lo guardado que apuntaba a un preset viejo se va; lo demás queda.
    final saved = await db.select(db.savedLooks).get();
    expect(saved.map((s) => s.lookId), ['tutorial-de-admin']);
    expect((await db.customSelect('PRAGMA user_version').getSingle()).data.values.single, 3);
  });

  test('syncPresets es idempotente y no pisa los presets que ya están', () async {
    final db = AppDatabase(NativeDatabase.memory(), seed: CatalogSeed.insertPresets);
    addTearDown(db.close);
    final id = CatalogSeed.idFor(RecipePresets.all.first.id);
    await (db.update(
      db.looks,
    )..where((t) => t.id.equals(id))).write(const LooksCompanion(steps: Value('[{"title":"x"}]')));
    await CatalogSeed.syncPresets(db);
    await CatalogSeed.syncPresets(db);
    final rows = await db.select(db.looks).get();
    expect(rows, hasLength(RecipePresets.all.length));
    expect(rows.firstWhere((r) => r.id == id).steps, '[{"title":"x"}]');
  });
}
