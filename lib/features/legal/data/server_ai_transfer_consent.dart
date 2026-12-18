import '../../../shared/data/ai_server_client.dart';
import '../domain/ai_transfer_consent.dart';
import '../domain/policy_consent.dart';

/// [IAiTransferConsent] sobre `GET/POST/DELETE /v1/account/consents/ai` con el
/// token de la sesión. Respuesta: `{ai: {status: granted|withdrawn, version,
/// at}}` o `{ai: null}` si nunca lo dio.
final class ServerAiTransferConsent implements IAiTransferConsent {
  ServerAiTransferConsent(this._client, this._authorized);

  final AiServerClient _client;
  final Future<T> Function<T>(Future<T> Function(String accessToken) call) _authorized;

  static const String path = '/v1/account/consents/ai';
  static const Duration _timeout = Duration(seconds: 20);

  @override
  Future<AiTransferStatus> status() async =>
      parse(await _call(() => _authorized((token) => _client.get(path, bearer: token, timeout: _timeout))));

  @override
  Future<void> grant(String version) async {
    final json = await _call(
      () => _authorized((token) => _client.post(path, {'version': version.trim()}, bearer: token, timeout: _timeout)),
    );
    if (parse(json) != AiTransferStatus.granted) throw const PolicyConsentException(PolicyConsentFailure.unavailable);
  }

  @override
  Future<void> withdraw() async {
    await _call(() => _authorized((token) => _client.delete(path, bearer: token, timeout: _timeout)));
  }

  static AiTransferStatus parse(Map<String, Object?> json) {
    final ai = json['ai'];
    if (ai is! Map<String, Object?>) return AiTransferStatus.never;
    return switch (ai['status']) {
      'granted' => AiTransferStatus.granted,
      'withdrawn' => AiTransferStatus.withdrawn,
      _ => AiTransferStatus.never,
    };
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
