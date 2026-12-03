import 'dart:async';
import 'dart:io';

import 'package:ar_makeup_app/features/app_lock/data/file_app_lock_store.dart';
import 'package:ar_makeup_app/features/app_lock/data/local_auth_authenticator.dart';
import 'package:ar_makeup_app/features/app_lock/domain/app_lock.dart';
import 'package:ar_makeup_app/features/app_lock/presentation/app_lock_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';

import 'fakes.dart';

void main() {
  group('AppLockSession', () {
    final t0 = DateTime(2026, 12, 3, 12);

    test('menos de 30 s afuera no bloquea; 30 s o más sí', () {
      final session = AppLockSession();
      session.onPaused(t0);
      expect(session.onResumed(t0.add(const Duration(seconds: 29))), isFalse);
      session.onPaused(t0);
      expect(session.onResumed(t0.add(const Duration(seconds: 30))), isTrue);
    });

    test('volver sin haber salido no bloquea', () {
      expect(AppLockSession().onResumed(t0), isFalse);
    });

    test('las pausas del diálogo del sistema no cuentan', () {
      final session = AppLockSession();
      session.beginAuthentication();
      session.onPaused(t0);
      expect(session.onResumed(t0.add(const Duration(minutes: 2))), isFalse);
      session.endAuthentication();
      expect(session.onResumed(t0.add(const Duration(minutes: 3))), isFalse);
    });

    test('una pausa durante el diálogo no se arrastra a la vuelta siguiente', () {
      final session = AppLockSession();
      session.beginAuthentication();
      session.onPaused(t0);
      session.endAuthentication();
      session.onPaused(t0.add(const Duration(minutes: 5)));
      expect(session.onResumed(t0.add(const Duration(minutes: 5, seconds: 10))), isFalse);
    });

    test('cuenta desde la primera pausa', () {
      final session = AppLockSession();
      session.onPaused(t0);
      session.onPaused(t0.add(const Duration(seconds: 20)));
      expect(session.onResumed(t0.add(const Duration(seconds: 31))), isTrue);
    });
  });

  group('FileAppLockStore', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('app_lock'));
    tearDown(() => dir.deleteSync(recursive: true));

    test('sin archivo devuelve null (vale el valor por defecto)', () async {
      expect(await FileAppLockStore(directory: () async => dir).read(), isNull);
    });

    test('lo que se escribe se lee igual', () async {
      final store = FileAppLockStore(directory: () async => dir);
      await store.write(false);
      expect(await store.read(), isFalse);
      await store.write(true);
      expect(await store.read(), isTrue);
    });

    test('un archivo corrupto cuenta como sin elegir', () async {
      File('${dir.path}/${FileAppLockStore.fileName}').writeAsStringSync('{no es json');
      expect(await FileAppLockStore(directory: () async => dir).read(), isNull);
    });
  });

  test('LocalAuthAuthenticator traduce los errores del sistema', () {
    expect(LocalAuthAuthenticator.mapException(LocalAuthExceptionCode.noCredentialsSet), DeviceAuthResult.notConfigured);
    expect(LocalAuthAuthenticator.mapException(LocalAuthExceptionCode.noBiometricsEnrolled), DeviceAuthResult.notConfigured);
    expect(LocalAuthAuthenticator.mapException(LocalAuthExceptionCode.userCanceled), DeviceAuthResult.canceled);
    expect(LocalAuthAuthenticator.mapException(LocalAuthExceptionCode.biometricLockout), DeviceAuthResult.canceled);
    expect(LocalAuthAuthenticator.mapException(LocalAuthExceptionCode.deviceError), DeviceAuthResult.error);
  });

  group('AppLockController', () {
    late DateTime now;
    setUp(() => now = DateTime(2026, 12, 3, 12));

    AppLockController controller(FakeAuthenticator auth, {bool? saved}) =>
        AppLockController(MemoryLockStore(saved), auth, clock: () => now);

    test('antes de cargar no bloquea ni pide nada', () async {
      final auth = FakeAuthenticator([DeviceAuthResult.canceled]);
      final lock = controller(auth);
      expect(lock.locked, isFalse);
      expect(await lock.unlockForCamera('r'), isTrue);
      expect(auth.calls, 0);
    });

    test('prendido por defecto: arranca bloqueada', () async {
      final lock = controller(FakeAuthenticator([]));
      await lock.load();
      expect(lock.enabled, isTrue);
      expect(lock.locked, isTrue);
    });

    test('apagado: no bloquea ni al volver ni para la cámara', () async {
      final auth = FakeAuthenticator([]);
      final lock = controller(auth, saved: false);
      await lock.load();
      expect(lock.locked, isFalse);
      lock.didPause();
      now = now.add(const Duration(minutes: 5));
      lock.didResume();
      expect(lock.locked, isFalse);
      expect(await lock.unlockForCamera('r'), isTrue);
      expect(auth.calls, 0);
    });

    test('cancelar deja bloqueada; desbloquear la abre', () async {
      final lock = controller(FakeAuthenticator([DeviceAuthResult.canceled, DeviceAuthResult.success]));
      await lock.load();
      expect(await lock.unlock('r'), isFalse);
      expect(lock.locked, isTrue);
      expect(await lock.unlock('r'), isTrue);
      expect(lock.locked, isFalse);
    });

    test('sin bloqueo en el teléfono deja pasar y avisa una vez', () async {
      final lock = controller(FakeAuthenticator([DeviceAuthResult.notConfigured, DeviceAuthResult.notConfigured]));
      await lock.load();
      expect(await lock.unlock('r'), isTrue);
      expect(lock.takeNotConfiguredNotice(), isTrue);
      expect(lock.takeNotConfiguredNotice(), isFalse);
      expect(await lock.unlockForCamera('r'), isTrue);
      expect(lock.takeNotConfiguredNotice(), isFalse);
    });

    test('vuelve a bloquear después de 30 s en segundo plano', () async {
      final lock = controller(FakeAuthenticator([DeviceAuthResult.success]));
      await lock.load();
      await lock.unlock('r');
      lock.didPause();
      now = now.add(const Duration(seconds: 10));
      lock.didResume();
      expect(lock.locked, isFalse);
      lock.didPause();
      now = now.add(const Duration(seconds: 45));
      lock.didResume();
      expect(lock.locked, isTrue);
      expect(lock.lockCount, 2);
    });

    test('la cámara pide siempre, aunque la app esté desbloqueada', () async {
      final auth = FakeAuthenticator([DeviceAuthResult.success, DeviceAuthResult.success, DeviceAuthResult.canceled]);
      final lock = controller(auth);
      await lock.load();
      await lock.unlock('r');
      now = now.add(const Duration(minutes: 1));
      expect(await lock.unlockForCamera('cam'), isTrue);
      lock.cameraClosed(appInForeground: true);
      now = now.add(const Duration(minutes: 1));
      expect(await lock.unlockForCamera('cam'), isFalse);
      expect(auth.calls, 3);
      expect(auth.reasons.last, 'cam');
    });

    test('ventana corta: un desbloqueo recién hecho vale y una cancelación no reabre sola', () async {
      final auth = FakeAuthenticator([DeviceAuthResult.success, DeviceAuthResult.canceled, DeviceAuthResult.success]);
      final lock = controller(auth);
      await lock.load();
      await lock.unlock('r');
      now = now.add(const Duration(seconds: 5));
      expect(await lock.unlockForCamera('cam'), isTrue);
      expect(auth.calls, 1, reason: 'recién desbloqueada');
      lock.cameraClosed(appInForeground: true);

      now = now.add(const Duration(minutes: 1));
      expect(await lock.unlockForCamera('cam'), isFalse);
      now = now.add(const Duration(seconds: 2));
      expect(await lock.unlockForCamera('cam'), isFalse);
      expect(auth.calls, 2, reason: 'no reabre el diálogo solo');
      expect(await lock.unlockForCamera('cam', userInitiated: true), isTrue);
      expect(auth.calls, 3);
    });

    test('la cámara no vuelve a pedir si se desmontó por el ciclo de vida; sí después de salir', () async {
      final auth = FakeAuthenticator([DeviceAuthResult.success, DeviceAuthResult.success, DeviceAuthResult.success]);
      final lock = controller(auth);
      await lock.load();
      await lock.unlock('r');
      now = now.add(const Duration(minutes: 1));
      expect(await lock.unlockForCamera('cam'), isTrue);
      expect(auth.calls, 2);

      // Barra de notificaciones: la pantalla desmonta la cámara y la remonta.
      lock.cameraClosed(appInForeground: false);
      now = now.add(const Duration(minutes: 1));
      expect(await lock.unlockForCamera('cam'), isTrue);
      expect(auth.calls, 2);

      // La persona salió de la cámara y vuelve a entrar: pide.
      lock.cameraClosed(appInForeground: true);
      now = now.add(const Duration(minutes: 1));
      expect(await lock.unlockForCamera('cam'), isTrue);
      expect(auth.calls, 3);
    });

    test('si la app se bloquea, la cámara vuelve a pedir', () async {
      final auth = FakeAuthenticator(List.filled(4, DeviceAuthResult.success, growable: true));
      final lock = controller(auth);
      await lock.load();
      await lock.unlock('r');
      now = now.add(const Duration(minutes: 1));
      await lock.unlockForCamera('cam');
      lock.cameraClosed(appInForeground: false);
      lock.didPause();
      now = now.add(const Duration(minutes: 2));
      lock.didResume();
      await lock.unlock('r');
      now = now.add(const Duration(minutes: 1));
      await lock.unlockForCamera('cam');
      expect(auth.calls, 4);
    });

    test('dos pedidos a la vez comparten el mismo diálogo', () async {
      final auth = FakeAuthenticator([]);
      final pending = Completer<DeviceAuthResult>();
      auth.next = pending.future;
      final lock = controller(auth);
      await lock.load();
      final a = lock.unlock('r');
      final b = lock.unlockForCamera('cam');
      expect(lock.authenticating, isTrue);
      pending.complete(DeviceAuthResult.success);
      expect(await a, isTrue);
      expect(await b, isTrue);
      expect(auth.calls, 1);
      expect(lock.authenticating, isFalse);
    });

    test('apagar pide el desbloqueo; prender no', () async {
      final auth = FakeAuthenticator([DeviceAuthResult.canceled, DeviceAuthResult.success]);
      final store = MemoryLockStore(null);
      final lock = AppLockController(store, auth, clock: () => now);
      await lock.load();
      expect(await lock.setEnabled(false, reason: 'off'), isFalse);
      expect(lock.enabled, isTrue);
      expect(await lock.setEnabled(false, reason: 'off'), isTrue);
      expect(lock.enabled, isFalse);
      expect(lock.locked, isFalse);
      expect(store.value, isFalse);
      expect(await lock.setEnabled(true, reason: 'on'), isTrue);
      expect(auth.calls, 2);
      expect(store.value, isTrue);
    });

    test('un error del autenticador cuenta como no desbloqueado', () async {
      final auth = FakeAuthenticator([]);
      auth.next = Future<DeviceAuthResult>.delayed(Duration.zero, () => throw StateError('canal roto'));
      final lock = controller(auth);
      await lock.load();
      expect(await lock.unlock('r'), isFalse);
      expect(lock.locked, isTrue);
    });
  });
}
