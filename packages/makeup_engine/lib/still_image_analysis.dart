/// Resultados del análisis de fotos del Studio (F4; docs/ar_engine/F4_PLAN.md):
/// medidas de un look sobre una foto de referencia y paleta de una foto de
/// producto. Solo números: la foto se procesa en el teléfono y no se guarda.
library;

/// Motivo del resultado ([StillFaceStatus] en studio/still_face_locator.h).
enum FaceImageStatus {
  ok,

  /// El detector no encontró una cara.
  noFace,

  /// La cara es muy chica en la foto.
  faceTooSmall,

  /// El modelo de landmarks no confirmó la cara.
  lowPresence,

  /// La cara está muy girada: hace falta una foto de frente.
  profile,

  /// La foto está vacía o no se pudo medir la piel.
  badImage,
}

/// Una región medida: color robusto OKLab, `gloss_score` [0, 1], cantidad de
/// muestras y cobertura (fracción de la máscara que se vio en la foto).
final class FaceImageRegion {
  const FaceImageRegion({
    required this.valid,
    required this.l,
    required this.a,
    required this.b,
    this.gloss = 0,
    this.samples = 0,
    this.coverage = 0,
  });

  static const FaceImageRegion missing = FaceImageRegion(valid: false, l: 0, a: 0, b: 0);

  final bool valid;
  final double l;
  final double a;
  final double b;
  final double gloss;
  final int samples;
  final double coverage;

  /// Bloque de [FaceImageAnalysis.regionFloats] valores desde [offset].
  static FaceImageRegion _at(List<double> values, int offset) => FaceImageRegion(
    valid: values[offset] >= 0.5,
    l: values[offset + 1],
    a: values[offset + 2],
    b: values[offset + 3],
    gloss: values[offset + 4],
    samples: values[offset + 5].round(),
    coverage: values[offset + 6],
  );
}

/// Medidas de un look sobre una foto (studio/look_analysis.h, mismo orden).
final class FaceImageAnalysis {
  const FaceImageAnalysis({
    required this.status,
    this.eyeDistancePx = 0,
    this.yawRatio = 0,
    this.skin = FaceImageRegion.missing,
    this.lips = FaceImageRegion.missing,
    this.lipLiner = FaceImageRegion.missing,
    this.lipInterior = FaceImageRegion.missing,
    this.cheeks = FaceImageRegion.missing,
    this.cheekPlacement = 0,
    this.eyeRegions = const [],
    this.liner = FaceImageRegion.missing,
    this.linerExtent = 0,
    this.wingExtent = 0,
    this.lipsSplit = false,
    this.sideMask = 0,
    this.cheekSkin = FaceImageRegion.missing,
    this.eyeSkin = FaceImageRegion.missing,
    this.contour = FaceImageRegion.missing,
    this.highlight = FaceImageRegion.missing,
    this.brows = FaceImageRegion.missing,
    this.cheeksOther = FaceImageRegion.missing,
    this.lidOther = FaceImageRegion.missing,
    this.contourOther = FaceImageRegion.missing,
    this.highlightOther = FaceImageRegion.missing,
    this.browsOther = FaceImageRegion.missing,
    this.bestSides = 0,
    this.lowerLid = FaceImageRegion.missing,
    this.lowerLidOther = FaceImageRegion.missing,
    this.lipCenter = FaceImageRegion.missing,
    this.lipEdge = FaceImageRegion.missing,
  });

  // Índices de kLook* (look_analysis.h).
  static const int regionFloats = 7;
  static const int eyeRegionCount = 5;
  static const int _skin = 3;
  static const int _lips = _skin + regionFloats;
  static const int _lipLiner = _lips + regionFloats;
  static const int _lipInterior = _lipLiner + regionFloats;
  static const int _cheeks = _lipInterior + regionFloats;
  static const int _cheekPlacement = _cheeks + regionFloats;
  static const int _eyeRegions = _cheekPlacement + 1;
  static const int _liner = _eyeRegions + eyeRegionCount * regionFloats;
  static const int _linerExtent = _liner + regionFloats;
  static const int _wingExtent = _linerExtent + 1;
  static const int _lipsSplit = _wingExtent + 1;
  static const int _sideMask = _lipsSplit + 1;
  static const int _cheekSkin = _sideMask + 1;
  static const int _eyeSkin = _cheekSkin + regionFloats;
  static const int _contour = _eyeSkin + regionFloats;
  static const int _highlight = _contour + regionFloats;
  static const int _brows = _highlight + regionFloats;

  static const int _cheeksOther = _brows + regionFloats;
  static const int _lidOther = _cheeksOther + regionFloats;
  static const int _contourOther = _lidOther + regionFloats;
  static const int _highlightOther = _contourOther + regionFloats;
  static const int _browsOther = _highlightOther + regionFloats;
  static const int _bestSides = _browsOther + regionFloats;
  static const int _lowerLid = _bestSides + 1;
  static const int _lowerLidOther = _lowerLid + regionFloats;
  static const int _lipCenter = _lowerLidOther + regionFloats;
  static const int _lipEdge = _lipCenter + regionFloats;

  /// Cantidad de valores que manda el nativo (kLookValueCount).
  static const int valueCount = _lipEdge + regionFloats;

