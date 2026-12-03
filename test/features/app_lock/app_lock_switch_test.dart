import 'package:ar_makeup_app/app_services.dart';
import 'package:ar_makeup_app/features/app_lock/domain/app_lock.dart';
import 'package:ar_makeup_app/features/app_lock/presentation/app_lock_controller.dart';
import 'package:ar_makeup_app/features/profile/presentation/account_settings_screen.dart';
import 'package:ar_makeup_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'fakes.dart';

void main() {
  late AppLockController previous;
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    previous = AppServices.appLock;
  });
  tearDown(() => AppServices.appLock = previous);

  testWidgets('apagar el bloqueo pide el desbloqueo; si cancela queda prendido', (tester) async {
    final auth = FakeAuthenticator([DeviceAuthResult.canceled, DeviceAuthResult.success]);
    final store = MemoryLockStore(true);
    final lock = AppLockController(store, auth);
    await lock.load();
    AppServices.appLock = lock;
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const Scaffold(body: AppLockSwitch()),
    ));
    final toggle = find.byKey(const ValueKey('app-lock-switch'));
    expect(tester.widget<SwitchListTile>(toggle).value, isTrue);

    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(auth.reasons.single, 'Desbloqueá para apagar el bloqueo');
    expect(tester.widget<SwitchListTile>(toggle).value, isTrue);

    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(toggle).value, isFalse);
    expect(store.value, isFalse);

    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(auth.calls, 2, reason: 'prender no pide nada');
    expect(tester.widget<SwitchListTile>(toggle).value, isTrue);
  });
}
