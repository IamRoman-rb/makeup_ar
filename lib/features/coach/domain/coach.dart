/// Guía de maquillaje (docs/ar_engine/COACH.md): mientras la usuaria se
/// maquilla de verdad, la app mide su cara con la cámara y la compara con el
/// look elegido, zona por zona. Dominio puro: sin Flutter ni el plugin.
///
/// La comparación usa el mismo modelo que el motor para pintar una capa
/// (`ImageRecipeBuilder.fitError`): sobre el color natural `base`, el color
/// de la receta con cantidad `t` da `base + t · (color − base)` (la L con
/// `lumaFollow`). Se busca la `t` que mejor explica lo observado:
/// - si con ninguna se parece, el tono no es el del look;
/// - si es menor que la opacidad de la receta, falta; si es mayor, sobra.
///
/// Las fases que la cámara no puede verificar (primer, corrector, máscara de
/// pestañas, sellado; base y cejas sin la referencia de cara lavada) son
/// pasos manuales: la guía dice qué aplicar y espera "Hecho".
library;

import 'dart:math' as math;

import '../../ar/domain/makeup_recipe.dart';
import '../../studio/domain/image_look.dart';
import '../../studio/domain/image_recipe.dart';
import '../../studio/domain/oklab.dart';
import 'coach_policy.dart';

/// Fases del maquillaje, en el orden en que se aplican: preparación y base,
/// cejas y ojos, mejillas, labios y sellado.
enum CoachZone {
  /// Fija (no sale de la receta): hidratar y aplicar primer.
  primer,
  foundation,

  /// Fija: corrector de ojeras e imperfecciones.
  concealer,
  brows,
  shadowLid,
  shadowCrease,
  shadowOuterV,
  shadowInnerCorner,
  shadowBrowBone,

  /// Párpado inferior (ahumado bajo las pestañas inferiores).
  shadowLowerLid,
  eyeLiner,
  lashes,
  contour,
  cheeks,
  highlight,
  lipLiner,
  lips,

  /// Fija: polvo traslúcido o spray fijador.
  setting;

  /// Fases que no salen de la receta: van en todo look con piel u ojos.
  bool get isFixed => this == primer || this == concealer || this == setting;

  static CoachZone shadow(ShadowRegion region) => switch (region) {
        ShadowRegion.lid => shadowLid,
        ShadowRegion.crease => shadowCrease,
        ShadowRegion.outerV => shadowOuterV,
        ShadowRegion.innerCorner => shadowInnerCorner,
        ShadowRegion.browBone => shadowBrowBone,
        ShadowRegion.lowerLid => shadowLowerLid,
      };

  ShadowRegion? get shadowRegion => switch (this) {
        shadowLid => ShadowRegion.lid,
        shadowCrease => ShadowRegion.crease,
        shadowOuterV => ShadowRegion.outerV,
        shadowInnerCorner => ShadowRegion.innerCorner,
        shadowBrowBone => ShadowRegion.browBone,
        shadowLowerLid => ShadowRegion.lowerLid,
        _ => null,
      };
}

/// Qué pasa en una zona respecto del look.
enum CoachVerdict {
  ok,

  /// Falta color (o delineado).
  tooLittle,

  /// Hay de más.
  tooMuch,

  /// El color quedó más oscuro, más claro u otro tono que el del look.
  tooDark,
  tooLight,
  otherTone,

  /// El tono es el del look pero más saturado ("muy intenso") o más lavado
  /// ("apagado"): mismo hue, otra croma.
  tooVivid,
  tooMuted,

  /// La cantidad está bien pero un lado tiene más que el otro: el lado
  /// izquierdo o el derecho de la usuaria es el más cargado.
  heavierLeft,
  heavierRight,

  /// Delineado: grosor y largo del wing.
  tooThin,
  tooThick,
  wingShort,
  wingLong,

  /// La zona no se ve lo suficiente (giro, pelo, mano).
  notVisible,

  /// El delineado no se puede juzgar con la cara lejos.
  tooFar,
}

/// Problemas de la toma que impiden opinar.
enum CoachIssue { lookAtCamera, comeCloser, moreLight }

/// Color de una capa de la receta.
final class ColorTarget {
  const ColorTarget({required this.color, required this.opacity, this.lumaFollow = 1, this.maskStrength = 1});

  final Oklab color;

  /// La de la receta (o la cobertura de la base).
  final double opacity;
  final double lumaFollow;

  /// Fuerza media de la máscara del motor donde se mide la zona (contorno e
  /// iluminador: máscaras suaves). La cantidad esperada es [expectedAmount].
  final double maskStrength;

  double get expectedAmount => opacity * maskStrength;
}

/// Máscara de pestañas de la receta (sin color: la del motor es negra).
final class LashesTarget {
  const LashesTarget({required this.opacity, this.volume});

  final double opacity;
  final double? volume;
}

