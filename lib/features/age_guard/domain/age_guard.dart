/// Control de edad (docs/ar_engine/AGE_GUARD.md): decide con lecturas del
/// estimador de edad del motor si la persona frente a la cámara puede ser
/// menor. Solo números: la imagen no sale del motor y nada se guarda.
library;

/// Estado de una lectura.
enum AgeReadingStatus {
  /// Hay [AgeReading.minorProbability] y [AgeReading.threshold].
  ok,

  /// No hubo una cara útil.
  noFace,

  /// La app no trae el modelo: el control por cámara está apagado y rige
  /// solo la fecha de nacimiento.
  noModel,

  /// Sin estimador en esta plataforma o sin sesión de cámara.
  unavailable,

  /// Lectura demasiado seguida o falla puntual: se ignora.
  skipped,
}

/// Una lectura del estimador.
final class AgeReading {
  const AgeReading(this.status, {this.minorProbability, this.threshold});

  const AgeReading.ok(double probability, double threshold)
      : this(AgeReadingStatus.ok, minorProbability: probability, threshold: threshold);

  final AgeReadingStatus status;

  /// P(menor de 20) en [0, 1].
  final double? minorProbability;

  /// Umbral del modelo (age_estimator.json): por encima, "puede ser menor".
  final double? threshold;

  /// null si la lectura no sirve para decidir.
  bool? get aboveThreshold {
    final p = minorProbability;
    final t = threshold;
    if (status != AgeReadingStatus.ok || p == null || t == null) return null;
    return p >= t;
  }
}

/// Fuente de lecturas (el motor nativo en la app; uno falso en los tests).
abstract interface class IAgeEstimator {
  /// La app trae el modelo y la plataforma tiene estimador (no abre la cámara).
  Future<bool> isAvailable();

  /// Una lectura de la cara de la sesión de cámara abierta. No lanza.
  Future<AgeReading> estimate();
}

/// Parámetros del control (AGE_GUARD.md §3).
final class AgeGuardPolicy {
  const AgeGuardPolicy({
    this.verificationReadings = 5,
    this.verificationTimeout = const Duration(seconds: 25),
    this.verificationInterval = const Duration(seconds: 3),
    this.liveInterval = const Duration(seconds: 4),
    this.liveWindow = 5,
    this.liveBlockCount = 3,
  })  : assert(verificationReadings > 0),
        assert(liveWindow > 0 && liveBlockCount > 0 && liveBlockCount <= liveWindow);

  /// Registro: lecturas válidas necesarias para decidir (por la mediana).
  final int verificationReadings;

  /// Registro: tiempo máximo para juntarlas.
  final Duration verificationTimeout;

  /// Registro: cada cuánto se pide una lectura (el motor no lee más seguido
  /// que kAgeMinIntervalMs = 3 s).
  final Duration verificationInterval;

  /// En vivo: cada cuánto se pide una lectura.
  final Duration liveInterval;

  /// En vivo: últimas lecturas válidas que se miran.
  final int liveWindow;

  /// En vivo: cuántas de [liveWindow] por encima del umbral bloquean.
  final int liveBlockCount;
}

/// Resultado del escaneo del registro.
enum AgeVerificationOutcome {
  /// Todavía faltan lecturas.
  pending,

  /// La mediana quedó por debajo del umbral.
  adult,

  /// La mediana quedó por encima: no se crea la cuenta.
  possibleMinor,

  /// La app no trae el modelo o la plataforma no tiene estimador: el paso se
  /// saltea y rige la fecha de nacimiento.
  unavailable,

  /// Se acabó el tiempo sin suficientes caras (se puede reintentar).
  timedOut,
}

/// Escaneo del registro: junta [AgeGuardPolicy.verificationReadings]
/// lecturas válidas y decide por la mediana de las probabilidades (una
/// lectura rara no decide). Sin estado global: una instancia por escaneo.
final class AgeVerification {
  AgeVerification({this.policy = const AgeGuardPolicy()});

  final AgeGuardPolicy policy;
  final List<double> _probabilities = [];
  double? _threshold;
  AgeVerificationOutcome _outcome = AgeVerificationOutcome.pending;

  AgeVerificationOutcome get outcome => _outcome;

  /// Lecturas válidas juntadas (para la barra de progreso).
  int get validReadings => _probabilities.length;

  /// Suma una lectura con [elapsed] desde el comienzo del escaneo.
  AgeVerificationOutcome add(AgeReading reading, Duration elapsed) {
    if (_outcome != AgeVerificationOutcome.pending) return _outcome;
    switch (reading.status) {
      case AgeReadingStatus.noModel:
      case AgeReadingStatus.unavailable:
        return _outcome = AgeVerificationOutcome.unavailable;
      case AgeReadingStatus.ok:
        final p = reading.minorProbability;
        final t = reading.threshold;
        if (p != null && t != null) {
          _probabilities.add(p);
          _threshold = t;
        }
      case AgeReadingStatus.noFace:
      case AgeReadingStatus.skipped:
        break;
    }
    final threshold = _threshold;
    if (_probabilities.length >= policy.verificationReadings && threshold != null) {
      return _outcome = median(_probabilities) >= threshold
          ? AgeVerificationOutcome.possibleMinor
          : AgeVerificationOutcome.adult;
    }
    if (elapsed >= policy.verificationTimeout) return _outcome = AgeVerificationOutcome.timedOut;
    return _outcome;
  }

  static double median(List<double> values) {
    final sorted = [...values]..sort();
    final mid = sorted.length ~/ 2;
    return sorted.length.isOdd ? sorted[mid] : (sorted[mid - 1] + sorted[mid]) / 2;
  }
}

/// Estado del control en vivo.
enum LiveAgeState {
  /// Hay modelo y todavía no alcanza para bloquear.
  watching,

  /// Sin modelo o sin estimador: el control por cámara está apagado.
  inactive,

  /// [AgeGuardPolicy.liveBlockCount] de las últimas
  /// [AgeGuardPolicy.liveWindow] lecturas dieron "puede ser menor".
  blocked,
}

/// Control en vivo (espejo, filtros, guía, Studio): ventana móvil de las
/// últimas lecturas válidas. Bloquear es definitivo para esta sesión de
/// cámara (la vista se cierra); las caras ausentes no cuentan.
final class LiveAgeGuard {
  LiveAgeGuard({this.policy = const AgeGuardPolicy()});

  final AgeGuardPolicy policy;
  final List<bool> _window = [];
  LiveAgeState _state = LiveAgeState.watching;

  LiveAgeState get state => _state;

  LiveAgeState add(AgeReading reading) {
    if (_state != LiveAgeState.watching) return _state;
    if (reading.status == AgeReadingStatus.noModel || reading.status == AgeReadingStatus.unavailable) {
      return _state = LiveAgeState.inactive;
    }
    final above = reading.aboveThreshold;
    if (above == null) return _state;
    _window.add(above);
    if (_window.length > policy.liveWindow) _window.removeAt(0);
    final count = _window.where((value) => value).length;
    if (count >= policy.liveBlockCount) _state = LiveAgeState.blocked;
    return _state;
  }
}
