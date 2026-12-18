import 'package:ar_makeup_app/app_services.dart';
import 'package:ar_makeup_app/features/auth/data/drift_auth_repository.dart';
import 'package:ar_makeup_app/features/auth/domain/app_user.dart';
import 'package:ar_makeup_app/features/auth/domain/password_hasher.dart';
import 'package:ar_makeup_app/features/auth/presentation/signup_screen.dart';
import 'package:ar_makeup_app/features/legal/domain/legal_info.dart';
import 'package:ar_makeup_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../helpers/memory_database.dart';

void main() {
  setUp(() => GoogleFonts.config.allowRuntimeFetching = false);

  Future<DriftAuthRepository> pumpSignUp(WidgetTester tester, {int minimumAge = 0}) async {
    final db = memoryDatabaseForWidgets();
    addTearDown(db.close);
    final auth = DriftAuthRepository(db, hasher: const PasswordHasher(iterations: 1));
    AppServices.useForTesting(database: db, auth: auth);
    tester.view.physicalSize = const Size(1080, 4000);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: SignUpScreen(
        legalInfo: LegalInfo(minimumAge: minimumAge),
        clock: () => DateTime(2026, 11, 2),
      ),
    ));
    return auth;
  }

  Future<void> fillForm(WidgetTester tester) async {
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Ana');
    await tester.enterText(fields.at(1), 'ana@mail.com');
    await tester.enterText(fields.at(2), 'secreta1234');
    // Fecha: el selector arranca en 2000-01-01.
    await tester.tap(find.text('mm/dd/yyyy'));
    await tester.pumpAndSettle();
    final ok = MaterialLocalizations.of(tester.element(find.byType(SignUpScreen))).okButtonLabel;
    await tester.tap(find.text(ok));
    await tester.pumpAndSettle();
  }

  Future<void> check(WidgetTester tester, String key) async {
    final box = find.byKey(ValueKey(key));
    await tester.ensureVisible(box);
    await tester.tap(box);
    await tester.pump();
  }

  Future<void> submit(WidgetTester tester) async {
    final button = find.byType(ElevatedButton);
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pump();
  }

  Future<void> createAccount(WidgetTester tester) async {
    await submit(tester);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pumpAndSettle();
  }

  testWidgets('no pide DNI ni la edad aparte de la fecha, y muestra los enlaces legales', (tester) async {
    await pumpSignUp(tester);
    expect(find.byType(TextFormField), findsNWidgets(3));
    expect(find.text('DNI'), findsNothing);
    expect(find.text('Política de privacidad'), findsOneWidget);
    expect(find.text('Términos y condiciones'), findsOneWidget);
    expect(find.text('Opcional. Se guarda solo en este teléfono, achicada y sin datos de ubicación.'), findsOneWidget);
  });

  testWidgets('términos y privacidad van en casillas separadas, sin marcar y obligatorias', (tester) async {
    final auth = await pumpSignUp(tester);
    for (final key in ['accept-terms', 'accept-privacy']) {
      expect(tester.widget<CheckboxListTile>(find.byKey(ValueKey(key))).value, isFalse);
    }
    await fillForm(tester);
    const message = 'Para crear la cuenta tenés que aceptar la política de privacidad y los términos.';
    await submit(tester);
    expect(find.text(message), findsOneWidget);

    // Solo los términos no alcanza.
    await check(tester, 'accept-terms');
    ScaffoldMessenger.of(tester.element(find.byType(SignUpScreen))).clearSnackBars();
    await tester.pumpAndSettle();
    await submit(tester);
    expect(find.text(message), findsOneWidget);
    expect(auth.currentUser, isNull);
  });

  testWidgets('el tono de piel es opcional: sin elegirlo la cuenta queda sin tono', (tester) async {
    final auth = await pumpSignUp(tester);
    await fillForm(tester);
    await check(tester, 'accept-terms');
    await check(tester, 'accept-privacy');
    await createAccount(tester);
    expect(auth.currentUser?.profile.skinTone, SkinTone.unset);
  });

  testWidgets('tocar de nuevo el tono elegido lo quita', (tester) async {
    final auth = await pumpSignUp(tester);
    await fillForm(tester);
    await check(tester, 'signup-tone-Medium');
    await check(tester, 'signup-tone-Medium');
    await check(tester, 'signup-tone-Tan');
    await check(tester, 'accept-terms');
    await check(tester, 'accept-privacy');
    await createAccount(tester);
    expect(auth.currentUser?.profile.skinTone, 'Tan');
  });

  testWidgets('con edad mínima configurada, bloquea a quien no la cumple', (tester) async {
    final auth = await pumpSignUp(tester, minimumAge: 30);
    await fillForm(tester);
    await check(tester, 'accept-terms');
    await check(tester, 'accept-privacy');
    await submit(tester);
    expect(find.text('Para crear una cuenta tenés que tener al menos 30 años.'), findsOneWidget);
    expect(auth.currentUser, isNull);
  });
}
