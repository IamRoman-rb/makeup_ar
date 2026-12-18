/// Consentimiento para mandar las preguntas de Guíame a Anthropic, en EE.UU.
/// (transferencia internacional a un país sin nivel adecuado: art. 12 de la
/// Ley 25.326). Es aparte de los términos y la política, opcional y se puede
/// retirar. La prueba vive en el servidor, que además rechaza la guía con IA
/// sin él (`403 consent_required`). Dominio puro: sin Flutter ni HTTP.
library;

import 'policy_consent.dart';

enum AiTransferStatus {
  /// Nunca lo dio: la primera vez que use Guíame se le pregunta.
  never,
  granted,

  /// Lo retiró: no se mandan más preguntas hasta que lo vuelva a dar.
  withdrawn,
}

abstract interface class IAiTransferConsent {
  /// Lanza [PolicyConsentException].
  Future<AiTransferStatus> status();

  /// Lo da para [version] de la política. Lanza [PolicyConsentException].
  Future<void> grant(String version);

  /// Lo retira. Lanza [PolicyConsentException].
  Future<void> withdraw();
}
