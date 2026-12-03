import 'package:flutter_test/flutter_test.dart';

import 'package:ar_makeup_app/features/ar/domain/makeup_recipe.dart';
import 'package:ar_makeup_app/features/coach/domain/coach.dart';
import 'package:ar_makeup_app/features/coach/domain/coach_policy.dart';
import 'package:ar_makeup_app/features/studio/domain/image_look.dart';
import 'package:ar_makeup_app/features/studio/domain/oklab.dart';

const _skin = Oklab(0.72, 0.035, 0.05);
const _naturalLip = Oklab(0.62, 0.08, 0.05);
const _red = RecipeColor(0xB3122D);

LookRegion _region(Oklab color, {double coverage = 0.9}) => LookRegion(valid: true, color: color, coverage: coverage);

/// Lo que el motor pinta con [color] a [amount] sobre [base] (mismo modelo).
Oklab _paint(Oklab base, RecipeColor color, double amount, {double lumaFollow = 1}) {
  final c = Oklab.fromColor(color);
  return Oklab(
    base.l + (c.l - base.l) * lumaFollow * amount,
    base.a + (c.a - base.a) * amount,
    base.b + (c.b - base.b) * amount,
  );
}

LookMeasurements _measure({
  Oklab? lips,
  Oklab? cheeks,
  Map<ShadowRegion, Oklab> shadows = const {},
  double linerExtent = 0,
  double wingExtent = 0,
  double eyeDistancePx = 220,
  PhotoLookStatus status = PhotoLookStatus.ok,
  double lipsCoverage = 0.9,
  Oklab skin = _skin,
  Oklab? brows,
  Oklab? contour,
  Oklab? highlight,
  Oklab? cheeksOther,
  int bestSides = 0,
  double yawRatio = 0,
}) =>
    LookMeasurements(
      status: status,
      yawRatio: yawRatio,
      cheeksOther: cheeksOther == null ? LookRegion.missing : _region(cheeksOther),
      bestSides: bestSides,
      eyeDistancePx: eyeDistancePx,
      skin: _region(skin),
      brows: brows == null ? LookRegion.missing : _region(brows),
      contour: contour == null ? LookRegion.missing : _region(contour),
      highlight: highlight == null ? LookRegion.missing : _region(highlight),
      lips: lips == null ? LookRegion.missing : _region(lips, coverage: lipsCoverage),
      cheeks: cheeks == null ? LookRegion.missing : _region(cheeks),
      cheekSkin: _region(_skin),
      eyeSkin: _region(_skin),
      eyeRegions: [
        for (final region in ShadowRegion.values)
          shadows[region] == null ? _region(_skin) : _region(shadows[region] ?? _skin),
      ],
      liner: linerExtent > 0 ? _region(const Oklab(0.2, 0, 0)) : LookRegion.missing,
      linerExtent: linerExtent,
      wingExtent: wingExtent,
    );

final _baseline = LookMeasurements(status: PhotoLookStatus.ok, skin: _region(_skin), lips: _region(_naturalLip));

MakeupRecipe _lipsRecipe({double opacity = 0.8}) =>
    MakeupRecipe(name: 'Rojo', lips: LipsSpec(color: _red, opacity: opacity, lumaFollow: 1));

const _foundation = RecipeColor(0xD9A98B);
const _browColor = RecipeColor(0x4A3428);
const _contour = RecipeColor(0x7A5A4A);
const _highlight = RecipeColor(0xF6E3C2);

/// Un look con todas las fases que salen de la receta.
MakeupRecipe _fullRecipe() => MakeupRecipe(
      name: 'Completo',
      lips: LipsSpec(color: _red, opacity: 0.8, lumaFollow: 1),
      cheeks: const CheeksSpec(color: RecipeColor(0xE07A7A), opacity: 0.4),
      eyes: EyesSpec(
        shadow: const [EyeShadowLayer(color: RecipeColor(0x6A3A7A), opacity: 0.6, region: ShadowRegion.lid)],
        liner: const EyeLinerSpec(color: RecipeColor(0x111111), opacity: 0.9, thickness: 0.4, wing: 0.5),
        lashes: const LashesSpec(opacity: 0.8, volume: 0.7),
        brows: const ColorLayer(color: _browColor, opacity: 0.5),
      ),
      skin: const SkinSpec(
        foundation: FoundationSpec(color: _foundation, coverage: 0.4),
        contour: ColorLayer(color: _contour, opacity: 0.3),
        highlight: ColorLayer(color: _highlight, opacity: 0.35),
      ),
    );

