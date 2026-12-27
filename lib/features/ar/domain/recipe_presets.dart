/// Presets locales de recetas: el respaldo cuando la IA falla, no responde o
/// devuelve algo que no valida.
///
/// Se definen como JSON y pasan por [RecipeValidator] igual que cualquier
/// receta externa, así un preset mal escrito nunca llega al motor (y el test
/// lo detecta).
library;

import 'makeup_recipe.dart';
import 'recipe_validator.dart';

final class RecipePreset {
  const RecipePreset._(this.id, this.category, this.recipe, this._keywords);

  /// Identificador estable (no se traduce).
  final String id;

  /// Ocasión del catálogo, como se guarda en `looks.category`
  /// (LookCategory.occasions: 'Day', 'Night', 'Cocktail', 'Gothic'; los
  /// filtros de solo delineado van en 'Eyes').
  final String category;
  final MakeupRecipe recipe;

  /// Palabras clave en minúsculas y sin acentos (es/en/pt/fr).
  final List<String> _keywords;
}

abstract final class RecipePresets {
  static const String fallbackId = 'day_champagne';

  static final List<RecipePreset> all = List.unmodifiable([
    for (final entry in _definitions) _build(entry),
  ]);

  static RecipePreset byId(String id) =>
      all.firstWhere((preset) => preset.id == id, orElse: () => all.firstWhere((p) => p.id == fallbackId));

  /// Preset más cercano a [prompt] por palabras clave; [fallbackId] si ninguna
  /// coincide. Determinista: ante empate gana el primero de [all].
  ///
  /// Una palabra clave simple coincide si alguna palabra del prompt empieza
  /// con ella ("gotico" → "góticos"); una con espacios, si aparece tal cual.
  static RecipePreset closestTo(String prompt) {
    final normalized = normalize(prompt);
    final words = normalized.split(_nonLetters).where((w) => w.isNotEmpty).toList(growable: false);
    RecipePreset? best;
    var bestScore = 0;
    for (final preset in all) {
      var score = 0;
      for (final keyword in preset._keywords) {
        final matches = keyword.contains(' ')
            ? normalized.contains(keyword)
            : words.any((word) => word.startsWith(keyword));
        if (matches) score++;
      }
      if (score > bestScore) {
        best = preset;
        bestScore = score;
      }
    }
    return best ?? byId(fallbackId);
  }

  static RecipePreset _build(_PresetDefinition definition) {
    final result = const RecipeValidator().validate(definition.json);
    final recipe = result.recipe;
    if (recipe == null) {
      throw StateError('Preset "${definition.id}" inválido: ${result.errors.join('; ')}');
    }
    return RecipePreset._(definition.id, definition.category, recipe, definition.keywords);
  }

  static final RegExp _nonLetters = RegExp(r'[^a-z0-9-]+');

  static const Map<String, String> _accents = {
    'á': 'a', 'à': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a',
    'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e',
    'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i',
    'ó': 'o', 'ò': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o',
    'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u',
    'ç': 'c', 'ñ': 'n',
  };

  /// Minúsculas y sin acentos (también lo usa el respaldo del Studio).
  static String normalize(String text) {
    final buffer = StringBuffer();
    for (final char in text.toLowerCase().split('')) {
      buffer.write(_accents[char] ?? char);
    }
    return buffer.toString();
  }

