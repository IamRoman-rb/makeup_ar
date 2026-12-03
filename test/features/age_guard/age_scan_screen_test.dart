import 'package:ar_makeup_app/features/age_guard/domain/age_guard.dart';
import 'package:ar_makeup_app/features/age_guard/presentation/age_scan_screen.dart';
import 'package:ar_makeup_app/features/ar/domain/i_makeup_renderer.dart';
import 'package:ar_makeup_app/features/ar/domain/makeup_recipe.dart';
import 'package:ar_makeup_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final class _Renderer implements IMakeupRenderer {
  int stops = 0;

  @override
  String? get unavailableReason => null;
  @override
  Future<MakeupSurface?> start() async => const MakeupSurface(textureId: 1, width: 720, height: 1280);
  @override
  Future<void> applyRecipe(MakeupRecipe? recipe) async {}
  @override
  Future<void> setShowLandmarks(bool show) async {}
  @override
  Future<void> setLightAdaptation(bool enabled) async {}
  @override
  Future<void> setTrackingEnabled(bool enabled) async {}
  @override
  Future<MakeupRendererStats> stats() async => MakeupRendererStats.empty;
  @override
  Future<void> stop() async => stops++;
}

final class _Estimator implements IAgeEstimator {
  _Estimator(this.readings, {this.available = true});

  final List<AgeReading> readings;
  final bool available;
  int calls = 0;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<AgeReading> estimate() async => readings[(calls++).clamp(0, readings.length - 1)];
}

void main() {
  const tick = Duration(seconds: 3);

  /// Abre el escaneo desde un botón y deja el resultado en [result].
  Future<List<AgeVerificationOutcome?>> pumpScan(WidgetTester tester, IAgeEstimator estimator,
      {_Renderer? renderer}) async {
    final result = <AgeVerificationOutcome?>[];
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async => result.add(await Navigator.push<AgeVerificationOutcome>(
            context,
            MaterialPageRoute(builder: (_) => AgeScanScreen(estimator: estimator, renderer: renderer ?? _Renderer())),
          )),
          child: const Text('abrir'),
        ),
      ),
    ));
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    return result;
  }

  testWidgets('consentimiento, 5 lecturas y vuelve "adulta"; la cámara se cierra', (tester) async {
    final renderer = _Renderer();
    final estimator = _Estimator([const AgeReading.ok(0.1, 0.4)]);
    final result = await pumpScan(tester, estimator, renderer: renderer);
    expect(find.text('Acepto, empezar'), findsOneWidget);
    expect(estimator.calls, 0); // nada antes de aceptar
    await tester.tap(find.text('Acepto, empezar'));
    await tester.pumpAndSettle();
    expect(find.text('Leyendo… 0 de 5'), findsOneWidget);
    for (var i = 0; i < 5; i++) {
      await tester.pump(tick);
    }
    await tester.pumpAndSettle();
    expect(result, [AgeVerificationOutcome.adult]);
    expect(renderer.stops, 1);
  });

  testWidgets('mediana sobre el umbral: "puede ser menor"', (tester) async {
    final result = await pumpScan(tester, _Estimator([const AgeReading.ok(0.8, 0.4)]));
    await tester.tap(find.text('Acepto, empezar'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 5; i++) {
      await tester.pump(tick);
    }
    await tester.pumpAndSettle();
    expect(result, [AgeVerificationOutcome.possibleMinor]);
  });

  testWidgets('sin cara vence el tiempo y se puede reintentar; cancelar devuelve null', (tester) async {
    final result = await pumpScan(tester, _Estimator([const AgeReading(AgeReadingStatus.noFace)]));
    await tester.tap(find.text('Acepto, empezar'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 9; i++) {
      await tester.pump(tick);
    }
    await tester.pumpAndSettle();
    expect(find.text('Reintentar'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(result, [null]);
  });

  testWidgets('run sin estimador no muestra nada y devuelve unavailable', (tester) async {
    late BuildContext context;
    await tester.pumpWidget(MaterialApp(home: Builder(builder: (c) {
      context = c;
      return const SizedBox();
    })));
    final outcome = await AgeScanScreen.run(context, estimator: _Estimator(const [], available: false));
    expect(outcome, AgeVerificationOutcome.unavailable);
  });
}
