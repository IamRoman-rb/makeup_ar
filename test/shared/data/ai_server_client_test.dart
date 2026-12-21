import 'dart:async';
import 'dart:io';

import 'package:ar_makeup_app/shared/data/ai_server_client.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late List<({String method, Uri uri, Map<String, Object?>? body, String? bearer})> calls;

  AiServerClient client(FutureOr<AiHttpResponse> Function() respond) {
    calls = [];
    return AiServerClient(
      Uri.parse('https://ia.example.com/base/'),
      transport: (method, uri, {body, bearer, required timeout}) async {
        calls.add((method: method, uri: uri, body: body, bearer: bearer));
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
    expect(calls.last.bearer, isNull);
  });

  test('Bearer, PATCH, DELETE con cuerpo y 201 del registro', () async {
    final c = client(() => const AiHttpResponse(201, {'ok': true}));
    expect(await c.post('/v1/auth/register', {'a': 1}), {'ok': true});
    await c.get('/v1/account', bearer: 'ga_1');
    expect(calls.last.bearer, 'ga_1');
    await c.patch('/v1/account', {'name': 'Ana'}, bearer: 'ga_1');
    expect(calls.last.method, 'PATCH');
    expect(calls.last.body, {'name': 'Ana'});
    await c.delete('/v1/account', body: {'password': 'x'}, bearer: 'ga_1');
    expect((calls.last.method, calls.last.bearer), ('DELETE', 'ga_1'));
    expect(calls.last.body, {'password': 'x'});
  });

  test('el código del servidor viaja en la excepción', () async {
    try {
      await client(() => const AiHttpResponse(409, {'error': 'email_taken', 'message': 'x'})).post('/v1/auth/register', {});
      fail('no tiró');
    } on AiServerException catch (e) {
      expect((e.error, e.status, e.code), (AiServerError.conflict, 409, 'email_taken'));
    }
  });

  test('status y código del servidor -> errores', () {
    expect(AiServerClient.errorFor(401, {'error': 'unauthorized'}), AiServerError.unauthorized);
    expect(AiServerClient.errorFor(402, null), AiServerError.notVip);
    expect(AiServerClient.errorFor(403, {'error': 'too_young'}), AiServerError.forbidden);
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

  group('dirección del servidor (pentest 2026-12-20)', () {
    bool ok(String url) => AiServerClient.isAllowedBaseUrl(Uri.parse(url));

    test('HTTPS se acepta', () {
      expect(ok('https://glamur.site'), isTrue);
      expect(ok('https://glamur.site/base/'), isTrue);
    });

    test('HTTP solo contra el propio teléfono (adb reverse)', () {
      expect(ok('http://127.0.0.1:8790'), isTrue);
      expect(ok('http://localhost:8790'), isTrue);
      expect(ok('http://glamur.site'), isFalse);
      expect(ok('http://192.168.0.10:8790'), isFalse);
    });

    test('sin host, con usuario o con otro esquema se rechaza', () {
      expect(ok('https://user:clave@glamur.site'), isFalse);
      expect(ok('ftp://glamur.site'), isFalse);
      expect(ok('glamur.site'), isFalse);
    });
  });
}