/// Delineado de ojos de la receta (unidades de la receta, 0..1).
final class LinerTarget {
  const LinerTarget({required this.thickness, required this.wing});

  final double thickness;
  final double wing;
}

/// Lo que pide el look, por zona.
final class CoachTarget {
  CoachTarget._(this.colors, this.liner, this.lashes, {required this.fixedSteps});

  /// `lumaFollow` del labial si la receta no lo trae (el del motor,
  /// RecipeParams.kt) y grosor del delineado por defecto (ídem).
  static const double defaultLipsLumaFollow = 0.8;
  static const double defaultLinerThickness = 0.5;

  factory CoachTarget.from(MakeupRecipe recipe) {
    final colors = <CoachZone, ColorTarget>{};
    void add(CoachZone zone, RecipeColor color, double opacity, {double lumaFollow = 1, double maskStrength = 1}) {
      if (opacity < CoachPolicy.minTargetOpacity) return;
      final previous = colors[zone];
      // Dos capas en la misma región: manda la más cubriente.
      if (previous != null && previous.opacity >= opacity) return;
      colors[zone] = ColorTarget(
        color: Oklab.fromColor(color),
        opacity: opacity,
        lumaFollow: lumaFollow,
        maskStrength: maskStrength,
      );
    }

    final skin = recipe.skin;
    final foundation = skin?.foundation;
    if (foundation != null) add(CoachZone.foundation, foundation.color, foundation.coverage);
    // El corrector sigue siendo un paso manual (no se mide): su color y su
    // cantidad solo van al texto del paso.
    final concealer = skin?.concealer;
    if (concealer != null) add(CoachZone.concealer, concealer.color, concealer.opacity);
    final contour = skin?.contour;
    if (contour != null) {
      add(CoachZone.contour, contour.color, contour.opacity, maskStrength: CoachPolicy.contourMaskStrength);
    }
    final highlight = skin?.highlight;
    if (highlight != null) {
      add(CoachZone.highlight, highlight.color, highlight.opacity,
          lumaFollow: CoachPolicy.highlightLumaFollow, maskStrength: CoachPolicy.highlightMaskStrength);
    }
    final lips = recipe.lips;
    if (lips != null) {
      add(CoachZone.lips, lips.color, lips.opacity, lumaFollow: lips.lumaFollow ?? defaultLipsLumaFollow);
      final liner = lips.liner;
      if (liner != null) add(CoachZone.lipLiner, liner.color, liner.opacity);
    }
    final cheeks = recipe.cheeks;
    if (cheeks != null) add(CoachZone.cheeks, cheeks.color, cheeks.opacity);
    final eyes = recipe.eyes;
    final brows = eyes?.brows;
    if (brows != null) add(CoachZone.brows, brows.color, brows.opacity);
    for (final layer in eyes?.shadow ?? const <EyeShadowLayer>[]) {
      add(CoachZone.shadow(layer.region), layer.color, layer.opacity);
    }
    final liner = eyes?.liner;
    final linerTarget = liner == null || liner.opacity < CoachPolicy.minTargetOpacity
        ? null
        : LinerTarget(thickness: liner.thickness ?? defaultLinerThickness, wing: liner.wing ?? 0);
    final lashes = eyes?.lashes;
    final lashesTarget = lashes == null || lashes.opacity < CoachPolicy.minTargetOpacity
        ? null
        : LashesTarget(opacity: lashes.opacity, volume: lashes.volume);
    // Primer, corrector y sellado en todo look con piel u ojos: un look de
    // labial solo no los pide.
    final fixedSteps = linerTarget != null ||
        lashesTarget != null ||
        colors.keys.any((zone) => zone != CoachZone.lips && zone != CoachZone.lipLiner);
    return CoachTarget._(Map.unmodifiable(colors), linerTarget, lashesTarget, fixedSteps: fixedSteps);
  }

  final Map<CoachZone, ColorTarget> colors;
  final LinerTarget? liner;
  final LashesTarget? lashes;

  /// El look lleva primer, corrector y sellado.
  final bool fixedSteps;

  /// Fases del look, en orden de aplicación.
  late final List<CoachZone> zones = List.unmodifiable([
    for (final zone in CoachZone.values)
      if (colors.containsKey(zone) ||
          (zone == CoachZone.eyeLiner && liner != null) ||
          (zone == CoachZone.lashes && lashes != null) ||
          (zone.isFixed && fixedSteps))
        zone,
  ]);

  bool get isEmpty => zones.isEmpty;

  /// La cámara no verifica [zone]: la guía dice qué aplicar y espera "Hecho".
  /// La base y las cejas se miden solo con la referencia de cara lavada (sin
  /// ella no se sabe cuál era la piel ni la ceja natural).
  static bool isManual(CoachZone zone, {required bool hasBaseline}) =>
      zone.isFixed ||
      zone == CoachZone.lashes ||
      (!hasBaseline && (zone == CoachZone.foundation || zone == CoachZone.brows));
}

