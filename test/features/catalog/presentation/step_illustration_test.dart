import 'package:ar_makeup_app/app_services.dart';
import 'package:ar_makeup_app/features/ar/domain/recipe_presets.dart';
import 'package:ar_makeup_app/features/auth/data/drift_auth_repository.dart';
import 'package:ar_makeup_app/features/auth/domain/app_user.dart';
import 'package:ar_makeup_app/features/auth/domain/password_hasher.dart';
import 'package:ar_makeup_app/features/catalog/data/catalog_seed.dart';
import 'package:ar_makeup_app/features/catalog/domain/catalog_look.dart';
import 'package:ar_makeup_app/features/catalog/domain/preset_tutorials.dart';
import 'package:ar_makeup_app/features/catalog/presentation/step_by_step_screen.dart';
import 'package:ar_makeup_app/features/catalog/presentation/step_illustration.dart';
import 'package:ar_makeup_app/features/catalog/presentation/svg_path.dart';
import 'package:ar_makeup_app/l10n/app_localizations.dart';
import 'package:ar_makeup_app/shared/data/local_db/app_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../helpers/memory_database.dart';

void main() {
  group('parseSvgPath', () {
    test('entiende M, L, H, V, Q, C y Z', () {
      final path = parseSvgPath('M10 10 L20 10 H30 V40 Q30 50 20 50 C10 50 10 40 10 30 Z');
      final bounds = path.getBounds();
      expect(bounds.left, closeTo(10, 1e-6));
      expect(bounds.top, closeTo(10, 1e-6));
      expect(bounds.right, closeTo(30, 1e-6));
      expect(bounds.bottom, closeTo(50, 1));
    });

    test('pares después de M son líneas, con comas o espacios', () {
      expect(parseSvgPath('M0,0 10,0 10,10').getBounds(), const Rect.fromLTRB(0, 0, 10, 10));
    });

    test('lo que no entiende es un error', () {
      expect(() => parseSvgPath('10 10'), throwsFormatException);
      expect(() => parseSvgPath('M10'), throwsFormatException);
    });

    test('mirrorPath refleja sobre el centro y samplePath recorre el path', () {
      final mirrored = mirrorPath(parseSvgPath('M10 0 L40 0'), 200).getBounds();
      expect(mirrored.left, closeTo(160, 1e-6));
      expect(mirrored.right, closeTo(190, 1e-6));
      final samples = samplePath(parseSvgPath('M0 0 L100 0'), 5);
      expect(samples.map((p) => p.dx.round()), [0, 25, 50, 75, 100]);
    });
  });

  test('cada parte de los tutoriales tiene dibujo', () {
    for (final part in TutorialPart.values) {
      expect(StepIllustration.canDraw([part.name]), isTrue, reason: part.name);
    }
    expect(StepIllustration.canDraw(const ['desconocida']), isFalse);
    expect(StepIllustration.canDraw(const []), isFalse);
  });

  test('los pasos de los presets dicen sus partes y sobreviven al JSON', () {
    for (final presetId in PresetTutorials.presetIds) {
      final steps = PresetTutorials.stepsFor(presetId);
      final parts = PresetTutorials.partsFor(presetId);
      for (var i = 0; i < steps.length; i++) {
        expect(steps[i].parts, [for (final p in parts[i]) p.name], reason: '$presetId #$i');
        expect(TutorialStep.fromJson(steps[i].toJson())?.parts, steps[i].parts);
      }
    }
    expect(TutorialStep.fromJson({'title': 'viejo'})?.parts, isEmpty, reason: 'pasos viejos: sin partes');
  });

  test('SkinTone.rgbFor: un color por tono y Medium sin elegir', () {
    expect({for (final tone in SkinTone.values) SkinTone.rgbFor(tone)}, hasLength(4));
    expect(SkinTone.rgbFor(SkinTone.unset), SkinTone.rgbFor('Medium'));
  });

  testWidgets('se mueve en vueltas, se queda quieta a los 30 s y un toque la vuelve a mover', (tester) async {
    await tester.pumpWidget(const Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: SizedBox(
          width: 240,
          child: StepIllustration(parts: ['liner'], partColors: {}, skinRgb: 0xD29E7D),
        ),
      ),
    ));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pump(const Duration(seconds: 10));
    expect(tester.hasRunningAnimations, isTrue, reason: 'sigue en vueltas');
    await tester.pump(const Duration(seconds: 21));
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse, reason: 'quieta después de 30 s');
    await tester.tap(find.byType(StepIllustration));
    await tester.pump();
    expect(tester.hasRunningAnimations, isTrue, reason: 'el toque la vuelve a mover');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('sin animación si el sistema pide reducir el movimiento', (tester) async {
    await tester.pumpWidget(const MediaQuery(
      data: MediaQueryData(disableAnimations: true),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: StepIllustration(parts: ['lips'], partColors: {}, skinRgb: 0x4A2F1D),
      ),
    ));
    expect(tester.hasRunningAnimations, isFalse);
  });

  group('en el paso a paso', () {
    late AppDatabase db;
    setUp(() {
      GoogleFonts.config.allowRuntimeFetching = false;
      db = memoryDatabaseForWidgets(seed: CatalogSeed.insertPresets);
      AppServices.useForTesting(database: db, auth: DriftAuthRepository(db, hasher: const PasswordHasher(iterations: 1)));
    });
    tearDown(() => db.close());

    testWidgets('cada paso de un preset muestra su ilustración y la animación termina', (tester) async {
      final preset = RecipePresets.all.firstWhere((p) => p.id.startsWith('liner_'));
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: StepByStepScreen(lookId: CatalogSeed.idFor(preset.id)),
      ));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('step-illustration-0')), findsOneWidget);
      expect(find.byType(StepIllustration), findsOneWidget);
    });
  });
}
