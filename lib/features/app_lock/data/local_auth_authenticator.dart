import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

import '../domain/app_lock.dart';

/// [IDeviceAuthenticator] con local_auth: biometría o, si no hay, la
/// credencial del teléfono (patrón, PIN o contraseña). Nunca solo biometría.
final class LocalAuthAuthenticator implements IDeviceAuthenticator {
  LocalAuthAuthenticator({LocalAuthentication? auth}) : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<DeviceAuthResult> authenticate(String reason) async {
    try {
      if (!await _auth.isDeviceSupported()) return DeviceAuthResult.notConfigured;
      final ok = await _auth.authenticate(
        localizedReason: reason,
        // Si la llamada entra o el sistema la manda a segundo plano, espera
        // a que vuelva y reintenta en lugar de devolver cancelado.
        persistAcrossBackgrounding: true,
      );
      return ok ? DeviceAuthResult.success : DeviceAuthResult.canceled;
    } on LocalAuthException catch (e) {
      return mapException(e.code);
    } on MissingPluginException {
      return DeviceAuthResult.unavailable;
    } on PlatformException catch (e) {
      debugPrint('APP_LOCK error del sistema (${e.code})');
      return DeviceAuthResult.error;
    }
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
