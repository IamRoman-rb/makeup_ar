import 'dart:async';

import 'package:ar_makeup_app/features/age_guard/domain/age_guard.dart';
import 'package:ar_makeup_app/features/app_lock/domain/app_lock.dart';
import 'package:ar_makeup_app/features/app_lock/presentation/app_lock_controller.dart';
import 'package:ar_makeup_app/features/app_lock/presentation/app_lock_gate.dart';
import 'package:ar_makeup_app/features/ar/domain/i_makeup_renderer.dart';
import 'package:ar_makeup_app/features/ar/domain/makeup_recipe.dart';
import 'package:ar_makeup_app/features/ar/domain/recipe_adjustments.dart';
import 'package:ar_makeup_app/features/ar/domain/recipe_presets.dart';
import 'package:ar_makeup_app/features/ar/presentation/test_filter_view.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../app_lock/fakes.dart';

/// Renderer de prueba: registra lo que recibe la vista.
final class FakeRenderer implements IMakeupRenderer {
  FakeRenderer({this.available = true});

  final bool available;
  final List<MakeupRecipe?> recipes = [];
  final List<bool> landmarks = [];
  final List<bool> lightAdaptation = [];
  final List<bool> tracking = [];
  int starts = 0;
  int stops = 0;

  @override
  String? get unavailableReason => available ? null : 'prueba';

  @override
  Future<MakeupSurface?> start() async {
    starts++;
    return available ? const MakeupSurface(textureId: 3, width: 720, height: 1280) : null;
  }

  @override
  Future<void> applyRecipe(MakeupRecipe? recipe) async => recipes.add(recipe);

  @override
  Future<void> setShowLandmarks(bool show) async => landmarks.add(show);

  @override
  Future<void> setLightAdaptation(bool enabled) async => lightAdaptation.add(enabled);

  @override
  Future<void> setTrackingEnabled(bool enabled) async => tracking.add(enabled);

  int statsCalls = 0;

  /// La pantalla se está grabando (iOS).
  bool screenCaptured = false;

  @override
  Future<MakeupRendererStats> stats() async {
    statsCalls++;
    return MakeupRendererStats(
        renderFps: 28,
        tracking: FaceTrackingState.tracking,
        trackerHz: 14,
        landmarkMs: 21,
        screenCaptured: screenCaptured);
  }

  @override
  Future<void> stop() async => stops++;
}

/// Estimador de edad de prueba: devuelve las lecturas en orden (la última se repite).
final class FakeAgeEstimator implements IAgeEstimator {
  FakeAgeEstimator(this.readings, {this.available = true});

  final List<AgeReading> readings;
  final bool available;
  int calls = 0;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<AgeReading> estimate() async => readings[(calls++).clamp(0, readings.length - 1)];
}