  // Filtros del catálogo, armados con fotos de referencia por ocasión (colores
  // medidos en las fotos; opacidades calibradas con tools/makeup/calibration_grid.py
  // en 5 tonos de piel). Ojos con capas suaves, labios con lumaFollow alto para
  // conservar la textura real.
  static const List<_PresetDefinition> _definitions = [
    // ── Día ──
    _PresetDefinition(
      id: 'day_champagne',
      category: 'Day',
      keywords: ['dia', 'day', 'jour', 'diario', 'everyday', 'natural', 'nude', 'naturel', 'champagne', 'champan', 'glow', 'luminoso', 'radiante', 'sutil', 'subtle', 'suave', 'soft', 'leve', 'leger', 'sin maquillaje', 'no makeup'],
      json: {
        'schema': kMakeupRecipeSchemaV2,
        'name': 'Champagne glow',
        'lips': {'color': '#B86A62', 'opacity': 0.65, 'finish': 'satin', 'gloss': 0.18, 'lumaFollow': 0.9},
        'cheeks': {'color': '#C97B62', 'opacity': 0.22, 'spread': 0.75, 'placement': 'high'},
        'eyes': {
          'shadow': [
            {'color': '#C08A6A', 'opacity': 0.55, 'region': 'lid', 'finish': 'shimmer', 'sparkleColor': '#F3D9B8'},
            {'color': '#9F6954', 'opacity': 0.42, 'region': 'crease', 'finish': 'matte'},
            {'color': '#EED8C4', 'opacity': 0.4, 'region': 'inner_corner', 'finish': 'shimmer', 'sparkleColor': '#FFF1DC'},
          ],
          'liner': {'color': '#2A1C16', 'opacity': 0.6, 'thickness': 0.25, 'wing': 0.2},
          'lashes': {'opacity': 0.8, 'length': 0.65, 'volume': 0.6},
          'brows': {'color': '#4A3428', 'opacity': 0.35},
        },
        'skin': {
          'foundation': {'color': '#D6AE92', 'coverage': 0.45},
          'contour': {'color': '#8A5E4A', 'opacity': 0.15},
          'highlight': {'color': '#EBC9A4', 'opacity': 0.22},
        },
        'effects': [
          {'type': 'sheen', 'intensity': 0.3, 'region': 'cheeks_nose'},
        ],
      },
    ),
    _PresetDefinition(
      id: 'day_rose_gold',
      category: 'Day',
      keywords: ['rose gold', 'oro rosa', 'ouro rosa', 'or rose', 'rosa', 'pink', 'rose', 'romantico', 'romantic', 'romantique', 'fresco', 'fresh', 'frais', 'primavera', 'spring', 'printemps', 'taupe'],
      json: {
        'schema': kMakeupRecipeSchemaV2,
        'name': 'Rose gold',
        'lips': {'color': '#BE5F6A', 'opacity': 0.65, 'finish': 'satin', 'gloss': 0.18, 'lumaFollow': 0.9},
        'cheeks': {'color': '#D88C80', 'opacity': 0.28, 'spread': 0.7, 'placement': 'apple'},
        'eyes': {
          'shadow': [
            {'color': '#C9928A', 'opacity': 0.45, 'region': 'lid', 'finish': 'shimmer', 'sparkleColor': '#F4C9B8'},
            {'color': '#9C7466', 'opacity': 0.38, 'region': 'crease', 'finish': 'matte'},
            {'color': '#7A5248', 'opacity': 0.3, 'region': 'outer_v', 'finish': 'matte'},
            {'color': '#EBC3B0', 'opacity': 0.45, 'region': 'inner_corner', 'finish': 'shimmer', 'sparkleColor': '#FBE0CF'},
          ],
          'liner': {'color': '#3A2620', 'opacity': 0.45, 'thickness': 0.2, 'wing': 0.1},
          'lashes': {'opacity': 0.75, 'length': 0.6, 'volume': 0.55},
          'brows': {'color': '#5A4034', 'opacity': 0.35},
        },
        'skin': {
          'foundation': {'color': '#D8AE96', 'coverage': 0.45},
          'highlight': {'color': '#EEC9B2', 'opacity': 0.2},
        },
      },
    ),
    _PresetDefinition(
      id: 'day_soft_brown',
      category: 'Day',
      keywords: ['marron', 'brown', 'marrom', 'brun', 'cafe', 'chocolate', 'tierra', 'earth', 'terre', 'mate', 'matte', 'difuminado', 'blended'],
      json: {
        'schema': kMakeupRecipeSchemaV2,
        'name': 'Marrón suave',
        'lips': {'color': '#94524A', 'opacity': 0.65, 'finish': 'satin', 'gloss': 0.18, 'lumaFollow': 0.9},
        'cheeks': {'color': '#C98673', 'opacity': 0.2, 'spread': 0.7, 'placement': 'apple'},
        'skin': {
          'foundation': {'color': '#CFA486', 'coverage': 0.45},
        },
        'eyes': {
          'shadow': [
            {'color': '#B98A72', 'opacity': 0.35, 'region': 'lid', 'finish': 'satin'},
            {'color': '#8A5A48', 'opacity': 0.5, 'region': 'crease', 'finish': 'matte'},
            {'color': '#5A3428', 'opacity': 0.45, 'region': 'outer_v', 'finish': 'matte'},
            {'color': '#7F4C3E', 'opacity': 0.35, 'region': 'lower_lid', 'finish': 'matte'},
          ],
          'liner': {'color': '#2E1E18', 'opacity': 0.55, 'thickness': 0.3, 'wing': 0.25},
          'lashes': {'opacity': 0.85, 'length': 0.65, 'volume': 0.6},
          'brows': {'color': '#4E3628', 'opacity': 0.4},
        },
      },
    ),
    // ── Noche de fiesta ──
    _PresetDefinition(
      id: 'night_smoky_grey',
      category: 'Night',
      keywords: ['noche', 'night', 'noite', 'nuit', 'smoky', 'ahumado', 'esfumado', 'fume', 'gris', 'grey', 'gray', 'cinza', 'casamiento', 'boda', 'wedding', 'casamento', 'mariage', 'elegante', 'elegant'],
      json: {
        'schema': kMakeupRecipeSchemaV2,
        'name': 'Smoky gris',
        'lips': {'color': '#9C4A5A', 'opacity': 0.65, 'finish': 'satin', 'gloss': 0.18, 'lumaFollow': 0.9},
        'cheeks': {'color': '#C9806A', 'opacity': 0.28, 'spread': 0.7, 'placement': 'high'},
        'eyes': {
          'shadow': [
            {'color': '#433A3C', 'opacity': 0.6, 'region': 'lid', 'finish': 'shimmer', 'sparkleColor': '#B8B0B4'},
            {'color': '#5E4A46', 'opacity': 0.45, 'region': 'crease', 'finish': 'matte'},
            {'color': '#2A2224', 'opacity': 0.55, 'region': 'outer_v', 'finish': 'matte'},
            {'color': '#3E3436', 'opacity': 0.45, 'region': 'lower_lid', 'finish': 'matte'},
          ],
          'liner': {'color': '#141012', 'opacity': 0.85, 'thickness': 0.45, 'wing': 0.35},
          'lashes': {'opacity': 0.9, 'length': 0.75, 'volume': 0.75},
          'brows': {'color': '#5A4232', 'opacity': 0.4},
        },
        'skin': {
          'foundation': {'color': '#D4AA8E', 'coverage': 0.55},
          'contour': {'color': '#7E5A4C', 'opacity': 0.25},
          'highlight': {'color': '#EBC9A8', 'opacity': 0.22},
        },
      },
    ),
    _PresetDefinition(
      id: 'night_golden_bronze',
      category: 'Night',
      keywords: ['dorado', 'gold', 'golden', 'dourado', 'dore', 'bronce', 'bronze', 'fiesta', 'party', 'festa', 'fete', 'glam', 'brillo', 'glitter', 'brilho', 'paillettes', 'shimmer', 'metalico', 'metallic'],
      json: {
        'schema': kMakeupRecipeSchemaV2,
        'name': 'Dorado bronce',
        'lips': {'color': '#A9503E', 'opacity': 0.65, 'finish': 'satin', 'gloss': 0.18, 'lumaFollow': 0.9},
        'cheeks': {'color': '#C47A62', 'opacity': 0.22, 'spread': 0.7, 'placement': 'high'},
        'eyes': {
          'shadow': [
            {'color': '#C2924E', 'opacity': 0.55, 'region': 'lid', 'finish': 'shimmer', 'sparkleColor': '#F6D27A'},
            {'color': '#7A4A2A', 'opacity': 0.45, 'region': 'crease', 'finish': 'matte'},
            {'color': '#3A2216', 'opacity': 0.55, 'region': 'outer_v', 'finish': 'matte'},
            {'color': '#5A3422', 'opacity': 0.4, 'region': 'lower_lid', 'finish': 'matte'},
          ],
          'liner': {'color': '#1E140E', 'opacity': 0.75, 'thickness': 0.35, 'wing': 0.3},
          'lashes': {'opacity': 0.9, 'length': 0.75, 'volume': 0.75},
          'brows': {'color': '#4A3226', 'opacity': 0.4},
        },
        'skin': {
          'foundation': {'color': '#CFA282', 'coverage': 0.55},
          'highlight': {'color': '#EDC99A', 'opacity': 0.22},
        },
        'effects': [
          {'type': 'glitter', 'intensity': 0.25, 'region': 'eyes', 'sparkleColor': '#F2C760'},
        ],
      },
    ),
    // ── Cóctel ──
    _PresetDefinition(
      id: 'cocktail_copper',
      category: 'Cocktail',
      keywords: ['coctel', 'cocktail', 'coquetel', 'cobre', 'copper', 'cuivre', 'durazno', 'peach', 'pessego', 'peche', 'gloss', 'glossy', 'brillante', 'jugoso', 'juicy', 'iluminado'],
      json: {
        'schema': kMakeupRecipeSchemaV2,
        'name': 'Cobre glossy',
        'lips': {'color': '#B94E3A', 'opacity': 0.6, 'finish': 'gloss', 'gloss': 0.75, 'lumaFollow': 0.85},
        'cheeks': {'color': '#C8705A', 'opacity': 0.3, 'spread': 0.7, 'placement': 'high'},
        'eyes': {
          'shadow': [
            {'color': '#C98A6E', 'opacity': 0.55, 'region': 'lid', 'finish': 'shimmer', 'sparkleColor': '#F7C9A6'},
            {'color': '#8E5040', 'opacity': 0.4, 'region': 'crease', 'finish': 'matte'},
            {'color': '#F0CDB4', 'opacity': 0.45, 'region': 'inner_corner', 'finish': 'shimmer', 'sparkleColor': '#FFE6CC'},
            {'color': '#7A4436', 'opacity': 0.3, 'region': 'lower_lid', 'finish': 'matte'},
          ],
          'liner': {'color': '#2A1A14', 'opacity': 0.6, 'thickness': 0.25, 'wing': 0.3},
          'lashes': {'opacity': 0.9, 'length': 0.75, 'volume': 0.75},
          'brows': {'color': '#3E2A20', 'opacity': 0.45},
        },
        'skin': {
          'foundation': {'color': '#D0A384', 'coverage': 0.5},
          'highlight': {'color': '#EEC39E', 'opacity': 0.26},
        },
        'effects': [
          {'type': 'sheen', 'intensity': 0.35, 'region': 'cheeks_nose'},
          {'type': 'glitter', 'intensity': 0.2, 'region': 'eyes', 'sparkleColor': '#F7C9A6'},
        ],
      },
    ),
    _PresetDefinition(
      id: 'cocktail_champagne_smoky',
      category: 'Cocktail',
      keywords: ['champagne smoky', 'plateado', 'silver', 'prata', 'argent', 'delineado', 'eyeliner', 'liner', 'alado', 'winged', 'cat eye', 'gatuno', 'gala', 'sofisticado', 'sophisticated'],
      json: {
        'schema': kMakeupRecipeSchemaV2,
        'name': 'Champagne smoky',
        'lips': {'color': '#A0646A', 'opacity': 0.65, 'finish': 'satin', 'gloss': 0.18, 'lumaFollow': 0.9},
        'cheeks': {'color': '#B87A66', 'opacity': 0.2, 'spread': 0.7, 'placement': 'high'},
        'eyes': {
          'shadow': [
            {'color': '#C9B09A', 'opacity': 0.4, 'region': 'lid', 'finish': 'shimmer', 'sparkleColor': '#F4EADF'},
            {'color': '#6A4A3C', 'opacity': 0.45, 'region': 'crease', 'finish': 'matte'},
            {'color': '#1E1614', 'opacity': 0.6, 'region': 'outer_v', 'finish': 'matte'},
            {'color': '#3A2A24', 'opacity': 0.4, 'region': 'lower_lid', 'finish': 'matte'},
          ],
          'liner': {'color': '#0E0A0A', 'opacity': 0.9, 'thickness': 0.45, 'wing': 0.6},
          'lashes': {'opacity': 0.9, 'length': 0.75, 'volume': 0.7},
          'brows': {'color': '#3A281E', 'opacity': 0.5},
        },
        'skin': {
          'foundation': {'color': '#D6AC92', 'coverage': 0.55},
          'contour': {'color': '#7A5848', 'opacity': 0.25},
        },
      },
    ),
    _PresetDefinition(
      id: 'cocktail_mocha',
      category: 'Cocktail',
      keywords: ['mocha', 'moka', 'malva', 'mauve', 'terracota', 'terracotta', 'canela', 'cinnamon', 'cannelle', 'vino', 'wine', 'vinho', 'cereza', 'berry'],
      json: {
        'schema': kMakeupRecipeSchemaV2,
        'name': 'Mocha',
        'lips': {'color': '#7C3632', 'opacity': 0.7, 'finish': 'gloss', 'gloss': 0.7, 'lumaFollow': 0.9},
        'cheeks': {'color': '#C26A52', 'opacity': 0.3, 'spread': 0.7, 'placement': 'apple'},
        'eyes': {
          'shadow': [
            {'color': '#A8664A', 'opacity': 0.5, 'region': 'lid', 'finish': 'shimmer', 'sparkleColor': '#F0B88A'},
            {'color': '#6E3A2A', 'opacity': 0.45, 'region': 'crease', 'finish': 'matte'},
            {'color': '#3E2018', 'opacity': 0.5, 'region': 'outer_v', 'finish': 'matte'},
            {'color': '#E8C098', 'opacity': 0.4, 'region': 'inner_corner', 'finish': 'shimmer', 'sparkleColor': '#FBDDB0'},
          ],
          'liner': {'color': '#140C0A', 'opacity': 0.9, 'thickness': 0.4, 'wing': 0.6},
          'lashes': {'opacity': 0.9, 'length': 0.75, 'volume': 0.75},
          'brows': {'color': '#2A1C16', 'opacity': 0.5},
        },
        'skin': {
          'foundation': {'color': '#CC9E80', 'coverage': 0.5},
          'highlight': {'color': '#EBC09A', 'opacity': 0.25},
        },
        'effects': [
          {'type': 'sheen', 'intensity': 0.3, 'region': 'cheeks_nose'},
        ],
      },
    ),
    _PresetDefinition(
      id: 'cocktail_icy_blue',
      category: 'Cocktail',
      keywords: ['azul', 'blue', 'bleu', 'celeste', 'turquesa', 'hielo', 'ice', 'icy', 'gelo', 'glace', 'glacial', 'fiesta', 'party', 'festa', 'fete', 'colorido', 'colorful'],
      json: {
        'schema': kMakeupRecipeSchemaV2,
        'name': 'Azul hielo',
        'lips': {'color': '#BA6672', 'opacity': 0.6, 'finish': 'gloss', 'gloss': 0.3, 'lumaFollow': 0.9, 'liner': {'color': '#9E525C', 'opacity': 0.3}},
        'cheeks': {'color': '#E08A7A', 'opacity': 0.3, 'spread': 0.75, 'placement': 'high'},
        'eyes': {
          'shadow': [
            {'color': '#7FB8E6', 'opacity': 0.7, 'region': 'lid', 'finish': 'shimmer', 'sparkleColor': '#E6F6FF'},
            {'color': '#3D78B8', 'opacity': 0.55, 'region': 'outer_v', 'finish': 'matte'},
            {'color': '#5B9BD5', 'opacity': 0.45, 'region': 'lower_lid', 'finish': 'shimmer', 'sparkleColor': '#D8EEFF'},
            {'color': '#DDEFFA', 'opacity': 0.45, 'region': 'inner_corner', 'finish': 'shimmer', 'sparkleColor': '#F4FBFF'},
          ],
          'liner': {'color': '#1A1A22', 'opacity': 0.75, 'thickness': 0.3, 'wing': 0.25},
          'lashes': {'opacity': 0.9, 'length': 0.75, 'volume': 0.75},
          'brows': {'color': '#6B4A34', 'opacity': 0.35},
        },
        'skin': {
          'foundation': {'color': '#D9A988', 'coverage': 0.45},
          'contour': {'color': '#8A5A44', 'opacity': 0.22},
          'highlight': {'color': '#F0D2B4', 'opacity': 0.25},
        },
      },
    ),
    // ── Gótico ──
    _PresetDefinition(
      id: 'gothic_vampire',
      category: 'Gothic',
      keywords: ['gotico', 'gothic', 'goth', 'gotique', 'vampiro', 'vampire', 'vampira', 'rojo', 'red', 'vermelho', 'rouge', 'cereza', 'cherry', 'sangre', 'blood', 'halloween'],
      json: {
        'schema': kMakeupRecipeSchemaV2,
        'name': 'Gótico vampiro',
        'lips': {'color': '#5A121E', 'opacity': 0.9, 'finish': 'gloss', 'gloss': 0.55, 'lumaFollow': 0.95},
        'eyes': {
          'shadow': [
            {'color': '#5A0F1C', 'opacity': 0.62, 'region': 'lid', 'finish': 'satin'},
            {'color': '#3A0810', 'opacity': 0.55, 'region': 'crease', 'finish': 'matte'},
            {'color': '#1A080C', 'opacity': 0.6, 'region': 'outer_v', 'finish': 'matte'},
            {'color': '#4E0E1A', 'opacity': 0.55, 'region': 'lower_lid', 'finish': 'matte'},
          ],
          'liner': {'color': '#050304', 'opacity': 1.0, 'thickness': 0.5, 'wing': 0.7},
          'lashes': {'opacity': 0.95, 'length': 0.8, 'volume': 0.85},
          'brows': {'color': '#1E1614', 'opacity': 0.6},
        },
        'skin': {
          'contour': {'color': '#6E5048', 'opacity': 0.25},
        },
      },
    ),
    _PresetDefinition(
      id: 'gothic_plum',
      category: 'Gothic',
      keywords: ['ciruela', 'plum', 'ameixa', 'prune', 'bordo', 'burgundy', 'bordeaux', 'borgonha', 'violeta', 'purple', 'roxo', 'violet', 'oscuro', 'dark', 'escuro', 'sombre', 'grunge'],
      json: {
        'schema': kMakeupRecipeSchemaV2,
        'name': 'Gótico ciruela',
        'lips': {'color': '#4E1222', 'opacity': 0.9, 'finish': 'matte', 'gloss': 0.05, 'lumaFollow': 1.0},
        'eyes': {
          'shadow': [
            {'color': '#521C32', 'opacity': 0.58, 'region': 'lid', 'finish': 'shimmer', 'sparkleColor': '#C87AA0'},
            {'color': '#3A1A28', 'opacity': 0.5, 'region': 'crease', 'finish': 'matte'},
            {'color': '#160A10', 'opacity': 0.6, 'region': 'outer_v', 'finish': 'matte'},
            {'color': '#4A1A2E', 'opacity': 0.5, 'region': 'lower_lid', 'finish': 'shimmer', 'sparkleColor': '#B86A90'},
          ],
          'liner': {'color': '#0A0608', 'opacity': 0.9, 'thickness': 0.4, 'wing': 0.55},
          'lashes': {'opacity': 0.9, 'length': 0.75, 'volume': 0.75},
          'brows': {'color': '#2A1E1A', 'opacity': 0.55},
        },
        'skin': {
          'contour': {'color': '#6A5050', 'opacity': 0.25},
          'highlight': {'color': '#E6CDBE', 'opacity': 0.18},
        },
      },
    ),
    _PresetDefinition(
      id: 'gothic_black',
      category: 'Gothic',
      keywords: ['negro', 'black', 'preto', 'noir', 'smoky negro', 'black smoky', 'emo', 'punk', 'rock', 'dramatico', 'dramatic', 'intenso', 'intense'],
      json: {
        'schema': kMakeupRecipeSchemaV2,
        'name': 'Gótico negro',
        'lips': {'color': '#1C1618', 'opacity': 0.92, 'finish': 'matte', 'gloss': 0.05, 'lumaFollow': 1.0},
        'eyes': {
          'shadow': [
            {'color': '#121012', 'opacity': 0.85, 'region': 'lid', 'finish': 'satin'},
            {'color': '#1A1618', 'opacity': 0.7, 'region': 'crease', 'finish': 'matte'},
            {'color': '#080606', 'opacity': 0.9, 'region': 'outer_v', 'finish': 'matte'},
            {'color': '#100C0E', 'opacity': 0.78, 'region': 'lower_lid', 'finish': 'matte'},
          ],
          'liner': {'color': '#000000', 'opacity': 1.0, 'thickness': 0.6, 'wing': 0.5},
          'lashes': {'opacity': 1.0, 'length': 0.8, 'volume': 0.9},
          'brows': {'color': '#1A1416', 'opacity': 0.65},
        },
        'skin': {
          'contour': {'color': '#5E4E4E', 'opacity': 0.3},
          'highlight': {'color': '#E6CDBE', 'opacity': 0.18},
        },
      },
    ),
    // ── Delineado: solo delineado, para aprender a delinearse ──
    _PresetDefinition(
      id: 'liner_black',
      category: 'Eyes',
      keywords: ['delineado', 'delineador', 'eyeliner', 'liner', 'delinear', 'aprender', 'learn', 'practicar', 'practice', 'rabito', 'cola', 'gatuno', 'cat eye', 'negro', 'black', 'preto', 'noir'],
      json: {
        'schema': kMakeupRecipeSchemaV2,
        'name': 'Delineado negro',
        'eyes': {
          'liner': {'color': '#111111', 'opacity': 0.9, 'thickness': 0.4, 'wing': 0.45},
        },
      },
    ),
    _PresetDefinition(
      id: 'liner_brown',
      category: 'Eyes',
      keywords: ['delineado', 'delineador', 'eyeliner', 'liner', 'delinear', 'aprender', 'learn', 'practicar', 'practice', 'rabito', 'cola', 'gatuno', 'cat eye', 'marron', 'brown', 'marrom', 'brun', 'cafe', 'chocolate'],
      json: {
        'schema': kMakeupRecipeSchemaV2,
        'name': 'Delineado marrón',
        'eyes': {
          'liner': {'color': '#4A2C1E', 'opacity': 0.9, 'thickness': 0.4, 'wing': 0.45},
        },
      },
    ),
    _PresetDefinition(
      id: 'liner_navy',
      category: 'Eyes',
      keywords: ['delineado', 'delineador', 'eyeliner', 'liner', 'delinear', 'aprender', 'learn', 'practicar', 'practice', 'rabito', 'cola', 'gatuno', 'cat eye', 'azul', 'azul marino', 'navy', 'marinho', 'marine', 'azul oscuro'],
      json: {
        'schema': kMakeupRecipeSchemaV2,
        'name': 'Delineado azul marino',
        'eyes': {
          'liner': {'color': '#1F2E5C', 'opacity': 0.9, 'thickness': 0.4, 'wing': 0.45},
        },
      },
    ),
    _PresetDefinition(
      id: 'liner_green',
      category: 'Eyes',
      keywords: ['delineado', 'delineador', 'eyeliner', 'liner', 'delinear', 'aprender', 'learn', 'practicar', 'practice', 'rabito', 'cola', 'gatuno', 'cat eye', 'verde', 'green', 'vert', 'esmeralda', 'emerald'],
      json: {
        'schema': kMakeupRecipeSchemaV2,
        'name': 'Delineado verde',
        'eyes': {
          'liner': {'color': '#1F5A45', 'opacity': 0.9, 'thickness': 0.4, 'wing': 0.45},
        },
      },
    ),
    _PresetDefinition(
      id: 'liner_plum',
      category: 'Eyes',
      keywords: ['delineado', 'delineador', 'eyeliner', 'liner', 'delinear', 'aprender', 'learn', 'practicar', 'practice', 'rabito', 'cola', 'gatuno', 'cat eye', 'ciruela', 'plum', 'ameixa', 'prune', 'violeta', 'purple'],
      json: {
        'schema': kMakeupRecipeSchemaV2,
        'name': 'Delineado ciruela',
        'eyes': {
          'liner': {'color': '#5A2A5E', 'opacity': 0.9, 'thickness': 0.4, 'wing': 0.45},
        },
      },
    ),
    _PresetDefinition(
      id: 'liner_burgundy',
      category: 'Eyes',
      keywords: ['delineado', 'delineador', 'eyeliner', 'liner', 'delinear', 'aprender', 'learn', 'practicar', 'practice', 'rabito', 'cola', 'gatuno', 'cat eye', 'bordo', 'burgundy', 'bordeaux', 'borgonha', 'vino', 'wine'],
      json: {
        'schema': kMakeupRecipeSchemaV2,
        'name': 'Delineado bordó',
        'eyes': {
          'liner': {'color': '#6B1E2E', 'opacity': 0.9, 'thickness': 0.4, 'wing': 0.45},
        },
      },
    ),
  ];
}

final class _PresetDefinition {
  const _PresetDefinition({required this.id, required this.category, required this.keywords, required this.json});

  final String id;
  final String category;
  final List<String> keywords;
  final Map<String, Object?> json;
}