/// Cuánto producto pide una capa del look (pasos sin cámara).
enum CoachAmount { light, medium, strong }

/// Grosor del delineado del look (pasos sin cámara).
enum CoachLinerWidth { thin, medium, thick }

/// Un paso del look para seguir sin cámara, cuando el motor no puede abrirla:
/// sale de la receta, en el orden de aplicación de la guía. No mide nada: dice
/// qué aplicar, dónde, con qué color y cuánto.
final class CoachStep {
  const CoachStep.color(this.zone, RecipeColor this.color, CoachAmount this.amount)
      : linerWidth = null,
        wing = false;
  const CoachStep.liner(CoachLinerWidth this.linerWidth, {required this.wing})
      : zone = CoachZone.eyeLiner,
        color = null,
        amount = null;

  /// Sin color: las fijas (sin cantidad) y la máscara de pestañas (cantidad
  /// = capas).
  const CoachStep.plain(this.zone, {this.amount})
      : color = null,
        linerWidth = null,
        wing = false;

  final CoachZone zone;

  /// Color de la receta (null en el delineado de ojos: la receta no lo usa
  /// para la guía).
  final RecipeColor? color;
  final CoachAmount? amount;
  final CoachLinerWidth? linerWidth;

  /// El delineado termina en cola.
  final bool wing;

  /// Los pasos de [target], en orden de aplicación (las mismas zonas que
  /// revisa la guía en vivo).
  static List<CoachStep> fromTarget(CoachTarget target) => [
        for (final zone in target.zones) ?forZone(target, zone),
      ];

  /// El paso de [zone] en [target] (también el texto de un paso manual en
  /// vivo), o null si el look no la tiene.
  static CoachStep? forZone(CoachTarget target, CoachZone zone) {
    if (zone.isFixed) {
      // El corrector de la receta lleva su color y su cantidad.
      final color = target.colors[zone];
      if (color != null) return CoachStep.color(zone, color.color.toRecipeColor(), _amount(color.opacity));
      return target.fixedSteps ? CoachStep.plain(zone) : null;
    }
    final liner = target.liner;
    if (zone == CoachZone.eyeLiner) {
      return liner == null ? null : CoachStep.liner(_width(liner.thickness), wing: liner.wing >= ImageRecipePolicy.wingMin);
    }
    final lashes = target.lashes;
    if (zone == CoachZone.lashes) {
      return lashes == null ? null : CoachStep.plain(zone, amount: _amount(lashes.volume ?? lashes.opacity));
    }
    final color = target.colors[zone];
    return color == null ? null : CoachStep.color(zone, color.color.toRecipeColor(), _amount(color.opacity));
  }

  static CoachAmount _amount(double opacity) => opacity < CoachPolicy.stepLightBelow
      ? CoachAmount.light
      : opacity < CoachPolicy.stepStrongFrom
          ? CoachAmount.medium
          : CoachAmount.strong;

  static CoachLinerWidth _width(double thickness) => thickness < CoachPolicy.stepLightBelow
      ? CoachLinerWidth.thin
      : thickness < CoachPolicy.stepStrongFrom
          ? CoachLinerWidth.medium
          : CoachLinerWidth.thick;

  @override
  bool operator ==(Object other) =>
      other is CoachStep &&
      other.zone == zone &&
      other.color?.rgb == color?.rgb &&
      other.amount == amount &&
      other.linerWidth == linerWidth &&
      other.wing == wing;

  @override
  int get hashCode => Object.hash(zone, color?.rgb, amount, linerWidth, wing);
}

abstract final class CoachEvaluator {
  /// Veredicto de cada zona de [target] con la medida [current] (status ok).
  /// [baseline]: la referencia con la cara lavada, si se tomó.
  /// Las zonas manuales ([CoachTarget.isManual]) no se evalúan.
  static Map<CoachZone, CoachVerdict> evaluate(CoachTarget target, LookMeasurements current,
      {LookMeasurements? baseline}) => {
        for (final zone in target.zones)
          if (!CoachTarget.isManual(zone, hasBaseline: baseline != null))
            zone: evaluateZone(zone, target, current, baseline: baseline),
      };

  static CoachVerdict evaluateZone(CoachZone zone, CoachTarget target, LookMeasurements current,
      {LookMeasurements? baseline}) {
    if (zone == CoachZone.eyeLiner) {
      final liner = target.liner;
      return liner == null ? CoachVerdict.ok : _liner(liner, current);
    }
    final wanted = target.colors[zone];
    if (wanted == null) return CoachVerdict.ok;
    final observed = _measured(zone, current);
    final base = _base(zone, current, baseline);
    if (!_visible(observed) || base == null) return CoachVerdict.notVisible;
    final verdict = colorVerdict(base, observed.color, wanted);
    // Primero cuánto; con eso bien, si los dos lados quedaron parejos.
    if (verdict != CoachVerdict.ok) return verdict;
    return balance(zone, base, observed.color, wanted, current) ?? CoachVerdict.ok;
  }

