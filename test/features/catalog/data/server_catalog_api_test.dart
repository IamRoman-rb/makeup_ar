import 'package:ar_makeup_app/features/ar/domain/recipe_presets.dart';
import 'package:ar_makeup_app/features/catalog/data/server_catalog_api.dart';
import 'package:ar_makeup_app/features/catalog/domain/catalog_sync.dart';
import 'package:ar_makeup_app/shared/data/ai_server_client.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, Object?> _itemJson(String id, {Object? name, Object? thumbnail = '/thumbs/preset-x.webp'}) => {
      'id': id,
      'name': name ?? {'es': 'Gótico vampiro', 'en': 'Gothic vampire', 'fr': ''},
      'category': 'Gothic',
      'vipOnly': false,
      'recipe': RecipePresets.all.first.recipe.toJson(),
      'thumbnailUrl': thumbnail,
      'updatedAt': '2026-12-09T12:00:00.000Z',
      'version': 2,
    };

void main() {
  final calls = <Uri>[];
  AiHttpResponse response = const AiHttpResponse(200, {});

  ServerCatalogApi api(String base) => ServerCatalogApi(AiServerClient(
        Uri.parse(base),
        transport: (method, uri, {body, bearer, required timeout}) async {
          calls.add(uri);
          expect((method, bearer), ('GET', null), reason: 'ruta pública, sin token');
          return response;
        },
      ));

  setUp(calls.clear);

  test('GET /v1/catalog?since=N y lee el contrato; un ítem malo se cuenta y se salta', () async {
    response = AiHttpResponse(200, {
      'version': 11,
      'items': [_itemJson('preset-gothic_vampire'), _itemJson('MAL id'), _itemJson('sin-es', name: {'en': 'x'})],
      'deleted': ['preset-viejo', 3],
    });
    final changes = await api('https://glamur.site').changes(since: 4);
    expect(calls.single.toString(), 'https://glamur.site/v1/catalog?since=4');
    expect((changes.version, changes.items.length, changes.skipped), (11, 1, 2));
    expect(changes.deleted, ['preset-viejo']);
    final item = changes.items.single;
    expect(item.names, {'es': 'Gótico vampiro', 'en': 'Gothic vampire'}, reason: 'sin textos vacíos');
    expect((item.category, item.vipOnly, item.version, item.minEngine), ('Gothic', false, 2, null));
    expect(item.updatedAt, DateTime.utc(2026, 12, 9, 12));
  });

  test('errores: sin red → offline, 5xx → unavailable, cuerpo raro → invalid', () async {
    final a = api('https://glamur.site');
    Future<CatalogRemoteError?> errorOf() async {
      try {
        await a.changes(since: 0);
        return null;
      } on CatalogRemoteException catch (e) {
        return e.error;
      }
    }

    response = const AiHttpResponse(503, {'error': 'unavailable'});
    expect(await errorOf(), CatalogRemoteError.unavailable);
    response = const AiHttpResponse(200, {'items': []});
    expect(await errorOf(), CatalogRemoteError.invalid);
    final offline = ServerCatalogApi(AiServerClient(
      Uri.parse('https://glamur.site'),
      transport: (method, uri, {body, bearer, required timeout}) async =>
          throw const AiServerException(AiServerError.offline),
    ));
    await expectLater(offline.changes(since: 0),
        throwsA(isA<CatalogRemoteException>().having((e) => e.error, 'error', CatalogRemoteError.offline)));
  });

  test('portadas: /thumbs/ contra el servidor, https tal cual, el resto no', () {
    final a = api('http://127.0.0.1:8790');
    expect(a.imageUrl('/thumbs/preset-day_champagne.webp'), 'http://127.0.0.1:8790/thumbs/preset-day_champagne.webp');
    expect(a.imageUrl('https://cdn.test/a.webp'), 'https://cdn.test/a.webp');
    expect(a.imageUrl('http://otro.test/a.webp'), isNull);
    expect(a.imageUrl('/thumbs/../v1/x'), isNull);
    expect(a.imageUrl('/otra/a.webp'), isNull);
    expect(a.imageUrl(null), isNull);
  });
}