void main() {
  group('CoachTarget', () {
    test('toma las zonas de la receta en orden de aplicación', () {
      final recipe = MakeupRecipe(
        name: 'Completo',
        lips: LipsSpec(color: _red, opacity: 0.8, liner: const ColorLayer(color: RecipeColor(0x6E0A1A), opacity: 0.7)),
        cheeks: const CheeksSpec(color: RecipeColor(0xE07A7A), opacity: 0.4),
        eyes: EyesSpec(
          shadow: const [
            EyeShadowLayer(color: RecipeColor(0x8A5A7A), opacity: 0.6, region: ShadowRegion.lid),
            EyeShadowLayer(color: RecipeColor(0x4A3050), opacity: 0.02, region: ShadowRegion.outerV),
          ],
          liner: const EyeLinerSpec(color: RecipeColor(0x111111), opacity: 0.9, thickness: 0.4, wing: 0.6),
        ),
      );
      final target = CoachTarget.from(recipe);
      // La sombra con opacidad 0,02 no se revisa: casi no se ve. Con ojos y
      // rubor van también primer, corrector y sellado.
      expect(target.zones, [
        CoachZone.primer,
        CoachZone.concealer,
        CoachZone.shadowLid,
        CoachZone.eyeLiner,
        CoachZone.cheeks,
        CoachZone.lipLiner,
        CoachZone.lips,
        CoachZone.setting,
      ]);
      expect(target.colors[CoachZone.lips]?.lumaFollow, CoachTarget.defaultLipsLumaFollow);
      expect(target.liner?.wing, 0.6);
    });

    test('una receta sin capas revisables queda vacía', () {
      expect(CoachTarget.from(MakeupRecipe(name: 'Nada')).isEmpty, isTrue);
    });

    test('todas las fases de un look completo, en orden de aplicación', () {
      final target = CoachTarget.from(_fullRecipe());
      expect(target.zones, [
        CoachZone.primer,
        CoachZone.foundation,
        CoachZone.concealer,
        CoachZone.brows,
        CoachZone.shadowLid,
        CoachZone.eyeLiner,
        CoachZone.lashes,
        CoachZone.contour,
        CoachZone.cheeks,
        CoachZone.highlight,
        CoachZone.lips,
        CoachZone.setting,
      ]);
      // La base usa la cobertura; contorno e iluminador, la fuerza de su máscara.
      expect(target.colors[CoachZone.foundation]?.opacity, 0.4);
      expect(target.colors[CoachZone.contour]?.expectedAmount, closeTo(0.3 * CoachPolicy.contourMaskStrength, 1e-9));
      expect(target.colors[CoachZone.highlight]?.lumaFollow, CoachPolicy.highlightLumaFollow);
      expect(target.colors[CoachZone.highlight]?.expectedAmount,
          closeTo(0.35 * CoachPolicy.highlightMaskStrength, 1e-9));
      expect(target.lashes?.volume, 0.7);
    });

    test('un look de labial solo no pide primer, corrector ni sellado', () {
      final target = CoachTarget.from(_lipsRecipe());
      expect(target.fixedSteps, isFalse);
      expect(target.zones, [CoachZone.lips]);
    });

    test('qué fases son manuales, con y sin referencia', () {
      for (final zone in [CoachZone.primer, CoachZone.concealer, CoachZone.lashes, CoachZone.setting]) {
        expect(CoachTarget.isManual(zone, hasBaseline: true), isTrue, reason: zone.name);
      }
      for (final zone in [CoachZone.foundation, CoachZone.brows]) {
        expect(CoachTarget.isManual(zone, hasBaseline: false), isTrue, reason: zone.name);
        expect(CoachTarget.isManual(zone, hasBaseline: true), isFalse, reason: zone.name);
      }
      for (final zone in [CoachZone.contour, CoachZone.highlight, CoachZone.lips, CoachZone.eyeLiner]) {
        expect(CoachTarget.isManual(zone, hasBaseline: false), isFalse, reason: zone.name);
      }
    });
  });

  group('CoachEvaluator: base, cejas, contorno e iluminador', () {
    final target = CoachTarget.from(_fullRecipe());
    const naturalBrow = Oklab(0.42, 0.02, 0.03);
    final baseline = LookMeasurements(
      status: PhotoLookStatus.ok,
      skin: _region(_skin),
      lips: _region(_naturalLip),
      brows: _region(naturalBrow),
    );

    CoachVerdict zone(CoachZone zone, LookMeasurements m, {LookMeasurements? reference}) =>
        CoachEvaluator.evaluateZone(zone, target, m, baseline: reference);

    test('base: la piel actual contra la de la referencia', () {
      expect(zone(CoachZone.foundation, _measure(), reference: baseline), CoachVerdict.tooLittle);
      expect(
        zone(CoachZone.foundation, _measure(skin: _paint(_skin, _foundation, 0.4)), reference: baseline),
        CoachVerdict.ok,
      );
    });

    test('cejas: la ceja actual contra la natural de la referencia', () {
      expect(zone(CoachZone.brows, _measure(brows: naturalBrow), reference: baseline), CoachVerdict.tooLittle);
      expect(
        zone(CoachZone.brows, _measure(brows: _paint(naturalBrow, _browColor, 0.5)), reference: baseline),
        CoachVerdict.ok,
      );
    });

    test('contorno e iluminador: la cantidad que deja su máscara suave', () {
      final contour = target.colors[CoachZone.contour];
      final highlight = target.colors[CoachZone.highlight];
      expect(contour, isNotNull);
      expect(highlight, isNotNull);
      final contourAmount = contour?.expectedAmount ?? 0;
      final highlightAmount = highlight?.expectedAmount ?? 0;
      final good = _measure(
        contour: _paint(_skin, _contour, contourAmount),
        highlight: _paint(_skin, _highlight, highlightAmount, lumaFollow: CoachPolicy.highlightLumaFollow),
      );
      expect(zone(CoachZone.contour, good), CoachVerdict.ok);
      expect(zone(CoachZone.highlight, good), CoachVerdict.ok);
      // Pintar la opacidad entera sobre la máscara es de más.
      expect(zone(CoachZone.contour, _measure(contour: _paint(_skin, _contour, 0.6))), CoachVerdict.tooMuch);
      expect(zone(CoachZone.contour, _measure(contour: _skin)), CoachVerdict.tooLittle);
    });

    test('las fases manuales no se evalúan', () {
      final withoutReference = CoachEvaluator.evaluate(target, _measure());
      for (final manual in [
        CoachZone.primer,
        CoachZone.foundation,
        CoachZone.concealer,
        CoachZone.brows,
        CoachZone.lashes,
        CoachZone.setting,
      ]) {
        expect(withoutReference.containsKey(manual), isFalse, reason: manual.name);
      }
      final withReference = CoachEvaluator.evaluate(target, _measure(), baseline: baseline);
      expect(withReference.containsKey(CoachZone.foundation), isTrue);
      expect(withReference.containsKey(CoachZone.brows), isTrue);
      expect(withReference.containsKey(CoachZone.lashes), isFalse);
    });
  });

  group('CoachEvaluator: color', () {
    final target = CoachTarget.from(_lipsRecipe());

    CoachVerdict lips(Oklab observed, {bool withBaseline = true}) => CoachEvaluator.evaluateZone(
          CoachZone.lips,
          target,
          _measure(lips: observed),
          baseline: withBaseline ? _baseline : null,
        );

    test('sin labial falta, con la cantidad justa está bien y de más sobra', () {
      expect(lips(_naturalLip), CoachVerdict.tooLittle);
      expect(lips(_paint(_naturalLip, _red, 0.3)), CoachVerdict.tooLittle);
      expect(lips(_paint(_naturalLip, _red, 0.8)), CoachVerdict.ok);
      expect(lips(_paint(_naturalLip, _red, 0.95)), CoachVerdict.ok);
      expect(lips(_paint(_naturalLip, _red, 1.0)), CoachVerdict.ok);
    });

    test('con poca opacidad en la receta, cubrir todo es de más', () {
      final soft = CoachTarget.from(_lipsRecipe(opacity: 0.4));
      final verdict = CoachEvaluator.evaluateZone(
        CoachZone.lips,
        soft,
        _measure(lips: _paint(_naturalLip, _red, 0.9)),
        baseline: _baseline,
      );
      expect(verdict, CoachVerdict.tooMuch);
    });

    test('otro color: más oscuro, más claro u otro tono', () {
      final expected = _paint(_naturalLip, _red, 0.8);
      expect(lips(Oklab(expected.l - 0.15, expected.a, expected.b)), CoachVerdict.tooDark);
      expect(lips(Oklab(expected.l + 0.15, expected.a, expected.b)), CoachVerdict.tooLight);
      // Un labial violeta: misma luz, croma muy distinta.
      expect(lips(Oklab(expected.l, 0.05, -0.12)), CoachVerdict.otherTone);
    });

    test('mismo tono con otra saturación: muy intenso o apagado', () {
      final expected = _paint(_naturalLip, _red, 0.8);
      Oklab scaled(double factor) => Oklab(expected.l, expected.a * factor, expected.b * factor);
      expect(lips(scaled(1.8)), CoachVerdict.tooVivid);
      expect(lips(scaled(0.35)), CoachVerdict.tooMuted);
      // Dentro de la tolerancia de croma no cambia el veredicto de cantidad.
      expect(lips(scaled(1.05)), CoachVerdict.ok);
    });

    test('sin croma el hue no cuenta: un gris no es "apagado", es otro tono', () {
      final expected = _paint(_naturalLip, _red, 0.8);
      expect(lips(Oklab(expected.l, 0.005, 0.0)), isNot(CoachVerdict.tooMuted));
    });

    test('sin referencia estima el labio natural desde la piel', () {
      final estimated = Oklab(_skin.l + CoachPolicy.naturalLipDeltaL, _skin.a + CoachPolicy.naturalLipDeltaA, _skin.b);
      expect(lips(_paint(estimated, _red, 0.8), withBaseline: false), CoachVerdict.ok);
      expect(lips(estimated, withBaseline: false), CoachVerdict.tooLittle);
    });

    test('una zona que no se ve no opina', () {
      final verdict = CoachEvaluator.evaluateZone(
        CoachZone.lips,
        target,
        _measure(lips: _naturalLip, lipsCoverage: 0.1),
        baseline: _baseline,
      );
      expect(verdict, CoachVerdict.notVisible);
    });

    test('rubor y sombras usan la piel con la misma luz', () {
      final recipe = MakeupRecipe(
        name: 'Rubor y párpado',
        cheeks: const CheeksSpec(color: RecipeColor(0xE07A7A), opacity: 0.5),
        eyes: EyesSpec(shadow: const [
          EyeShadowLayer(color: RecipeColor(0x6A3A7A), opacity: 0.7, region: ShadowRegion.lid),
        ]),
      );
      final t = CoachTarget.from(recipe);
      final good = _measure(
        cheeks: _paint(_skin, const RecipeColor(0xE07A7A), 0.5),
        shadows: {ShadowRegion.lid: _paint(_skin, const RecipeColor(0x6A3A7A), 0.7)},
      );
      expect(CoachEvaluator.evaluate(t, good), {CoachZone.shadowLid: CoachVerdict.ok, CoachZone.cheeks: CoachVerdict.ok});
      final heavy = _measure(
        cheeks: _paint(_skin, const RecipeColor(0xE07A7A), 1.0),
        shadows: {ShadowRegion.lid: _skin},
      );
      expect(CoachEvaluator.evaluate(t, heavy),
          {CoachZone.shadowLid: CoachVerdict.tooLittle, CoachZone.cheeks: CoachVerdict.tooMuch});
    });
  });

  group('CoachEvaluator: asimetría', () {
    const blush = RecipeColor(0xE07A7A);
    final t = CoachTarget.from(MakeupRecipe(
      name: 'Rubor',
      cheeks: const CheeksSpec(color: blush, opacity: 0.5),
    ));
    CoachVerdict cheeks(LookMeasurements m) => CoachEvaluator.evaluate(t, m)[CoachZone.cheeks] ?? CoachVerdict.ok;

    test('los dos lados parejos: bien', () {
      final m = _measure(cheeks: _paint(_skin, blush, 0.5), cheeksOther: _paint(_skin, blush, 0.45));
      expect(cheeks(m), CoachVerdict.ok);
    });

    test('un lado casi sin rubor: avisa el lado más cargado', () {
      // Lado principal 0 = derecho de la usuaria (CoachPolicy.side0IsUserRight).
      final right = _measure(cheeks: _paint(_skin, blush, 0.5), cheeksOther: _skin);
      expect(cheeks(right), CoachPolicy.side0IsUserRight ? CoachVerdict.heavierRight : CoachVerdict.heavierLeft);
      // Con el lado principal 1 el más cargado es el otro.
      final left = _measure(cheeks: _paint(_skin, blush, 0.5), cheeksOther: _skin, bestSides: 1);
      expect(cheeks(left), CoachPolicy.side0IsUserRight ? CoachVerdict.heavierLeft : CoachVerdict.heavierRight);
    });

    test('primero la cantidad: si falta, no se habla de los lados', () {
      final m = _measure(cheeks: _skin, cheeksOther: _paint(_skin, blush, 0.5));
      expect(cheeks(m), CoachVerdict.tooLittle);
    });

    test('con la cara girada o sin el otro lado no se juzga', () {
      final turned = _measure(
        cheeks: _paint(_skin, blush, 0.5),
        cheeksOther: _paint(_skin, blush, 0.05),
        yawRatio: CoachPolicy.maxYawForBalance + 0.05,
      );
      expect(cheeks(turned), CoachVerdict.ok);
      expect(cheeks(_measure(cheeks: _paint(_skin, blush, 0.5))), CoachVerdict.ok);
    });
  });

  group('CoachEvaluator: delineado', () {
    final target = CoachTarget.from(MakeupRecipe(
      name: 'Delineado',
      eyes: EyesSpec(liner: const EyeLinerSpec(color: RecipeColor(0x111111), opacity: 0.9, thickness: 0.4, wing: 0.6)),
    ));

    // Extensión medida para un grosor de receta (inverso del de ImageRecipeBuilder).
    double extentFor(double thickness) => 0.12 + 0.08 / 2 + thickness * (0.6 - 0.12);

    CoachVerdict liner({required double thickness, required double wing, double eyes = 220, bool none = false}) =>
        CoachEvaluator.evaluateZone(
          CoachZone.eyeLiner,
          target,
          _measure(linerExtent: none ? 0 : extentFor(thickness), wingExtent: wing, eyeDistancePx: eyes),
        );

    test('grosor y cola como el look', () {
      expect(liner(thickness: 0.4, wing: 0.6), CoachVerdict.ok);
    });

    test('sin delineado falta; fino, grueso, cola corta y larga', () {
      expect(liner(thickness: 0, wing: 0, none: true), CoachVerdict.tooLittle);
      expect(liner(thickness: 0.1, wing: 0.6), CoachVerdict.tooThin);
      expect(liner(thickness: 0.8, wing: 0.6), CoachVerdict.tooThick);
      expect(liner(thickness: 0.4, wing: 0.2), CoachVerdict.wingShort);
      expect(liner(thickness: 0.4, wing: 0.95), CoachVerdict.wingLong);
    });

    test('con la cara lejos no se juzga el delineado', () {
      expect(liner(thickness: 0.4, wing: 0.6, eyes: 100), CoachVerdict.tooFar);
    });

    test('un look sin cola marca la cola de más', () {
      final noWing = CoachTarget.from(MakeupRecipe(
        name: 'Fino',
        eyes: EyesSpec(liner: const EyeLinerSpec(color: RecipeColor(0x111111), opacity: 0.9, thickness: 0.3)),
      ));
      final verdict = CoachEvaluator.evaluateZone(
        CoachZone.eyeLiner,
        noWing,
        _measure(linerExtent: extentFor(0.3), wingExtent: 0.7),
      );
      expect(verdict, CoachVerdict.wingLong);
    });
  });

  group('CoachStep', () {
    test('un paso por zona revisable, en orden de aplicación, con color y cantidad', () {
      final recipe = MakeupRecipe(
        name: 'Completo',
        lips: LipsSpec(color: _red, opacity: 0.8, lumaFollow: 1),
        cheeks: const CheeksSpec(color: RecipeColor(0xE07A7A), opacity: 0.25),
        eyes: EyesSpec(
          shadow: const [EyeShadowLayer(color: RecipeColor(0x6A3A7A), opacity: 0.5, region: ShadowRegion.lid)],
          liner: const EyeLinerSpec(color: RecipeColor(0x111111), opacity: 0.9, thickness: 0.2),
        ),
      );
      final all = CoachStep.fromTarget(CoachTarget.from(recipe));
      // Primer, corrector y sellado van sin color ni cantidad.
      expect(all.first, const CoachStep.plain(CoachZone.primer));
      expect(all[1], const CoachStep.plain(CoachZone.concealer));
      expect(all.last, const CoachStep.plain(CoachZone.setting));
      final steps = [for (final step in all) if (!step.zone.isFixed) step];
      expect(steps.map((s) => s.zone), [CoachZone.shadowLid, CoachZone.eyeLiner, CoachZone.cheeks, CoachZone.lips]);
      expect(steps[0].amount, CoachAmount.medium);
      expect(steps[1], const CoachStep.liner(CoachLinerWidth.thin, wing: false));
      expect(steps[2].amount, CoachAmount.light);
      expect(steps[3].amount, CoachAmount.strong);
      // El color de la muestra es el de la receta (ida y vuelta por OKLab).
      for (final (step, rgb) in [(steps[0], 0x6A3A7A), (steps[2], 0xE07A7A), (steps[3], _red.rgb)]) {
        final color = step.color;
        expect(color, isNotNull);
        for (final shift in [16, 8, 0]) {
          expect(((color?.rgb ?? 0) >> shift) & 0xFF, closeTo((rgb >> shift) & 0xFF, 1));
        }
      }
    });

    test('párpado inferior medido y corrector de la receta con color y cantidad', () {
      final recipe = MakeupRecipe(
        name: 'Ahumado abajo',
        eyes: EyesSpec(shadow: const [
          EyeShadowLayer(color: RecipeColor(0x6A3A7A), opacity: 0.5, region: ShadowRegion.lid),
          EyeShadowLayer(color: RecipeColor(0x3E6B66), opacity: 0.6, region: ShadowRegion.lowerLid),
        ]),
        skin: const SkinSpec(concealer: ColorLayer(color: RecipeColor(0xE8C4A8), opacity: 0.3)),
      );
      final target = CoachTarget.from(recipe);
      // En orden de aplicación: el inferior después de las sombras de arriba.
      expect(target.zones, [
        CoachZone.primer,
        CoachZone.concealer,
        CoachZone.shadowLid,
        CoachZone.shadowLowerLid,
        CoachZone.setting,
      ]);
      // El corrector sigue siendo manual; el párpado inferior se mide.
      expect(CoachTarget.isManual(CoachZone.concealer, hasBaseline: true), isTrue);
      expect(CoachTarget.isManual(CoachZone.shadowLowerLid, hasBaseline: false), isFalse);
      final concealer = CoachStep.forZone(target, CoachZone.concealer);
      expect(concealer?.amount, CoachAmount.light);
      expect(concealer?.color, isNotNull);
      expect(((concealer?.color?.rgb ?? 0) >> 16) & 0xFF, closeTo(0xE8, 1));
    });

    test('delineado grueso con cola', () {
      final recipe = MakeupRecipe(
        name: 'Gato',
        eyes: EyesSpec(liner: const EyeLinerSpec(color: RecipeColor(0x111111), opacity: 0.9, thickness: 0.8, wing: 0.6)),
      );
      expect(CoachStep.fromTarget(CoachTarget.from(recipe)), [
        const CoachStep.plain(CoachZone.primer),
        const CoachStep.plain(CoachZone.concealer),
        const CoachStep.liner(CoachLinerWidth.thick, wing: true),
        const CoachStep.plain(CoachZone.setting),
      ]);
    });

    test('todas las fases de un look completo; la máscara en capas según el volumen', () {
      final steps = CoachStep.fromTarget(CoachTarget.from(_fullRecipe()));
      expect(steps.map((s) => s.zone), CoachTarget.from(_fullRecipe()).zones);
      final lashes = steps.firstWhere((s) => s.zone == CoachZone.lashes);
      expect(lashes, const CoachStep.plain(CoachZone.lashes, amount: CoachAmount.strong));
      expect(lashes.color, isNull);
      final brows = steps.firstWhere((s) => s.zone == CoachZone.brows);
      expect(brows.color, isNotNull);
      expect(brows.amount, CoachAmount.medium);
    });
  });

  group('CoachSession', () {
    Duration s(int seconds) => Duration(seconds: seconds);

    test('fases manuales: se dicen una vez, avanzan con "Hecho" y no dependen de la toma', () {
      final session = CoachSession(CoachTarget.from(_fullRecipe()));
      expect(session.current, const CoachPrompt.manual(CoachZone.primer));
      expect(session.start(s(0)), const CoachPrompt.manual(CoachZone.primer));
      // Sin cara (la mano delante) el paso manual sigue en pantalla y no se repite.
      expect(session.add(_measure(status: PhotoLookStatus.noFace), s(1)), isNull);
      expect(session.current, const CoachPrompt.manual(CoachZone.primer));
      expect(session.add(_measure(), s(10)), isNull);
      // Sin referencia, base y cejas también son manuales.
      expect(session.confirm(CoachZone.primer, s(11)), const CoachPrompt.manual(CoachZone.foundation));
      expect(session.confirm(CoachZone.foundation, s(12)), const CoachPrompt.manual(CoachZone.concealer));
      expect(session.confirm(CoachZone.concealer, s(13)), const CoachPrompt.manual(CoachZone.brows));
      // La muestra de s(10) ya midió las sombras (cara sin maquillaje): sigue la sombra.
      expect(session.confirm(CoachZone.brows, s(14)), const CoachPrompt.zone(CoachZone.shadowLid, CoachVerdict.tooLittle));
      expect(session.confirmed, {CoachZone.primer, CoachZone.foundation, CoachZone.concealer, CoachZone.brows});
    });

    test('las medidas quedan bien y la guía sigue con la máscara, después el sellado', () {
      final recipe = MakeupRecipe(
        name: 'Ojos y labios',
        lips: LipsSpec(color: _red, opacity: 0.8, lumaFollow: 1),
        eyes: EyesSpec(
          shadow: const [EyeShadowLayer(color: RecipeColor(0x6A3A7A), opacity: 0.7, region: ShadowRegion.lid)],
          lashes: const LashesSpec(opacity: 0.8, volume: 0.4),
        ),
      );
      final session = CoachSession(CoachTarget.from(recipe))..baseline = _baseline;
      session
        ..confirm(CoachZone.primer, s(0))
        ..confirm(CoachZone.concealer, s(0));
      final lid = _paint(_skin, const RecipeColor(0x6A3A7A), 0.7);
      final good = _measure(lips: _paint(_naturalLip, _red, 0.8), shadows: {ShadowRegion.lid: lid});
      expect(session.add(good, s(1)), const CoachPrompt.manual(CoachZone.lashes));
      expect(session.done, isFalse);
      expect(session.confirm(CoachZone.lashes, s(2)), const CoachPrompt.manual(CoachZone.setting));
      expect(session.confirm(CoachZone.setting, s(3)), const CoachPrompt.done());
      expect(session.done, isTrue);
    });

    test('"Pasar" una zona medida que no se logra verificar', () {
      final session = CoachSession(CoachTarget.from(_lipsRecipe()))..baseline = _baseline;
      expect(session.add(_measure(lips: _naturalLip), s(0)), const CoachPrompt.zone(CoachZone.lips, CoachVerdict.tooLittle));
      expect(session.confirm(CoachZone.lips, s(1)), const CoachPrompt.done());
      expect(session.done, isTrue);
      // Una zona fuera del look no cuenta.
      expect(session.confirm(CoachZone.contour, s(2)), isNull);
      expect(session.confirmed, {CoachZone.lips});
    });

    test('resumen: bien de entrada, corregido y pasado', () {
      final good = _paint(_naturalLip, _red, 0.8);

      final rightAway = CoachSession(CoachTarget.from(_lipsRecipe()))..baseline = _baseline;
      rightAway.add(_measure(lips: good), s(0));
      expect(rightAway.summary.zones.single.outcome, CoachOutcome.rightAway);

      final corrected = CoachSession(CoachTarget.from(_lipsRecipe()))..baseline = _baseline;
      corrected.add(_measure(lips: _naturalLip), s(0));
      expect(corrected.summary.zones.single.outcome, CoachOutcome.pending);
      corrected.add(_measure(lips: good), s(1));
      corrected.add(_measure(lips: good), s(2));
      final fixed = corrected.summary.zones.single;
      expect(fixed.outcome, CoachOutcome.corrected);
      expect(fixed.issue, CoachVerdict.tooLittle);

      final skipped = CoachSession(CoachTarget.from(_lipsRecipe()))..baseline = _baseline;
      skipped.add(_measure(lips: _naturalLip), s(0));
      skipped.confirm(CoachZone.lips, s(1));
      expect(skipped.summary.zones.single.outcome, CoachOutcome.skipped);
      expect(skipped.summary.count(CoachOutcome.skipped), 1);
    });

    test('resumen: una zona que no se vio y se pasó no tiene problema registrado', () {
      final session = CoachSession(CoachTarget.from(_lipsRecipe()))..baseline = _baseline;
      session.add(_measure(lips: _naturalLip, lipsCoverage: 0.1), s(0));
      session.confirm(CoachZone.lips, s(1));
      final item = session.summary.zones.single;
      expect(item.outcome, CoachOutcome.skipped);
      expect(item.issue, isNull);
    });

    test('lo pendiente que no se ve se nombra (y se puede pasar)', () {
      final session = CoachSession(CoachTarget.from(_lipsRecipe()))..baseline = _baseline;
      session.add(_measure(lips: _naturalLip, lipsCoverage: 0.1), s(0));
      expect(session.current, const CoachPrompt.zone(CoachZone.lips, CoachVerdict.notVisible));
      expect(session.confirm(CoachZone.lips, s(1)), const CoachPrompt.done());
    });

    test('la primera lectura vale; después hacen falta dos iguales para cambiar', () {
      final session = CoachSession(CoachTarget.from(_lipsRecipe()))..baseline = _baseline;
      expect(session.add(_measure(lips: _naturalLip), s(0)), const CoachPrompt.zone(CoachZone.lips, CoachVerdict.tooLittle));
      // Una lectura buena suelta (ruido) no alcanza.
      expect(session.add(_measure(lips: _paint(_naturalLip, _red, 0.8)), s(1)), isNull);
      expect(session.verdicts[CoachZone.lips], CoachVerdict.tooLittle);
      // La segunda confirma: listo.
      expect(session.add(_measure(lips: _paint(_naturalLip, _red, 0.8)), s(2)), const CoachPrompt.done());
      expect(session.done, isTrue);
      // "Listo" no se repite.
      expect(session.add(_measure(lips: _paint(_naturalLip, _red, 0.8)), s(20)), isNull);
    });

    test('foco en la primera zona sin terminar y repetición espaciada', () {
      final recipe = MakeupRecipe(
        name: 'Ojos y labios',
        lips: LipsSpec(color: _red, opacity: 0.8, lumaFollow: 1),
        eyes: EyesSpec(shadow: const [
          EyeShadowLayer(color: RecipeColor(0x6A3A7A), opacity: 0.7, region: ShadowRegion.lid),
        ]),
      );
      final session = CoachSession(CoachTarget.from(recipe))..baseline = _baseline;
      // Primero los pasos manuales: primer y corrector.
      expect(session.start(s(0)), const CoachPrompt.manual(CoachZone.primer));
      expect(session.confirm(CoachZone.primer, s(0)), const CoachPrompt.manual(CoachZone.concealer));
      // Sin medir todavía: el sellado no se adelanta.
      expect(session.confirm(CoachZone.concealer, s(0)), isNull);
      expect(session.focus, isNull);
      final bare = _measure(lips: _naturalLip);
      expect(session.add(bare, s(0)), const CoachPrompt.zone(CoachZone.shadowLid, CoachVerdict.tooLittle));
      expect(session.add(bare, s(3)), isNull);
      expect(session.add(bare, s(6)), const CoachPrompt.zone(CoachZone.shadowLid, CoachVerdict.tooLittle));
      expect(session.focus, CoachZone.shadowLid);
    });

    test('sin cara o lejos avisa en pantalla, no lo dice y no toca los veredictos', () {
      final session = CoachSession(CoachTarget.from(_lipsRecipe()))..baseline = _baseline;
      session.add(_measure(lips: _paint(_naturalLip, _red, 0.8)), s(0));
      expect(session.add(_measure(status: PhotoLookStatus.noFace), s(1)), isNull);
      expect(session.current, const CoachPrompt.issue(CoachIssue.lookAtCamera));
      expect(session.add(_measure(status: PhotoLookStatus.faceTooSmall), s(2)), isNull);
      expect(session.current, const CoachPrompt.issue(CoachIssue.comeCloser));
      expect(session.add(_measure(status: PhotoLookStatus.badImage), s(3)), isNull);
      expect(session.current, const CoachPrompt.issue(CoachIssue.moreLight));
      expect(session.verdicts[CoachZone.lips], CoachVerdict.ok);
    });

    test('al volver la cara, la misma indicación no se repite antes de tiempo', () {
      final session = CoachSession(CoachTarget.from(_lipsRecipe()))..baseline = _baseline;
      const missing = CoachPrompt.zone(CoachZone.lips, CoachVerdict.tooLittle);
      expect(session.add(_measure(lips: _naturalLip), s(0)), missing);
      expect(session.add(_measure(status: PhotoLookStatus.noFace), s(1)), isNull);
      expect(session.add(_measure(lips: _naturalLip), s(2)), isNull);
      expect(session.current, missing);
      // Pasado repeatAfter sí se recuerda.
      expect(session.add(_measure(lips: _naturalLip), s(6)), missing);
    });

    test('"Listo" se dice una sola vez aunque una zona se mueva y vuelva', () {
      final session = CoachSession(CoachTarget.from(_lipsRecipe()))..baseline = _baseline;
      final good = _measure(lips: _paint(_naturalLip, _red, 0.8));
      final bare = _measure(lips: _naturalLip);
      expect(session.add(good, s(0)), const CoachPrompt.done());
      session.add(bare, s(1));
      expect(session.add(bare, s(2)), const CoachPrompt.zone(CoachZone.lips, CoachVerdict.tooLittle));
      session.add(good, s(3));
      expect(session.add(good, s(4)), isNull);
      expect(session.done, isTrue);
      expect(session.current, const CoachPrompt.done());
    });

    test('resume: al reactivar la voz dice lo que está en pantalla, salvo avisos de toma y "Listo"', () {
      final session = CoachSession(CoachTarget.from(_lipsRecipe()))..baseline = _baseline;
      expect(session.resume(s(0)), isNull, reason: 'sin medidas todavía');
      const missing = CoachPrompt.zone(CoachZone.lips, CoachVerdict.tooLittle);
      session.add(_measure(lips: _naturalLip), s(0));
      expect(session.resume(s(1)), missing);
      // Cuenta como dicha: no se repite enseguida.
      expect(session.add(_measure(lips: _naturalLip), s(2)), isNull);
      session.add(_measure(status: PhotoLookStatus.noFace), s(3));
      expect(session.resume(s(3)), isNull);
      final good = _measure(lips: _paint(_naturalLip, _red, 0.8));
      session.add(good, s(4));
      expect(session.add(good, s(5)), const CoachPrompt.done());
      expect(session.resume(s(6)), isNull);
    });

    test('la referencia promedia las muestras que salieron bien', () {
      final session = CoachSession(CoachTarget.from(_lipsRecipe()));
      final ok = session.setBaseline([
        LookMeasurements(status: PhotoLookStatus.ok, skin: _region(_skin), lips: _region(const Oklab(0.60, 0.08, 0.05))),
        const LookMeasurements(status: PhotoLookStatus.noFace),
        LookMeasurements(status: PhotoLookStatus.ok, skin: _region(_skin), lips: _region(const Oklab(0.64, 0.08, 0.05))),
      ]);
      expect(ok, isTrue);
      expect(session.baseline?.lips.color.l, closeTo(0.62, 1e-9));
      expect(session.setBaseline(const [LookMeasurements(status: PhotoLookStatus.profile)]), isFalse);
    });
  });
}
