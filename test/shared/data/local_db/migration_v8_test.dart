import 'dart:convert';
import 'dart:io';

import 'package:ar_makeup_app/features/ar/domain/makeup_recipe.dart';
import 'package:ar_makeup_app/features/ar/domain/recipe_presets.dart';
import 'package:ar_makeup_app/features/catalog/data/catalog_seed.dart';
import 'package:ar_makeup_app/shared/data/local_db/app_database.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  test('v7 → v8 pone al día la receta de un preset que ya estaba sembrado', () async {
    final dir = Directory.systemTemp.createTempSync('makeup_db_v7');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/makeup_ar.sqlite');

    // Base v7 con la receta vieja de "Gótico vampiro" (labios con brillo 0,55).
    final id = CatalogSeed.idFor('gothic_vampire');
    final old = AppDatabase(NativeDatabase(file), seed: CatalogSeed.insertPresets);
    await (old.update(old.looks)..where((t) => t.id.equals(id))).write(LooksCompanion(
          recipe: Value(jsonEncode({
            'schema': kMakeupRecipeSchemaV2,
            'name': 'Gótico vampiro',
            'lips': {'color': '#5A121E', 'opacity': 0.9, 'finish': 'gloss', 'gloss': 0.55},
          })),
        ));
    await old.close();
    sqlite3.open(file.path)
      ..execute('PRAGMA user_version = 7')
      ..close();

    final db = AppDatabase(NativeDatabase(file), presetSync: CatalogSeed.syncPresets);
    addTearDown(db.close);
    final row = await (db.select(db.looks)..where((t) => t.id.equals(id))).getSingle();
    final preset = RecipePresets.all.firstWhere((p) => p.id == 'gothic_vampire');
    expect(row.recipe, isNotNull);
    expect(jsonDecode(row.recipe ?? ''), preset.recipe.toJson());
    expect((await db.customSelect('PRAGMA user_version').getSingle()).data.values.single, 8);
  });
}
