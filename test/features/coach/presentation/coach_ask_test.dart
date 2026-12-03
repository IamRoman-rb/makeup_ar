import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ar_makeup_app/features/ar/domain/makeup_recipe.dart';
import 'package:ar_makeup_app/features/ar/presentation/test_filter_view.dart';
import 'package:ar_makeup_app/features/coach/domain/coach.dart';
import 'package:ar_makeup_app/features/coach/domain/coach_assistant.dart';
import 'package:ar_makeup_app/features/coach/presentation/coach_screen.dart';
import 'package:ar_makeup_app/features/studio/domain/image_look.dart';
import 'package:ar_makeup_app/l10n/app_localizations.dart';

import '../../ar/presentation/test_filter_view_test.dart' show FakeRenderer;

final class _Sampler implements ICoachSampler {
  @override
  Future<LookMeasurements> sample() async => const LookMeasurements(status: PhotoLookStatus.noFace);
}

final class _Voice implements ICoachVoice {
  final List<String> spoken = [];
  int stops = 0;

  @override
  Future<bool> speak(String text, {required String locale}) async {
    spoken.add(text);
    return true;
  }

  @override
  Future<void> stop() async => stops++;

  @override
  Future<void> release() async {}
}

final class _Assistant implements ICoachAssistant {
  CoachAnswer next = const CoachAnswer.reply('Poné un poco más en el centro.', leftToday: 19);
  final List<List<CoachChatMessage>> asked = [];
  final List<Map<String, Object?>> states = [];
  Map<String, Object?>? look;

  @override
  Future<CoachAnswer> ask({
    required String locale,
    required Map<String, Object?> look,
    required Map<String, Object?> state,
    required List<CoachChatMessage> messages,
  }) async {
    asked.add(messages);
    states.add(state);
    this.look = look;
    return next;
  }
}

final class _SlowAssistant implements ICoachAssistant {
  final Completer<CoachAnswer> reply = Completer();

  @override
  Future<CoachAnswer> ask({
    required String locale,
    required Map<String, Object?> look,
    required Map<String, Object?> state,
    required List<CoachChatMessage> messages,
  }) =>
      reply.future;
}

final class _Listener implements ICoachListener {
  CoachHeard next = const CoachHeard(CoachListenStatus.ok, text: '¿qué pincel uso?');
  int listens = 0;
  int cancels = 0;

  @override
  Future<CoachHeard> listen({required String locale}) async {
    listens++;
    return next;
  }

  @override
  Future<void> cancel() async => cancels++;
}

final class _Mic implements ICoachMicPermission {
  _Mic(this.current, {this.afterRequest = MicAccess.granted});

  MicAccess current;
  final MicAccess afterRequest;
  int requests = 0;

  @override
  Future<MicAccess> status() async => current;

  @override
  Future<MicAccess> request() async {
    requests++;
    return current = afterRequest;
  }
}

TestFilterOption _look() => TestFilterOption(
      id: 'look-1',
      label: 'Rojo',
      recipe: MakeupRecipe(name: 'Rojo', lips: const LipsSpec(color: RecipeColor(0xB3122D), opacity: 0.8, lumaFollow: 1)),
    );

Widget _app(Widget home) => MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    );

