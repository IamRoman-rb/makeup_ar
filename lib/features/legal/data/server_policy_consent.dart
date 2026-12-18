import '../../../shared/data/ai_server_client.dart';
import '../domain/policy_consent.dart';

/// [IPolicyConsent] sobre `GET/POST /v1/account/consents` con el token de la
/// sesión ([_authorized] refresca el access si hace falta).
final class ServerPolicyConsent implements IPolicyConsent {
  ServerPolicyConsent(this._client, this._authorized);

  final AiServerClient _client;
  final Future<T> Function<T>(Future<T> Function(String accessToken) call) _authorized;

  static const Duration _timeout = Duration(seconds: 20);

  @override
  Future<AcceptedPolicy?> accepted() async {
    final json = await _call(() => _authorized((token) => _client.get('/v1/account/consents', bearer: token, timeout: _timeout)));
    return parse(json);
  }

  @override
  Future<AcceptedPolicy> accept(String version) async {
    final json = await _call(
      () => _authorized((token) => _client.post('/v1/account/consents', {'version': version.trim()}, bearer: token, timeout: _timeout)),
    );
    return parse(json) ?? (throw const PolicyConsentException(PolicyConsentFailure.unavailable));
  }

  /// Términos y privacidad se aceptan juntos: si las dos últimas no son la
  /// misma versión, no hay aceptación completa. Vale la fecha más vieja.
  static AcceptedPolicy? parse(Map<String, Object?> json) {
    final privacy = _record(json['privacy']);
    final terms = _record(json['terms']);
    if (privacy == null || terms == null || privacy.version != terms.version) return null;
    return privacy.acceptedAt.isBefore(terms.acceptedAt) ? privacy : terms;
  }

  static AcceptedPolicy? _record(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final version = json['version'];
    final at = json['acceptedAt'];
    final acceptedAt = at is String ? DateTime.tryParse(at) : null;
    if (version is! String || acceptedAt == null) return null;
    return AcceptedPolicy(version: version, acceptedAt: acceptedAt);
  }

  Future<Map<String, Object?>> _call(Future<Map<String, Object?>> Function() request) async {
    try {
      return await request();
    } on AiServerException catch (e) {
      throw PolicyConsentException(
        e.error == AiServerError.offline ? PolicyConsentFailure.offline : PolicyConsentFailure.unavailable,
      );
    }
  }
}
