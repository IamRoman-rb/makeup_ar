import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ar_makeup_app/features/ar/domain/makeup_recipe.dart';
import 'package:ar_makeup_app/features/ar/presentation/test_filter_view.dart';
import 'package:ar_makeup_app/features/coach/domain/coach.dart';
import 'package:ar_makeup_app/features/coach/presentation/coach_screen.dart';
import 'package:ar_makeup_app/features/studio/domain/image_look.dart';
import 'package:ar_makeup_app/features/studio/domain/oklab.dart';
import 'package:ar_makeup_app/l10n/app_localizations.dart';

import '../../ar/presentation/test_filter_view_test.dart' show FakeRenderer;

const _skin = Oklab(0.72, 0.035, 0.05);
const _naturalLip = Oklab(0.62, 0.08, 0.05);
const _red = RecipeColor(0xB3122D);

LookRegion _region(Oklab color) => LookRegion(valid: true, color: color, coverage: 0.9);

LookMeasurements _face(Oklab lips) => LookMeasurements(
      status: PhotoLookStatus.ok,
      eyeDistancePx: 220,
      skin: _region(_skin),
      lips: _region(lips),
    );

Oklab _painted(double amount) {
  final c = Oklab.fromColor(_red);
  return Oklab(
    _naturalLip.l + (c.l - _naturalLip.l) * amount,
    _naturalLip.a + (c.a - _naturalLip.a) * amount,
    _naturalLip.b + (c.b - _naturalLip.b) * amount,
  );
}

final class _FakeSampler implements ICoachSampler {
  _FakeSampler(this.results);

  final List<LookMeasurements> results;
  int calls = 0;

  @override
  Future<LookMeasurements> sample() async {
    final result = results[calls < results.length ? calls : results.length - 1];
    calls++;
    return result;
  }
}

/// Cada muestra queda pendiente hasta que el test la completa.
final class _GateSampler implements ICoachSampler {
  final List<Completer<LookMeasurements>> pending = [];

  @override
  Future<LookMeasurements> sample() {
    final completer = Completer<LookMeasurements>();
    pending.add(completer);
    return completer.future;
  }
}

final class _FakeVoice implements ICoachVoice {
  final List<String> spoken = [];
  int stops = 0;
  int releases = 0;
  bool available = true;

  /// El motor de voz no contesta nunca (servicio colgado).
  bool hang = false;

  @override
  Future<bool> speak(String text, {required String locale}) {
    spoken.add(text);
    return hang ? Completer<bool>().future : Future.value(available);
  }

  @override
  Future<void> stop() async => stops++;

  @override
  Future<void> release() async => releases++;
}

TestFilterOption _look({MakeupRecipe? recipe}) => TestFilterOption(
      id: 'look-1',
      label: 'Rojo',
      recipe: recipe ?? MakeupRecipe(name: 'Rojo', lips: const LipsSpec(color: _red, opacity: 0.8, lumaFollow: 1)),
    );

Widget _app(Widget home) => MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    );

/// Como [_app], con TalkBack (o VoiceOver) activo.
Widget _screenReaderApp(Widget home) => MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(accessibleNavigation: true),
        child: child ?? const SizedBox.shrink(),
      ),
      home: home,
    );

/// Varias vueltas del loop async (muestra -> evaluar -> setState -> voz).
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump();
  }
}

/// Desmonta la pantalla: cancela el timer de muestras.
Future<void> _close(WidgetTester tester) => tester.pumpWidget(const SizedBox());

/// Indicación de labios sin color y el consejo que la sigue (coach_texts.dart).
const _lipsMissing = 'Labios: falta color, sumá un poco más.';
const _lipsTip = 'Sumá otra capa fina y presioná los labios con un pañuelo.';
const _lipsMissingSpoken = '$_lipsMissing $_lipsTip';

