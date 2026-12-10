import 'package:ar_makeup_app/app_services.dart';
import 'package:ar_makeup_app/features/auth/data/drift_auth_repository.dart';
import 'package:ar_makeup_app/features/auth/domain/app_user.dart';
import 'package:ar_makeup_app/features/auth/domain/dni.dart';
import 'package:ar_makeup_app/features/auth/domain/identity_registry.dart';
import 'package:ar_makeup_app/features/auth/domain/password_hasher.dart';
import 'package:ar_makeup_app/features/auth/presentation/signup_screen.dart';
import 'package:ar_makeup_app/features/legal/domain/legal_info.dart';
import 'package:ar_makeup_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../helpers/memory_database.dart';

/// Registro del servidor que contesta siempre lo mismo.
final class _FixedRegistry implements IIdentityRegistry {
  _FixedRegistry(this.answer);

  final DniClaim answer;
  final List<String> released = [];

  @override
  Future<DniClaim> claim({required String userId, required Dni dni}) async => answer;

  @override
  Future<void> release(String userId) async => released.add(userId);
}

void main() {
  setUp(() => GoogleFonts.config.allowRuntimeFetching = false);

  Future<DriftAuthRepository> pumpSignUp(WidgetTester tester,
      {int minimumAge = 0, IIdentityRegistry identity = const LocalOnlyIdentityRegistry()}) async {
    final db = memoryDatabaseForWidgets();
    addTearDown(db.close);
    final auth = DriftAuthRepository(db, identity: identity, hasher: const PasswordHasher(iterations: 1));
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

  Future<void> fillForm(WidgetTester tester, {String dni = '30.123.456'}) async {
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Ana');
    await tester.enterText(fields.at(1), 'ana@mail.com');
    await tester.enterText(find.byKey(const ValueKey('signup-dni')), dni);
    await tester.enterText(fields.at(3), 'secreta1234');
    // Fecha: el selector arranca en 2000-01-01.
    await tester.tap(find.text('mm/dd/yyyy'));
    await tester.pumpAndSettle();
    final ok = MaterialLocalizations.of(tester.element(find.byType(SignUpScreen))).okButtonLabel;
    await tester.tap(find.text(ok));
    await tester.pumpAndSettle();
  }

  Future<void> submit(WidgetTester tester) async {
    final button = find.byType(ElevatedButton);
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pump();
  }

  testWidgets('pide el DNI, no pide la edad aparte de la fecha y muestra los enlaces legales', (tester) async {
    await pumpSignUp(tester);
    expect(find.byType(TextFormField), findsNWidgets(4));
    expect(find.byKey(const ValueKey('signup-dni')), findsOneWidget);
    expect(find.text('Política de privacidad'), findsOneWidget);
    expect(find.text('Términos y condiciones'), findsOneWidget);
    expect(find.text('Opcional. Se guarda solo en este teléfono, achicada y sin datos de ubicación.'), findsOneWidget);
  });

  testWidgets('sin aceptar la política y los términos no se crea la cuenta', (tester) async {
    final auth = await pumpSignUp(tester);
    await fillForm(tester);
    await submit(tester);
    expect(find.text('Para crear la cuenta tenés que aceptar la política de privacidad y los términos.'), findsOneWidget);
    expect(auth.currentUser, isNull);
  });

  testWidgets('con edad mínima configurada, bloquea a quien no la cumple', (tester) async {
    final auth = await pumpSignUp(tester, minimumAge: 30);
    await fillForm(tester);
    final accept = find.byKey(const ValueKey('accept-legal'));
    await tester.ensureVisible(accept);
    await tester.tap(accept);
    await tester.pump();
    await submit(tester);
    expect(find.text('Para crear una cuenta tenés que tener al menos 30 años.'), findsOneWidget);
    expect(auth.currentUser, isNull);
  });

  Future<void> acceptAndSubmit(WidgetTester tester, {bool settle = true, String dni = '30.123.456'}) async {
    await fillForm(tester, dni: dni);
    final accept = find.byKey(const ValueKey('accept-legal'));
    await tester.ensureVisible(accept);
    await tester.tap(accept);
    await tester.pump();
    await submit(tester);
    if (settle) await tester.pumpAndSettle();
  }

  testWidgets('un DNI con letras o de pocos números no crea la cuenta', (tester) async {
    final auth = await pumpSignUp(tester);
    await acceptAndSubmit(tester, dni: '12AB');
    expect(find.text('El DNI tiene que tener 7 u 8 números.'), findsOneWidget);
    expect(auth.currentUser, isNull);
  });

  testWidgets('un DNI que ya usa otra cuenta del teléfono no crea la cuenta', (tester) async {
    final auth = await pumpSignUp(tester);
    await tester.runAsync(() async {
      expect(
        await auth.signUp(
          email: 'otra@mail.com',
          password: 'secreta1234',
          profile: UserProfile(name: 'Otra', birthDate: DateTime(1990), dni: '30123456'),
        ),
        isNull,
      );
      await auth.signOut();
    });
    await acceptAndSubmit(tester);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
    expect(find.text('Ese DNI ya está registrado en otra cuenta.'), findsOneWidget);
    expect(auth.currentUser, isNull);
  });

  testWidgets('sin conexión con el servidor no se crea la cuenta y lo dice', (tester) async {
    final registry = _FixedRegistry(DniClaim.offline);
    final auth = await pumpSignUp(tester, identity: registry);
    await acceptAndSubmit(tester, settle: false);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 500)));
    await tester.pumpAndSettle();
    expect(find.text('Necesitás conexión a internet para comprobar tu DNI.'), findsOneWidget);
    expect(auth.currentUser, isNull);
  });
}
