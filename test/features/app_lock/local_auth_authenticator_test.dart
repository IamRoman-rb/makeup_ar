import 'dart:async';

import 'package:ar_makeup_app/features/app_lock/data/local_auth_authenticator.dart';
import 'package:ar_makeup_app/features/app_lock/domain/app_lock.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';

/// local_auth falso: [result] decide cuándo y cómo vuelve authenticate.
final class _FakeLocalAuth implements LocalAuthentication {
  _FakeLocalAuth({this.supported = true});

  final bool supported;
  final Completer<bool> result = Completer<bool>();
  int stops = 0;

  @override
  Future<bool> isDeviceSupported() async => supported;

  @override
  Future<bool> authenticate({
    required String localizedReason,
    Iterable<Object> authMessages = const [],
    bool biometricOnly = false,
    bool sensitiveTransaction = true,
    bool persistAcrossBackgrounding = false,
  }) => result.future;

  @override
  Future<bool> stopAuthentication() async {
    stops++;
    return true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('sin vigía (Android): devuelve lo que diga el sistema', () async {
    final auth = _FakeLocalAuth();
    final authenticator = LocalAuthAuthenticator(auth: auth, watchDialog: false);
    final pending = authenticator.authenticate('r');
    auth.result.complete(true);
    expect(await pending, DeviceAuthResult.success);
  });

  test('iOS: si el diálogo no aparece, cancela y deja pasar como sin bloqueo', () async {
    final auth = _FakeLocalAuth();
    final authenticator = LocalAuthAuthenticator(
      auth: auth,
      watchDialog: true,
      dialogAppeared: (_) async => false,
    );
    expect(await authenticator.authenticate('r'), DeviceAuthResult.unavailable);
    expect(auth.stops, 1);
    // Un resultado tardío no rompe nada.
    auth.result.complete(false);
    await Future<void>.delayed(Duration.zero);
  });

  test('iOS: con el diálogo a la vista, espera la respuesta de la persona', () async {
    final auth = _FakeLocalAuth();
    final appeared = Completer<bool>();
    final authenticator = LocalAuthAuthenticator(
      auth: auth,
      watchDialog: true,
      dialogAppeared: (_) => appeared.future,
    );
    final pending = authenticator.authenticate('r');
    appeared.complete(true);
    await Future<void>.delayed(Duration.zero);
    auth.result.complete(false);
    expect(await pending, DeviceAuthResult.canceled);
    expect(auth.stops, 0);
  });

  test('iOS: si el sistema responde antes del plazo, vale esa respuesta', () async {
    final auth = _FakeLocalAuth();
    final authenticator = LocalAuthAuthenticator(
      auth: auth,
      watchDialog: true,
      dialogAppeared: (_) => Completer<bool>().future,
    );
    final pending = authenticator.authenticate('r');
    auth.result.complete(true);
    expect(await pending, DeviceAuthResult.success);
  });

  test('iOS: un error del sistema se traduce igual que antes', () async {
    final auth = _FakeLocalAuth();
    final authenticator = LocalAuthAuthenticator(
      auth: auth,
      watchDialog: true,
      dialogAppeared: (_) => Completer<bool>().future,
    );
    final pending = authenticator.authenticate('r');
    auth.result.completeError(const LocalAuthException(code: LocalAuthExceptionCode.noCredentialsSet));
    expect(await pending, DeviceAuthResult.notConfigured);
  });

  test('sin bloqueo soportado no llama al diálogo', () async {
    final auth = _FakeLocalAuth(supported: false);
    final authenticator = LocalAuthAuthenticator(auth: auth, watchDialog: true, dialogAppeared: (_) async => false);
    expect(await authenticator.authenticate('r'), DeviceAuthResult.notConfigured);
  });

  testWidgets('vigía por defecto: vence sin cambio de ciclo de vida y ve el paso a inactiva', (tester) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final expired = LocalAuthAuthenticator.lifecycleDialogWatch(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 60));
    expect(await expired, isFalse);

    final seen = LocalAuthAuthenticator.lifecycleDialogWatch(const Duration(seconds: 5));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    expect(await seen, isTrue);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  });
}
