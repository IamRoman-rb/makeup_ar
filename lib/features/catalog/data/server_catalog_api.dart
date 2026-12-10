import '../../../shared/data/ai_server_client.dart';
import '../domain/catalog_sync.dart';

/// [ICatalogRemote] sobre `GET /v1/catalog?since=` (público, sin token).
final class ServerCatalogApi implements ICatalogRemote {
  ServerCatalogApi(this._client);

  final AiServerClient _client;

  @override
  Future<CatalogChanges> changes({required int since}) async {
    final Map<String, Object?> body;
    try {
      body = await _client.get('/v1/catalog', query: {'since': '$since'});
    } on AiServerException catch (e) {
      throw CatalogRemoteException(switch (e.error) {
        AiServerError.offline => CatalogRemoteError.offline,
        AiServerError.unavailable => CatalogRemoteError.unavailable,
        _ => CatalogRemoteError.invalid,
      });
    }
    return CatalogChanges.tryFromJson(body) ?? (throw const CatalogRemoteException(CatalogRemoteError.invalid));
  }

  @override
  String? imageUrl(String? thumbnailUrl) {
    if (thumbnailUrl == null || thumbnailUrl.isEmpty) return null;
    if (thumbnailUrl.startsWith('https://')) return thumbnailUrl;
    // Sin `..`: una portada relativa no sale de /thumbs/.
    if (thumbnailUrl.startsWith('/thumbs/') && !thumbnailUrl.contains('..')) {
      return _client.resolve(thumbnailUrl).toString();
    }
    return null;
  }
}
