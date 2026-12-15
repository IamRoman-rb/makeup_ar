import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:local_auth/local_auth.dart';

import '../domain/app_lock.dart';

/// Espera hasta [grace] a que la app pase a inactiva (señal de que el sistema
/// mostró su diálogo). true si pasó; false si venció el plazo.
typedef DialogAppearedWatch = Future<bool> Function(Duration grace);

/// [IDeviceAuthenticator] con local_auth: biometría o, si no hay, la
/// credencial del teléfono (patrón, PIN o contraseña). Nunca solo biometría.
final class LocalAuthAuthenticator implements IDeviceAuthenticator {
  /// [dialogAppeared]: vigía del diálogo del sistema. Por defecto solo en iOS,
  /// donde Face ID, Touch ID y el código pasan la app a inactiva. En un iPhone
  /// sin diálogo posible (simulador, equipo sin código) `authenticate` no
  /// vuelve nunca y la app quedaba trabada en "App bloqueada" (simulación de
  /// iPhone, 2026-12-14). En Android no hace falta: sin bloqueo, local_auth
  /// responde `noCredentialsSet` enseguida, y BiometricPrompt no pasa la app a
  /// inactiva.
  LocalAuthAuthenticator({
    LocalAuthentication? auth,
    DialogAppearedWatch? dialogAppeared,
    bool? watchDialog,
    this.dialogGrace = const Duration(seconds: 4),
  }) : _auth = auth ?? LocalAuthentication(),
       _dialogAppeared = (watchDialog ?? defaultTargetPlatform == TargetPlatform.iOS)
           ? (dialogAppeared ?? lifecycleDialogWatch)
           : null;

  final LocalAuthentication _auth;
  final DialogAppearedWatch? _dialogAppeared;

  /// Cuánto se espera a que aparezca el diálogo del sistema.
  final Duration dialogGrace;

  // Centinelas distintos: dos `const Object()` serían la misma instancia.
  static final Object _appeared = Object();
  static final Object _noDialog = Object();

  @override
  Future<DeviceAuthResult> authenticate(String reason) async {
    try {
      if (!await _auth.isDeviceSupported()) return DeviceAuthResult.notConfigured;
      final request = _auth.authenticate(
        localizedReason: reason,
        // Si la llamada entra o el sistema la manda a segundo plano, espera
        // a que vuelva y reintenta en lugar de devolver cancelado.
        persistAcrossBackgrounding: true,
      );
      final watch = _dialogAppeared;
      if (watch == null) return _fromBool(await request);

      final first = await Future.any<Object>([
        request.then<Object>((ok) => ok),
        watch(dialogGrace).then<Object>((appeared) => appeared ? _appeared : _noDialog),
      ]);
      if (first is bool) return _fromBool(first);
      if (identical(first, _appeared)) return _fromBool(await request);

      // El diálogo no apareció: no hay cómo pedir el bloqueo en este equipo.
      unawaited(request.then<void>((_) {}, onError: (Object _) {}));
      try {
        await _auth.stopAuthentication();
      } on Object {
        // Best effort: el pedido queda descartado igual.
      }
      debugPrint('APP_LOCK el diálogo del sistema no apareció en ${dialogGrace.inSeconds} s');
      return DeviceAuthResult.unavailable;
    } on LocalAuthException catch (e) {
      return mapException(e.code);
    } on MissingPluginException {
      return DeviceAuthResult.unavailable;
    } on PlatformException catch (e) {
      debugPrint('APP_LOCK error del sistema (${e.code})');
      return DeviceAuthResult.error;
    }
  }

  static DeviceAuthResult _fromBool(bool ok) => ok ? DeviceAuthResult.success : DeviceAuthResult.canceled;

  /// Vigía por defecto: el ciclo de vida de la app. Se libera solo al pasar a
  /// inactiva o al vencer el plazo.
  @visibleForTesting
  static Future<bool> lifecycleDialogWatch(Duration grace) {
    final completer = Completer<bool>();
    late final AppLifecycleListener listener;
    late final Timer timer;
    void finish(bool appeared) {
      if (completer.isCompleted) return;
      timer.cancel();
      listener.dispose();
      completer.complete(appeared);
    }

    listener = AppLifecycleListener(
      onInactive: () => finish(true),
      onHide: () => finish(true),
      onPause: () => finish(true),
    );
    timer = Timer(grace, () => finish(false));
    final state = WidgetsBinding.instance.lifecycleState;
    if (state != null && state != AppLifecycleState.resumed) finish(true);
    return completer.future;
  }

  @visibleForTesting
  static DeviceAuthResult mapException(LocalAuthExceptionCode code) => switch (code) {
        LocalAuthExceptionCode.noCredentialsSet ||
        LocalAuthExceptionCode.noBiometricsEnrolled ||
        LocalAuthExceptionCode.noBiometricHardware =>
          DeviceAuthResult.notConfigured,
        LocalAuthExceptionCode.userCanceled ||
        LocalAuthExceptionCode.systemCanceled ||
        LocalAuthExceptionCode.timeout ||
        LocalAuthExceptionCode.temporaryLockout ||
        LocalAuthExceptionCode.biometricLockout ||
        LocalAuthExceptionCode.userRequestedFallback ||
        LocalAuthExceptionCode.authInProgress =>
          DeviceAuthResult.canceled,
        _ => DeviceAuthResult.error,
      };
}