  /// Compara los dos lados de [zone] ([observed] es el lado principal): el
  /// lado más cargado, o null si están parejos o no se puede juzgar (zona sin
  /// dos lados, cara girada, el otro lado no se ve o poco contraste).
  static CoachVerdict? balance(CoachZone zone, Oklab base, Oklab observed, ColorTarget wanted, LookMeasurements m) {
    final bit = _sideBit(zone);
    if (bit == null || m.yawRatio.abs() > CoachPolicy.maxYawForBalance) return null;
    final other = _otherSide(zone, m);
    if (!_visible(other)) return null;
    final dl = (wanted.color.l - base.l) * wanted.lumaFollow;
    final da = wanted.color.a - base.a;
    final db = wanted.color.b - base.b;
    final contrast2 = dl * dl + da * da + db * db;
    if (contrast2 < CoachPolicy.minContrast * CoachPolicy.minContrast) return null;
    double amount(Oklab c) =>
        (((c.l - base.l) * dl + (c.a - base.a) * da + (c.b - base.b) * db) / contrast2).clamp(0.0, CoachPolicy.maxAmount);
    final main = amount(observed);
    final second = amount(other.color);
    // Ruido de la medida en cada lado (como en colorVerdict); dos lados
    // independientes: √2 veces el de uno.
    final slack = math.sqrt2 * CoachPolicy.measurementNoise / math.sqrt(contrast2);
    if ((main - second).abs() <= wanted.expectedAmount * CoachPolicy.asymmetryTolerance + slack) return null;
    final mainSide = (m.bestSides >> bit) & 1;
    final heavier = main > second ? mainSide : 1 - mainSide;
    final heavierIsRight = (heavier == 0) == CoachPolicy.side0IsUserRight;
    return heavierIsRight ? CoachVerdict.heavierRight : CoachVerdict.heavierLeft;
  }

  /// Bit de [LookMeasurements.bestSides] de las zonas con dos lados medidos.
  static int? _sideBit(CoachZone zone) => switch (zone) {
        CoachZone.cheeks => 0,
        CoachZone.shadowLid => 1,
        CoachZone.contour => 2,
        CoachZone.highlight => 3,
        CoachZone.brows => 4,
        CoachZone.shadowLowerLid => 5,
        _ => null,
      };

  static LookRegion _otherSide(CoachZone zone, LookMeasurements m) => switch (zone) {
        CoachZone.cheeks => m.cheeksOther,
        CoachZone.shadowLid => m.lidOther,
        CoachZone.contour => m.contourOther,
        CoachZone.highlight => m.highlightOther,
        CoachZone.brows => m.browsOther,
        CoachZone.shadowLowerLid => m.lowerLidOther,
        _ => LookRegion.missing,
      };

  /// Compara un color observado sobre [base] con la capa [wanted].
  static CoachVerdict colorVerdict(Oklab base, Oklab observed, ColorTarget wanted) {
    final dl = (wanted.color.l - base.l) * wanted.lumaFollow;
    final da = wanted.color.a - base.a;
    final db = wanted.color.b - base.b;
    final contrast2 = dl * dl + da * da + db * db;
    final target = wanted.expectedAmount;
    final expected = Oklab(base.l + dl * target, base.a + da * target, base.b + db * target);
    if (contrast2 < CoachPolicy.minContrast * CoachPolicy.minContrast) {
      // El look casi no se distingue del color natural: solo el tono.
      return observed.distanceTo(expected) <= CoachPolicy.toneTolerance ? CoachVerdict.ok : _tone(observed, expected);
    }
    final ol = observed.l - base.l;
    final oa = observed.a - base.a;
    final ob = observed.b - base.b;
    final amount = ((ol * dl + oa * da + ob * db) / contrast2).clamp(0.0, CoachPolicy.maxAmount);
    final fitted = Oklab(base.l + dl * amount, base.a + da * amount, base.b + db * amount);
    if (fitted.distanceTo(observed) > CoachPolicy.toneTolerance) return _tone(observed, expected);
    // El ruido de la medida (ΔE) mueve la cantidad hasta ruido / contraste: con
    // poco contraste entre el look y el natural hace falta más evidencia para
    // decir que falta o que sobra (coach_calibration_test.dart).
    final slack = CoachPolicy.measurementNoise / math.sqrt(contrast2);
    if (amount < target * (1 - CoachPolicy.amountLow) - slack) return CoachVerdict.tooLittle;
    if (amount > target * (1 + CoachPolicy.amountHigh) + slack) return CoachVerdict.tooMuch;
    return CoachVerdict.ok;
  }

