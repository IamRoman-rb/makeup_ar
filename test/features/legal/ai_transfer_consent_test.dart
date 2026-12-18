import 'dart:io';

import 'package:ar_makeup_app/features/legal/data/server_ai_transfer_consent.dart';
import 'package:ar_makeup_app/features/legal/domain/ai_transfer_consent.dart';
import 'package:ar_makeup_app/features/legal/domain/policy_consent.dart';
import 'package:ar_makeup_app/features/legal/presentation/ai_transfer_consent_dialog.dart';
import 'package:ar_makeup_app/l10n/app_localizations.dart';
import 'package:ar_makeup_app/shared/data/ai_server_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUp(() => GoogleFonts.config.allowRuntimeFetching = false);

  group('ServerAiTransferConsent', () {
    late List<({String method, String path, Map<String, Object?>? body, String? bearer})> calls;

    ServerAiTransferConsent consent(AiHttpResponse response) {
      calls = [];
      final client = AiServerClient(Uri.parse('http://127.0.0.1:8790'), transport: (method, uri, {body, bearer, required timeout}) async {
        calls.add((method: method, path: uri.path, body: body, bearer: bearer));
        return response;
      });
      return ServerAiTransferConsent(client, <T>(call) => call('ga_1'));
    }

    test('lee nunca, dado y retirado', () async {
      expect(await consent(const AiHttpResponse(200, {'ai': null})).status(), AiTransferStatus.never);
      expect(
        await consent(const AiHttpResponse(200, {'ai': {'status': 'granted', 'version': 'v1', 'at': '2026-12-17T10:00:00Z'}}))
            .status(),
        AiTransferStatus.granted,
      );
      expect(await consent(const AiHttpResponse(200, {'ai': {'status': 'withdrawn'}})).status(), AiTransferStatus.withdrawn);
      expect((calls.single.method, calls.single.path, calls.single.bearer), ('GET', '/v1/account/consents/ai', 'ga_1'));
    });

    test('dar manda la versión; retirar es DELETE', () async {
      final c = consent(const AiHttpResponse(200, {'ai': {'status': 'granted', 'version': 'v1'}}));
      await c.grant(' v1 ');
      expect(calls.last.method, 'POST');
      expect(calls.last.body, {'version': 'v1'});
      await c.withdraw();
      expect(calls.last.method, 'DELETE');
    });

    test('sin red: PolicyConsentException offline', () async {
      final client = AiServerClient(Uri.parse('http://127.0.0.1:8790'),
          transport: (method, uri, {body, bearer, required timeout}) async => throw const SocketException('sin red'));
      final c = ServerAiTransferConsent(client, <T>(call) => call('ga_1'));
      await expectLater(
        c.status(),
        throwsA(isA<PolicyConsentException>().having((e) => e.failure, 'failure', PolicyConsentFailure.offline)),
      );
    });
  });

  group('AiTransferConsentDialog', () {
    Future<List<bool?>> open(WidgetTester tester, Future<void> Function() onGrant) async {
      final results = <bool?>[];
      // Tamaño de teléfono: el diálogo es largo.
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async =>
                results.add(await showDialog<bool>(context: context, builder: (_) => AiTransferConsentDialog(onGrant: onGrant))),
            child: const Text('abrir'),
          ),
        ),
      ));
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
      return results;
    }

    testWidgets('explica a quién se manda, la casilla empieza sin marcar y sin marcarla no se acepta', (tester) async {
      var grants = 0;
      final results = await open(tester, () async => grants++);
      expect(find.textContaining('Anthropic, PBC'), findsOneWidget);
      expect(find.textContaining('Estados Unidos'), findsWidgets);
      expect(tester.widget<CheckboxListTile>(find.byKey(const ValueKey('ai-consent-check'))).value, isFalse);
      expect(tester.widget<FilledButton>(find.byKey(const ValueKey('ai-consent-accept'))).onPressed, isNull);

      await tester.ensureVisible(find.byKey(const ValueKey('ai-consent-check')));
      await tester.tap(find.byKey(const ValueKey('ai-consent-check')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('ai-consent-accept')));
      await tester.pumpAndSettle();
      expect(grants, 1);
      expect(results, [true]);
    });

    testWidgets('"Ahora no" no lo registra', (tester) async {
      var grants = 0;
      final results = await open(tester, () async => grants++);
      await tester.tap(find.byKey(const ValueKey('ai-consent-decline')));
      await tester.pumpAndSettle();
      expect(grants, 0);
      expect(results, [false]);
    });

    testWidgets('si el servidor falla, se queda abierto y lo dice', (tester) async {
      await open(tester, () async => throw const PolicyConsentException(PolicyConsentFailure.offline));
      await tester.ensureVisible(find.byKey(const ValueKey('ai-consent-check')));
      await tester.tap(find.byKey(const ValueKey('ai-consent-check')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('ai-consent-accept')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('ai-consent')), findsOneWidget);
      expect(find.textContaining('No pudimos comprobar tu consentimiento'), findsOneWidget);
    });
  });
}
