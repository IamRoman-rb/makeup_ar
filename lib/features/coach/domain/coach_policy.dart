/// Umbrales de la guía de maquillaje (docs/ar_engine/COACH.md). Valores
/// iniciales a calibrar en el E20 con maquillaje real: cada uno dice qué
/// diferencia con el look cuenta como "falta", "sobra" u "otro tono".
abstract final class CoachPolicy {
  /// Fracción de la máscara de la región que se tiene que ver para opinar.
  static const double minCoverage = 0.4;

  /// ΔE OK entre lo observado y lo que el motor pintaría con la receta a
  /// partir del cual el color no es el del look (otro tono, más oscuro o más
  /// claro). La cámara en vivo tiene ruido de ~0,02.
  static const double toneTolerance = 0.05;

  /// Cantidad aplicada / la de la receta: debajo de 1 − esto falta, arriba de
  /// 1 + [amountHigh] sobra.
  static const double amountLow = 0.3;
  static const double amountHigh = 0.35;

  /// Ruido de una región medida en vivo (ΔE OK): la cámara del E20, la
  /// mediana robusta de cada región y el movimiento entre muestras. A
  /// calibrar en el E20 (línea COACH).
  static const double measurementNoise = 0.015;

  /// Hasta dónde se busca la cantidad (× la del color de la receta).
  static const double maxAmount = 1.5;

  /// Muy intenso / apagado: el hue observado está a menos de esto (radianes,
  /// ~20°) del esperado, y la croma lo supera en más de [chromaHigh] o queda
  /// por debajo en más de [chromaLow] (fracciones de la croma esperada). Con
  /// menos croma que [minChromaForHue] el color es casi gris y el hue no se
  /// mide. Valores iniciales a calibrar en el E20.
  static const double hueTolerance = 0.35;
  static const double chromaHigh = 0.25;
  static const double chromaLow = 0.25;
  static const double minChromaForHue = 0.03;

  /// Asimetría: con la cantidad de la zona ya bien, si un lado tiene más que
  /// el otro en más de esto (fracción de la cantidad del look, más el ruido de
  /// los dos lados) se avisa de qué lado sobra. Solo de frente (|yawRatio|
  /// hasta [maxYawForBalance]; de 3/4 la luz y la perspectiva oscurecen un
  /// lado). Valores iniciales a calibrar en el E20.
  static const double asymmetryTolerance = 0.35;
  static const double maxYawForBalance = 0.08;

  /// El lado 0 de la malla (u < 0,5) es el lado derecho de la usuaria: el
  /// landmark 33 (ojo derecho de la persona en FaceMesh) tiene u 0,28. Vale si
  /// el tracker recibe la imagen sin espejar; si en el E20 sale al revés,
  /// cambiar esto (protocolo en COACH.md).
  static const bool side0IsUserRight = true;

  /// Debajo de este ΔE entre el color del look y el natural no se puede decir
  /// cuánto hay: solo si el color coincide.
  static const double minContrast = 0.03;

  /// Labio natural estimado desde la piel cuando no hay referencia: más
  /// oscuro y más rojo (aproximado; con la referencia es exacto).
  static const double naturalLipDeltaL = -0.06;
  static const double naturalLipDeltaA = 0.04;

  /// Delineado (unidades de la receta, 0..1): tolerancia de grosor y de wing.
  static const double linerThicknessTolerance = 0.2;
  static const double wingTolerance = 0.2;

  /// El delineado mide ~1 mm: con la cara lejos no se distingue (en la cámara
  /// frontal a 720p, con los ojos a menos de esto en px no se juzga).
  static const double minEyeDistanceForLinerPx = 170;

  /// Una opacidad de receta menor que esto no se revisa (casi no se ve).
  static const double minTargetOpacity = 0.05;

  /// Lecturas iguales seguidas para cambiar el veredicto de una zona.
  static const int confirmations = 2;

  /// La misma indicación no se repite antes de esto.
  static const Duration repeatAfter = Duration(seconds: 6);

  /// Cada cuánto se toma una muestra.
  static const Duration samplePeriod = Duration(milliseconds: 1500);

  /// Muestras de la referencia con la cara lavada.
  static const int referenceSamples = 2;

  /// Fuerza media de las máscaras del contorno y del iluminador donde se
  /// miden (mediana de G y B ≥ kRegionMaskThreshold en face_maps.h): un
  /// contorno bien puesto pinta ~0,64 de su opacidad en esos texels. La
  /// cantidad esperada es opacidad × esto.
  static const double contourMaskStrength = 0.64;
  static const double highlightMaskStrength = 0.78;

  /// `lumaFollow` del iluminador en el motor (kHighlightLumaFollow).
  static const double highlightLumaFollow = 0.4;

  /// Pasos sin cámara: una opacidad de receta (o un grosor de delineado,
  /// 0..1) debajo de esto se pide "suave" / "fino"; desde [stepStrongFrom],
  /// "cubriente" / "grueso"; en el medio, "cantidad media" / "medio".
  static const double stepLightBelow = 0.35;
  static const double stepStrongFrom = 0.65;
}
