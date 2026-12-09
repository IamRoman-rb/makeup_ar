// Exporta los presets de la app (RecipePresets.all) como seed del catálogo del
// servidor: server/seed/presets.json (docs/ar_engine/CATALOG_API.md).
//
//   dart run tool/catalog/export_presets.dart          (escribe)
//   dart run tool/catalog/export_presets.dart --check  (verifica que esté al día)
//
// Los ids son los mismos que siembra la app (CatalogSeed.idFor: preset-<id>),
// así la sincronización (fase 2) combina por id sin duplicar.
import 'dart:convert';
import 'dart:io';

import 'package:ar_makeup_app/features/ar/domain/recipe_presets.dart';
import 'package:ar_makeup_app/features/studio/domain/studio_look.dart';

const seedPath = 'server/seed/presets.json';

/// Nombres traducidos; el español sale de la receta.
const Map<String, Map<String, String>> translations = {
  'natural': {'en': 'Natural', 'pt': 'Natural', 'fr': 'Naturel'},
  'classic_red': {'en': 'Classic red', 'pt': 'Vermelho clássico', 'fr': 'Rouge classique'},
  'gothic': {'en': 'Gothic', 'pt': 'Gótico', 'fr': 'Gothique'},
  'golden_glam': {'en': 'Golden glam', 'pt': 'Glam dourado', 'fr': 'Glam doré'},
  'coral_gradient': {'en': 'Coral gradient', 'pt': 'Degradê coral', 'fr': 'Dégradé corail'},
  'fresh_pink': {'en': 'Fresh pink', 'pt': 'Rosa fresco', 'fr': 'Rose frais'},
};

String buildSeed() {
  final items = [
    for (final preset in RecipePresets.all)
      {
        'id': 'preset-${preset.id}',
        'name': {'es': preset.recipe.name, ...?translations[preset.id]},
        'category': LookCategory.of(preset.recipe).wireName,
        'vipOnly': false,
        'recipe': preset.recipe.toJson(),
        // La app arma la portada desde la receta.
        'thumbnailUrl': null,
      },
  ];
  final missing = RecipePresets.all.where((p) => !translations.containsKey(p.id)).map((p) => p.id).toList();
  if (missing.isNotEmpty) throw StateError('Faltan traducciones para: ${missing.join(', ')}');
  return '${const JsonEncoder.withIndent('  ').convert({'schema': 'makeup-catalog-seed/1', 'items': items})}\n';
}

void main(List<String> args) {
  final seed = buildSeed();
  final file = File(seedPath);
  if (args.contains('--check')) {
    final current = file.existsSync() ? file.readAsStringSync().replaceAll('\r\n', '\n') : '';
    if (current != seed) {
      stderr.writeln('$seedPath está desactualizado: corré dart run tool/catalog/export_presets.dart');
      exitCode = 1;
      return;
    }
    stdout.writeln('$seedPath al día (${RecipePresets.all.length} presets).');
    return;
  }
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(seed);
  stdout.writeln('Escrito $seedPath (${RecipePresets.all.length} presets).');
}
