import 'package:ar_makeup_app/app_services.dart';
import 'package:ar_makeup_app/features/auth/data/drift_auth_repository.dart';
import 'package:ar_makeup_app/features/auth/domain/app_user.dart';
import 'package:ar_makeup_app/features/auth/domain/password_hasher.dart';
import 'package:ar_makeup_app/features/catalog/data/catalog_seed.dart';
import 'package:ar_makeup_app/features/catalog/presentation/catalog_screen.dart';
import 'package:ar_makeup_app/features/legal/domain/legal_info.dart';
import 'package:ar_makeup_app/features/legal/domain/policy_consent.dart';
import 'package:ar_makeup_app/l10n/app_localizations.dart';
import 'package:ar_makeup_app/shared/data/local_db/app_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../helpers/memory_database.dart';

final class _FakeConsent implements IPolicyConsent {
  AcceptedPolicy? current;
  final List<String> acceptedVersions = [];
  PolicyConsentFailure? failNextAccept;

  @override
  Future<AcceptedPolicy?> accepted() async => current;

  @override
  Future<AcceptedPolicy> accept(String version) async {
    final failure = failNextAccept;
    failNextAccept = null;
    if (failure != null) throw PolicyConsentException(failure);
    acceptedVersions.add(version);
    return current = AcceptedPolicy(version: version, acceptedAt: DateTime.now());
  }
}

void main() {
  late AppDatabase db;
  late DriftAuthRepository auth;
  late _FakeConsent consent;
  const v2 = 'v2.0 - 2027-01-10';

  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    db = memoryDatabaseForWidgets(seed: CatalogSeed.insertPresets);
    auth = DriftAuthRepository(db, hasher: const PasswordHasher(iterations: 1));
    consent = _FakeConsent()..current = AcceptedPolicy(version: 'v1.0 - 2026-12-15', acceptedAt: DateTime(2026, 12, 15));
    AppServices.useForTesting(database: db, auth: auth, policyConsent: consent, legalInfo: const LegalInfo(policyVersion: v2));
  });
  tearDown(() => db.close());

  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
  }

  Future<void> signUpAndOpenCatalog(WidgetTester tester) async {
    await tester.runAsync(() async {
      await auth.signUp(email: 'ana@mail.com', password: 'secreta1234', profile: UserProfile(name: 'Ana', birthDate: DateTime(1990, 5, 4)));
      await AppServices.checkPolicyConsent();
    });
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const CatalogScreen(),
    ));
    await settle(tester);
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await settle(tester);
  }

  testWidgets('versión nueva: el aviso no se cierra con atrás y aceptar la registra', (tester) async {
    await signUpAndOpenCatalog(tester);
    expect(find.byKey(const ValueKey('policy-update')), findsOneWidget);
    expect(find.textContaining(v2), findsOneWidget);

    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.byKey(const ValueKey('policy-update')), findsOneWidget, reason: 'atrás no lo cierra');

    // Dos casillas sin marcar: sin las dos no se puede aceptar.
    final accept = find.byKey(const ValueKey('policy-update-accept'));
    expect(tester.widget<FilledButton>(accept).onPressed, isNull);
    await tester.tap(find.byKey(const ValueKey('policy-update-terms')));
    await tester.pump();
    expect(tester.widget<FilledButton>(accept).onPressed, isNull, reason: 'falta la política');
    await tester.tap(find.byKey(const ValueKey('policy-update-privacy')));
    await tester.pump();

    // Sin red: se queda y lo dice.
    consent.failNextAccept = PolicyConsentFailure.offline;
    await tester.tap(find.byKey(const ValueKey('policy-update-accept')));
    await settle(tester);
    expect(find.byKey(const ValueKey('policy-update-error')), findsOneWidget);
    expect(consent.acceptedVersions, isEmpty);

    await tester.tap(find.byKey(const ValueKey('policy-update-accept')));
    await settle(tester);
    expect(find.byKey(const ValueKey('policy-update')), findsNothing);
    expect(consent.acceptedVersions, [v2]);
    expect(AppServices.policyUpdatePending.value, isFalse);
    await close(tester);
  });

  testWidgets('se pueden leer la política y los términos desde el aviso', (tester) async {
    await signUpAndOpenCatalog(tester);
    await tester.tap(find.text('Política de privacidad'));
    await settle(tester);
    expect(find.byKey(const ValueKey('policy-update')), findsNothing, reason: 'la política tapa el aviso');
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.byKey(const ValueKey('policy-update')), findsOneWidget);
    await close(tester);
  });

  testWidgets('ya aceptó la versión vigente: no hay aviso', (tester) async {
    consent.current = AcceptedPolicy(version: v2, acceptedAt: DateTime(2027, 1, 10));
    await signUpAndOpenCatalog(tester);
    expect(find.byKey(const ValueKey('policy-update')), findsNothing);
    await close(tester);
  });
}
