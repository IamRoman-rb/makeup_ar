// Auditoría de accesibilidad por pantalla (docs/compliance/ACCESSIBILITY.md):
// área táctil de 48 dp, etiqueta en todo lo tocable, contraste WCAG del texto
// y nada que desborde. Se corre en español e inglés a 360 dp de ancho (E20).
import 'package:ar_makeup_app/features/coach/domain/coach_assistant.dart';
import 'package:ar_makeup_app/features/coach/presentation/coach_ask_sheet.dart';
import 'package:ar_makeup_app/app_services.dart';
import 'package:ar_makeup_app/features/age_guard/domain/age_guard.dart';
import 'package:ar_makeup_app/features/age_guard/presentation/age_scan_screen.dart';
import 'package:ar_makeup_app/features/app_lock/presentation/app_lock_gate.dart';
import 'package:ar_makeup_app/features/ar/domain/recipe_presets.dart';
import 'package:ar_makeup_app/features/ar/presentation/camera_screen.dart';
import 'package:ar_makeup_app/features/ar/presentation/test_filter_view.dart';
import 'package:ar_makeup_app/features/auth/data/drift_auth_repository.dart';
import 'package:ar_makeup_app/features/auth/domain/app_user.dart';
import 'package:ar_makeup_app/features/auth/domain/password_hasher.dart';
import 'package:ar_makeup_app/features/auth/presentation/login_screen.dart';
import 'package:ar_makeup_app/features/auth/presentation/signup_screen.dart';
import 'package:ar_makeup_app/features/catalog/data/catalog_seed.dart';
import 'package:ar_makeup_app/features/catalog/presentation/catalog_screen.dart';
import 'package:ar_makeup_app/features/catalog/presentation/filter_editor_screen.dart';
import 'package:ar_makeup_app/features/catalog/presentation/saved_looks_screen.dart';
import 'package:ar_makeup_app/features/catalog/presentation/step_by_step_screen.dart';
import 'package:ar_makeup_app/features/coach/domain/coach.dart';
import 'package:ar_makeup_app/features/coach/presentation/coach_screen.dart';
import 'package:ar_makeup_app/features/legal/domain/legal_document.dart';
import 'package:ar_makeup_app/features/legal/presentation/legal_document_screen.dart';
import 'package:ar_makeup_app/features/legal/presentation/privacy_center_screen.dart';
import 'package:ar_makeup_app/features/my_looks/presentation/my_looks_screen.dart';
import 'package:ar_makeup_app/features/profile/presentation/account_settings_screen.dart';
import 'package:ar_makeup_app/features/profile/presentation/edit_profile_screen.dart';
import 'package:ar_makeup_app/features/profile/presentation/language_screen.dart';
import 'package:ar_makeup_app/features/profile/presentation/profile_screen.dart';
import 'package:ar_makeup_app/features/studio/data/local_recipe_generator.dart';
import 'package:ar_makeup_app/features/studio/domain/image_look.dart';
import 'package:ar_makeup_app/features/studio/domain/oklab.dart';
import 'package:ar_makeup_app/features/studio/presentation/studio_screen.dart';
import 'package:ar_makeup_app/features/vip/presentation/manage_subscription_screen.dart';
import 'package:ar_makeup_app/features/vip/presentation/vip_paywall_screen.dart';
import 'package:ar_makeup_app/l10n/app_localizations.dart';
import 'package:ar_makeup_app/shared/data/local_db/app_database.dart';
import 'package:ar_makeup_app/shared/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import '../features/ar/presentation/test_filter_view_test.dart' show FakeRenderer;
import '../helpers/memory_database.dart';

final class _NoFaceAgeEstimator implements IAgeEstimator {
  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<AgeReading> estimate() async => const AgeReading(AgeReadingStatus.noFace);
}

final class _NoFaceSampler implements ICoachSampler {
  @override
  Future<LookMeasurements> sample() async => const LookMeasurements(status: PhotoLookStatus.noFace);
}

