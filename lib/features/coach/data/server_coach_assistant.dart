import 'package:flutter/foundation.dart';

import '../../../shared/data/ai_server_client.dart';
import '../../auth/domain/auth_server.dart';
import '../domain/coach_assistant.dart';

/// Corre un pedido con el access token de la sesión del servidor
/// (ServerSession.authorized: refresca y reintenta un 401).
typedef AuthorizedCall = Future<T> Function<T>(Future<T> Function(String accessToken) call);

/// [ICoachAssistant] con `POST /v1/coach/chat` del servidor (Claude). La
/// persona se identifica con el Bearer de su sesión, no con su id.
final class ServerCoachAssistant implements ICoachAssistant {
  ServerCoachAssistant(this._client, this._authorized, {required this._signedIn});

  final AiServerClient _client;
  final AuthorizedCall _authorized;
  final bool Function() _signedIn;

  static const Duration timeout = Duration(seconds: 45);

  @override
  Future<CoachAnswer> ask({
    required String locale,
    required Map<String, Object?> look,
    required Map<String, Object?> state,
    required List<CoachChatMessage> messages,
  }) async {
    if (!_signedIn()) return const CoachAnswer.failed(CoachAskFailure.unauthenticated);
    final history = trimChatHistory(messages);
    if (history.isEmpty || !history.last.fromUser) return const CoachAnswer.failed(CoachAskFailure.invalid);
    try {
      final json = await _authorized((access) => _client.post(
            '/v1/coach/chat',
            {
              'locale': locale,
              'look': look,
              'state': state,
              'messages': [for (final m in history) m.toJson()],
            },
            bearer: access,
            timeout: timeout,
          ));
      final reply = json['reply'];
      if (reply is! String || reply.trim().isEmpty) return const CoachAnswer.failed(CoachAskFailure.refused);
      final left = json['coachLeftToday'];
      return CoachAnswer.reply(reply.trim(), leftToday: left is int ? left : null);
    } on AiServerException catch (e) {
      debugPrint('AI_SERVER coach: ${e.error.name} ${e.code ?? ''}');
      if (e.code == 'consent_required') return const CoachAnswer.failed(CoachAskFailure.consentRequired);
      return CoachAnswer.failed(failureFor(e.error));
    } on AuthServerException catch (e) {
      // Sin sesión o sin poder refrescarla.
      debugPrint('AI_SERVER coach: sesión ${e.error.name}');
      return CoachAnswer.failed(
          e.error == AuthServerError.offline ? CoachAskFailure.offline : CoachAskFailure.unauthenticated);
    }
  }

  @visibleForTesting
  static CoachAskFailure failureFor(AiServerError error) => switch (error) {
        AiServerError.notVip => CoachAskFailure.notVip,
        AiServerError.unauthorized => CoachAskFailure.unauthenticated,
        AiServerError.quotaExhausted => CoachAskFailure.quotaExhausted,
        AiServerError.offline => CoachAskFailure.offline,
        AiServerError.unavailable => CoachAskFailure.unavailable,
        AiServerError.refused || AiServerError.noValidVariants => CoachAskFailure.refused,
        AiServerError.invalidInput ||
        AiServerError.conflict ||
        AiServerError.forbidden ||
        AiServerError.unknown =>
          CoachAskFailure.invalid,
      };
}