void main() {
  const labels = TestFilterLabels(
    noFilter: 'Sin filtro',
    intensity: 'Intensidad',
    note: 'nota',
    showPoints: 'Ver puntos',
    compare: 'Comparar',
    matte: 'Mate',
    satin: 'Satinado',
    gloss: 'Brillo',
    shimmer: 'Shimmer',
    zoneAll: 'Todo',
    zoneLips: 'Labios',
    zoneEyes: 'Ojos',
    zoneCheeks: 'Mejillas',
    zoneSkin: 'Piel',
    unavailable: 'No disponible',
    screenCaptured: 'Cámara oculta',
  );

  testWidgets('iOS: con la pantalla grabándose tapa la cámara, también en el Espejo', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      final renderer = FakeRenderer();
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(body: TestFilterView(labels: labels, renderer: renderer, mirrorOnly: true)),
      ));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Cámara oculta'), findsNothing);

      renderer.screenCaptured = true;
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(find.text('Cámara oculta'), findsOneWidget);

      renderer.screenCaptured = false;
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(find.text('Cámara oculta'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  group('control de edad en vivo', () {
    const blockedLabels = TestFilterLabels(
      noFilter: 'Sin filtro',
      intensity: 'Intensidad',
      note: 'nota',
      showPoints: 'Ver puntos',
      compare: 'Comparar',
      matte: 'Mate',
      satin: 'Satinado',
      gloss: 'Brillo',
      shimmer: 'Shimmer',
      zoneAll: 'Todo',
      zoneLips: 'Labios',
      zoneEyes: 'Ojos',
      zoneCheeks: 'Mejillas',
      zoneSkin: 'Piel',
      unavailable: 'No disponible',
      ageBlocked: 'Podrías ser menor',
      ageBlockedBack: 'Volver',
    );
    const minor = AgeReading.ok(0.9, 0.4);
    const adult = AgeReading.ok(0.1, 0.4);

    testWidgets('3 de 5 lecturas de menor cierran la cámara y muestran el aviso', (tester) async {
      final renderer = FakeRenderer();
      final estimator = FakeAgeEstimator([adult, minor, minor, minor]);
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(body: TestFilterView(labels: blockedLabels, renderer: renderer, ageEstimator: estimator)),
      ));
      await tester.pumpAndSettle();
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(seconds: 4));
      }
      expect(find.text('Podrías ser menor'), findsNothing);
      expect(renderer.stops, 0);
      await tester.pump(const Duration(seconds: 4));
      await tester.pump();
      expect(find.text('Podrías ser menor'), findsOneWidget);
      expect(find.text('Volver'), findsOneWidget);
      expect(renderer.stops, 1);
      expect(find.byType(Texture), findsNothing);
      // Bloqueado: no pide más lecturas.
      await tester.pump(const Duration(seconds: 12));
      expect(estimator.calls, 4);
    });

    testWidgets('sin modelo deja de preguntar y el Espejo sigue sin tracker', (tester) async {
      final renderer = FakeRenderer();
      final estimator = FakeAgeEstimator(const [], available: false);
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: TestFilterView(labels: blockedLabels, renderer: renderer, ageEstimator: estimator, mirrorOnly: true)),
      ));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 20));
      expect(estimator.calls, 0);
      expect(renderer.tracking, isNot(contains(true)));
      expect(find.text('Podrías ser menor'), findsNothing);
    });

    testWidgets('lectura no_model en vivo también apaga el control', (tester) async {
      final estimator = FakeAgeEstimator([const AgeReading(AgeReadingStatus.noModel)]);
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(body: TestFilterView(labels: blockedLabels, renderer: FakeRenderer(), ageEstimator: estimator)),
      ));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 20));
      expect(estimator.calls, 1);
    });

    testWidgets('con modelo, el Espejo presta el tracker solo durante la lectura', (tester) async {
      final renderer = FakeRenderer();
      final estimator = FakeAgeEstimator([adult]);
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: TestFilterView(labels: blockedLabels, renderer: renderer, ageEstimator: estimator, mirrorOnly: true)),
      ));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 4));
      await tester.pump();
      expect(estimator.calls, 1);
      expect(renderer.tracking, containsAllInOrder([true, false]));
      expect(renderer.tracking.last, isFalse);
    });

    testWidgets('ageGuard: false no lee', (tester) async {
      final estimator = FakeAgeEstimator([minor]);
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: TestFilterView(labels: blockedLabels, renderer: FakeRenderer(), ageEstimator: estimator, ageGuard: false)),
      ));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 20));
      expect(estimator.calls, 0);
    });
  });

  testWidgets('Android: el Espejo no pide métricas (la sesión ya tiene FLAG_SECURE)', (tester) async {
    final renderer = FakeRenderer()..screenCaptured = true;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: TestFilterView(labels: labels, renderer: renderer, mirrorOnly: true)),
    ));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 3));
    expect(renderer.statsCalls, 0);
    expect(find.text('Cámara oculta'), findsNothing);
  });

  Widget app(IMakeupRenderer renderer, {VoidCallback? onUnavailable}) => MaterialApp(
        home: Scaffold(body: TestFilterView(labels: labels, renderer: renderer, onUnavailable: onUnavailable)),
      );

  Widget mirrorApp(IMakeupRenderer renderer, {required bool mirrorOnly}) => MaterialApp(
        home: Scaffold(body: TestFilterView(labels: labels, renderer: renderer, mirrorOnly: mirrorOnly)),
      );

  testWidgets('Espejo: sin tracker desde antes de abrir la cámara, sin receta ni controles', (tester) async {
    final renderer = FakeRenderer();
    await tester.pumpWidget(mirrorApp(renderer, mirrorOnly: true));
    await tester.pumpAndSettle();

    expect(renderer.starts, 1);
    expect(renderer.tracking, [false]);
    expect(renderer.recipes, isNotEmpty);
    expect(renderer.recipes.every((r) => r == null), isTrue);
    expect(find.byType(Texture), findsOneWidget);
    expect(find.text('Comparar'), findsNothing);
    expect(find.text('Intensidad'), findsNothing);
    await tester.pump(const Duration(seconds: 2));
    expect(find.textContaining('fps'), findsNothing);
  });

  testWidgets('Espejo -> filtro -> Espejo: misma sesión, conserva el look elegido', (tester) async {
    final renderer = FakeRenderer();
    await tester.pumpWidget(mirrorApp(renderer, mirrorOnly: false));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rojo clásico'));
    await tester.pumpAndSettle();
    expect(renderer.recipes.last?.lips?.color.toHex(), '#B3122D');

    await tester.pumpWidget(mirrorApp(renderer, mirrorOnly: true));
    await tester.pumpAndSettle();
    expect(renderer.tracking.last, isFalse);
    expect(renderer.recipes.last, isNull);
    expect(find.text('Rojo clásico'), findsNothing);

    await tester.pumpWidget(mirrorApp(renderer, mirrorOnly: false));
    await tester.pumpAndSettle();
    expect(renderer.tracking.last, isTrue);
    expect(renderer.recipes.last?.lips?.color.toHex(), '#B3122D');
    expect(renderer.starts, 1, reason: 'alternar no reabre la cámara');
    expect(renderer.stops, 0);
  });

  testWidgets('controls: intensity muestra solo el slider, sin otros filtros ni zonas', (tester) async {
    final renderer = FakeRenderer();
    final red = RecipePresets.byId('classic_red').recipe;
    final look = TestFilterOption(id: 'look-1', label: 'Mi look', recipe: red);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: TestFilterView(
          labels: labels,
          renderer: renderer,
          options: [look],
          initialOptionId: look.id,
          controls: TestFilterControls.intensity,
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(renderer.recipes.last?.lips?.color.toHex(), '#B3122D');
    expect(find.byType(Slider), findsOneWidget);
    expect(find.text('Comparar'), findsOneWidget);
    expect(find.text('Mi look'), findsNothing);
    expect(find.text('Sin filtro'), findsNothing);
    expect(find.text('Labios'), findsNothing);
    expect(find.text('Ver puntos'), findsNothing);
    expect(find.text('Mate'), findsNothing);

    // El slider sigue escalando el look.
    tester.widget<Slider>(find.byType(Slider)).onChanged?.call(0.5);
    await tester.pumpAndSettle();
    expect(renderer.recipes.last?.lips?.opacity, closeTo((red.lips?.opacity ?? 0) * 0.5, 1e-9));
  });

  testWidgets('controls: none no muestra controles abajo; comparar sigue', (tester) async {
    final renderer = FakeRenderer();
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: TestFilterView(labels: labels, renderer: renderer, controls: TestFilterControls.none)),
    ));
    await tester.pumpAndSettle();
    expect(renderer.recipes.last, isNotNull);
    expect(find.byType(Slider), findsNothing);
    expect(find.text('Sin filtro'), findsNothing);
    expect(find.text('Labios'), findsNothing);
    expect(find.text('Comparar'), findsOneWidget);
  });

  testWidgets('showStats: false oculta el FPS y no pide métricas; comparar sigue', (tester) async {
    final renderer = FakeRenderer();
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: TestFilterView(labels: labels, renderer: renderer, showStats: false)),
    ));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));
    expect(find.textContaining('fps'), findsNothing);
    expect(find.text('Comparar'), findsOneWidget);
    expect(renderer.statsCalls, 0);
  });

  test('las opciones son "sin filtro" + los presets, con su color', () {
    final options = TestFilterOption.fromPresets('Sin filtro');
    expect(options.first.color, isNull);
    expect(options.length, RecipePresets.all.length + 1);
    expect(options.skip(1).every((o) => o.color != null), isTrue);
    final red = options.firstWhere((o) => o.id == 'classic_red');
    expect(red.color?.toHex(), '#B3122D');
  });

  testWidgets('inicia el renderer y manda el primer preset completo', (tester) async {
    final renderer = FakeRenderer();
    await tester.pumpWidget(app(renderer));
    await tester.pumpAndSettle();

    expect(renderer.starts, 1);
    expect(find.byType(Texture), findsOneWidget);
    final natural = RecipePresets.all.first.recipe;
    final sent = renderer.recipes.last;
    expect(sent?.name, natural.name);
    expect(sent?.lips?.color.toHex(), natural.lips?.color.toHex());
    expect(sent?.cheeks?.opacity, natural.cheeks?.opacity);
    expect(sent?.eyes?.shadow?.length, natural.eyes?.shadow?.length);
    expect(find.textContaining('28 fps'), findsNothing);  // el timer de métricas todavía no corrió
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('28 fps'), findsOneWidget);
    expect(find.textContaining('14 Hz'), findsOneWidget);
    // Desmontar detiene el timer y el renderer.
    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    expect(renderer.stops, 1);
  });

  testWidgets('zona, acabado, intensidad, comparar y "sin filtro"', (tester) async {
    final renderer = FakeRenderer();
    await tester.pumpWidget(app(renderer));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Rojo clásico'));
    await tester.pumpAndSettle();
    expect(renderer.recipes.last?.lips?.color.toHex(), '#B3122D');
    expect(renderer.recipes.last?.eyes?.liner, isNotNull);

    await tester.tap(find.text('Ojos'));
    await tester.pumpAndSettle();
    expect(renderer.recipes.last?.lips, isNull);
    expect(renderer.recipes.last?.eyes?.liner, isNotNull);
    expect(find.text('Brillo'), findsNothing);  // sin labios no hay acabado

    await tester.tap(find.text('Labios'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Brillo'));
    await tester.pumpAndSettle();
    expect(renderer.recipes.last?.lips?.finish, LipFinish.gloss);
    expect(renderer.recipes.last?.eyes, isNull);

    final slider = tester.widget<Slider>(find.byType(Slider));
    slider.onChanged?.call(0.5);
    await tester.pumpAndSettle();
    expect(renderer.recipes.last?.lips?.opacity, closeTo(0.85 * 0.5, 1e-9));

    final gesture = await tester.startGesture(tester.getCenter(find.text('Comparar')));
    await tester.pumpAndSettle();
    expect(renderer.recipes.last, isNull);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(renderer.recipes.last?.lips?.opacity, closeTo(0.425, 1e-9));

    await tester.tap(find.text('Sin filtro'));
    await tester.pumpAndSettle();
    expect(renderer.recipes.last, isNull);
    expect(find.byType(Slider), findsNothing);
  });

  group('botón de comparar', () {
    Future<void> phone(WidgetTester tester) async {
      // Pantalla del E20 en dp (720 × 1600 px a 2x).
      tester.view.physicalSize = const Size(720, 1600);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
    }

    Widget intensityApp(IMakeupRenderer renderer, {Widget? action, ValueListenable<double>? covered}) => MaterialApp(
          home: Scaffold(
            body: TestFilterView(
              labels: labels,
              renderer: renderer,
              options: [TestFilterOption(id: 'red', label: 'Rojo', recipe: RecipePresets.byId('classic_red').recipe)],
              controls: TestFilterControls.intensity,
              bottomAction: action,
              coveredBottom: covered,
            ),
          ),
        );

    testWidgets('abajo a la derecha, encima del slider, con área táctil de 48 dp', (tester) async {
      await phone(tester);
      await tester.pumpWidget(intensityApp(FakeRenderer()));
      await tester.pumpAndSettle();
      final button = tester.getRect(find.byKey(const ValueKey('filter-compare')));
      final slider = tester.getRect(find.byType(Slider));
      final screen = tester.getRect(find.byType(TestFilterView));
      expect(button.bottom, lessThanOrEqualTo(slider.top), reason: 'no tapa el slider');
      expect(button.top, greaterThan(screen.height * 0.75), reason: 'en el cuarto de abajo, al alcance del pulgar');
      expect(screen.right - button.right, closeTo(12, 0.5));
      expect(button.height, greaterThanOrEqualTo(48));
      expect(button.width, greaterThanOrEqualTo(48));
      final semantics = tester.getSemantics(find.byKey(const ValueKey('filter-compare')));
      expect(semantics.label, 'Comparar');
    });

    testWidgets('si el sistema cancela el toque, vuelve el look', (tester) async {
      final renderer = FakeRenderer();
      await tester.pumpWidget(intensityApp(renderer));
      await tester.pumpAndSettle();
      final gesture = await tester.startGesture(tester.getCenter(find.byKey(const ValueKey('filter-compare'))));
      await tester.pumpAndSettle();
      expect(renderer.recipes.last, isNull);
      await gesture.cancel();
      await tester.pumpAndSettle();
      expect(renderer.recipes.last?.lips?.color.toHex(), '#B3122D');
    });

    testWidgets('la acción de quien monta la vista va en la misma fila, sin taparse', (tester) async {
      await phone(tester);
      var tapped = 0;
      await tester.pumpWidget(intensityApp(
        FakeRenderer(),
        action: FilledButton(onPressed: () => tapped++, child: const Text('Guíame')),
      ));
      await tester.pumpAndSettle();
      final action = tester.getRect(find.byType(FilledButton));
      final button = tester.getRect(find.byKey(const ValueKey('filter-compare')));
      expect(action.right, lessThan(button.left));
      expect(action.bottom, closeTo(button.bottom, 0.5));
      expect(button.bottom, lessThanOrEqualTo(tester.getRect(find.byType(Slider)).top));
      await tester.tap(find.text('Guíame'));
      expect(tapped, 1);
    });

    testWidgets('con un panel que tapa abajo, va encima y lo sigue', (tester) async {
      await phone(tester);
      final covered = ValueNotifier(0.3);
      addTearDown(covered.dispose);
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: TestFilterView(
            labels: labels,
            renderer: FakeRenderer(),
            controls: TestFilterControls.none,
            coveredBottom: covered,
          ),
        ),
      ));
      await tester.pumpAndSettle();
      final height = tester.getRect(find.byType(TestFilterView)).height;
      Rect button() => tester.getRect(find.byKey(const ValueKey('filter-compare')));
      expect(button().bottom, closeTo(height * 0.7 - 12, 0.5));
      covered.value = 0.12;
      await tester.pump();
      expect(button().bottom, closeTo(height * 0.88 - 12, 0.5));
      // Panel casi hasta arriba: el botón no se va de la vista.
      covered.value = 1;
      await tester.pump();
      expect(button().top, greaterThanOrEqualTo(0));
    });
  });

  testWidgets('"ver puntos" prende los landmarks', (tester) async {
    final renderer = FakeRenderer();
    await tester.pumpWidget(app(renderer));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ver puntos'));
    await tester.pumpAndSettle();
    expect(renderer.landmarks, [true]);
    await tester.tap(find.text('Ver puntos'));
    await tester.pumpAndSettle();
    expect(renderer.landmarks, [true, false]);
  });

  testWidgets('sin maquillaje disponible muestra el aviso y avisa a quien la monta', (tester) async {
    final renderer = FakeRenderer(available: false);
    var unavailable = 0;
    await tester.pumpWidget(app(renderer, onUnavailable: () => unavailable++));
    await tester.pumpAndSettle();
    expect(find.text('No disponible'), findsOneWidget);
    expect(find.byType(Texture), findsNothing);
    expect(unavailable, 1);
    expect(renderer.recipes, isEmpty);
  });

  testWidgets('las opciones extra van después de los presets', (tester) async {
    final renderer = FakeRenderer();
    final extra = TestFilterOption(id: 'x', label: 'Prueba', recipe: MakeupRecipe(name: 'Prueba'));
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: TestFilterView(labels: labels, renderer: renderer, extraOptions: [extra])),
    ));
    await tester.pumpAndSettle();
    // La lista de looks se construye a demanda: hay que desplazarla.
    // Se fija el Scrollable una vez: al desplazar, "Natural" sale de pantalla.
    final looks = tester.widget<Scrollable>(
      find.ancestor(of: find.text('Natural'), matching: find.byType(Scrollable)).first,
    );
    await tester.scrollUntilVisible(find.text('Prueba'), 200, scrollable: find.byWidget(looks));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Prueba'));
    await tester.pumpAndSettle();
    expect(renderer.recipes.last?.name, 'Prueba');
  });

  testWidgets('el chip de luz adaptada solo aparece con su etiqueta y la apaga', (tester) async {
    final renderer = FakeRenderer();
    await tester.pumpWidget(app(renderer));
    await tester.pumpAndSettle();
    expect(find.text('Luz adaptada'), findsNothing);

    const withLight = TestFilterLabels(
      noFilter: 'Sin filtro',
      intensity: 'Intensidad',
      note: 'nota',
      showPoints: 'Ver puntos',
      compare: 'Comparar',
      matte: 'Mate',
      satin: 'Satinado',
      gloss: 'Brillo',
      shimmer: 'Shimmer',
      zoneAll: 'Todo',
      zoneLips: 'Labios',
      zoneEyes: 'Ojos',
      zoneCheeks: 'Mejillas',
      zoneSkin: 'Piel',
      unavailable: 'No disponible',
      lightAdaptation: 'Luz adaptada',
    );
    final other = FakeRenderer();
    // Otra key: si no, Flutter reusa el State anterior (y su renderer).
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: TestFilterView(key: const ValueKey('luz'), labels: withLight, renderer: other)),
    ));
    await tester.pumpAndSettle();
    // La fila de chips se desplaza: se trae el chip a la vista antes de tocarlo.
    await tester.ensureVisible(find.text('Luz adaptada'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Luz adaptada'));
    await tester.pumpAndSettle();
    expect(other.lightAdaptation, [false]);
  });

  testWidgets('opciones propias: la edición en vivo se manda y la elección se conserva', (tester) async {
    final renderer = FakeRenderer();
    final red = RecipePresets.byId('classic_red').recipe;
    final selected = <String>[];
    Widget view(List<TestFilterOption> options) => MaterialApp(
          home: Scaffold(
            body: TestFilterView(
              labels: labels,
              renderer: renderer,
              options: options,
              initialOptionId: 'b',
              onOptionSelected: (option) => selected.add(option.id),
            ),
          ),
        );
    final a = TestFilterOption(id: 'a', label: 'A', recipe: MakeupRecipe(name: 'A', lips: red.lips));
    final b = TestFilterOption(id: 'b', label: 'B', recipe: MakeupRecipe(name: 'B', lips: red.lips));
    await tester.pumpWidget(view([a, b]));
    await tester.pumpAndSettle();
    expect(renderer.recipes.last?.name, 'B');  // initialOptionId
    expect(find.text('Rojo clásico'), findsNothing);  // sin presets

    // La opción elegida cambió de receta (edición): se vuelve a mandar.
    final edited = TestFilterOption(id: 'b', label: 'B2', recipe: MakeupRecipe(name: 'B2', lips: red.lips));
    await tester.pumpWidget(view([a, edited]));
    await tester.pumpAndSettle();
    expect(renderer.recipes.last?.name, 'B2');

    await tester.tap(find.text('A'));
    await tester.pumpAndSettle();
    expect(selected, ['a']);
    expect(renderer.recipes.last?.name, 'A');
    // Si la elegida desaparece, vuelve a initialOptionId.
    await tester.pumpWidget(view([edited]));
    await tester.pumpAndSettle();
    expect(renderer.recipes.last?.name, 'B2');
  });

  test('etiqueta del tracker según su estado', () {
    expect(trackerLabel(MakeupRendererStats.empty), 'Tracker: iniciando…');
    expect(trackerLabel(const MakeupRendererStats(tracking: FaceTrackingState.loading)), 'Tracker: cargando modelos…');
    expect(trackerLabel(const MakeupRendererStats(tracking: FaceTrackingState.searching)), 'Tracker: buscando cara…');
    expect(
      trackerLabel(const MakeupRendererStats(tracking: FaceTrackingState.tracking, trackerHz: 14.6, landmarkMs: 21.2)),
      'Tracker: 15 Hz · 21 ms',
    );
  });

  test('las zonas tienen etiqueta', () {
    expect(MakeupZone.values.map(labels.zone).toSet().length, MakeupZone.values.length);
  });

  group('bloqueo con el bloqueo del teléfono', () {
    const texts = AppLockTexts(cameraReason: 'abrir cámara', cameraLocked: 'Cámara bloqueada', unlock: 'Desbloquear');

    Future<AppLockController> loaded(FakeAuthenticator auth, {bool? saved}) async {
      var now = DateTime(2026, 12, 3, 12);
      final lock = AppLockController(MemoryLockStore(saved), auth, clock: () => now);
      await lock.load();
      // La app ya está desbloqueada (la compuerta) hace rato: solo cuenta el
      // pedido de la cámara.
      if (lock.locked) {
        auth.results.insert(0, DeviceAuthResult.success);
        await lock.unlock('app');
        auth.calls = 0;
        auth.reasons.clear();
      }
      now = now.add(const Duration(minutes: 1));
      return lock;
    }

    Widget lockedApp(AppLockController lock, FakeRenderer renderer) => MaterialApp(
          home: Scaffold(
            body: AppLockScope(
              controller: lock,
              texts: texts,
              child: TestFilterView(labels: labels, renderer: renderer, ageGuard: false),
            ),
          ),
        );

    testWidgets('pide el desbloqueo antes de abrir la cámara', (tester) async {
      final auth = FakeAuthenticator([DeviceAuthResult.success]);
      final renderer = FakeRenderer();
      await tester.pumpWidget(lockedApp(await loaded(auth), renderer));
      await tester.pumpAndSettle();
      expect(auth.reasons, ['abrir cámara']);
      expect(renderer.starts, 1);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('si cancela la cámara no arranca; el botón reintenta', (tester) async {
      final auth = FakeAuthenticator([DeviceAuthResult.canceled, DeviceAuthResult.success]);
      final renderer = FakeRenderer();
      await tester.pumpWidget(lockedApp(await loaded(auth), renderer));
      await tester.pumpAndSettle();
      expect(renderer.starts, 0);
      expect(find.byKey(const ValueKey('camera-locked')), findsOneWidget);

      await tester.tap(find.text('Desbloquear'));
      await tester.pumpAndSettle();
      expect(auth.calls, 2);
      expect(renderer.starts, 1);
      expect(find.byKey(const ValueKey('camera-locked')), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('el diálogo desmonta la cámara: al volver no se pide de nuevo', (tester) async {
      // Lo que pasaba en el E20: el diálogo del sistema pasa la app a
      // inactiva, la pantalla desmonta la cámara y la vuelve a montar.
      final auth = FakeAuthenticator([]);
      final lock = await loaded(auth);
      final dialog = Completer<DeviceAuthResult>();
      auth.next = dialog.future;
      final renderer = FakeRenderer();
      await tester.pumpWidget(lockedApp(lock, renderer));
      await tester.pump();
      // Diálogo abierto: la pantalla desmonta la cámara; la persona desbloquea.
      await tester.pumpWidget(const SizedBox());
      dialog.complete(DeviceAuthResult.success);
      await tester.pumpAndSettle();
      await tester.pumpWidget(lockedApp(lock, renderer));
      await tester.pumpAndSettle();
      expect(auth.calls, 1);
      expect(renderer.starts, 1);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('después de cancelar, volver a montar no reabre el diálogo (se puede volver atrás)', (tester) async {
      final auth = FakeAuthenticator([DeviceAuthResult.canceled, DeviceAuthResult.success]);
      final lock = await loaded(auth);
      final renderer = FakeRenderer();
      await tester.pumpWidget(lockedApp(lock, renderer));
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(lockedApp(lock, renderer));
      await tester.pumpAndSettle();
      expect(auth.calls, 1);
      expect(find.byKey(const ValueKey('camera-locked')), findsOneWidget);

      await tester.tap(find.text('Desbloquear'));
      await tester.pumpAndSettle();
      expect(auth.calls, 2);
      expect(renderer.starts, 1);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('con el ajuste apagado no pide nada', (tester) async {
      final auth = FakeAuthenticator([]);
      final renderer = FakeRenderer();
      await tester.pumpWidget(lockedApp(await loaded(auth, saved: false), renderer));
      await tester.pumpAndSettle();
      expect(auth.calls, 0);
      expect(renderer.starts, 1);
      await tester.pumpWidget(const SizedBox());
    });
    testWidgets('si la app se bloquea con la cámara abierta la cierra y al desbloquear vuelve', (tester) async {
      var now = DateTime(2026, 12, 3, 12);
      // App, cámara y la vuelta después del bloqueo.
      final auth = FakeAuthenticator(List.filled(3, DeviceAuthResult.success, growable: true));
      final lock = AppLockController(MemoryLockStore(null), auth, clock: () => now);
      await lock.load();
      await lock.unlock('r');
      final renderer = FakeRenderer();
      await tester.pumpWidget(lockedApp(lock, renderer));
      await tester.pumpAndSettle();
      expect(renderer.starts, 1);

      lock.didPause();
      now = now.add(const Duration(minutes: 1));
      lock.didResume();
      await tester.pumpAndSettle();
      expect(lock.locked, isTrue);
      expect(renderer.stops, 1);
      expect(find.byType(Texture), findsNothing);

      // La app se desbloquea (la compuerta): la cámara vuelve sin pedir de nuevo.
      final calls = auth.calls;
      await lock.unlock('r');
      await tester.pumpAndSettle();
      expect(auth.calls, calls + 1);
      expect(renderer.starts, 2);
      expect(find.byType(Texture), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  });
}
