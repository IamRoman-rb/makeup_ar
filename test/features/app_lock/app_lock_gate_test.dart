import 'package:ar_makeup_app/features/app_lock/domain/app_lock.dart';
import 'package:ar_makeup_app/features/app_lock/presentation/app_lock_controller.dart';
import 'package:ar_makeup_app/features/app_lock/presentation/app_lock_gate.dart';
import 'package:ar_makeup_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  Widget app(AppLockController lock) => MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => AppLockGate(controller: lock, child: child ?? const SizedBox.shrink()),
        home: const Scaffold(body: Text('catálogo')),
      );

  final lockScreen = find.byKey(const ValueKey('app-lock-screen'));

  testWidgets('tapa la app y abre el diálogo solo; al desbloquear desaparece', (tester) async {
    final auth = FakeAuthenticator([DeviceAuthResult.success]);
    final lock = AppLockController(MemoryLockStore(null), auth);
    await lock.load();
    await tester.pumpWidget(app(lock));
    await tester.pumpAndSettle();
    expect(auth.calls, 1);
    expect(auth.reasons.single, 'Desbloqueá para entrar a la app');
    expect(lockScreen, findsNothing);
    expect(find.text('catálogo'), findsOneWidget);
  });

  testWidgets('si cancela queda la pantalla y el botón reintenta', (tester) async {
    final auth = FakeAuthenticator([DeviceAuthResult.canceled, DeviceAuthResult.success]);
    final lock = AppLockController(MemoryLockStore(null), auth);
    await lock.load();
    await tester.pumpWidget(app(lock));
    await tester.pumpAndSettle();
    expect(lockScreen, findsOneWidget);
    expect(find.text('App bloqueada'), findsOneWidget);
    expect(auth.calls, 1, reason: 'el diálogo se abre solo una vez por bloqueo');

    await tester.tap(find.byKey(const ValueKey('app-lock-unlock')));
    await tester.pumpAndSettle();
    expect(auth.calls, 2);
    expect(lockScreen, findsNothing);
  });

  testWidgets('sin bloqueo en el teléfono deja pasar con un aviso', (tester) async {
    final lock = AppLockController(MemoryLockStore(null), FakeAuthenticator([DeviceAuthResult.notConfigured]));
    await lock.load();
    await tester.pumpWidget(app(lock));
    await tester.pumpAndSettle();
    expect(lockScreen, findsNothing);
    expect(find.text('Tu teléfono no tiene bloqueo de pantalla: configurá uno para proteger la app.'), findsOneWidget);
  });

  testWidgets('con el ajuste apagado no tapa nada', (tester) async {
    final auth = FakeAuthenticator([]);
    final lock = AppLockController(MemoryLockStore(false), auth);
    await lock.load();
    await tester.pumpWidget(app(lock));
    await tester.pumpAndSettle();
    expect(lockScreen, findsNothing);
    expect(auth.calls, 0);
  });

  testWidgets('al volver de más de 30 s en segundo plano se bloquea y pide de nuevo', (tester) async {
    var now = DateTime(2026, 12, 3, 12);
    final auth = FakeAuthenticator([DeviceAuthResult.success, DeviceAuthResult.canceled]);
    final lock = AppLockController(MemoryLockStore(null), auth, clock: () => now);
    await lock.load();
    await tester.pumpWidget(app(lock));
    await tester.pumpAndSettle();
    expect(lockScreen, findsNothing);

    for (final state in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    now = now.add(const Duration(minutes: 1));
    for (final state in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(auth.calls, 2);
    expect(lockScreen, findsOneWidget);
  });
}
