/// Preguntarle a la guía con IA (Claude, a través del servidor de IA): la
/// persona escribe o dice una pregunta y la respuesta se muestra y se dice en
/// voz alta. Claude no ve la cámara: recibe el look y lo que la guía ya midió
/// (en números y palabras). Ninguna imagen sale del teléfono. Dart puro.
library;

/// Un mensaje de la conversación con la guía.
final class CoachChatMessage {
  const CoachChatMessage.user(this.text) : fromUser = true;
  const CoachChatMessage.assistant(this.text) : fromUser = false;

  final bool fromUser;
  final String text;

  Map<String, Object?> toJson() => {'role': fromUser ? 'user' : 'assistant', 'content': text};
}

/// Por qué no hubo respuesta.
enum CoachAskFailure {
  /// La IA es parte del VIP: mostrar el paywall.
  notVip,

  /// Se agotaron las preguntas de hoy: la guía sigue con sus reglas.
  quotaExhausted,

  /// Sin conexión con el servidor.
  offline,

  /// El servidor o la IA no respondieron.
  unavailable,

  /// La IA no respondió eso (fuera de tema o rechazado).
  refused,

  /// Sin sesión iniciada.
  unauthenticated,

  /// No dio (o retiró) el consentimiento para mandar las preguntas a
  /// Anthropic (servidor: 403 consent_required).
  consentRequired,

  /// Pregunta vacía o demasiado larga, o error inesperado.
  invalid,
}

final class CoachAnswer {
  const CoachAnswer.reply(String this.reply, {this.leftToday}) : failure = null;
  const CoachAnswer.failed(CoachAskFailure this.failure)
      : reply = null,
        leftToday = null;

  final String? reply;
  final CoachAskFailure? failure;

  /// Preguntas que quedan hoy; null = sin límite o desconocido.
  final int? leftToday;
}

/// Límites de la conversación (los mismos que impone el servidor).
abstract final class CoachChatLimits {
  /// Mensajes que se mandan como historial (los últimos; impar: termina en
  /// la persona).
  static const int maxMessages = 11;

  /// Largo máximo de una pregunta.
  static const int maxQuestionLength = 500;
}

abstract interface class ICoachAssistant {
  /// Manda [messages] (alternados, empieza y termina la persona) con el [look]
  /// y el estado medido ([state]) y devuelve la respuesta de la IA.
  Future<CoachAnswer> ask({
    required String locale,
    required Map<String, Object?> look,
    required Map<String, Object?> state,
    required List<CoachChatMessage> messages,
  });
}

/// Cómo terminó una escucha por voz.
enum CoachListenStatus { ok, noMatch, noPermission, unavailable, network, busy, canceled, error }

final class CoachHeard {
  const CoachHeard(this.status, {this.text});

  final CoachListenStatus status;
  final String? text;
}

/// Pregunta por voz (implementación: reconocedor de voz de Android en el
/// plugin). Solo vuelve el texto; la app no graba audio.
abstract interface class ICoachListener {
  /// Escucha una pregunta en [locale] (es, en, pt o fr). El permiso del
  /// micrófono lo pide la pantalla antes.
  Future<CoachHeard> listen({required String locale});

  Future<void> cancel();
}

/// El historial que se manda: los últimos [CoachChatLimits.maxMessages]
/// mensajes, empezando por la persona (el servidor exige que alternen).
List<CoachChatMessage> trimChatHistory(List<CoachChatMessage> messages) {
  var start = messages.length > CoachChatLimits.maxMessages ? messages.length - CoachChatLimits.maxMessages : 0;
  while (start < messages.length && !messages[start].fromUser) {
    start++;
  }
  return messages.sublist(start);
}

/// Permiso del micrófono para preguntar por voz.
enum MicAccess { granted, denied, permanentlyDenied }

abstract interface class ICoachMicPermission {
  Future<MicAccess> status();
  Future<MicAccess> request();
}