void main() {
  testWidgets('saltear: mide, dice qué falta y la cámara muestra la cara sin maquillaje', (tester) async {
    final renderer = FakeRenderer();
    final sampler = _FakeSampler([_face(_naturalLip)]);
    final voice = _FakeVoice();
    await tester.pumpWidget(_app(CoachScreen(look: _look(), renderer: renderer, sampler: sampler, voice: voice)));
    await _settle(tester);
    expect(find.text('Antes de empezar'), findsOneWidget);
    expect(sampler.calls, 0);

    await tester.tap(find.byKey(const ValueKey('coach-skip')));
    await _settle(tester);
    expect(sampler.calls, 1);
    const expected = 'Labios: falta color, sumá un poco más.';
    expect(find.text(expected), findsOneWidget);
    expect(voice.spoken, [_lipsMissingSpoken]);
    expect(find.byKey(const ValueKey('coach-zone-lips')), findsOneWidget);
    // La cámara no pinta el look: la cara real.
    expect(renderer.recipes.every((r) => r == null), isTrue);
    // Sin FPS ni comparar en la guía.
    expect(find.textContaining('fps'), findsNothing);

    // La muestra siguiente llega con el timer; la misma indicación no se repite enseguida.
    await tester.pump(const Duration(milliseconds: 1500));
    await _settle(tester);
    expect(sampler.calls, 2);
    expect(voice.spoken, hasLength(1));

    await _close(tester);
    expect(voice.releases, 1);
  });

  testWidgets('con referencia: mide la cara lavada y después el labial bien puesto da "listo"', (tester) async {
    final sampler = _FakeSampler([
      _face(_naturalLip),
      _face(_naturalLip),
      _face(_painted(0.8)),
    ]);
    final voice = _FakeVoice();
    await tester.pumpWidget(_app(CoachScreen(look: _look(), renderer: FakeRenderer(), sampler: sampler, voice: voice)));
    await _settle(tester);
    await tester.tap(find.byKey(const ValueKey('coach-reference')));
    await _settle(tester);
    expect(sampler.calls, greaterThanOrEqualTo(3));
    expect(find.text('¡Listo! Tu maquillaje coincide con el look.'), findsOneWidget);
    expect(voice.spoken.last, '¡Listo! Tu maquillaje coincide con el look.');
    await _close(tester);
  });

  testWidgets('vibra cuando una zona queda bien y al terminar', (tester) async {
    final haptics = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'HapticFeedback.vibrate') haptics.add(call.arguments as String);
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    final sampler = _FakeSampler([_face(_naturalLip), _face(_painted(0.8)), _face(_painted(0.8))]);
    await tester.pumpWidget(_app(CoachScreen(look: _look(), renderer: FakeRenderer(), sampler: sampler, voice: _FakeVoice())));
    await _settle(tester);
    await tester.tap(find.byKey(const ValueKey('coach-skip')));
    await _settle(tester);
    expect(haptics, isEmpty);
    for (var i = 0; i < 2; i++) {
      await tester.pump(const Duration(milliseconds: 1500));
      await _settle(tester);
    }
    // Una sola zona: al quedar bien, terminó (la vibración de "listo").
    expect(haptics, ['HapticFeedbackType.mediumImpact']);
    await _close(tester);
  });

  testWidgets('silenciar corta la voz y no habla más', (tester) async {
    final sampler = _FakeSampler([_face(_naturalLip), const LookMeasurements(status: PhotoLookStatus.faceTooSmall)]);
    final voice = _FakeVoice();
    await tester.pumpWidget(_app(CoachScreen(look: _look(), renderer: FakeRenderer(), sampler: sampler, voice: voice)));
    await _settle(tester);
    await tester.tap(find.byKey(const ValueKey('coach-skip')));
    await _settle(tester);
    expect(voice.spoken, hasLength(1));
    await tester.tap(find.byKey(const ValueKey('coach-mute')));
    await tester.pump();
    expect(voice.stops, greaterThanOrEqualTo(1));
    await tester.pump(const Duration(milliseconds: 1500));
    await _settle(tester);
    // Cambió la indicación (acercate) pero está silenciada: solo en pantalla.
    expect(find.text('Acercate un poco a la cámara.'), findsOneWidget);
    expect(voice.spoken, hasLength(1));
    await _close(tester);
  });

  testWidgets('reactivar la voz dice la indicación que está en pantalla', (tester) async {
    final voice = _FakeVoice();
    await tester.pumpWidget(_app(CoachScreen(
      look: _look(),
      renderer: FakeRenderer(),
      sampler: _FakeSampler([_face(_naturalLip)]),
      voice: voice,
    )));
    await _settle(tester);
    await tester.tap(find.byKey(const ValueKey('coach-skip')));
    await _settle(tester);
    expect(voice.spoken, [_lipsMissingSpoken]);
    await tester.tap(find.byKey(const ValueKey('coach-mute')));
    await tester.pump();
    expect(find.byTooltip('Activar voz'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('coach-mute')));
    await _settle(tester);
    expect(find.byTooltip('Silenciar'), findsOneWidget);
    expect(voice.spoken, [_lipsMissingSpoken, _lipsMissingSpoken]);
    await _close(tester);
  });

  testWidgets('una muestra inválida se muestra pero no se dice', (tester) async {
    final voice = _FakeVoice();
    final sampler = _FakeSampler([_face(_naturalLip), const LookMeasurements(status: PhotoLookStatus.noFace)]);
    await tester.pumpWidget(_app(CoachScreen(look: _look(), renderer: FakeRenderer(), sampler: sampler, voice: voice)));
    await _settle(tester);
    await tester.tap(find.byKey(const ValueKey('coach-skip')));
    await _settle(tester);
    await tester.pump(const Duration(milliseconds: 1500));
    await _settle(tester);
    expect(find.text('Mirá de frente a la cámara.'), findsOneWidget);
    expect(voice.spoken, [_lipsMissingSpoken]);
    expect(find.byIcon(Icons.arrow_upward), findsOneWidget, reason: 'el veredicto de labios no cambia');
    await _close(tester);
  });

  testWidgets('al pausar se calla, deja de medir y descarta la muestra en vuelo', (tester) async {
    final voice = _FakeVoice();
    final sampler = _GateSampler();
    await tester.pumpWidget(_app(CoachScreen(look: _look(), renderer: FakeRenderer(), sampler: sampler, voice: voice)));
    await _settle(tester);
    await tester.tap(find.byKey(const ValueKey('coach-skip')));
    await _settle(tester);
    expect(sampler.pending, hasLength(1));

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(voice.stops, 1);
    sampler.pending.single.complete(_face(_naturalLip));
    await _settle(tester);
    await tester.pump(const Duration(seconds: 3));
    expect(voice.spoken, isEmpty);
    expect(sampler.pending, hasLength(1), reason: 'en pausa no se mide');

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await _settle(tester);
    expect(sampler.pending, hasLength(2));
    sampler.pending.last.complete(_face(_naturalLip));
    await _settle(tester);
    expect(voice.spoken, [_lipsMissingSpoken]);
    await _close(tester);
  });

  testWidgets('si el motor de voz no responde, la guía sigue midiendo', (tester) async {
    final voice = _FakeVoice()..hang = true;
    final sampler = _FakeSampler([_face(_naturalLip), _face(_painted(0.8)), _face(_painted(0.8))]);
    await tester.pumpWidget(_app(CoachScreen(look: _look(), renderer: FakeRenderer(), sampler: sampler, voice: voice)));
    await _settle(tester);
    await tester.tap(find.byKey(const ValueKey('coach-skip')));
    await _settle(tester);
    expect(voice.spoken, hasLength(1));
    for (var i = 0; i < 2; i++) {
      await tester.pump(const Duration(milliseconds: 1500));
      await _settle(tester);
    }
    expect(sampler.calls, 3);
    expect(find.text('¡Listo! Tu maquillaje coincide con el look.'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('pausar y volver rápido descarta la muestra pedida antes de la pausa', (tester) async {
    final voice = _FakeVoice();
    final sampler = _GateSampler();
    await tester.pumpWidget(_app(CoachScreen(look: _look(), renderer: FakeRenderer(), sampler: sampler, voice: voice)));
    await _settle(tester);
    await tester.tap(find.byKey(const ValueKey('coach-skip')));
    await _settle(tester);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await _settle(tester);
    // La vieja llega tarde: no cuenta. La nueva sí.
    sampler.pending.first.complete(_face(_naturalLip));
    await _settle(tester);
    expect(voice.spoken, isEmpty);
    expect(find.text('Mirá a la cámara para empezar.'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1500));
    await _settle(tester);
    sampler.pending.last.complete(_face(_naturalLip));
    await _settle(tester);
    expect(voice.spoken, [_lipsMissingSpoken]);
    await _close(tester);
  });

  testWidgets('pausar durante la referencia vuelve a "Antes de empezar" sin referencia a medias', (tester) async {
    final sampler = _GateSampler();
    await tester.pumpWidget(_app(CoachScreen(look: _look(), renderer: FakeRenderer(), sampler: sampler, voice: _FakeVoice())));
    await _settle(tester);
    await tester.tap(find.byKey(const ValueKey('coach-reference')));
    await _settle(tester);
    expect(find.text('Quedate quieta mirando a la cámara…'), findsOneWidget);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    sampler.pending.single.complete(_face(_naturalLip));
    await _settle(tester);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await _settle(tester);
    expect(find.text('Antes de empezar'), findsOneWidget);
    expect(find.text('No se pudo tomar la referencia. Seguimos sin ella.'), findsNothing);
    expect(sampler.pending, hasLength(1), reason: 'no mide hasta que elija de nuevo');
    await _close(tester);
  });

  testWidgets('al salir se calla enseguida y libera la voz', (tester) async {
    final voice = _FakeVoice();
    final sampler = _GateSampler();
    await tester.pumpWidget(_app(Builder(
      builder: (context) => TextButton(
        onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => CoachScreen(look: _look(), renderer: FakeRenderer(), sampler: sampler, voice: voice),
        )),
        child: const Text('abrir'),
      ),
    )));
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('coach-skip')));
    await _settle(tester);

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pop();
    await tester.pump();
    expect(voice.stops, 1, reason: 'antes de que termine la transición');
    expect(voice.releases, 0);
    sampler.pending.single.complete(_face(_naturalLip));
    await tester.pumpAndSettle();
    expect(voice.spoken, isEmpty);
    expect(voice.releases, 1);
  });

  testWidgets('sin voz para el idioma avisa una vez', (tester) async {
    final voice = _FakeVoice()..available = false;
    await tester.pumpWidget(_app(CoachScreen(
      look: _look(),
      renderer: FakeRenderer(),
      sampler: _FakeSampler([_face(_naturalLip)]),
      voice: voice,
    )));
    await _settle(tester);
    await tester.tap(find.byKey(const ValueKey('coach-skip')));
    await _settle(tester);
    expect(find.textContaining('no tiene voz para este idioma'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('mantener "ver el look" pinta el look y al soltar vuelve la cara real', (tester) async {
    final renderer = FakeRenderer();
    await tester.pumpWidget(_app(CoachScreen(
      look: _look(),
      renderer: renderer,
      sampler: _FakeSampler([_face(_naturalLip)]),
      voice: _FakeVoice(),
    )));
    await _settle(tester);
    await tester.tap(find.byKey(const ValueKey('coach-skip')));
    await _settle(tester);
    final gesture = await tester.startGesture(tester.getCenter(find.byKey(const ValueKey('coach-show-target'))));
    await _settle(tester);
    expect(renderer.recipes.last?.lips?.color.toHex(), '#B3122D');
    await gesture.up();
    await _settle(tester);
    expect(renderer.recipes.last, isNull);
    expect(renderer.starts, 1, reason: 'mostrar el look no reabre la cámara');
    await _close(tester);
  });

  group('todas las fases en vivo', () {
    final eyesLook = _look(
      recipe: MakeupRecipe(
        name: 'Ojos y labios',
        lips: const LipsSpec(color: _red, opacity: 0.8, lumaFollow: 1),
        eyes: EyesSpec(lashes: const LashesSpec(opacity: 0.8, volume: 0.4)),
      ),
    );
    const primer = 'Primer: con la piel limpia e hidratada, aplicá una capa fina de primer en toda la cara.';
    const concealer = 'Corrector: cubrí ojeras e imperfecciones con un tono igual o apenas más claro que la base y '
        'difuminá los bordes.';

    testWidgets('un paso manual se muestra, se dice y avanza con "Hecho"', (tester) async {
      final voice = _FakeVoice();
      await tester.pumpWidget(_app(CoachScreen(
        look: eyesLook,
        renderer: FakeRenderer(),
        sampler: _FakeSampler([_face(_naturalLip)]),
        voice: voice,
      )));
      await _settle(tester);
      await tester.tap(find.byKey(const ValueKey('coach-skip')));
      await _settle(tester);
      // El primer va primero aunque la muestra ya diga que faltan los labios.
      expect(find.text(primer), findsOneWidget);
      expect(voice.spoken, [primer]);
      expect(find.byKey(const ValueKey('coach-zone-primer')), findsOneWidget);
      expect(find.byKey(const ValueKey('coach-zone-lashes')), findsOneWidget);
      expect(find.byKey(const ValueKey('coach-skip-zone')), findsNothing);

      await tester.tap(find.byKey(const ValueKey('coach-manual-done')));
      await _settle(tester);
      expect(find.text(concealer), findsOneWidget);
      expect(voice.spoken.last, concealer);
      // Un paso manual no se repite con las muestras siguientes.
      await tester.pump(const Duration(seconds: 7));
      await _settle(tester);
      expect(voice.spoken.where((t) => t == concealer), hasLength(1));
      await _close(tester);
    });

    testWidgets('"Pasar" deja atrás una zona medida que no se logra verificar', (tester) async {
      final voice = _FakeVoice();
      await tester.pumpWidget(_app(CoachScreen(
        look: _look(),
        renderer: FakeRenderer(),
        sampler: _FakeSampler([_face(_naturalLip)]),
        voice: voice,
      )));
      await _settle(tester);
      await tester.tap(find.byKey(const ValueKey('coach-skip')));
      await _settle(tester);
      expect(find.text('Labios: falta color, sumá un poco más.'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('coach-skip-zone')));
      await _settle(tester);
      expect(find.text('¡Listo! Tu maquillaje coincide con el look.'), findsOneWidget);
      expect(voice.spoken.last, '¡Listo! Tu maquillaje coincide con el look.');
      // Al terminar, el resumen dice que los labios se pasaron sin verificar.
      expect(find.byKey(const ValueKey('coach-summary')), findsOneWidget);
      expect(find.text('Labios: pasado sin verificar'), findsOneWidget);
      expect(find.byKey(const ValueKey('coach-back-to-look')), findsOneWidget);
      await _close(tester);
    });
  });

  group('sin motor AR: pasos del look', () {
    final fullLook = _look(
      recipe: MakeupRecipe(
        name: 'Completo',
        lips: const LipsSpec(color: _red, opacity: 0.8, lumaFollow: 1),
        cheeks: const CheeksSpec(color: RecipeColor(0xE07A7A), opacity: 0.25),
        eyes: EyesSpec(liner: const EyeLinerSpec(color: RecipeColor(0x111111), opacity: 0.9, thickness: 0.7, wing: 0.6)),
      ),
    );
    const liner = 'Delineado: marcá la línea de las pestañas con un trazo grueso y terminá con una cola hacia afuera.';
    const cheeks = 'Rubor: aplicá el color de la muestra en una capa suave.';
    const lips = 'Labios: aplicá el color de la muestra bien cubriente.';
    // Con ojos y rubor, el look lleva también primer, corrector y sellado.
    const primer = 'Primer: con la piel limpia e hidratada, aplicá una capa fina de primer en toda la cara.';
    const concealer = 'Corrector: cubrí ojeras e imperfecciones con un tono igual o apenas más claro que la base y '
        'difuminá los bordes.';

    testWidgets('no mide ni deja la cámara: muestra y dice los pasos en orden', (tester) async {
      final sampler = _FakeSampler([_face(_naturalLip)]);
      final voice = _FakeVoice();
      final renderer = FakeRenderer(available: false);
      await tester.pumpWidget(_app(CoachScreen(look: fullLook, renderer: renderer, sampler: sampler, voice: voice)));
      await _settle(tester);
      expect(find.byKey(const ValueKey('coach-skip')), findsNothing);
      expect(find.text('Pasos del look'), findsOneWidget);
      expect(find.text(primer), findsOneWidget);
      expect(find.text(concealer), findsOneWidget);
      expect(find.text(liner), findsOneWidget);
      expect(find.text('Paso 1 de 6'), findsOneWidget);
      expect(voice.spoken, [primer]);
      expect(find.byType(TestFilterView), findsNothing, reason: 'sin motor no se queda con la cámara');
      await tester.pump(const Duration(seconds: 3));
      expect(sampler.calls, 0);
      await _close(tester);
    });

    testWidgets('"Hecho" avanza y dice el siguiente; al final, empezar de nuevo', (tester) async {
      final voice = _FakeVoice();
      await tester.pumpWidget(_app(CoachScreen(
        look: fullLook,
        renderer: FakeRenderer(available: false),
        sampler: _FakeSampler([_face(_naturalLip)]),
        voice: voice,
      )));
      await _settle(tester);
      await tester.tap(find.byKey(const ValueKey('coach-step-next')));
      await _settle(tester);
      expect(find.text('Paso 2 de 6'), findsOneWidget);
      expect(voice.spoken.last, concealer);
      await tester.tap(find.byKey(const ValueKey('coach-step-back')));
      await _settle(tester);
      expect(voice.spoken.last, primer);
      await tester.tap(find.byKey(const ValueKey('coach-step-next')));
      await _settle(tester);
      await tester.tap(find.byKey(const ValueKey('coach-step-next')));
      await _settle(tester);
      expect(voice.spoken.last, liner);
      await tester.tap(find.byKey(const ValueKey('coach-step-next')));
      await _settle(tester);
      expect(voice.spoken.last, cheeks);
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.byKey(const ValueKey('coach-step-next')));
        await _settle(tester);
      }
      expect(voice.spoken.last, '¡Terminaste todos los pasos del look!');
      // Con 6 pasos el cartel queda debajo: la lista es perezosa.
      await tester.scrollUntilVisible(find.byKey(const ValueKey('coach-steps-finished')), 200);
      expect(find.byKey(const ValueKey('coach-steps-finished')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('coach-steps-restart')));
      await _settle(tester);
      expect(find.text('Paso 1 de 6'), findsOneWidget);
      expect(voice.spoken.last, primer);
      // Tocar un paso vuelve a él.
      await tester.ensureVisible(find.text(lips));
      await tester.tap(find.text(lips));
      await _settle(tester);
      expect(find.text('Paso 5 de 6'), findsOneWidget);
      await _close(tester);
    });

    testWidgets('silenciada no habla; al reactivar dice el paso actual', (tester) async {
      final voice = _FakeVoice();
      await tester.pumpWidget(_app(CoachScreen(
        look: fullLook,
        renderer: FakeRenderer(available: false),
        sampler: _FakeSampler([_face(_naturalLip)]),
        voice: voice,
      )));
      await _settle(tester);
      await tester.tap(find.byKey(const ValueKey('coach-mute')));
      await _settle(tester);
      await tester.tap(find.byKey(const ValueKey('coach-step-next')));
      await _settle(tester);
      expect(voice.spoken, [primer]);
      await tester.tap(find.byKey(const ValueKey('coach-mute')));
      await _settle(tester);
      expect(voice.spoken, [primer, concealer]);
      await _close(tester);
    });

    testWidgets('con TalkBack no usa su voz: el paso es una región en vivo', (tester) async {
      final semantics = tester.ensureSemantics();
      final voice = _FakeVoice();
      await tester.pumpWidget(_screenReaderApp(CoachScreen(
        look: fullLook,
        renderer: FakeRenderer(available: false),
        sampler: _FakeSampler([_face(_naturalLip)]),
        voice: voice,
      )));
      await _settle(tester);
      final live = find.byKey(const ValueKey('coach-step-live'));
      expect(tester.getSemantics(live), isSemantics(isLiveRegion: true, label: 'Paso 1 de 6. $primer'));

      await tester.tap(find.byKey(const ValueKey('coach-step-next')));
      await _settle(tester);
      expect(tester.getSemantics(live), isSemantics(isLiveRegion: true, label: 'Paso 2 de 6. $concealer'));
      expect(voice.spoken, isEmpty);
      expect(find.byKey(const ValueKey('coach-mute')), findsNothing);
      semantics.dispose();
      await _close(tester);
    });
  });

  testWidgets('con TalkBack la indicación se dice por el lector, no por la voz de la guía', (tester) async {
    final semantics = tester.ensureSemantics();
    final voice = _FakeVoice();
    await tester.pumpWidget(_screenReaderApp(
      CoachScreen(look: _look(), renderer: FakeRenderer(), sampler: _FakeSampler([_face(_naturalLip)]), voice: voice),
    ));
    await _settle(tester);
    await tester.tap(find.byKey(const ValueKey('coach-skip')));
    await _settle(tester);
    const expected = 'Labios: falta color, sumá un poco más.';
    expect(find.text(expected), findsOneWidget);
    expect(
      tester.getSemantics(find.byKey(const ValueKey('coach-prompt'))),
      isSemantics(isLiveRegion: true, label: '$expected\n$_lipsTip'),
    );
    expect(voice.spoken, isEmpty);
    expect(find.byKey(const ValueKey('coach-mute')), findsNothing);
    semantics.dispose();
    await _close(tester);
  });

  testWidgets('un look sin zonas revisables lo dice y no mide', (tester) async {
    final sampler = _FakeSampler([_face(_naturalLip)]);
    await tester.pumpWidget(_app(CoachScreen(
      look: _look(recipe: MakeupRecipe(name: 'Vacío')),
      renderer: FakeRenderer(),
      sampler: sampler,
      voice: _FakeVoice(),
    )));
    await _settle(tester);
    expect(find.text('Este look no tiene zonas que la guía pueda revisar.'), findsOneWidget);
    expect(find.byKey(const ValueKey('coach-skip')), findsNothing);
    expect(sampler.calls, 0);
    await _close(tester);
  });
}
