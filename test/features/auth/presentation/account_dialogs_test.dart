import 'package:ar_makeup_app/features/auth/domain/auth_server.dart';
import 'package:ar_makeup_app/features/auth/presentation/migrate_account_dialog.dart';
import 'package:ar_makeup_app/features/profile/presentation/account_settings_screen.dart';
import 'package:ar_makeup_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Abre [dialog] con un botón y guarda lo que devuelve en [result].
Widget _host(Widget dialog, void Function(Object?) result) => MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async => result(await showDialog<Object?>(context: context, builder: (_) => dialog)),
          child: const Text('abrir'),
        ),
      ),
    );

void main() {
  testWidgets('migración: valida la contraseña nueva y devuelve lo completado', (tester) async {
    Object? result;
    await tester.pumpWidget(_host(const MigrateAccountDialog(needs: MigrationNeeds(newPassword: true, identity: false)), (r) => result = r));
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('migrate-birth-date')), findsNothing);
    await tester.enterText(find.byKey(const ValueKey('migrate-password')), 'corta1');
    await tester.tap(find.byKey(const ValueKey('migrate-submit')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('migrate-error')), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('migrate-password')), 'nueva12345');
    await tester.tap(find.byKey(const ValueKey('migrate-submit')));
    await tester.pumpAndSettle();
    expect(result, (newPassword: 'nueva12345', birthDate: null));
  });

  testWidgets('migración sin fecha de nacimiento: la pide (y no pide DNI)', (tester) async {
    await tester.pumpWidget(_host(const MigrateAccountDialog(needs: MigrationNeeds(newPassword: false, identity: true)), (_) {}));
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('migrate-password')), findsNothing);
    expect(find.text('DNI'), findsNothing);
    expect(find.byKey(const ValueKey('migrate-birth-date')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('migrate-submit')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('migrate-error')), findsOneWidget);
  });

  testWidgets('borrar una cuenta con VIP vigente avisa que deja de funcionar, sin enlaces', (tester) async {
    await tester.pumpWidget(_host(DeleteAccountDialog(askPassword: true, vipUntil: DateTime(2027, 3, 1)), (_) {}));
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    final warning = find.byKey(const ValueKey('delete-vip-warning'));
    expect(warning, findsOneWidget);
    expect(tester.widget<Text>(warning).data, contains('dalo de baja donde lo contrataste'));
    expect(tester.widget<Text>(warning).data, isNot(contains('http')));
  });

  testWidgets('borrar una cuenta sin VIP no muestra el aviso', (tester) async {
    await tester.pumpWidget(_host(const DeleteAccountDialog(askPassword: true), (_) {}));
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('delete-vip-warning')), findsNothing);
  });

  testWidgets('borrar con cuentas en el servidor: sin contraseña no se puede confirmar', (tester) async {
    Object? result;
    await tester.pumpWidget(_host(const DeleteAccountDialog(askPassword: true), (r) => result = r));
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    final confirm = find.byKey(const ValueKey('delete-confirm'));
    expect(tester.widget<ElevatedButton>(confirm).onPressed, isNull);
    await tester.enterText(find.byKey(const ValueKey('delete-password')), 'secreta1234');
    await tester.pump();
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    expect(result, (password: 'secreta1234'));
  });

  testWidgets('borrar sin servidor: no pide contraseña', (tester) async {
    Object? result;
    await tester.pumpWidget(_host(const DeleteAccountDialog(askPassword: false), (r) => result = r));
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('delete-password')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('delete-confirm')));
    await tester.pumpAndSettle();
    expect(result, (password: null));
  });
}
