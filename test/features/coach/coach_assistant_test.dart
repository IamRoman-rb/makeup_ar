import 'package:ar_makeup_app/features/coach/data/server_coach_assistant.dart';
import 'package:ar_makeup_app/features/coach/domain/coach_assistant.dart';
import 'package:ar_makeup_app/features/vip/domain/ai_access.dart';
import 'package:ar_makeup_app/shared/data/ai_server_client.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('el historial se recorta a los últimos y empieza por la persona', () {
    final messages = [
      for (var i = 0; i < 14; i++) i.isEven ? CoachChatMessage.user('q$i') : CoachChatMessage.assistant('a$i'),
      const CoachChatMessage.user('última'),
    ];
    final trimmed = trimChatHistory(messages);
    expect(trimmed.length, lessThanOrEqualTo(CoachChatLimits.maxMessages));
    expect(trimmed.first.fromUser, isTrue);
    expect(trimmed.last.text, 'última');
  });

  group('ServerCoachAssistant', () {
    late List<Map<String, Object?>?> bodies;

    ServerCoachAssistant assistant(AiHttpResponse response, {String? userId = 'user-0001'}) {
      bodies = [];
      final client = AiServerClient(Uri.parse('http://127.0.0.1:8787'), transport: (method, uri, {body, required timeout}) async {
        bodies.add(body);
        return response;
      });
      return ServerCoachAssistant(client, () => userId);
    }

    Future<CoachAnswer> ask(ServerCoachAssistant a) => a.ask(
          locale: 'es',
          look: {'name': 'Rojo'},
          state: {'zones': {'lips': 'tooLittle'}},
          messages: const [CoachChatMessage.user('¿cuánto?')],
        );

    test('manda look, estado y mensajes; devuelve la respuesta y el cupo', () async {
      final a = assistant(const AiHttpResponse(200, {'reply': ' Un poco más. ', 'coachLeftToday': 19}));
      final answer = await ask(a);
      expect(answer.reply, 'Un poco más.');
      expect(answer.leftToday, 19);
      expect(bodies.single?['messages'], [
        {'role': 'user', 'content': '¿cuánto?'},
      ]);
      expect(bodies.single?['state'], {'zones': {'lips': 'tooLittle'}});
    });

    test('errores del servidor', () async {
      expect((await ask(assistant(const AiHttpResponse(402, null)))).failure, CoachAskFailure.notVip);
      expect((await ask(assistant(const AiHttpResponse(429, null)))).failure, CoachAskFailure.quotaExhausted);
      expect((await ask(assistant(const AiHttpResponse(503, null)))).failure, CoachAskFailure.unavailable);
      expect((await ask(assistant(const AiHttpResponse(200, {'reply': ''})))).failure, CoachAskFailure.refused);
      expect((await ask(assistant(const AiHttpResponse(200, {}), userId: null))).failure, CoachAskFailure.unauthenticated);
    });
  });

  test('AiAccount.fromJson', () {
    final a = AiAccount.fromJson({
      'vip': true,
      'admin': false,
      'recipesLeftThisWeek': 1,
      'recipeWeeklyQuota': 2,
      'coachLeftToday': null,
      'coachDailyQuota': 20,
    });
    expect(a?.allowed, isTrue);
    expect(a?.recipesLeftThisWeek, 1);
    expect(a?.coachLeftToday, isNull);
    expect(AiAccount.fromJson({'vip': 'sí'}), isNull);
  });
}