/// Cara sin maquillaje con todas las regiones a la vista: las zonas medidas
/// dan "falta" (aparece "Pasar").
final class _BareFaceSampler implements ICoachSampler {
  static const _skin = LookRegion(valid: true, color: Oklab(0.72, 0.035, 0.05), coverage: 0.9);

  @override
  Future<LookMeasurements> sample() async => LookMeasurements(
        status: PhotoLookStatus.ok,
        eyeDistancePx: 220,
        skin: _skin,
        lips: const LookRegion(valid: true, color: Oklab(0.62, 0.08, 0.05), coverage: 0.9),
        cheeks: _skin,
        cheekSkin: _skin,
        eyeSkin: _skin,
        eyeRegions: const [_skin, _skin, _skin, _skin, _skin],
      );
}

final class _SilentVoice implements ICoachVoice {
  @override
  Future<bool> speak(String text, {required String locale}) async => true;

  @override
  Future<void> stop() async {}

  @override
  Future<void> release() async {}
}

TestFilterOption _look() =>
    TestFilterOption(id: 'look', label: RecipePresets.all.first.recipe.name, recipe: RecipePresets.all.first.recipe);

void main() {
  late AppDatabase db;
  late DriftAuthRepository auth;

  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    db = memoryDatabaseForWidgets(seed: CatalogSeed.insertPresets);
    auth = DriftAuthRepository(db, hasher: const PasswordHasher(iterations: 1));
    AppServices.useForTesting(database: db, auth: auth);
  });
  tearDown(() => db.close());

  String uid() => auth.currentUser?.id ?? 'sin-sesion';

  // La primera cuenta es admin: el catálogo muestra también el lápiz.
  final screens = <String, Widget Function()>{
    'login': () => const LoginScreen(),
    'registro': () => const SignUpScreen(),
    'verificación de edad': () => AgeScanScreen(estimator: _NoFaceAgeEstimator(), renderer: FakeRenderer()),
    'bloqueo de la app': () => Builder(builder: (context) {
          final l10n = AppLocalizations.of(context)!;
          return AppLockScreen(
              title: l10n.appLockTitle, message: l10n.appLockMessage, unlockLabel: l10n.appLockUnlock, onUnlock: () {});
        }),
    'preguntas a la guía': () => Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: CoachAskSheet(
              assistant: _SilentAssistant(),
              conversation: [
                const CoachChatMessage.user('¿Cuánto rubor me pongo?'),
                const CoachChatMessage.assistant('Poco: dos toques en la parte alta del pómulo y difuminá hacia la sien.'),
              ],
              locale: 'es',
              look: const {},
              state: () => const {},
              onReply: (_) {},
              onStopSpeaking: () {},
              listener: _SilentListener(),
            ),
          ),
        ),
    'catálogo': () => const CatalogScreen(),
    'guardados': () => const SavedLooksScreen(),
    'pasos': () => StepByStepScreen(lookId: CatalogSeed.idFor(RecipePresets.all.first.id)),
    'perfil': () => const ProfileScreen(),
    'editar perfil': () => const EditProfileScreen(),
    'cuenta': () => const AccountSettingsScreen(),
    'idioma': () => const LanguageScreen(),
    'privacidad': () => const PrivacyCenterScreen(),
    'documento legal': () => LegalDocumentScreen(
          kind: LegalDocumentKind.privacy,
          loader: (_) async => '# Política\n\n## Datos\n\nTexto de prueba.\n\n- Un punto',
        ),
    'suscripción': () => ManageSubscriptionScreen(loadManagementUrl: () async => null, isApple: false),
    'paywall': () => const VipPaywallScreen(),
    'espejo': () => CameraScreen(renderer: FakeRenderer()),
    'probar look': () => CameraScreen(renderer: FakeRenderer(), initialLook: _look()),
    'guía': () => CoachScreen(look: _look(), renderer: FakeRenderer(), sampler: _NoFaceSampler(), voice: _SilentVoice()),
    'guía sin motor': () => CoachScreen(
          look: _look(),
          renderer: FakeRenderer(available: false),
          sampler: _NoFaceSampler(),
          voice: _SilentVoice(),
        ),
    'studio': () => StudioScreen(
          generator: const LocalRecipeGenerator(),
          repository: AppServices.studioLooks(uid()),
          renderer: FakeRenderer(),
        ),
    'mis looks': () => MyLooksScreen(
          repository: AppServices.aiLooks(uid()),
          generator: const LocalRecipeGenerator(),
          onTryOn: (_) {},
        ),
    'editor de looks': () => const FilterEditorScreen(),
  };

  // La guía en marcha: el paso manual con "Hecho" y, después, una zona
  // medida con "Pasar" y la fila de fichas de todas las fases.
  // Cada pantalla en los dos modos del tema (día y noche), con el tema real.
  final variants = [
    for (final (mode, theme) in [('día', AppTheme.light()), ('noche', AppTheme.dark())])
      for (final locale in const ['es', 'en']) (mode: mode, theme: theme, locale: locale),
  ];

  for (final (:mode, :theme, :locale) in variants) {
    testWidgets('guía en marcha ($locale, $mode): cumple las guías de accesibilidad', (tester) async {
      tester.view.physicalSize = const Size(720, 2800);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(MaterialApp(
        theme: theme,
        locale: Locale(locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: CoachScreen(look: _look(), renderer: FakeRenderer(), sampler: _BareFaceSampler(), voice: _SilentVoice()),
      ));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('coach-skip')));
      for (var i = 0; i < 5; i++) {
        await tester.pump();
      }

      Future<void> check() async {
        expect(tester.takeException(), isNull, reason: 'nada desborda ni falla al dibujar');
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }

      expect(find.byKey(const ValueKey('coach-manual-done')), findsOneWidget);
      await check();
      // "Hecho" hasta llegar a una zona medida.
      while (find.byKey(const ValueKey('coach-manual-done')).evaluate().isNotEmpty) {
        await tester.tap(find.byKey(const ValueKey('coach-manual-done')));
        for (var i = 0; i < 5; i++) {
          await tester.pump();
        }
      }
      expect(find.byKey(const ValueKey('coach-skip-zone')), findsOneWidget);
      await check();

      semantics.dispose();
      await tester.pumpWidget(const SizedBox());
    });
  }

  for (final (:mode, :theme, :locale) in variants) {
    for (final MapEntry(key: name, value: build) in screens.entries) {
      testWidgets('$name ($locale, $mode): cumple las guías de accesibilidad', (tester) async {
        // Ancho del E20 (720 px a 2x); alto de sobra para revisar toda la pantalla.
        tester.view.physicalSize = const Size(720, 2800);
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        final semantics = tester.ensureSemantics();

        await tester.runAsync(
          () => auth.signUp(email: 'ana@mail.com', password: 'secreta', profile: const UserProfile(name: 'Ana')),
        );
        await tester.pumpWidget(MaterialApp(
          theme: theme,
          locale: Locale(locale),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: build(),
        ));
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        expect(tester.takeException(), isNull, reason: 'nada desborda ni falla al dibujar');
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));

        semantics.dispose();
        // Cierra los streams de drift y los timers de la pantalla.
        await tester.pumpWidget(const SizedBox());
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      });
    }
  }
}

final class _SilentAssistant implements ICoachAssistant {
  @override
  Future<CoachAnswer> ask({
    required String locale,
    required Map<String, Object?> look,
    required Map<String, Object?> state,
    required List<CoachChatMessage> messages,
  }) async =>
      const CoachAnswer.failed(CoachAskFailure.offline);
}

final class _SilentListener implements ICoachListener {
  @override
  Future<CoachHeard> listen({required String locale}) async => const CoachHeard(CoachListenStatus.canceled);

  @override
  Future<void> cancel() async {}
}
