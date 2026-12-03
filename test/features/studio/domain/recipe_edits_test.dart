import 'package:ar_makeup_app/features/ar/domain/makeup_recipe.dart';
import 'package:ar_makeup_app/features/ar/domain/recipe_presets.dart';
import 'package:ar_makeup_app/features/ar/domain/recipe_validator.dart';
import 'package:ar_makeup_app/features/studio/domain/recipe_edits.dart';
import 'package:ar_makeup_app/features/studio/presentation/recipe_editor_panel.dart';
import 'package:ar_makeup_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final red = RecipePresets.byId('classic_red').recipe;
  final valid = const RecipeValidator();

  test('lista las capas presentes con su valor', () {
    final layers = RecipeEdits.layersOf(red);
    expect(layers, contains(RecipeLayer.lips));
    expect(layers, contains(RecipeLayer.eyeLiner));
    final lips = RecipeEdits.valueOf(red, RecipeLayer.lips);
    expect(lips?.color?.toHex(), '#B3122D');
    expect(lips?.amount, red.lips?.opacity);
    expect(RecipeEdits.valueOf(red, RecipeLayer.lipLiner), isNull);
  });

  test('cambia color y cantidad y la receta sigue validando', () {
    final color = RecipeColor.tryParse('#6E0A1A');
    expect(color, isNotNull);
    if (color == null) return;
    var edited = RecipeEdits.withColor(red, RecipeLayer.lips, color);
    edited = RecipeEdits.withAmount(edited, RecipeLayer.lips, 0.4);
    expect(edited.lips?.color.toHex(), '#6E0A1A');
    expect(edited.lips?.opacity, 0.4);
    expect(valid.validate(edited.toJson()).isValid, isTrue);
    // Fuera de rango se recorta.
    expect(RecipeEdits.withAmount(red, RecipeLayer.lips, 3).lips?.opacity, 1.0);
    // La base usa coverage.
    final natural = RecipePresets.byId('natural').recipe;
    if (RecipeEdits.valueOf(natural, RecipeLayer.foundation) != null) {
      expect(RecipeEdits.withAmount(natural, RecipeLayer.foundation, 0.2).skin?.foundation?.coverage, 0.2);
    }
  });

  test('las pestañas no tienen color', () {
    final lashes = RecipeEdits.layersOf(red).contains(RecipeLayer.lashes);
    if (!lashes) return;
    expect(RecipeEdits.valueOf(red, RecipeLayer.lashes)?.color, isNull);
    final color = RecipeColor.tryParse('#FF0000');
    if (color == null) return;
    expect(identical(RecipeEdits.withColor(red, RecipeLayer.lashes, color), red), isTrue);
  });

  test('quitar capas: la región vacía desaparece', () {
    final noLips = RecipeEdits.without(red, RecipeLayer.lips);
    expect(noLips.lips, isNull);
    expect(noLips.eyes, isNotNull);
    var noEyes = red;
    for (final layer in RecipeEdits.layersOf(red).where((l) => l.path.first == 'eyes').toList().reversed) {
      noEyes = RecipeEdits.without(noEyes, layer);
    }
    expect(noEyes.eyes, isNull);
    expect(valid.validate(noEyes.toJson()).isValid, isTrue);
  });

  test('color de la paleta: cambia la capa o la agrega', () {
    final color = RecipeColor.tryParse('#7A3E8C');
    expect(color, isNotNull);
    if (color == null) return;
    // Existente: igual que withColor.
    expect(RecipeEdits.withColorOrAdd(red, RecipeLayer.lips, color).lips?.color, color);
    // Rubor nuevo con valores por defecto.
    final noCheeks = RecipeEdits.without(red, RecipeLayer.cheeks);
    final cheeks = RecipeEdits.withColorOrAdd(noCheeks, RecipeLayer.cheeks, color).cheeks;
    expect(cheeks?.color, color);
    expect(cheeks?.opacity, 0.35);
    // Sombra nueva: la siguiente libre, en una región sin usar.
    final next = RecipeEdits.nextShadow(red);
    expect(next, isNotNull);
    if (next == null) return;
    final withShadow = RecipeEdits.withColorOrAdd(red, next, color);
    final before = red.eyes?.shadow?.length ?? 0;
    expect(withShadow.eyes?.shadow, hasLength(before + 1));
    final regions = withShadow.eyes?.shadow?.map((s) => s.region).toSet();
    expect(regions, hasLength(before + 1));
    expect(valid.validate(withShadow.toJson()).isValid, isTrue);
    // Saltear una sombra o pintar pestañas no cambia nada.
    if (next != RecipeLayer.shadow3) {
      final skipped = RecipeLayer.values[next.index + 1];
      expect(identical(RecipeEdits.withColorOrAdd(red, skipped, color), red), isTrue);
    }
    expect(identical(RecipeEdits.withColorOrAdd(red, RecipeLayer.lashes, color), red), isTrue);
    // Delineado de labios sin labial: no se puede.
    final noLips = RecipeEdits.without(red, RecipeLayer.lips);
    expect(RecipeEdits.withColorOrAdd(noLips, RecipeLayer.lipLiner, color).lips, isNull);
    // Receta sin ojos: delineado nuevo.
    final liner = RecipeEdits.withColorOrAdd(MakeupRecipe(name: 'x'), RecipeLayer.eyeLiner, color);
    expect(liner.eyes?.liner?.color, color);
  });

  test('degradé de labios: se agrega con labial, se abre y se quita', () {
    const berry = RecipeColor(0xC2263F);
    final lips = RecipeEdits.withColorOrAdd(MakeupRecipe(name: 'x'), RecipeLayer.lips, const RecipeColor(0xE07A62));
    final withGradient = RecipeEdits.withColorOrAdd(lips, RecipeLayer.lipGradient, berry);
    expect(withGradient.lips?.gradient?.color, berry);
    expect(withGradient.lips?.gradient?.spread, 0.5);
    expect(RecipeEdits.layersOf(withGradient), contains(RecipeLayer.lipGradient));
    final wider = RecipeEdits.withAmount(withGradient, RecipeLayer.lipGradient, 0.8);
    expect(wider.lips?.gradient?.spread, 0.8);
    expect(RecipeEdits.valueOf(wider, RecipeLayer.lipGradient)?.amount, 0.8);
    final without = RecipeEdits.without(wider, RecipeLayer.lipGradient);
    expect(without.lips?.gradient, isNull);
    expect(without.lips, isNotNull);
    // Sin labial no hay degradé.
    expect(RecipeEdits.withColorOrAdd(MakeupRecipe(name: 'x'), RecipeLayer.lipGradient, berry).lips, isNull);
  });

  test('destellos de color: solo donde hay brillo; se ponen y vuelven a blancos', () {
    const gold = RecipeColor(0xF2C760);
    final recipe = const RecipeValidator().validate({
      'schema': kMakeupRecipeSchemaV2,
      'name': 'x',
      'lips': {'color': '#A4544A', 'opacity': 0.7, 'finish': 'shimmer'},
      'eyes': {
        'shadow': [
          {'color': '#6B4423', 'opacity': 0.4, 'region': 'crease', 'finish': 'matte'},
          {'color': '#C9A15A', 'opacity': 0.5, 'region': 'lid', 'finish': 'shimmer'},
        ],
      },
      'effects': [
        {'type': 'sheen', 'intensity': 0.2},
        {'type': 'glitter', 'intensity': 0.3},
      ],
    }).recipe;
    expect(recipe, isNotNull);
    if (recipe == null) return;
    final slots = RecipeEdits.sparkleSlotsOf(recipe);
    expect(slots, [
      const SparkleSlot(SparkleKind.lips),
      const SparkleSlot(SparkleKind.shadow, 1),
      const SparkleSlot(SparkleKind.glitter, 1),
    ]);
    for (final slot in slots) {
      expect(RecipeEdits.sparkleColorOf(recipe, slot), isNull);
      final tinted = RecipeEdits.withSparkleColor(recipe, slot, gold);
      expect(RecipeEdits.sparkleColorOf(tinted, slot), gold);
      expect(RecipeEdits.sparkleColorOf(RecipeEdits.withSparkleColor(tinted, slot, null), slot), isNull);
    }
    expect(RecipeEdits.withSparkleColor(recipe, slots[1], gold).eyes?.shadow?[1].sparkleColor, gold);
    // Labial mate: sin destellos que elegir.
    final matte = RecipeEdits.withLipFinish(recipe, LipFinish.matte);
    expect(RecipeEdits.sparkleSlotsOf(matte), isNot(contains(const SparkleSlot(SparkleKind.lips))));
  });

  testWidgets('el editor muestra el color de los destellos y lo vuelve a blanco', (tester) async {
    var recipe = RecipeEdits.withSparkleColor(
      RecipeEdits.withLipFinish(
        RecipeEdits.withColorOrAdd(MakeupRecipe(name: 'x'), RecipeLayer.lips, const RecipeColor(0xA4544A)),
        LipFinish.shimmer,
      ),
      const SparkleSlot(SparkleKind.lips),
      const RecipeColor(0xF2C760),
    );
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) => SingleChildScrollView(
            child: RecipeEditorPanel(recipe: recipe, onChanged: (r) => setState(() => recipe = r)),
          ),
        ),
      ),
    ));
    expect(find.text('Destellos: Labial'), findsOneWidget);
    await tester.tap(find.byTooltip('Destellos blancos'));
    await tester.pump();
    expect(recipe.lips?.sparkleColor, isNull);
  });

  test('iris: se agrega, se edita y se quita', () {
    const blue = RecipeColor(0x3A7BD5);
    final base = MakeupRecipe(name: 'x');
    final withIris = RecipeEdits.withColorOrAdd(base, RecipeLayer.iris, blue);
    expect(withIris.eyes?.iris?.color, blue);
    expect(withIris.eyes?.iris?.opacity, 0.6);
    expect(RecipeEdits.layersOf(withIris), [RecipeLayer.iris]);
    final softer = RecipeEdits.withAmount(withIris, RecipeLayer.iris, 0.3);
    expect(softer.eyes?.iris?.opacity, 0.3);
    final removed = RecipeEdits.without(softer, RecipeLayer.iris);
    expect(removed.eyes, isNull);
  });

  test('cejas: se agregan, se editan y se quitan', () {
    const brown = RecipeColor(0x4A3428);
    final withBrows = RecipeEdits.withColorOrAdd(MakeupRecipe(name: 'x'), RecipeLayer.brows, brown);
    expect(withBrows.eyes?.brows?.color, brown);
    expect(withBrows.eyes?.brows?.opacity, 0.4);
    expect(RecipeEdits.layersOf(withBrows), [RecipeLayer.brows]);
    final softer = RecipeEdits.withAmount(withBrows, RecipeLayer.brows, 0.25);
    expect(softer.eyes?.brows?.opacity, 0.25);
    expect(RecipeEdits.without(softer, RecipeLayer.brows).eyes, isNull);
  });

  test('acabado y nombre', () {
    final matte = RecipeEdits.withLipFinish(red, LipFinish.matte);
    expect(matte.lips?.finish, LipFinish.matte);
    expect(matte.lips?.gloss, 0.0);
    final gloss = RecipeEdits.withLipFinish(matte, LipFinish.gloss);
    expect(gloss.lips?.gloss, greaterThanOrEqualTo(0.5));
    expect(RecipeEdits.withName(red, '  Rojo noche  ').name, 'Rojo noche');
    expect(RecipeEdits.withName(red, '   ').name, red.name);
    expect(RecipeEdits.withName(red, 'x' * 80).name.length, RecipeLimits.nameMaxLength);
  });

  test('corrector y párpado inferior: se agregan, se editan y vuelven del JSON', () {
    final peach = RecipeColor.tryParse('#E8C4A8');
    final teal = RecipeColor.tryParse('#3E6B66');
    expect(peach, isNotNull);
    expect(teal, isNotNull);
    if (peach == null || teal == null) return;
    final withConcealer = RecipeEdits.withColorOrAdd(red, RecipeLayer.concealer, peach);
    expect(withConcealer.skin?.concealer?.color, peach);
    expect(RecipeEdits.layersOf(withConcealer), contains(RecipeLayer.concealer));
    expect(RecipeEdits.valueOf(withConcealer, RecipeLayer.concealer)?.amount, 0.5);
    final lighter = RecipeEdits.withAmount(withConcealer, RecipeLayer.concealer, 0.3);
    expect(lighter.skin?.concealer?.opacity, closeTo(0.3, 1e-9));

    final lowerLid = MakeupRecipe(
      name: 'Ahumado inferior',
      eyes: EyesSpec(shadow: [EyeShadowLayer(color: teal, opacity: 0.6, region: ShadowRegion.lowerLid)]),
      skin: SkinSpec(concealer: ColorLayer(color: peach, opacity: 0.5)),
    );
    final parsed = valid.validate(lowerLid.toJson());
    expect(parsed.isValid, isTrue);
    expect(parsed.recipe?.eyes?.shadow?.single.region, ShadowRegion.lowerLid);
    expect(parsed.recipe?.skin?.concealer?.color, peach);
    expect(lowerLid.toJson()['eyes'], containsPair('shadow', [containsPair('region', 'lower_lid')]));
  });
}
