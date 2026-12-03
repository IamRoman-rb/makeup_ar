import 'dart:async';
import 'dart:io';

import 'package:ar_makeup_app/shared/data/ai_server_client.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late List<({String method, Uri uri, Map<String, Object?>? body})> calls;

  AiServerClient client(FutureOr<AiHttpResponse> Function() respond) {
    calls = [];
    return AiServerClient(
      Uri.parse('https://ia.example.com/base/'),
      transport: (method, uri, {body, required timeout}) async {
        calls.add((method: method, uri: uri, body: body));
        return respond();
      },
    );
  }

  test('arma la URL con la base y manda el cuerpo', () async {
    final c = client(() => const AiHttpResponse(200, {'ok': true}));
    expect(await c.get('/v1/me', query: {'userId': 'u-1'}), {'ok': true});
    expect(calls.single.uri.toString(), 'https://ia.example.com/base/v1/me?userId=u-1');
    await c.post('/v1/recipes', {'a': 1});
    expect(calls.last.method, 'POST');
    expect(calls.last.body, {'a': 1});
  });

  test('status y código del servidor -> errores', () {
    expect(AiServerClient.errorFor(402, null), AiServerError.notVip);
    expect(AiServerClient.errorFor(429, null), AiServerError.quotaExhausted);
    expect(AiServerClient.errorFor(400, null), AiServerError.invalidInput);
    expect(AiServerClient.errorFor(413, null), AiServerError.invalidInput);
    expect(AiServerClient.errorFor(422, {'error': 'no_valid_variants'}), AiServerError.noValidVariants);
    expect(AiServerClient.errorFor(422, {'error': 'refused'}), AiServerError.refused);
    expect(AiServerClient.errorFor(503, null), AiServerError.unavailable);
    expect(AiServerClient.errorFor(404, null), AiServerError.unknown);
  });

  test('sin red o timeout = offline; 200 sin objeto = unknown', () async {
    Future<AiServerError> errorOf(FutureOr<AiHttpResponse> Function() respond) async {
      try {
        await client(respond).get('/v1/me');
      } on AiServerException catch (e) {
        return e.error;
      }
      fail('no tiró');
    }

    expect(await errorOf(() => throw const SocketException('x')), AiServerError.offline);
    expect(await errorOf(() => throw TimeoutException('x')), AiServerError.offline);
    expect(await errorOf(() => const AiHttpResponse(200, [1])), AiServerError.unknown);
    expect(await errorOf(() => const AiHttpResponse(402, {'error': 'not_vip'})), AiServerError.notVip);
  });

  test('sin AI_SERVER_URL no hay cliente', () {
    expect(AiServerClient.fromEnvironment(), isNull);
  });
}