void main() {
  late _Voice voice;
  late _Assistant assistant;
  late _Listener listener;

  setUp(() {
    voice = _Voice();
    assistant = _Assistant();
    listener = _Listener();
  });

  Future<void> pump(WidgetTester tester, {ICoachAssistant? withAssistant, _Mic? mic, Future<void> Function()? paywall}) async {
    await tester.pumpWidget(_app(CoachScreen(
      look: _look(),
      renderer: FakeRenderer(),
      sampler: _Sampler(),
      voice: voice,
      assistant: withAssistant,
      listener: listener,
      micPermission: mic ?? _Mic(MicAccess.granted),
      onOpenPaywall: paywall,
    )));
    await tester.pumpAndSettle();
  }

  Future<void> ask(WidgetTester tester, String text) async {
    await tester.enterText(find.byKey(const ValueKey('coach-ask-input')), text);
    await tester.tap(find.byKey(const ValueKey('coach-ask-send')));
    await tester.pumpAndSettle();
  }

  testWidgets('sin servidor de IA no hay botón de preguntar', (tester) async {
    await pump(tester);
    expect(find.byKey(const ValueKey('coach-ask')), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('pregunta escrita: la respuesta se muestra y se dice; va el look y lo medido', (tester) async {
    await pump(tester, withAssistant: assistant);
    await tester.tap(find.byKey(const ValueKey('coach-ask')));
    await tester.pumpAndSettle();
    expect(find.text('Preguntale a la guía'), findsOneWidget);
    await ask(tester, '¿cuánto labial?');
    expect(find.text('¿cuánto labial?'), findsOneWidget);
    expect(find.text('Poné un poco más en el centro.'), findsOneWidget);
    expect(find.text('Te quedan 19 preguntas hoy'), findsOneWidget);
    expect(voice.spoken.last, 'Poné un poco más en el centro.');
    expect(assistant.look?['name'], 'Rojo');
    expect(assistant.states.single['cameraAvailable'], isTrue);
    expect(assistant.asked.single.single.text, '¿cuánto labial?');

    // La conversación sigue al cerrar y volver a abrir el panel.
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('coach-ask')));
    await tester.pumpAndSettle();
    expect(find.text('Poné un poco más en el centro.'), findsOneWidget);
    await ask(tester, '¿y ahora?');
    expect(assistant.asked.last.map((m) => m.text), ['¿cuánto labial?', 'Poné un poco más en el centro.', '¿y ahora?']);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('sin VIP: aviso y botón del paywall; la pregunta vuelve al campo', (tester) async {
    assistant.next = const CoachAnswer.failed(CoachAskFailure.notVip);
    var opened = 0;
    await pump(tester, withAssistant: assistant, paywall: () async => opened++);
    await tester.tap(find.byKey(const ValueKey('coach-ask')));
    await tester.pumpAndSettle();
    await ask(tester, 'hola');
    expect(find.text('Preguntarle a la IA es parte del VIP.'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'hola'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('coach-ask-vip')));
    await tester.pumpAndSettle();
    expect(opened, 1);
    expect(voice.spoken, isEmpty);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('se cierra el panel mientras espera: la respuesta queda y se dice igual', (tester) async {
    final slow = _SlowAssistant();
    await pump(tester, withAssistant: slow);
    await tester.tap(find.byKey(const ValueKey('coach-ask')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('coach-ask-input')), '¿y el rubor?');
    await tester.tap(find.byKey(const ValueKey('coach-ask-send')));
    await tester.pump();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    slow.reply.complete(const CoachAnswer.reply('Dos toques en el pómulo.', leftToday: 18));
    await tester.pumpAndSettle();
    expect(voice.spoken.last, 'Dos toques en el pómulo.');
    await tester.tap(find.byKey(const ValueKey('coach-ask')));
    await tester.pumpAndSettle();
    expect(find.text('¿y el rubor?'), findsOneWidget);
    expect(find.text('Dos toques en el pómulo.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('tope diario: avisa que la guía sigue con sus indicaciones', (tester) async {
    assistant.next = const CoachAnswer.failed(CoachAskFailure.quotaExhausted);
    await pump(tester, withAssistant: assistant);
    await tester.tap(find.byKey(const ValueKey('coach-ask')));
    await tester.pumpAndSettle();
    await ask(tester, 'hola');
    expect(find.text('Ya usaste las preguntas de hoy. La guía sigue con sus indicaciones.'), findsOneWidget);
    expect(find.text('Te quedan 0 preguntas hoy'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('por voz: explica, pide el permiso, calla la guía, escucha y manda', (tester) async {
    final mic = _Mic(MicAccess.denied);
    await pump(tester, withAssistant: assistant, mic: mic);
    await tester.tap(find.byKey(const ValueKey('coach-ask')));
    await tester.pumpAndSettle();
    final stopsBefore = voice.stops;
    await tester.tap(find.byKey(const ValueKey('coach-ask-mic')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('coach-mic-explain')), findsOneWidget);
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();
    expect(mic.requests, 1);
    expect(listener.listens, 1);
    expect(voice.stops, greaterThan(stopsBefore));
    expect(assistant.asked.single.single.text, '¿qué pincel uso?');
    expect(find.text('Poné un poco más en el centro.'), findsOneWidget);

    // Con el permiso ya dado no vuelve a explicar.
    listener.next = const CoachHeard(CoachListenStatus.noMatch);
    await tester.tap(find.byKey(const ValueKey('coach-ask-mic')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('coach-mic-explain')), findsNothing);
    expect(find.text('No te escuché bien. Probá de nuevo.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('permiso del micrófono negado: avisa y no escucha', (tester) async {
    final mic = _Mic(MicAccess.denied, afterRequest: MicAccess.denied);
    await pump(tester, withAssistant: assistant, mic: mic);
    await tester.tap(find.byKey(const ValueKey('coach-ask')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('coach-ask-mic')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();
    expect(listener.listens, 0);
    expect(find.text('Sin permiso del micrófono: escribí la pregunta.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
