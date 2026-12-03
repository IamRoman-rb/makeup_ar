/// Bloqueo de la app con el bloqueo del teléfono (huella, cara, patrón, PIN o
/// contraseña). La app nunca ve el dato: el sistema muestra su diálogo y solo
/// devuelve sí o no. Dart puro: sin Flutter ni base.
library;

/// Lo que respondió el sistema al pedir el desbloqueo.
enum DeviceAuthResult {
  /// La persona se identificó.
  success,

  /// Canceló el diálogo, falló demasiadas veces o el sistema lo cerró.
  canceled,

  /// El teléfono no tiene ningún bloqueo configurado: se deja pasar con aviso.
  notConfigured,

  /// La plataforma no lo soporta (escritorio, tests sin canal).
  unavailable,

  /// Error inesperado del sistema: cuenta como no desbloqueado.
  error,
}

/// El diálogo del sistema.
abstract interface class IDeviceAuthenticator {
  Future<DeviceAuthResult> authenticate(String reason);
}

/// Dónde se guarda si el bloqueo está prendido (preferencia del teléfono).
abstract interface class IAppLockPreferenceStore {
  /// null si nunca se eligió o no se puede leer: vale el valor por defecto.
  Future<bool?> read();

  Future<void> write(bool enabled);
}

final class AppLockPolicy {
  const AppLockPolicy({
    this.backgroundGrace = const Duration(seconds: 30),
    this.cameraReuse = const Duration(seconds: 10),
    this.enabledByDefault = true,
  });

  /// Tiempo en segundo plano a partir del cual, al volver, se pide de nuevo.
  final Duration backgroundGrace;

  /// Ventana corta en la que la cámara no vuelve a pedir: un desbloqueo
  /// recién hecho vale, y una cancelación recién hecha no reabre el diálogo
  /// sola. El diálogo del sistema pasa la app a inactiva y las pantallas de
  /// cámara se desmontan y se vuelven a montar al volver; sin esta ventana
  /// cada montaje pedía de nuevo y el diálogo no terminaba nunca.
  final Duration cameraReuse;
  final bool enabledByDefault;
}

/// Cuándo hay que pedir el desbloqueo por el ciclo de vida de la app.
///
/// El diálogo de PIN o patrón abre otra pantalla del sistema y la app pasa
/// a segundo plano: esas pausas no cuentan ([beginAuthentication] /
/// [endAuthentication]), si no se pediría dos veces seguidas.
final class AppLockSession {
  AppLockSession({this.policy = const AppLockPolicy()});

  final AppLockPolicy policy;

  DateTime? _pausedAt;
  int _authenticating = 0;

  bool get authenticating => _authenticating > 0;

  void beginAuthentication() => _authenticating++;

  void endAuthentication() {
    if (_authenticating > 0) _authenticating--;
    // La pausa que causó el diálogo no se arrastra a la próxima vuelta.
    if (_authenticating == 0) _pausedAt = null;
  }

  /// La app pasó a segundo plano.
  void onPaused(DateTime now) {
    if (authenticating) return;
    _pausedAt ??= now;
  }

  /// La app volvió. true si estuvo afuera [AppLockPolicy.backgroundGrace] o
  /// más (y no por el diálogo propio): hay que bloquear.
  bool onResumed(DateTime now) {
    final pausedAt = _pausedAt;
    _pausedAt = null;
    if (authenticating || pausedAt == null) return false;
    return now.difference(pausedAt) >= policy.backgroundGrace;
  }
}
