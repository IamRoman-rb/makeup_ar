// Auditoría de accesibilidad por pantalla (docs/compliance/ACCESSIBILITY.md):
// área táctil de 48 dp, etiqueta en todo lo tocable, contraste WCAG del texto
// y nada que desborde. Se corre en español e inglés a 360 dp de ancho (E20).
import 'package:ar_makeup_app/app_services.dart';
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
import 'package:ar_makeup_app/features/studio/presentation/studio_screen.dart';
import 'package:ar_makeup_app/features/vip/presentation/manage_subscription_screen.dart';
import 'package:ar_makeup_app/features/vip/presentation/vip_paywall_screen.dart';
import 'package:ar_makeup_app/l10n/app_localizations.dart';
import 'package:ar_makeup_app/shared/data/local_db/app_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import '../features/ar/presentation/test_filter_view_test.dart' show FakeRenderer;
import '../helpers/memory_database.dart';

final class _NoFaceSampler implements ICoachSampler {
  @override
  Future<LookMeasurements> sample() async => const LookMeasurements(status: PhotoLookStatus.noFace);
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

  for (final locale in const ['es', 'en']) {
    for (final MapEntry(key: name, value: build) in screens.entries) {
      testWidgets('$name ($locale): cumple las guías de accesibilidad', (tester) async {
        // Ancho del E20 (720 px a 2x); alto de sobra para revisar toda la pantalla.
        tester.view.physicalSize = const Size(720, 2800);
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        final semantics = tester.ensureSemantics();

        await tester.runAsync(
          () => auth.signUp(email: 'ana@mail.com', password: 'secreta', profile: const UserProfile(name: 'Ana')),
        );
        await tester.pumpWidget(MaterialApp(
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
