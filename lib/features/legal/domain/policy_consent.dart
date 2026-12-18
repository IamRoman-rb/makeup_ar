/// Qué versión de los términos y la política de privacidad aceptó la cuenta,
/// y cuándo. Es la prueba del consentimiento y vive en el servidor
/// (docs/ar_engine/AI_SERVER.md §Aceptación de términos y privacidad): una copia
/// solo en el teléfono no prueba nada. Dominio puro: sin Flutter ni HTTP.
library;

/// Última aceptación registrada en el servidor.
final class AcceptedPolicy {
  const AcceptedPolicy({required this.version, required this.acceptedAt});

  final String version;
  final DateTime acceptedAt;
}

enum PolicyConsentFailure { offline, unavailable }

final class PolicyConsentException implements Exception {
  const PolicyConsentException(this.failure);

  final PolicyConsentFailure failure;

  @override
  String toString() => 'PolicyConsentException(${failure.name})';
}

abstract interface class IPolicyConsent {
  /// La última versión aceptada (de términos y privacidad, que van juntos);
  /// null si nunca aceptó ninguna. Lanza [PolicyConsentException].
  Future<AcceptedPolicy?> accepted();

  /// Registra que aceptó [version] ahora. Lanza [PolicyConsentException].
  Future<AcceptedPolicy> accept(String version);
}

abstract final class PolicyConsentRules {
  /// Mismo formato que el servidor (POLICY_VERSION en shared/contracts.ts).
  static final RegExp _version = RegExp(r'^[A-Za-z0-9 ._:\-]{1,40}$');

  static bool isValidVersion(String version) => _version.hasMatch(version.trim());

  /// Hay que pedir que acepte: hay una versión vigente configurada y la
  /// última aceptada es otra (o ninguna). Sin versión configurada (build de
  /// desarrollo) no se pide nada.
  static bool needsAcceptance({required String current, required AcceptedPolicy? accepted}) {
    final version = current.trim();
    if (!isValidVersion(version)) return false;
    return accepted?.version != version;
  }
}