  static CoachVerdict _tone(Oklab observed, Oklab expected) {
    final dl = observed.l - expected.l;
    final dc = observed.chromaDistanceTo(expected);
    if (dl.abs() >= dc) return dl < 0 ? CoachVerdict.tooDark : CoachVerdict.tooLight;
    return _chroma(observed, expected) ?? CoachVerdict.otherTone;
  }

  /// Mismo tono (hue) que el look con otra saturación: muy intenso o apagado.
  /// null si el hue es otro o si alguno de los dos colores es casi gris (sin
  /// croma el hue no dice nada).
  static CoachVerdict? _chroma(Oklab observed, Oklab expected) {
    final co = math.sqrt(observed.a * observed.a + observed.b * observed.b);
    final ce = math.sqrt(expected.a * expected.a + expected.b * expected.b);
    if (ce < CoachPolicy.minChromaForHue || co < CoachPolicy.minChromaForHue) return null;
    var dh = (math.atan2(observed.b, observed.a) - math.atan2(expected.b, expected.a)).abs();
    if (dh > math.pi) dh = 2 * math.pi - dh;
    if (dh > CoachPolicy.hueTolerance) return null;
    if (co > ce * (1 + CoachPolicy.chromaHigh)) return CoachVerdict.tooVivid;
    if (co < ce * (1 - CoachPolicy.chromaLow)) return CoachVerdict.tooMuted;
    return null;
  }

  static CoachVerdict _liner(LinerTarget wanted, LookMeasurements current) {
    if (current.eyeDistancePx > 0 && current.eyeDistancePx < CoachPolicy.minEyeDistanceForLinerPx) {
      return CoachVerdict.tooFar;
    }
    if (!current.liner.valid && current.linerExtent <= 0) {
      return wanted.thickness > 0 ? CoachVerdict.tooLittle : CoachVerdict.ok;
    }
    // Mismo mapeo que "Desde foto" (ImageRecipeBuilder.build).
    final detected = current.linerExtent >= ImageRecipePolicy.linerThicknessMin + ImageRecipePolicy.linerMinMargin;
    if (!detected) return CoachVerdict.tooLittle;
    final thickness = ((current.linerExtent - ImageRecipePolicy.linerFeather / 2 - ImageRecipePolicy.linerThicknessMin) /
            (ImageRecipePolicy.linerThicknessMax - ImageRecipePolicy.linerThicknessMin))
        .clamp(0.0, 1.0);
    if (thickness < wanted.thickness - CoachPolicy.linerThicknessTolerance) return CoachVerdict.tooThin;
    if (thickness > wanted.thickness + CoachPolicy.linerThicknessTolerance) return CoachVerdict.tooThick;
    final wing = current.wingExtent >= ImageRecipePolicy.wingMin ? current.wingExtent.clamp(0.0, 1.0) : 0.0;
    if (wanted.wing >= ImageRecipePolicy.wingMin) {
      if (wing < wanted.wing - CoachPolicy.wingTolerance) return CoachVerdict.wingShort;
      if (wing > wanted.wing + CoachPolicy.wingTolerance) return CoachVerdict.wingLong;
    } else if (wing > ImageRecipePolicy.wingMin + CoachPolicy.wingTolerance) {
      return CoachVerdict.wingLong;  // el look no lleva cola
    }
    return CoachVerdict.ok;
  }

  static LookRegion _measured(CoachZone zone, LookMeasurements m) => switch (zone) {
        CoachZone.lips => m.lips,
        CoachZone.lipLiner => m.lipLiner,
        CoachZone.cheeks => m.cheeks,
        CoachZone.eyeLiner => m.liner,
        CoachZone.foundation => m.skin,
        CoachZone.brows => m.brows,
        CoachZone.contour => m.contour,
        CoachZone.highlight => m.highlight,
        _ => m.eye(zone.shadowRegion ?? ShadowRegion.lid),
      };

  static bool _visible(LookRegion region) => region.valid && region.coverage >= CoachPolicy.minCoverage;

  /// Color natural de la zona: la referencia con la cara lavada si hay; si
  /// no, la piel con la misma luz (el labio, estimado desde la piel).
  static Oklab? _base(CoachZone zone, LookMeasurements current, LookMeasurements? baseline) {
    Oklab? valid(LookRegion? region) => region != null && region.valid ? region.color : null;
    final skin = valid(current.skin);
    switch (zone) {
      case CoachZone.lips:
        final natural = valid(baseline?.lips);
        if (natural != null) return natural;
        return skin == null
            ? null
            : Oklab(skin.l + CoachPolicy.naturalLipDeltaL, skin.a + CoachPolicy.naturalLipDeltaA, skin.b);
      case CoachZone.lipLiner:
        // El delineado va sobre el labial: su base es el centro del labio.
        return valid(current.lipInterior) ?? _base(CoachZone.lips, current, baseline);
      case CoachZone.cheeks:
        return valid(baseline?.cheeks) ?? valid(current.cheekSkin) ?? skin;
      case CoachZone.eyeLiner:
        return skin;
      case CoachZone.foundation:
        // La piel de antes de la base: solo con la referencia.
        return valid(baseline?.skin);
      case CoachZone.brows:
        // La ceja natural: solo con la referencia.
        return valid(baseline?.brows);
      case CoachZone.contour || CoachZone.highlight:
        // Van sobre la base: la piel actual junto al rubor tiene la misma luz.
        return valid(current.cheekSkin) ?? skin;
      default:
        final region = zone.shadowRegion ?? ShadowRegion.lid;
        return valid(baseline?.eye(region)) ?? valid(current.eyeSkin) ?? skin;
    }
  }
}

