import 'package:flutter/foundation.dart';

import '../../../shared/data/ai_server_client.dart';
import '../domain/dni.dart';
import '../domain/identity_registry.dart';

/// DNI único entre teléfonos con el servidor (server/src/identity.ts).
///
/// El DNI viaja por HTTPS solo para esto; el servidor guarda una huella (HMAC
/// con un secreto que solo él tiene), nunca el número. En los logs de la app
/// no aparece el DNI.
final class ServerIdentityRegistry implements IIdentityRegistry {
  ServerIdentityRegistry(this._client);

  final AiServerClient _client;

  static const Duration _timeout = Duration(seconds: 15);

  @override
  Future<DniClaim> claim({required String userId, required Dni dni}) async {
    try {
      await _client.post('/v1/identity/dni', {'userId': userId, 'dni': dni.digits}, timeout: _timeout);
      return DniClaim.ok;
    } on AiServerException catch (e) {
      return switch (e.error) {
        AiServerError.conflict => DniClaim.taken,
        AiServerError.offline => DniClaim.offline,
        _ => DniClaim.unavailable,
      };
    }
  }

  @override
  Future<void> release(String userId) async {
    try {
      await _client.delete('/v1/identity/${Uri.encodeComponent(userId)}', timeout: _timeout);
    } on AiServerException catch (e) {
      debugPrint('makeup_identity: no se liberó el DNI (${e.error.name})');
    }
  }
}
