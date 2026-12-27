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

const seedPath = 'server/seed/presets.json';

/// Nombres traducidos; el español sale de la receta.
const Map<String, Map<String, String>> translations = {
  'day_champagne': {'en': 'Champagne glow', 'pt': 'Champagne glow', 'fr': 'Champagne lumineux'},
  'day_rose_gold': {'en': 'Rose gold', 'pt': 'Ouro rosé', 'fr': 'Or rose'},
  'day_soft_brown': {'en': 'Soft brown', 'pt': 'Marrom suave', 'fr': 'Brun doux'},
  'night_smoky_grey': {'en': 'Grey smoky', 'pt': 'Esfumado cinza', 'fr': 'Smoky gris'},
  'night_golden_bronze': {'en': 'Golden bronze', 'pt': 'Bronze dourado', 'fr': 'Bronze doré'},
  'cocktail_copper': {'en': 'Glossy copper', 'pt': 'Cobre glossy', 'fr': 'Cuivre brillant'},
  'cocktail_champagne_smoky': {'en': 'Champagne smoky', 'pt': 'Champagne esfumado', 'fr': 'Smoky champagne'},
  'cocktail_mocha': {'en': 'Mocha', 'pt': 'Mocha', 'fr': 'Moka'},
  'gothic_vampire': {'en': 'Gothic vampire', 'pt': 'Gótico vampiro', 'fr': 'Gothique vampire'},
  'gothic_plum': {'en': 'Gothic plum', 'pt': 'Gótico ameixa', 'fr': 'Gothique prune'},
  'gothic_black': {'en': 'Gothic black', 'pt': 'Gótico preto', 'fr': 'Gothique noir'},
  'cocktail_icy_blue': {'en': 'Icy blue', 'pt': 'Azul gelo', 'fr': 'Bleu glacé'},
  'liner_black': {'en': 'Black eyeliner', 'pt': 'Delineado preto', 'fr': 'Eye-liner noir'},
  'liner_brown': {'en': 'Brown eyeliner', 'pt': 'Delineado marrom', 'fr': 'Eye-liner brun'},
  'liner_navy': {'en': 'Navy eyeliner', 'pt': 'Delineado azul-marinho', 'fr': 'Eye-liner bleu marine'},
  'liner_green': {'en': 'Green eyeliner', 'pt': 'Delineado verde', 'fr': 'Eye-liner vert'},
  'liner_plum': {'en': 'Plum eyeliner', 'pt': 'Delineado ameixa', 'fr': 'Eye-liner prune'},
  'liner_burgundy': {'en': 'Burgundy eyeliner', 'pt': 'Delineado bordô', 'fr': 'Eye-liner bordeaux'},
};

String buildSeed() {
  final items = [
    for (final preset in RecipePresets.all)
      {
        'id': 'preset-${preset.id}',
        'name': {'es': preset.recipe.name, ...?translations[preset.id]},
        'category': preset.category,
        'vipOnly': false,
        'recipe': preset.recipe.toJson(),
        // La app arma la portada desde la receta.
        // Las sirve nginx; deploy.sh sube assets/covers/ como preset-<id>.webp.
        'thumbnailUrl': '/thumbs/preset-${preset.id}.webp',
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
