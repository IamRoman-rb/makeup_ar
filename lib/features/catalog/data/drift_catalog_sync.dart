import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../shared/data/local_db/app_database.dart';
import '../../ar/domain/makeup_recipe.dart';
import '../../ar/domain/recipe_presets.dart';
import '../../studio/domain/studio_look.dart';
import '../domain/catalog_sync.dart';
import '../domain/preset_tutorials.dart';
import 'catalog_seed.dart';

/// [ICatalogSync] sobre la tabla `looks` (docs/ar_engine/CATALOG_API.md §7).
///
/// - El servidor gana por id: un preset sembrado (`preset-<id>`) se reescribe
///   con lo que mande el servidor y queda con su `remote_version`.
/// - Cada receta se vuelve a validar (`lookRecipe`, con `minEngine`). Si no
///   valida, el ítem se ignora y queda la versión anterior.
/// - Los presets conservan su portada empaquetada (sin red) y su paso a paso
///   (`PresetTutorials`); un look nuevo del servidor no trae tutorial.
/// - Un id en `deleted` queda con lápida (`deleted_at`), sin tocar quién lo
///   tenía guardado.
/// - Si el servidor tiene una versión menor que la guardada (otra base o un
///   backup), manda todo: lo que vino del servidor y no está se marca
///   borrado. Los presets que nunca vinieron del servidor quedan.
/// - Todo en una transacción: si algo falla, la base queda como estaba.
final class DriftCatalogSync implements ICatalogSync {
  DriftCatalogSync(this._db, this._remote, {this._clock = DateTime.now});

  final AppDatabase _db;
  final ICatalogRemote _remote;
  final DateTime Function() _clock;

  /// Clave de `sync_state` con la última versión del catálogo.
  static const String versionKey = 'catalog_version';

  /// Última versión guardada; 0 si nunca se sincronizó.
  Future<int> storedVersion() async {
    final row = await (_db.select(_db.syncState)..where((s) => s.key.equals(versionKey))).getSingleOrNull();
    return int.tryParse(row?.value ?? '') ?? 0;
  }

  @override
  Future<CatalogSyncReport> sync() async {
    final since = await storedVersion();
    final changes = await _remote.changes(since: since);
    final fullReset = changes.version < since;
    return _db.transaction(() async {
      final now = _clock().millisecondsSinceEpoch;
      final existing = {for (final row in await _db.select(_db.looks).get()) row.id: row};
      final presets = RecipePresets.all;
      final presetIndex = {for (var i = 0; i < presets.length; i++) CatalogSeed.idFor(presets[i].id): i};
      var applied = 0;
      var rejected = changes.skipped;
      for (final item in changes.items) {
        final recipe = lookRecipe({'recipe': item.recipe, 'minEngine': item.minEngine});
        if (recipe == null) {
          rejected++;
          continue;
        }
        await _db.into(_db.looks).insertOnConflictUpdate(_row(item, recipe, existing[item.id], presetIndex[item.id]));
        applied++;
      }
      final gone = {
        ...changes.deleted,
        if (fullReset) ...{
          for (final row in existing.values)
            if (row.remoteVersion != null) row.id,
        }.difference({for (final item in changes.items) item.id}),
      };
      var deleted = 0;
      if (gone.isNotEmpty) {
        deleted = await (_db.update(_db.looks)..where((l) => l.id.isIn(gone) & l.deletedAt.isNull()))
            .write(LooksCompanion(deletedAt: Value(now), updatedAt: Value(now), dirty: const Value(false)));
      }
      await _db
          .into(_db.syncState)
          .insertOnConflictUpdate(SyncStateCompanion.insert(key: versionKey, value: '${changes.version}'));
      return CatalogSyncReport(
        version: changes.version,
        applied: applied,
        rejected: rejected,
        deleted: deleted,
        fullReset: fullReset,
      );
    });
  }

  LooksCompanion _row(RemoteCatalogItem item, MakeupRecipe recipe, LookRow? previous, int? presetIndex) {
    final presetId = presetIndex == null ? null : RecipePresets.all[presetIndex].id;
    final updatedAt = item.updatedAt.millisecondsSinceEpoch;
    return LooksCompanion.insert(
      id: item.id,
      name: item.names['es'] ?? recipe.name,
      nameI18n: Value(jsonEncode(item.names)),
      category: item.category,
      image: Value(presetId != null ? CatalogSeed.coverFor(presetId) : _remote.imageUrl(item.thumbnailUrl)),
      steps: Value(previous?.steps ??
          (presetId == null
              ? '[]'
              : jsonEncode([for (final step in PresetTutorials.stepsFor(presetId)) step.toJson()]))),
      // Los presets mantienen su lugar; un look nuevo va después, por fecha.
      sortOrder: Value(previous?.sortOrder ?? presetIndex),
      recipe: Value(jsonEncode(recipe.toJson())),
      recipeSchema: const Value(kMakeupRecipeSchemaV2),
      minEngine: Value(item.minEngine ?? kMakeupEngineVersion),
      source: Value(previous?.source ?? jsonEncode({'type': LookSourceType.manual.wireName})),
      createdBy: Value(previous?.createdBy),
      createdAt: previous?.createdAt ?? updatedAt,
      updatedAt: updatedAt,
      deletedAt: const Value(null),
      // Viene del servidor: nada que subir.
      dirty: const Value(false),
      remoteVersion: Value(item.version),
      vipOnly: Value(item.vipOnly),
    );
  }
}