/// Lo que la guía tiene para decir ahora.
final class CoachPrompt {
  const CoachPrompt.zone(CoachZone this.zone, CoachVerdict this.verdict)
      : issue = null,
        done = false,
        manual = false;
  const CoachPrompt.issue(CoachIssue this.issue)
      : zone = null,
        verdict = null,
        done = false,
        manual = false;
  const CoachPrompt.done()
      : zone = null,
        verdict = null,
        issue = null,
        done = true,
        manual = false;

  /// Paso manual: qué aplicar en [zone]; avanza con "Hecho".
  const CoachPrompt.manual(CoachZone this.zone)
      : verdict = null,
        issue = null,
        done = false,
        manual = true;

  final CoachZone? zone;
  final CoachVerdict? verdict;
  final CoachIssue? issue;
  final bool done;
  final bool manual;

  @override
  bool operator ==(Object other) =>
      other is CoachPrompt &&
      other.zone == zone &&
      other.verdict == verdict &&
      other.issue == issue &&
      other.done == done &&
      other.manual == manual;

  @override
  int get hashCode => Object.hash(zone, verdict, issue, done, manual);
}

/// Estado de una guía: veredictos estables por zona (histéresis), las fases
/// confirmadas a mano, la zona en foco y cuándo decir algo. El reloj se
/// inyecta (tests).
///
/// La guía avanza fase por fase en orden de aplicación: una zona medida pasa
/// sola cuando queda bien; una manual, con "Hecho" ([confirm]). [confirm]
/// también pasa una zona medida que no se logra verificar ("Pasar").
final class CoachSession {
  CoachSession(this.target);

  final CoachTarget target;

  /// Referencia con la cara lavada (promedio de las muestras), o null.
  LookMeasurements? baseline;

  final Map<CoachZone, CoachVerdict> _stable = {};
  final Set<CoachZone> _confirmed = {};

  /// Para el resumen: el primer problema estable de cada zona medida y las
  /// zonas que se pasaron sin quedar bien.
  final Map<CoachZone, CoachVerdict> _firstIssue = {};
  final Set<CoachZone> _skipped = {};
  final Map<CoachZone, ({CoachVerdict verdict, int count})> _pending = {};
  CoachIssue? _issue;
  CoachPrompt? _lastSpoken;
  Duration? _lastSpokenAt;
  bool _doneSpoken = false;

  /// Veredicto estable por zona (las que todavía no se midieron no están).
  Map<CoachZone, CoachVerdict> get verdicts => Map.unmodifiable(_stable);

  /// Problema de la última toma (mirá de frente, acercate, falta luz).
  CoachIssue? get issue => _issue;

  /// Zonas confirmadas a mano ("Hecho" o "Pasar").
  Set<CoachZone> get confirmed => Set.unmodifiable(_confirmed);

  /// [zone] se aplica sin verificar con la cámara (depende de la referencia).
  bool isManual(CoachZone zone) => CoachTarget.isManual(zone, hasBaseline: baseline != null);

  /// [zone] ya está: confirmada a mano o, si se mide, bien.
  bool isSettled(CoachZone zone) =>
      _confirmed.contains(zone) || (!isManual(zone) && _stable[zone] == CoachVerdict.ok);

  /// La primera fase, en orden de aplicación, pendiente: una medida que no
  /// está bien o una manual sin confirmar.
  ///
  /// Una medida que todavía no se midió o no se ve no frena a las medidas
  /// siguientes (se miden todas a la vez), pero sí a las manuales: el sellado
  /// no se pide antes de saber cómo quedaron los labios. Entonces no hay foco
  /// y [current] pide la toma.
  CoachZone? get focus {
    var unknown = false;
    for (final zone in target.zones) {
      if (isSettled(zone)) continue;
      if (isManual(zone)) return unknown ? null : zone;
      final verdict = _stable[zone];
      if (verdict == null || verdict == CoachVerdict.notVisible) {
        unknown = true;
        continue;
      }
      return zone;
    }
    return null;
  }

  bool get done => target.zones.isNotEmpty && target.zones.every(isSettled);

