import 'package:permission_handler/permission_handler.dart';

import '../domain/coach_assistant.dart';

/// [ICoachMicPermission] con permission_handler (ya era dependencia). Se pide
/// recién al tocar el micrófono en la guía con IA.
final class SystemMicPermission implements ICoachMicPermission {
  const SystemMicPermission();

  static MicAccess _map(PermissionStatus status) => switch (status) {
        PermissionStatus.granted || PermissionStatus.limited => MicAccess.granted,
        PermissionStatus.permanentlyDenied || PermissionStatus.restricted => MicAccess.permanentlyDenied,
        PermissionStatus.denied || PermissionStatus.provisional => MicAccess.denied,
      };

  @override
  Future<MicAccess> status() async => _map(await Permission.microphone.status);

  @override
  Future<MicAccess> request() async => _map(await Permission.microphone.request());
}
