// Hoja de contacto de las pantallas en día y noche, sin teléfono (no captura
// nada del dispositivo: renderiza las pantallas con el tema real).
//
// Uso: flutter test tool/screenshots/screens_test.dart --dart-define=SHOTS_DIR=<carpeta>
//
// Las fuentes de la marca (Inter, Playfair) se reemplazan por Roboto del SDK
// de Flutter con los mismos nombres de familia: sirve para revisar colores y
// disposición, no la tipografía. No corre en `flutter test` (está fuera de test/).
import 'dart:io';
import 'dart:ui' as ui;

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
import 'package:ar_makeup_app/features/catalog/presentation/step_by_step_screen.dart';
import 'package:ar_makeup_app/features/coach/domain/coach.dart';
import 'package:ar_makeup_app/features/coach/presentation/coach_screen.dart';
import 'package:ar_makeup_app/features/my_looks/presentation/my_looks_screen.dart';
import 'package:ar_makeup_app/features/profile/presentation/account_settings_screen.dart';
import 'package:ar_makeup_app/features/profile/presentation/edit_profile_screen.dart';
import 'package:ar_makeup_app/features/profile/presentation/profile_screen.dart';
import 'package:ar_makeup_app/features/studio/data/local_recipe_generator.dart';
import 'package:ar_makeup_app/features/studio/domain/image_look.dart';
import 'package:ar_makeup_app/features/studio/domain/oklab.dart';
import 'package:ar_makeup_app/features/studio/presentation/studio_screen.dart';
import 'package:ar_makeup_app/features/vip/presentation/vip_paywall_screen.dart';
import 'package:ar_makeup_app/l10n/app_localizations.dart';
import 'package:ar_makeup_app/shared/data/local_db/app_database.dart';
import 'package:ar_makeup_app/shared/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../test/features/ar/presentation/test_filter_view_test.dart' show FakeRenderer;
import '../../test/helpers/memory_database.dart';

const _shotsDir = String.fromEnvironment('SHOTS_DIR');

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

/// Roboto del SDK con los nombres de familia que usa google_fonts.
Future<void> _loadFonts() async {
  final sdk = Platform.environment['FLUTTER_ROOT'] ?? r'C:\flutter';
  final fonts = '$sdk/bin/cache/artifacts/material_fonts';
  Future<ByteData> read(String name) async => ByteData.sublistView(await File('$fonts/$name').readAsBytes());
  final regular = await read('roboto-regular.ttf');
  final medium = await read('roboto-medium.ttf');
  final bold = await read('roboto-bold.ttf');
  final families = <String>{};
  for (final weight in FontWeight.values) {
    families
      ..add(GoogleFonts.inter(fontWeight: weight).fontFamily ?? '')
      ..add(GoogleFonts.playfairDisplay(fontWeight: weight).fontFamily ?? '');
  }
  families
    ..remove('')
    ..addAll(['Roboto', 'Inter', 'Playfair Display']);
  for (final family in families) {
    final data = family.contains('Bold') || family.contains('Black') || family.contains('700') || family.contains('800')
        ? bold
        : family.contains('Medium') || family.contains('SemiBold') || family.contains('500') || family.contains('600')
            ? medium
            : regular;
    await (FontLoader(family)..addFont(Future.value(data))).load();
  }
  await (FontLoader('MaterialIcons')..addFont(read('materialicons-regular.otf'))).load();
}

void main() {
  late AppDatabase db;
  late DriftAuthRepository auth;

  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await _loadFonts();
  });
  setUp(() {
    db = memoryDatabaseForWidgets(seed: CatalogSeed.insertPresets);
    auth = DriftAuthRepository(db, hasher: const PasswordHasher(iterations: 1));
    // Es un test (fuera de test/ para no correr en la suite).
    // ignore: invalid_use_of_visible_for_testing_member
    AppServices.useForTesting(database: db, auth: auth);
  });
  tearDown(() => db.close());

  String uid() => auth.currentUser?.id ?? 'sin-sesion';

  final screens = <String, Widget Function()>{
    'login': () => const LoginScreen(),
    'registro': () => const SignUpScreen(),
    'catalogo': () => const CatalogScreen(),
    'pasos': () => StepByStepScreen(lookId: CatalogSeed.idFor(RecipePresets.all.first.id)),
    'perfil': () => const ProfileScreen(),
    'editar_perfil': () => const EditProfileScreen(),
    'ajustes': () => const AccountSettingsScreen(),
    'vip': () => const VipPaywallScreen(),
    'espejo': () => CameraScreen(renderer: FakeRenderer()),
    'probar_look': () => CameraScreen(renderer: FakeRenderer(), initialLook: _look()),
    'guia': () => CoachScreen(look: _look(), renderer: FakeRenderer(), sampler: _BareFaceSampler(), voice: _SilentVoice()),
    'studio': () => StudioScreen(
          generator: const LocalRecipeGenerator(),
          repository: AppServices.studioLooks(uid()),
          renderer: FakeRenderer(),
        ),
    'mis_looks': () => MyLooksScreen(
          repository: AppServices.aiLooks(uid()),
          generator: const LocalRecipeGenerator(),
          onTryOn: (_) {},
        ),
    'editor': () => const FilterEditorScreen(),
  };

  for (final (mode, theme) in [('dia', AppTheme.light()), ('noche', AppTheme.dark())]) {
    for (final MapEntry(key: name, value: build) in screens.entries) {
      testWidgets('$name $mode', (tester) async {
        // Pantalla del E20: 360 × 800 dp a 2x.
        tester.view.physicalSize = const Size(720, 1600);
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        await tester.runAsync(
          () => auth.signUp(email: 'ana@mail.com', password: 'secreta', profile: const UserProfile(name: 'Ana')),
        );
        final boundary = GlobalKey();
        await tester.pumpWidget(RepaintBoundary(
          key: boundary,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: theme,
            locale: const Locale('es'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: build(),
          ),
        ));
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        // La guía: empezar sin referencia para ver una indicación con consejo.
        final skip = find.byKey(const ValueKey('coach-skip'));
        if (skip.evaluate().isNotEmpty) {
          await tester.tap(skip);
          for (var i = 0; i < 6; i++) {
            await tester.pump();
          }
          while (find.byKey(const ValueKey('coach-manual-done')).evaluate().isNotEmpty) {
            await tester.tap(find.byKey(const ValueKey('coach-manual-done')));
            for (var i = 0; i < 6; i++) {
              await tester.pump();
            }
          }
        }
        tester.takeException();

        final render = boundary.currentContext?.findRenderObject();
        if (_shotsDir.isNotEmpty && render is RenderRepaintBoundary) {
          await tester.runAsync(() async {
            final image = await render.toImage(pixelRatio: 2);
            final png = await image.toByteData(format: ui.ImageByteFormat.png);
            image.dispose();
            if (png != null) {
              await File('$_shotsDir/${mode}_$name.png').writeAsBytes(png.buffer.asUint8List());
            }
          });
        }

        await tester.pumpWidget(const SizedBox());
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      });
    }
  }
}
