import 'package:flutter/foundation.dart';

import '../../../shared/data/ai_server_client.dart';
import '../domain/ai_access.dart';

/// [IAiAccountService] con `GET /v1/me` del servidor de IA.
final class ServerAiAccountService implements IAiAccountService {
  ServerAiAccountService(this._client, this._userId);

  final AiServerClient _client;
  final String? Function() _userId;

  @override
  Future<AiAccount?> fetch() async {
    final userId = _userId();
    if (userId == null) return null;
    try {
      return AiAccount.fromJson(await _client.get('/v1/me', query: {'userId': userId}));
    } on AiServerException catch (e) {
      debugPrint('AI_SERVER me: ${e.error.name}');
      return null;
    }
  }
}
