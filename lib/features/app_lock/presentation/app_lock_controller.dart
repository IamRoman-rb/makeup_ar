import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/app_lock.dart';

/// Estado del bloqueo de la app. Hasta [load] está apagado y desbloqueado
/// (los tests y los arneses no lo cargan: no bloquea nada).
///
/// Un solo pedido al sistema por vez: si la compuerta y la cámara piden a la
/// vez, comparten el mismo diálogo.
final class AppLockController extends ChangeNotifier {
  AppLockController(
    this._store,
    this._authenticator, {
    AppLockPolicy policy = const AppLockPolicy(),
    DateTime Function()? clock,
  })  : _policy = policy,
        _session = AppLockSession(policy: policy),
        _clock = clock ?? DateTime.now;

  final IAppLockPreferenceStore _store;
  final IDeviceAuthenticator _authenticator;
  final AppLockPolicy _policy;
  final AppLockSession _session;
  final DateTime Function() _clock;

  bool _enabled = false;
  bool _locked = false;
  bool _notConfiguredPending = false;
  bool _notConfiguredShown = false;
  int _lockCount = 0;
  Future<DeviceAuthResult>? _inFlight;

  bool get enabled => _enabled;

  /// La app está tapada por la pantalla de bloqueo.
  bool get locked => _locked;

  /// Sube cada vez que la app se bloquea: la compuerta abre el diálogo una
  /// sola vez por bloqueo (si la persona cancela, queda el botón).
  int get lockCount => _lockCount;

  bool get authenticating => _inFlight != null;

  /// Lee la preferencia y, si está prendido, arranca bloqueada.
  Future<void> load() async {
    bool? saved;
    try {
      saved = await _store.read();
    } on Object {
      saved = null;
    }
    _enabled = saved ?? _policy.enabledByDefault;
    if (_enabled) _lock();
    notifyListeners();
  }

  void _lock() {
    if (_locked) return;
    _locked = true;
    _cameraGranted = false;
    _lockCount++;
  }

  /// El teléfono no tiene bloqueo: el aviso se muestra una vez por arranque.
  bool takeNotConfiguredNotice() {
    final pending = _notConfiguredPending;
    _notConfiguredPending = false;
    return pending;
  }

  /// Pide el diálogo del sistema (o se suma al que está abierto). true si se
  /// puede pasar: desbloqueó, o el teléfono no tiene bloqueo / no lo soporta.
  Future<bool> _authenticate(String reason) async {
    final DeviceAuthResult result;
    final pending = _inFlight;
    if (pending != null) {
      result = await pending;
    } else {
      _session.beginAuthentication();
      final request = _authenticator.authenticate(reason).catchError((Object _) => DeviceAuthResult.error);
      _inFlight = request;
      // En una microtarea: la cámara lo pide desde initState, en pleno build,
      // y el scope no puede marcar dependientes en ese momento.
      scheduleMicrotask(notifyListeners);
      try {
        result = await request;
      } finally {
        _inFlight = null;
        _session.endAuthentication();
      }
    }
    switch (result) {
      case DeviceAuthResult.success:
        _lastSuccessAt = _clock();
        _lastCameraCancelAt = null;
        return true;
      case DeviceAuthResult.notConfigured:
      case DeviceAuthResult.unavailable:
        if (!_notConfiguredShown) {
          _notConfiguredShown = true;
          _notConfiguredPending = true;
        }
        return true;
      case DeviceAuthResult.canceled:
      case DeviceAuthResult.error:
        return false;
    }
  }

  /// Desbloquea la app (pantalla de bloqueo).
  Future<bool> unlock(String reason) async {
    if (!_locked) return true;
    final ok = await _authenticate(reason);
    if (ok) _locked = false;
    notifyListeners();
    return ok;
  }

  /// Antes de mostrar un dato sensible (el DNI completo): pide el bloqueo
  /// del teléfono aunque el bloqueo de la app esté apagado. Un teléfono sin
  /// bloqueo configurado no puede pedir nada y deja pasar.
  Future<bool> confirmSensitive(String reason) async {
    final ok = await _authenticate(reason);
    notifyListeners();
    return ok;
  }

  DateTime? _lastSuccessAt;
  DateTime? _lastCameraCancelAt;

  /// La cámara se desbloqueó y no se cerró por decisión de la persona. Si la
  /// pantalla la desmonta por el ciclo de vida (barra de notificaciones,
  /// diálogo del sistema) y la vuelve a montar, no se pide de nuevo. Se pierde
  /// al cerrar la cámara con la app en primer plano (volver atrás) o cuando la
  /// app se bloquea.
  bool _cameraGranted = false;

  /// La vista de cámara se desmontó. [appInForeground]: la app estaba en
  /// primer plano (la persona salió de la cámara); si no, fue el ciclo de vida.
  void cameraClosed({required bool appInForeground}) {
    if (appInForeground) _cameraGranted = false;
  }

  /// Antes de abrir la cámara: pide cada vez que se abre, aunque la app esté
  /// desbloqueada, salvo dentro de [AppLockPolicy.cameraReuse]:
  /// - un desbloqueo recién hecho vale (la cámara se vuelve a montar al
  ///   cerrarse el diálogo del sistema);
  /// - después de cancelar no se reabre solo (si no, no se puede volver
  ///   atrás); [userInitiated] (el botón "Desbloquear") pide igual.
  Future<bool> unlockForCamera(String reason, {bool userInitiated = false}) async {
    if (!_enabled) return true;
    if (_cameraGranted && !_locked) return true;
    if (_inFlight == null) {
      final now = _clock();
      if (_within(_lastSuccessAt, now)) {
        _cameraGranted = true;
        return true;
      }
      if (!userInitiated && _within(_lastCameraCancelAt, now)) return false;
    }
    final ok = await _authenticate(reason);
    if (ok) {
      _cameraGranted = true;
    } else {
      _lastCameraCancelAt = _clock();
    }
    notifyListeners();
    return ok;
  }

  bool _within(DateTime? at, DateTime now) => at != null && now.difference(at) < _policy.cameraReuse;

  /// Prender no pide nada; apagar pide el desbloqueo. Devuelve si cambió.
  Future<bool> setEnabled(bool value, {required String reason}) async {
    if (value == _enabled) return true;
    if (!value && !await _authenticate(reason)) {
      notifyListeners();
      return false;
    }
    _enabled = value;
    if (!value) _locked = false;
    notifyListeners();
    try {
      await _store.write(value);
    } on Object catch (e) {
      // Vale para esta sesión aunque no se guarde.
      debugPrint('APP_LOCK no se pudo guardar: $e');
    }
    return true;
  }

  /// La app pasó a segundo plano (lo avisa la compuerta).
  void didPause() => _session.onPaused(_clock());

  /// La app volvió: si estuvo afuera el tiempo de gracia, se bloquea.
  void didResume() {
    if (_session.onResumed(_clock()) && _enabled && !_locked) {
      _lock();
      notifyListeners();
    }
  }
}
