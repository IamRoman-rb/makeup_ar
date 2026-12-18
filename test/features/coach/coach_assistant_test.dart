import 'package:ar_makeup_app/features/auth/data/secure_session_token_store.dart';
import 'package:ar_makeup_app/features/auth/data/server_session.dart';
import 'package:ar_makeup_app/features/coach/data/server_coach_assistant.dart';
import 'package:ar_makeup_app/features/coach/domain/coach_assistant.dart';
import 'package:ar_makeup_app/shared/data/ai_server_client.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_auth_server.dart';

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
    late List<String?> bearers;
    late FakeAuthServer server;

    /// Sesión real (ServerSession) contra el servidor de cuentas falso.
    Future<ServerCoachAssistant> assistant(List<AiHttpResponse> responses, {bool signedIn = true}) async {
      bodies = [];
      bearers = [];
      server = FakeAuthServer()..seed(id: 'user-0001', email: 'ana@mail.com', password: 'secreta1234');
      final session = ServerSession(server, MemorySessionTokenStore());
      if (signedIn) await session.start((await server.login(email: 'ana@mail.com', password: 'secreta1234')).tokens);
      var i = 0;
      final client = AiServerClient(Uri.parse('http://127.0.0.1:8790'), transport: (method, uri, {body, bearer, required timeout}) async {
        bodies.add(body);
        bearers.add(bearer);
        return responses[i < responses.length - 1 ? i++ : i];
      });
      return ServerCoachAssistant(client, session.authorized, signedIn: () => signedIn && session.hasTokens);
    }

    Future<CoachAnswer> ask(ServerCoachAssistant a) => a.ask(
          locale: 'es',
          look: {'name': 'Rojo'},
          state: {'zones': {'lips': 'tooLittle'}},
          messages: const [CoachChatMessage.user('¿cuánto?')],
        );

    test('sin consentimiento para mandar a Anthropic (403 consent_required): consentRequired', () async {
      final a = await assistant([const AiHttpResponse(403, {'error': 'consent_required'})]);
      expect((await ask(a)).failure, CoachAskFailure.consentRequired);
    });

    test('manda look, estado y mensajes con el Bearer (sin userId); devuelve la respuesta y el cupo', () async {
      final a = await assistant([const AiHttpResponse(200, {'reply': ' Un poco más. ', 'coachLeftToday': 19})]);
      final answer = await ask(a);
      expect(answer.reply, 'Un poco más.');
      expect(answer.leftToday, 19);
      expect(bodies.single?['messages'], [
        {'role': 'user', 'content': '¿cuánto?'},
      ]);
      expect(bodies.single?['state'], {'zones': {'lips': 'tooLittle'}});
      expect(bodies.single?.containsKey('userId'), isFalse);
      expect(bearers.single, startsWith('ga_'));
    });

    test('un 401 refresca la sesión y reintenta con el token nuevo', () async {
      final a = await assistant([
        const AiHttpResponse(401, {'error': 'unauthorized'}),
        const AiHttpResponse(200, {'reply': 'Listo.'}),
      ]);
      final answer = await ask(a);
      expect(answer.reply, 'Listo.');
      expect(server.refreshCount, 1);
      expect(bearers, hasLength(2));
      expect(bearers.first, isNot(bearers.last));
    });

    test('errores del servidor', () async {
      expect((await ask(await assistant([const AiHttpResponse(402, null)]))).failure, CoachAskFailure.notVip);
      expect((await ask(await assistant([const AiHttpResponse(429, null)]))).failure, CoachAskFailure.quotaExhausted);
      expect((await ask(await assistant([const AiHttpResponse(503, null)]))).failure, CoachAskFailure.unavailable);
      expect((await ask(await assistant([const AiHttpResponse(200, {'reply': ''})]))).failure, CoachAskFailure.refused);
      expect((await ask(await assistant([const AiHttpResponse(200, {})], signedIn: false))).failure,
          CoachAskFailure.unauthenticated);
      // 401 también después del refresh: sin sesión válida.
      expect((await ask(await assistant([const AiHttpResponse(401, null)]))).failure, CoachAskFailure.unauthenticated);
    });
  });
}
