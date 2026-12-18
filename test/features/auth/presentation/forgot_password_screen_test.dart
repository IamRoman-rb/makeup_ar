import 'package:ar_makeup_app/app_services.dart';
import 'package:ar_makeup_app/features/auth/data/drift_auth_repository.dart';
import 'package:ar_makeup_app/features/auth/domain/password_hasher.dart';
import 'package:ar_makeup_app/features/auth/domain/password_reset.dart';
import 'package:ar_makeup_app/features/auth/presentation/forgot_password_screen.dart';
import 'package:ar_makeup_app/l10n/app_localizations.dart';
import 'package:ar_makeup_app/shared/data/local_db/app_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../helpers/memory_database.dart';

final class _FakeReset implements IPasswordReset {
  final List<String> requested = [];
  String validCode = '123456';
  PasswordResetFailure? requestFailure;

  @override
  Future<PasswordResetFailure?> requestCode({required String email, required String locale}) async {
    requested.add('$email/$locale');
    return requestFailure;
  }

  @override
  Future<PasswordResetFailure?> resetPassword({required String email, required String code, required String newPassword}) async =>
      code == validCode ? null : PasswordResetFailure.invalidCode;
}

void main() {
  late AppDatabase db;

  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    db = memoryDatabaseForWidgets();
    AppServices.useForTesting(database: db, auth: DriftAuthRepository(db, hasher: const PasswordHasher(iterations: 1)));
  });
  tearDown(() => db.close());

  /// Abre la pantalla encima de una raíz que guarda el resultado.
  Future<List<PasswordResetDone?>> open(WidgetTester tester, {IPasswordReset? reset, String email = ''}) async {
    final results = <PasswordResetDone?>[];
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async => results.add(await Navigator.push<PasswordResetDone>(
                  context,
                  MaterialPageRoute(builder: (_) => ForgotPasswordScreen(reset: reset, initialEmail: email)),
                )),
            child: const Text('login'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('login'));
    await tester.pumpAndSettle();
    return results;
  }

  testWidgets('email → código → contraseña nueva: vuelve al login con los datos', (tester) async {
    final reset = _FakeReset();
    final results = await open(tester, reset: reset, email: ' Ana@Mail.com ');

    await tester.tap(find.text('Mandarme el código'));
    await tester.pumpAndSettle();
    expect(reset.requested, ['ana@mail.com/es']);
    expect(find.textContaining('Si ana@mail.com tiene una cuenta'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('forgot-code')), '123456');
    await tester.enterText(find.byKey(const ValueKey('forgot-password')), 'nueva-clave-456');
    await tester.enterText(find.byKey(const ValueKey('forgot-confirm')), 'nueva-clave-456');
    await tester.tap(find.text('Cambiar la contraseña'));
    await tester.pumpAndSettle();

    expect(find.byType(ForgotPasswordScreen), findsNothing);
    expect(results.single?.email, 'ana@mail.com');
    expect(results.single?.password, 'nueva-clave-456');
  });

  testWidgets('código malo o contraseñas distintas: se queda y lo dice', (tester) async {
    final reset = _FakeReset();
    await open(tester, reset: reset, email: 'ana@mail.com');
    await tester.tap(find.text('Mandarme el código'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const ValueKey('forgot-code')), '999999');
    await tester.enterText(find.byKey(const ValueKey('forgot-password')), 'nueva-clave-456');
    await tester.enterText(find.byKey(const ValueKey('forgot-confirm')), 'otra-clave-789');
    await tester.tap(find.text('Cambiar la contraseña'));
    await tester.pumpAndSettle();
    expect(find.text('Las contraseñas no coinciden.'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('forgot-confirm')), 'nueva-clave-456');
    await tester.tap(find.text('Cambiar la contraseña'));
    await tester.pumpAndSettle();
    expect(find.text('El código no es válido o ya venció. Pedí uno nuevo.'), findsOneWidget);
    expect(find.byType(ForgotPasswordScreen), findsOneWidget);

    // Reenviar y cambiar de email.
    await tester.ensureVisible(find.text('Mandarme otro código'));
    await tester.tap(find.text('Mandarme otro código'));
    await tester.pumpAndSettle();
    expect(reset.requested, hasLength(2));
    await tester.ensureVisible(find.text('Usar otro email'));
    await tester.tap(find.text('Usar otro email'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('forgot-code')), findsNothing);
  });

  testWidgets('si el servidor no puede mandar mails, lo explica', (tester) async {
    await open(tester, reset: _FakeReset()..requestFailure = PasswordResetFailure.unavailable, email: 'ana@mail.com');
    await tester.tap(find.text('Mandarme el código'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('forgot-error')), findsOneWidget);
    expect(find.byKey(const ValueKey('forgot-code')), findsNothing);
  });

  testWidgets('sin servidor de cuentas explica por qué no se puede', (tester) async {
    await open(tester);
    expect(find.byKey(const ValueKey('forgot-no-server')), findsOneWidget);
    expect(find.text('Mandarme el código'), findsNothing);
  });
}
