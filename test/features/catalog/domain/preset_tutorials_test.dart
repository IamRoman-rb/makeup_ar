import 'package:ar_makeup_app/features/ar/domain/recipe_presets.dart';
import 'package:ar_makeup_app/features/catalog/domain/catalog_look.dart';
import 'package:ar_makeup_app/features/catalog/domain/preset_tutorials.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('cada preset tiene tutorial y no sobra ninguno', () {
    expect(PresetTutorials.presetIds.toSet(), {for (final p in RecipePresets.all) p.id});
  });

  test('cada paso tiene título y descripción en los 4 idiomas', () {
    for (final preset in RecipePresets.all) {
      final steps = PresetTutorials.stepsFor(preset.id);
      expect(steps.length, inInclusiveRange(5, 8), reason: preset.id);
      for (final step in steps) {
        for (final language in PresetTutorials.languages) {
          expect(step.title[language]?.trim(), isNotEmpty, reason: '${preset.id} $language');
          expect(step.description[language]?.trim(), isNotEmpty, reason: '${preset.id} $language');
        }
      }
    }
  });

  test('cada parte que nombra un paso existe en la receta del preset', () {
    for (final preset in RecipePresets.all) {
      for (final parts in PresetTutorials.partsFor(preset.id)) {
        for (final part in parts) {
          expect(PresetTutorials.recipeHas(preset.recipe, part), isTrue, reason: '${preset.id}: $part');
        }
      }
    }
  });

  test('las capas de color de la receta aparecen en algún paso', () {
    for (final preset in RecipePresets.all) {
      final shown = PresetTutorials.stepsFor(preset.id).expand((s) => s.colors).toSet();
      final recipe = preset.recipe;
      final expected = [
        ?recipe.lips?.color.rgb,
        ?recipe.cheeks?.color.rgb,
        for (final layer in recipe.eyes?.shadow ?? const []) layer.color.rgb,
        ?recipe.eyes?.liner?.color.rgb,
        ?recipe.eyes?.brows?.color.rgb,
        ?recipe.skin?.contour?.color.rgb,
        ?recipe.skin?.highlight?.color.rgb,
      ];
      expect(shown, containsAll(expected), reason: preset.id);
    }
  });

  test('el paso se guarda y se lee igual; el formato viejo se lee como español', () {
    final step = PresetTutorials.stepsFor('gothic_black').last;
    final back = TutorialStep.fromJson(step.toJson());
    expect(back?.title, step.title);
    expect(back?.colors, step.colors);
    final old = TutorialStep.fromJson({'title': 'Base', 'image': '', 'description': 'Difuminar'});
    expect(old?.titleFor('en'), 'Base', reason: 'sin inglés cae al español');
    expect(old?.descriptionFor('es'), 'Difuminar');
    expect(TutorialStep.fromJson({'colors': ['#ABCDEF', 'rojo']})?.colors, [0xABCDEF]);
  });
}