  /// null si la lista no tiene el largo esperado o trae valores no finitos.
  static FaceImageAnalysis? fromValues(List<double> values) {
    if (values.length != valueCount || values.any((v) => !v.isFinite)) return null;
    final statusIndex = values[0].round();
    final status = statusIndex >= 0 && statusIndex < FaceImageStatus.values.length
        ? FaceImageStatus.values[statusIndex]
        : FaceImageStatus.badImage;
    return FaceImageAnalysis(
      status: status,
      eyeDistancePx: values[1],
      yawRatio: values[2],
      skin: FaceImageRegion._at(values, _skin),
      lips: FaceImageRegion._at(values, _lips),
      lipLiner: FaceImageRegion._at(values, _lipLiner),
      lipInterior: FaceImageRegion._at(values, _lipInterior),
      cheeks: FaceImageRegion._at(values, _cheeks),
      cheekPlacement: values[_cheekPlacement].round().clamp(0, 2),
      eyeRegions: [
        for (var i = 0; i < eyeRegionCount; i++) FaceImageRegion._at(values, _eyeRegions + i * regionFloats),
      ],
      liner: FaceImageRegion._at(values, _liner),
      linerExtent: values[_linerExtent],
      wingExtent: values[_wingExtent],
      lipsSplit: values[_lipsSplit] >= 0.5,
      sideMask: values[_sideMask].round(),
      cheekSkin: FaceImageRegion._at(values, _cheekSkin),
      eyeSkin: FaceImageRegion._at(values, _eyeSkin),
      contour: FaceImageRegion._at(values, _contour),
      highlight: FaceImageRegion._at(values, _highlight),
      brows: FaceImageRegion._at(values, _brows),
      cheeksOther: FaceImageRegion._at(values, _cheeksOther),
      lidOther: FaceImageRegion._at(values, _lidOther),
      contourOther: FaceImageRegion._at(values, _contourOther),
      highlightOther: FaceImageRegion._at(values, _highlightOther),
      browsOther: FaceImageRegion._at(values, _browsOther),
      bestSides: values[_bestSides].round(),
      lowerLid: FaceImageRegion._at(values, _lowerLid),
      lowerLidOther: FaceImageRegion._at(values, _lowerLidOther),
      lipCenter: FaceImageRegion._at(values, _lipCenter),
      lipEdge: FaceImageRegion._at(values, _lipEdge),
    );
  }

  final FaceImageStatus status;
  final double eyeDistancePx;
  final double yawRatio;

  /// Piel base (frente, puente de la nariz, mentón): la referencia sin maquillaje.
  final FaceImageRegion skin;
  final FaceImageRegion lips;

  /// Mitad interna del anillo del delineado de labios.
  final FaceImageRegion lipLiner;

  /// Centro del labio (para comparar con el anillo).
  final FaceImageRegion lipInterior;

  /// Rubor en el placement que más se aparta de la piel.
  final FaceImageRegion cheeks;

  /// 0 apple, 1 high, 2 low (orden de `placement` del esquema).
  final int cheekPlacement;

  /// Párpado, pliegue, V externa, lagrimal y hueso de la ceja (orden de `region`).
  final List<FaceImageRegion> eyeRegions;

  /// Color de los texels oscuros del delineado y del wing.
  final FaceImageRegion liner;

  /// Grosor medido del delineado: distancia normalizada a la línea de pestañas [0, 1].
  final double linerExtent;

  /// Largo medido del wing [0, 1] (avance a lo largo de su eje).
  final double wingExtent;

  /// El labio tenía dos colores y se usó uno (el más maquillado).
  final bool lipsSplit;

  /// Lado de la cara usado (0 = mitad u < 0,5 de la malla): bit 0 rubor,
  /// bit 1 párpado, bit 2 delineado. Diagnóstico.
  final int sideMask;

  /// Piel con la misma luz que el rubor (anillo alrededor) y que los ojos
  /// (ojera). Inválidas si no hubo muestras: se usa [skin].
  final FaceImageRegion cheekSkin;
  final FaceImageRegion eyeSkin;

  /// Contorno e iluminador (máscaras del mapa de cara) y cejas (polígono de
  /// sus landmarks), cada uno del lado con más maquillaje. Los usa la guía.
  final FaceImageRegion contour;
  final FaceImageRegion highlight;
  final FaceImageRegion brows;

  /// El otro lado de rubor (mismo placement), párpado, contorno, iluminador y
  /// cejas: la guía compara los dos para avisar si quedó desparejo.
  final FaceImageRegion cheeksOther;
  final FaceImageRegion lidOther;
  final FaceImageRegion contourOther;
  final FaceImageRegion highlightOther;
  final FaceImageRegion browsOther;

  /// Lado de la región elegida (0 = mitad u < 0,5 de la malla; el "otro" es
  /// el contrario): bit 0 rubor, 1 párpado, 2 contorno, 3 iluminador, 4 cejas,
  /// 5 párpado inferior.
  final int bestSides;

  /// Sombra del párpado inferior (banda bajo las pestañas inferiores), del
  /// lado con más maquillaje, y la del otro lado.
  final FaceImageRegion lowerLid;
  final FaceImageRegion lowerLidOther;

  /// Labio degradé: centro de la boca y borde externo (canal A del mapa de
  /// labios: profundidad hacia la boca).
  final FaceImageRegion lipCenter;
  final FaceImageRegion lipEdge;
}

/// Un color de la paleta de un producto: sRGB [0, 1] y fracción del área.
final class PaletteSwatch {
  const PaletteSwatch({required this.r, required this.g, required this.b, required this.fraction});

  final double r;
  final double g;
  final double b;
  final double fraction;

  /// Grupos de 4 valores (r, g, b, fracción); ignora un resto incompleto.
  static List<PaletteSwatch> fromValues(List<double> values) => [
    for (var i = 0; i + 3 < values.length; i += 4)
      if (values.sublist(i, i + 4).every((v) => v.isFinite))
        PaletteSwatch(
          r: values[i].clamp(0.0, 1.0),
          g: values[i + 1].clamp(0.0, 1.0),
          b: values[i + 2].clamp(0.0, 1.0),
          fraction: values[i + 3].clamp(0.0, 1.0),
        ),
  ];
}
