import 'package:flutter/foundation.dart';

import '../../../shared/data/ai_server_client.dart';
import '../domain/coach_assistant.dart';

/// [ICoachAssistant] con `POST /v1/coach/chat` del servidor de IA (Claude).
final class ServerCoachAssistant implements ICoachAssistant {
  ServerCoachAssistant(this._client, this._userId);

  final AiServerClient _client;
  final String? Function() _userId;

  static const Duration timeout = Duration(seconds: 45);

  @override
  Future<CoachAnswer> ask({
    required String locale,
    required Map<String, Object?> look,
    required Map<String, Object?> state,
    required List<CoachChatMessage> messages,
  }) async {
    final userId = _userId();
    if (userId == null) return const CoachAnswer.failed(CoachAskFailure.unauthenticated);
    final history = trimChatHistory(messages);
    if (history.isEmpty || !history.last.fromUser) return const CoachAnswer.failed(CoachAskFailure.invalid);
    try {
      final json = await _client.post(
        '/v1/coach/chat',
        {
          'userId': userId,
          'locale': locale,
          'look': look,
          'state': state,
          'messages': [for (final m in history) m.toJson()],
        },
        timeout: timeout,
      );
      final reply = json['reply'];
      if (reply is! String || reply.trim().isEmpty) return const CoachAnswer.failed(CoachAskFailure.refused);
      final left = json['coachLeftToday'];
      return CoachAnswer.reply(reply.trim(), leftToday: left is int ? left : null);
    } on AiServerException catch (e) {
      debugPrint('AI_SERVER coach: ${e.error.name}');
      return CoachAnswer.failed(failureFor(e.error));
    }
  }

  @visibleForTesting
  static CoachAskFailure failureFor(AiServerError error) => switch (error) {
        AiServerError.notVip => CoachAskFailure.notVip,
        AiServerError.quotaExhausted => CoachAskFailure.quotaExhausted,
        AiServerError.offline => CoachAskFailure.offline,
        AiServerError.unavailable => CoachAskFailure.unavailable,
        AiServerError.refused || AiServerError.noValidVariants => CoachAskFailure.refused,
        AiServerError.invalidInput || AiServerError.conflict || AiServerError.unknown => CoachAskFailure.invalid,
      };
}
