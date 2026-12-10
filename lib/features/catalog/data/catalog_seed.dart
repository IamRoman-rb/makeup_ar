import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../shared/data/local_db/app_database.dart';
import '../../ar/domain/makeup_recipe.dart';
import '../../ar/domain/recipe_presets.dart';
import '../../studio/domain/studio_look.dart';

/// Catálogo inicial de una base nueva (y el de la migración v3): un look por
/// preset local ([RecipePresets.all]) con su ocasión como categoría, receta para
/// "Probar en AR" y sin tutorial.
///
/// Los ids son estables (`preset-<id>`): cuando haya servidor, el mismo preset
/// sembrado en dos teléfonos es el mismo look, no dos.
abstract final class CatalogSeed {
  static String idFor(String presetId) => 'preset-$presetId';

  static Future<void> insertPresets(AppDatabase db, {DateTime? now}) => db.batch((batch) {
    batch.insertAll(db.looks, _rows(now));
  });

  /// Pone los presets de la base al día con [RecipePresets.all]: borra los
  /// looks `preset-*` que ya no existen (y quién los tenía guardados) e
  /// inserta los que faltan. Los que siguen existiendo no se tocan; los looks
  /// de admins y "Mis looks" tampoco. Idempotente.
  ///
  /// Borra de verdad, sin lápida: la sincronización con el servidor todavía
  /// no existe, y el servidor borra sus presets viejos por su cuenta
  /// (`npm run catalog:seed`).
  static Future<void> syncPresets(AppDatabase db, {DateTime? now}) => db.transaction(() async {
    final current = {for (final preset in RecipePresets.all) idFor(preset.id)};
    final stale = await (db.select(
      db.looks,
    )..where((t) => t.id.like('${idFor('')}%') & t.id.isNotIn(current))).map((row) => row.id).get();
    if (stale.isNotEmpty) {
      await (db.delete(db.savedLooks)..where((t) => t.lookId.isIn(stale))).go();
      await (db.delete(db.looks)..where((t) => t.id.isIn(stale))).go();
    }
    await db.batch((batch) {
      batch.insertAll(db.looks, _rows(now), mode: InsertMode.insertOrIgnore);
    });
  });

  static List<LooksCompanion> _rows(DateTime? now) {
    final ms = (now ?? DateTime.now()).millisecondsSinceEpoch;
    final presets = RecipePresets.all;
    return [
      for (var i = 0; i < presets.length; i++)
        LooksCompanion.insert(
          id: idFor(presets[i].id),
          name: presets[i].recipe.name,
          category: presets[i].category,
          recipe: Value(jsonEncode(presets[i].recipe.toJson())),
          recipeSchema: const Value(kMakeupRecipeSchemaV2),
          minEngine: const Value(kMakeupEngineVersion),
          source: Value(jsonEncode({'type': LookSourceType.manual.wireName})),
          // Enteros chicos: los presets van primero en el catálogo.
          sortOrder: Value(i),
          createdAt: ms,
          updatedAt: ms,
          // Contenido de la app, no un cambio del usuario: nada que subir.
          dirty: const Value(false),
        ),
    ];
  }
}
