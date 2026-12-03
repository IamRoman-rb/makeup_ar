import 'package:ar_makeup_app/features/app_lock/domain/app_lock.dart';

/// Devuelve los resultados en orden (o [next], si está puesto, una vez).
final class FakeAuthenticator implements IDeviceAuthenticator {
  FakeAuthenticator(this.results);

  final List<DeviceAuthResult> results;
  final List<String> reasons = [];
  Future<DeviceAuthResult>? next;
  int calls = 0;

  @override
  Future<DeviceAuthResult> authenticate(String reason) {
    calls++;
    reasons.add(reason);
    final pending = next;
    if (pending != null) {
      next = null;
      return pending;
    }
    return Future.value(results.isEmpty ? DeviceAuthResult.canceled : results.removeAt(0));
  }
}

final class MemoryLockStore implements IAppLockPreferenceStore {
  MemoryLockStore(this.value);

  bool? value;

  @override
  Future<bool?> read() async => value;

  @override
  Future<void> write(bool enabled) async => value = enabled;
}
