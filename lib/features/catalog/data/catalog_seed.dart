import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../shared/data/local_db/app_database.dart';
import '../../ar/domain/makeup_recipe.dart';
import '../../ar/domain/recipe_presets.dart';
import '../../studio/domain/studio_look.dart';
import '../domain/preset_tutorials.dart';

/// Catálogo inicial de una base nueva (y el de las migraciones v3 y v4): un
/// look por preset local ([RecipePresets.all]) con su ocasión como categoría,
/// receta para "Probar en AR" y su paso a paso ([PresetTutorials]).
///
/// Los ids son estables (`preset-<id>`): cuando haya servidor, el mismo preset
/// sembrado en dos teléfonos es el mismo look, no dos.
abstract final class CatalogSeed {
  static String idFor(String presetId) => 'preset-$presetId';

  /// Portada empaquetada del preset (assets/covers/, fotos de banco libres:
  /// créditos en assets/covers/CREDITS.md). LookCover la resuelve.
  static String coverFor(String presetId) => 'asset:covers/$presetId.webp';

  static Future<void> insertPresets(AppDatabase db, {DateTime? now}) => db.batch((batch) {
    batch.insertAll(db.looks, _rows(now));
  });

  /// Pone los presets de la base al día con [RecipePresets.all]: borra los
  /// looks `preset-*` que ya no existen (y quién los tenía guardados), inserta
  /// los que faltan y reescribe los que siguen (nombre, categoría, receta,
  /// tutorial, portada, orden): son contenido de la app, nadie los edita en
  /// el teléfono. Los looks de admins y "Mis looks" no se tocan. Idempotente.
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
      for (final row in _rows(now)) {
        // createdAt queda el de la primera siembra.
        batch.insert(db.looks, row, onConflict: DoUpdate((_) => row.copyWith(createdAt: const Value.absent())));
      }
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
          image: Value(coverFor(presets[i].id)),
          steps: Value(jsonEncode([for (final step in PresetTutorials.stepsFor(presets[i].id)) step.toJson()])),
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
