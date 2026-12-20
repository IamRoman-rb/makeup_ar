// Capturas para App Store Connect (iPhone 6,3" e iPad 13"), en español, con
// las fuentes de la marca y la plataforma iOS (sin VIP ni Guíame, como la
// versión 1.0 de iOS). Renderiza las pantallas reales con el tema real; no
// usa el teléfono.
//
// Uso: flutter test tool/screenshots/store_shots_test.dart --dart-define=SHOTS_DIR=<carpeta>
// No corre en `flutter test` (está fuera de test/).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:ar_makeup_app/app_services.dart';
import 'package:ar_makeup_app/features/ar/domain/recipe_presets.dart';
import 'package:ar_makeup_app/features/auth/data/drift_auth_repository.dart';
import 'package:ar_makeup_app/features/auth/domain/app_user.dart';
import 'package:ar_makeup_app/features/auth/domain/password_hasher.dart';
import 'package:ar_makeup_app/features/catalog/data/catalog_seed.dart';
import 'package:ar_makeup_app/features/catalog/presentation/catalog_screen.dart';
import 'package:ar_makeup_app/features/catalog/presentation/step_by_step_screen.dart';
import 'package:ar_makeup_app/features/profile/presentation/profile_screen.dart';
import 'package:ar_makeup_app/l10n/app_localizations.dart';
import 'package:ar_makeup_app/shared/data/local_db/app_database.dart';
import 'package:ar_makeup_app/shared/theme/app_theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../test/helpers/memory_database.dart';

const _shotsDir = String.fromEnvironment('SHOTS_DIR');

/// Fuentes de la marca empaquetadas, con los nombres de familia de google_fonts.
Future<void> _loadFonts() async {
  final sdk = Platform.environment['FLUTTER_ROOT'] ?? r'C:\flutter';
  Future<ByteData> read(String path) async => ByteData.sublistView(await File(path).readAsBytes());
  String file(String base, FontWeight w) => switch (w.value) {
        >= 700 => '$base-Bold.ttf',
        600 => '$base-SemiBold.ttf',
        500 => '$base-Medium.ttf',
        _ => '$base-Regular.ttf',
      };
  for (final weight in const [FontWeight.w400, FontWeight.w500, FontWeight.w600, FontWeight.w700]) {
    for (final (base, style) in [
      ('Inter', GoogleFonts.inter(fontWeight: weight)),
      ('PlayfairDisplay', GoogleFonts.playfairDisplay(fontWeight: weight)),
    ]) {
      final family = style.fontFamily;
      if (family == null || family.isEmpty) continue;
      await (FontLoader(family)..addFont(read('assets/google_fonts/${file(base, weight)}'))).load();
    }
  }
  await (FontLoader('Inter')..addFont(read('assets/google_fonts/Inter-Regular.ttf'))).load();
  await (FontLoader('Playfair Display')..addFont(read('assets/google_fonts/PlayfairDisplay-Bold.ttf'))).load();
  await (FontLoader('MaterialIcons')
        ..addFont(read('$sdk/bin/cache/artifacts/material_fonts/materialicons-regular.otf')))
      .load();
}

String _idOf(String presetPrefix) =>
    CatalogSeed.idFor(RecipePresets.all.firstWhere((p) => p.id.startsWith(presetPrefix), orElse: () => RecipePresets.all.first).id);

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
    // ignore: invalid_use_of_visible_for_testing_member
    AppServices.useForTesting(database: db, auth: auth);
  });
  tearDown(() => db.close());

  // (nombre, tema, pantalla, veces que se toca "Siguiente")
  final screens = <(String, ThemeData Function(), Widget Function(), int)>[
    ('01_catalogo', AppTheme.light, () => const CatalogScreen(), 0),
    ('02_pasos_dia', AppTheme.light, () => StepByStepScreen(lookId: _idOf('day_rose')), 3),
    ('03_pasos_noche', AppTheme.dark, () => StepByStepScreen(lookId: _idOf('night_smoky')), 2),
    ('04_catalogo_noche', AppTheme.dark, () => const CatalogScreen(), 0),
    ('05_perfil', AppTheme.light, () => const ProfileScreen(), 0),
  ];
  final devices = <(String, Size, double)>[
    ('iphone_1206x2622', const Size(1206, 2622), 3),
    ('ipad_2064x2752', const Size(2064, 2752), 2),
  ];

  for (final (device, size, dpr) in devices) {
    for (final (name, theme, build, nexts) in screens) {
      testWidgets('$device $name', (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
        // Los tests pintan las sombras como bordes negros: acá se quieren reales.
        debugDisableShadows = false;
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = dpr;
        addTearDown(tester.view.reset);
        await tester.runAsync(
          () => auth.signUp(
            email: 'ana@mail.com',
            password: 'secreta1234',
            profile: UserProfile(name: 'Ana', birthDate: DateTime(1990, 5, 4)),
          ),
        );
        final boundary = GlobalKey();
        await tester.pumpWidget(RepaintBoundary(
          key: boundary,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: theme(),
            locale: const Locale('es'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: build(),
          ),
        ));
        // Las portadas (webp) se decodifican fuera del reloj falso.
        for (var i = 0; i < 12; i++) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
          await tester.pump(const Duration(milliseconds: 100));
        }
        final images = find.byType(Image).evaluate().toList();
        for (final e in images) {
          final widget = e.widget;
          if (widget is Image) {
            await tester.runAsync(() => precacheImage(widget.image, e));
          }
        }
        for (var i = 0; i < nexts; i++) {
          await tester.tap(find.text('Siguiente'));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 600));
        }
        await tester.pump(const Duration(milliseconds: 500));
        tester.takeException();

        final render = boundary.currentContext?.findRenderObject();
        if (_shotsDir.isNotEmpty && render is RenderRepaintBoundary) {
          await tester.runAsync(() async {
            final image = await render.toImage(pixelRatio: dpr);
            final png = await image.toByteData(format: ui.ImageByteFormat.png);
            image.dispose();
            if (png != null) {
              await File('$_shotsDir/${device}_$name.png').writeAsBytes(png.buffer.asUint8List());
            }
          });
        }

        await tester.pumpWidget(const SizedBox());
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        debugDefaultTargetPlatformOverride = null;
        debugDisableShadows = true;
      });
    }
  }
}