  /// Lo que hay que mostrar ahora (null hasta la primera medida útil, salvo
  /// que la fase en foco sea manual).
  CoachPrompt? get current {
    final zone = focus;
    // Un paso manual no depende de la toma: con la mano o la esponja delante
    // de la cara sigue en pantalla.
    if (zone != null && isManual(zone)) return CoachPrompt.manual(zone);
    final issue = _issue;
    if (issue != null) return CoachPrompt.issue(issue);
    if (done) return const CoachPrompt.done();
    if (zone != null) return CoachPrompt.zone(zone, _stable[zone] ?? CoachVerdict.ok);
    // Lo que queda pendiente no se ve: se nombra la primera zona (así se
    // puede pasar si no hay forma de que se vea, por ejemplo con anteojos).
    for (final zone in target.zones) {
      if (!isSettled(zone) && _stable[zone] == CoachVerdict.notVisible) {
        return CoachPrompt.zone(zone, CoachVerdict.notVisible);
      }
    }
    return null;
  }

  /// Agrega una medida tomada en [now]. Devuelve la indicación para decir en
  /// voz alta, o null si no cambió (o se dijo hace menos de repeatAfter).
  ///
  /// Una muestra inválida (sin cara, lejos, sin luz) no toca los veredictos y
  /// no se dice: el aviso queda en pantalla ([current]). Así una mano o el
  /// pincel delante de la cara no cortan la indicación que se está diciendo,
  /// y al volver la cara la misma indicación no se repite antes de tiempo.
  CoachPrompt? add(LookMeasurements m, Duration now) {
    final issue = issueOf(m.status);
    _issue = issue;
    if (issue != null) return null;
    final raw = CoachEvaluator.evaluate(target, m, baseline: baseline);
    raw.forEach(_confirm);
    return _toSpeak(now);
  }

  /// Da por hecha [zone] en [now] ("Hecho" en un paso manual, "Pasar" en una
  /// zona medida). Devuelve la indicación siguiente para decir, o null.
  CoachPrompt? confirm(CoachZone zone, Duration now) {
    if (!target.zones.contains(zone)) return null;
    if (!isManual(zone) && _stable[zone] != CoachVerdict.ok) _skipped.add(zone);
    _confirmed.add(zone);
    return _toSpeak(now);
  }

  /// La indicación para decir al empezar (el primer paso, si es manual), o
  /// null.
  CoachPrompt? start(Duration now) => _toSpeak(now);

  /// La indicación a decir al volver a activar la voz: la que está en
  /// pantalla, salvo que venga de una muestra inválida o sea "Listo" (que se
  /// dice una sola vez). Cuenta como dicha en [now].
  CoachPrompt? resume(Duration now) {
    final prompt = current;
    if (_issue != null || prompt == null || prompt.done) return null;
    _lastSpoken = prompt;
    _lastSpokenAt = now;
    return prompt;
  }

  /// Promedio de las muestras con la cara lavada (las que salieron bien).
  /// Devuelve false si ninguna sirvió.
  bool setBaseline(List<LookMeasurements> samples) {
    final ok = [for (final m in samples) if (m.status == PhotoLookStatus.ok) m];
    if (ok.isEmpty) return false;
    baseline = averageMeasurements(ok);
    return true;
  }

  void _confirm(CoachZone zone, CoachVerdict verdict) {
    final stable = _stable[zone];
    if (stable == null) {
      _setStable(zone, verdict);  // la primera lectura vale
      return;
    }
    if (verdict == stable) {
      _pending.remove(zone);
      return;
    }
    final pending = _pending[zone];
    final count = pending != null && pending.verdict == verdict ? pending.count + 1 : 1;
    if (count >= CoachPolicy.confirmations) {
      _setStable(zone, verdict);
      _pending.remove(zone);
    } else {
      _pending[zone] = (verdict: verdict, count: count);
    }
  }

  void _setStable(CoachZone zone, CoachVerdict verdict) {
    _stable[zone] = verdict;
    final problem = verdict != CoachVerdict.ok && verdict != CoachVerdict.notVisible && verdict != CoachVerdict.tooFar;
    if (problem) _firstIssue.putIfAbsent(zone, () => verdict);
  }

  /// Cómo le fue a cada zona del look, en orden de aplicación (para mostrar
  /// al terminar).
  CoachSummary get summary => CoachSummary([
        for (final zone in target.zones)
          if (isManual(zone))
            CoachZoneSummary(zone, CoachOutcome.manual)
          else if (_skipped.contains(zone))
            CoachZoneSummary(zone, CoachOutcome.skipped, issue: _firstIssue[zone])
          else if (_stable[zone] != CoachVerdict.ok)
            CoachZoneSummary(zone, CoachOutcome.pending, issue: _firstIssue[zone])
          else if (_firstIssue[zone] case final issue?)
            CoachZoneSummary(zone, CoachOutcome.corrected, issue: issue)
          else
            CoachZoneSummary(zone, CoachOutcome.rightAway),
      ]);

