import 'package:ar_makeup_app/features/ar/domain/recipe_presets.dart';
import 'package:ar_makeup_app/features/ar/domain/recipe_validator.dart';
import 'package:ar_makeup_app/features/studio/domain/studio_look.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('hay 11 presets con ids y nombres únicos', () {
    expect(RecipePresets.all, hasLength(11));
    expect(RecipePresets.all.map((p) => p.id).toSet(), hasLength(11));
    expect(RecipePresets.all.map((p) => p.recipe.name).toSet(), hasLength(11));
  });

  test('cada preset es de una ocasión del catálogo, y cada ocasión tiene al menos dos', () {
    final occasions = {for (final category in LookCategory.occasions) category.wireName};
    for (final preset in RecipePresets.all) {
      expect(occasions, contains(preset.category), reason: preset.id);
    }
    for (final occasion in occasions) {
      expect(RecipePresets.all.where((p) => p.category == occasion).length, greaterThanOrEqualTo(2), reason: occasion);
    }
  });

  test('Dorado bronce trae destellos dorados en el párpado y glitter en los ojos', () {
    final bronze = RecipePresets.byId('night_golden_bronze').recipe;
    expect(bronze.eyes?.shadow?.first.sparkleColor?.toHex(), '#F6D27A');
    expect(bronze.effects?.single.sparkleColor?.toHex(), '#F2C760');
  });

  test('los góticos llevan labios oscuros y muy cubrientes', () {
    for (final id in ['gothic_vampire', 'gothic_plum', 'gothic_black']) {
      final lips = RecipePresets.byId(id).recipe.lips;
      expect(lips?.opacity, greaterThanOrEqualTo(0.9), reason: id);
      final color = lips?.color.rgb ?? 0xFFFFFF;
      final brightest = [color >> 16 & 0xFF, color >> 8 & 0xFF, color & 0xFF].reduce((a, b) => a > b ? a : b);
      expect(brightest, lessThan(0x60), reason: id);
    }
  });

  test('cada preset valida contra el esquema y sobrevive ida y vuelta', () {
    for (final preset in RecipePresets.all) {
      final json = preset.recipe.toJson();
      final result = const RecipeValidator().validate(json);
      expect(result.isValid, isTrue, reason: '${preset.id}: ${result.errors.join('; ')}');
      expect(result.recipe?.toJson(), json);
    }
  });

  test('existe el preset de respaldo', () {
    expect(RecipePresets.byId(RecipePresets.fallbackId).id, RecipePresets.fallbackId);
    expect(RecipePresets.byId('no-existe').id, RecipePresets.fallbackId);
  });

  group('closestTo', () {
    final expectations = {
      'labios góticos y rubor naranja': 'gothic_vampire',
      'Gothic dark lips': 'gothic_vampire',
      'batom vermelho': 'gothic_vampire',
      'labios ciruela': 'gothic_plum',
      'smoky negro dramático': 'gothic_black',
      'algo natural para el día': 'day_champagne',
      'maquillage léger et naturel': 'day_champagne',
      'ROSADO PRIMAVERA': 'day_rose_gold',
      'marrón suave mate': 'day_soft_brown',
      'smoky gris para un casamiento': 'night_smoky_grey',
      'glam dorado con glitter para fiesta': 'night_golden_bronze',
      'cóctel con labios glossy': 'cocktail_copper',
      'delineado alado gatuno': 'cocktail_champagne_smoky',
      'labial mocha': 'cocktail_mocha',
    };
    expectations.forEach((prompt, expectedId) {
      test('"$prompt" → $expectedId', () {
        expect(RecipePresets.closestTo(prompt).id, expectedId);
      });
    });

    test('sin coincidencias devuelve el respaldo', () {
      expect(RecipePresets.closestTo('qwerty asdf').id, RecipePresets.fallbackId);
      expect(RecipePresets.closestTo('').id, RecipePresets.fallbackId);
    });

    test('no confunde subcadenas dentro de otras palabras', () {
      // "red" no debe coincidir dentro de "bored", ni "rose" dentro de "prose".
      expect(RecipePresets.closestTo('bored prose').id, RecipePresets.fallbackId);
    });
  });
}
