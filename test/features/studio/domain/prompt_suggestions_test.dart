import 'package:ar_makeup_app/features/ar/domain/recipe_presets.dart';
import 'package:ar_makeup_app/features/ar/domain/recipe_validator.dart';
import 'package:ar_makeup_app/features/studio/domain/prompt_fallback.dart';
import 'package:ar_makeup_app/features/studio/domain/prompt_suggestions.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('idioma desconocido: inglés', () {
    expect(PromptSuggestions.forLanguage('de'), PromptSuggestions.forLanguage('en'));
  });

  test('cada sugerencia da una receta válida y no es el preset sin cambios', () {
    for (final language in ['es', 'en', 'pt', 'fr']) {
      for (final prompt in PromptSuggestions.forLanguage(language)) {
        final recipe = PromptFallback.recipeFor(prompt);
        final result = const RecipeValidator().validate(recipe.toJson());
        expect(result.recipe, isNotNull, reason: '$prompt: ${result.errors}');
        final preset = RecipePresets.closestTo(prompt).recipe;
        final natural = prompt.toLowerCase().contains('natur');
        if (!natural) expect(recipe.toJson(), isNot(preset.toJson()), reason: prompt);
      }
    }
  });
}