  CoachPrompt? _toSpeak(Duration now) {
    final prompt = current;
    if (prompt == null) return null;
    // "Listo" una sola vez por sesión, aunque una zona se mueva y vuelva.
    if (prompt.done) {
      if (_doneSpoken) return null;
      _doneSpoken = true;
    }
    final last = _lastSpoken;
    final lastAt = _lastSpokenAt;
    // Un paso manual se dice una vez: la usuaria lo está haciendo.
    final repeat = !prompt.done && !prompt.manual && lastAt != null && now - lastAt >= CoachPolicy.repeatAfter;
    if (prompt == last && !repeat) return null;
    _lastSpoken = prompt;
    _lastSpokenAt = now;
    return prompt;
  }

  static CoachIssue? issueOf(PhotoLookStatus status) => switch (status) {
        PhotoLookStatus.ok => null,
        PhotoLookStatus.faceTooSmall => CoachIssue.comeCloser,
        PhotoLookStatus.badImage => CoachIssue.moreLight,
        PhotoLookStatus.noFace || PhotoLookStatus.lowPresence || PhotoLookStatus.profile => CoachIssue.lookAtCamera,
      };
}

/// Promedio región por región (las válidas en alguna muestra).
LookMeasurements averageMeasurements(List<LookMeasurements> samples) {
  LookRegion avg(LookRegion Function(LookMeasurements m) pick) {
    final valid = [for (final m in samples) if (pick(m).valid) pick(m)];
    if (valid.isEmpty) return LookRegion.missing;
    final n = valid.length;
    return LookRegion(
      valid: true,
      color: Oklab(
        valid.fold(0.0, (s, r) => s + r.color.l) / n,
        valid.fold(0.0, (s, r) => s + r.color.a) / n,
        valid.fold(0.0, (s, r) => s + r.color.b) / n,
      ),
      gloss: valid.fold(0.0, (s, r) => s + r.gloss) / n,
      coverage: valid.fold(1.0, (s, r) => math.min(s, r.coverage)),
    );
  }

  final first = samples.first;
  return LookMeasurements(
    status: PhotoLookStatus.ok,
    yawRatio: first.yawRatio,
    eyeDistancePx: first.eyeDistancePx,
    skin: avg((m) => m.skin),
    lips: avg((m) => m.lips),
    lipLiner: avg((m) => m.lipLiner),
    lipInterior: avg((m) => m.lipInterior),
    cheeks: avg((m) => m.cheeks),
    cheekPlacement: first.cheekPlacement,
    eyeRegions: [
      for (final region in ShadowRegion.values) avg((m) => m.eye(region)),
    ],
    liner: avg((m) => m.liner),
    linerExtent: samples.fold(0.0, (s, m) => s + m.linerExtent) / samples.length,
    wingExtent: samples.fold(0.0, (s, m) => s + m.wingExtent) / samples.length,
    cheekSkin: avg((m) => m.cheekSkin),
    eyeSkin: avg((m) => m.eyeSkin),
    contour: avg((m) => m.contour),
    highlight: avg((m) => m.highlight),
    brows: avg((m) => m.brows),
  );
}

/// Toma una medida de la cara en vivo (implementación: el motor nativo).
/// Sin cara devuelve status noFace (no tira).
abstract interface class ICoachSampler {
  Future<LookMeasurements> sample();
}

/// Voz de la guía (implementación: TextToSpeech de Android en el plugin).
abstract interface class ICoachVoice {
  /// Dice [text] cortando lo anterior. [locale]: es, en, pt o fr. Devuelve
  /// false si el idioma no está disponible (queda solo el texto).
  Future<bool> speak(String text, {required String locale});
  Future<void> stop();

  /// Libera el motor de voz (al salir de la guía).
  Future<void> release();
}

/// Cómo terminó una zona en la guía.
enum CoachOutcome {
  /// Quedó bien desde la primera medida.
  rightAway,

  /// Tuvo un problema y se corrigió.
  corrected,

  /// Se pasó sin verificar ("Pasar").
  skipped,

  /// Paso manual, confirmado con "Hecho" (o todavía no).
  manual,

  /// Todavía no quedó bien (la guía no terminó).
  pending,
}

/// Una zona del resumen: cómo terminó y, si tuvo uno, el primer problema.
final class CoachZoneSummary {
  const CoachZoneSummary(this.zone, this.outcome, {this.issue});

  final CoachZone zone;
  final CoachOutcome outcome;
  final CoachVerdict? issue;
}

/// Resumen de la guía al terminar.
final class CoachSummary {
  const CoachSummary(this.zones);

  final List<CoachZoneSummary> zones;

  int count(CoachOutcome outcome) => zones.where((z) => z.outcome == outcome).length;
}
