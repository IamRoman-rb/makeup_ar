import 'package:ar_makeup_app/app_services.dart';
import 'package:ar_makeup_app/features/ar/domain/recipe_presets.dart';
import 'package:ar_makeup_app/features/ar/presentation/camera_screen.dart';
import 'package:ar_makeup_app/features/ar/presentation/test_filter_view.dart';
import 'package:ar_makeup_app/features/auth/data/drift_auth_repository.dart';
import 'package:ar_makeup_app/features/auth/domain/password_hasher.dart';
import 'package:ar_makeup_app/features/catalog/data/catalog_seed.dart';
import 'package:ar_makeup_app/features/catalog/presentation/catalog_screen.dart';
import 'package:ar_makeup_app/features/catalog/presentation/step_by_step_screen.dart';
import 'package:ar_makeup_app/l10n/app_localizations.dart';
import 'package:ar_makeup_app/shared/data/local_db/app_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../helpers/memory_database.dart';
import '../../ar/presentation/test_filter_view_test.dart' show FakeRenderer;

/// Volver del tutorial abierto desde el espejo: vuelve al espejo con el mismo
/// look, no al catálogo.
void main() {
  late AppDatabase db;
  final preset = RecipePresets.all.first;
  final lookId = CatalogSeed.idFor(preset.id);
  final look = TestFilterOption(id: 'look-$lookId', label: preset.recipe.name, recipe: preset.recipe);

  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    db = memoryDatabaseForWidgets(seed: CatalogSeed.insertPresets);
    AppServices.useForTesting(database: db, auth: DriftAuthRepository(db, hasher: const PasswordHasher(iterations: 1)));
  });
  tearDown(() => db.close());

  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
  }

  /// Raíz "catálogo" (un botón) → espejo con el look → "Ver tutorial".
  Future<List<FakeRenderer>> openTutorialFromMirror(WidgetTester tester) async {
    final renderers = <FakeRenderer>[];
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              key: const ValueKey('fake-catalog'),
              onPressed: () => Navigator.of(context).push(lookCameraRoute(lookId, look, renderer: () {
                final renderer = FakeRenderer();
                renderers.add(renderer);
                return renderer;
              })),
              child: const Text('catálogo'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.byKey(const ValueKey('fake-catalog')));
    await settle(tester);
    expect(find.byType(CameraScreen), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('camera-open-tutorial')));
    await settle(tester);
    expect(find.byType(StepByStepScreen), findsOneWidget);
    expect(find.byType(CameraScreen), findsNothing, reason: 'el tutorial libera la cámara');
    return renderers;
  }

  Future<void> expectBackInMirror(WidgetTester tester, List<FakeRenderer> renderers) async {
    expect(find.byType(StepByStepScreen), findsNothing);
    expect(find.byType(CameraScreen), findsOneWidget, reason: 'vuelve al espejo, no al catálogo');
    expect(renderers, hasLength(2));
    expect(renderers.last.recipes.last?.name, preset.recipe.name, reason: 'con el mismo look puesto');
    // Y desde el espejo, atrás sí vuelve al catálogo.
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.byKey(const ValueKey('fake-catalog')), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await settle(tester);
  }

  testWidgets('la flecha del tutorial vuelve al espejo con el mismo look', (tester) async {
    final renderers = await openTutorialFromMirror(tester);
    await tester.tap(find.byTooltip('Atrás'));
    await settle(tester);
    await expectBackInMirror(tester, renderers);
  });

  testWidgets('el atrás del sistema también vuelve al espejo', (tester) async {
    final renderers = await openTutorialFromMirror(tester);
    final handled = await tester.binding.handlePopRoute();
    expect(handled, isTrue);
    await settle(tester);
    await expectBackInMirror(tester, renderers);
  });

  testWidgets('sin onBack (desde los guardados) la flecha cierra el tutorial', (tester) async {
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => StepByStepScreen(lookId: lookId))),
          child: const Text('guardados'),
        ),
      ),
    ));
    await tester.tap(find.text('guardados'));
    await settle(tester);
    await tester.tap(find.byTooltip('Atrás'));
    await settle(tester);
    expect(find.byType(StepByStepScreen), findsNothing);
    expect(find.text('guardados'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await settle(tester);
  });
}
