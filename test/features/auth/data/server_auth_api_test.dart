import 'dart:io';

import 'package:ar_makeup_app/features/auth/data/server_auth_api.dart';
import 'package:ar_makeup_app/features/auth/domain/app_user.dart';
import 'package:ar_makeup_app/features/auth/domain/auth_server.dart';
import 'package:ar_makeup_app/shared/data/ai_server_client.dart';
import 'package:flutter_test/flutter_test.dart';

const _account = {
  'id': '7f0c2a52-6a0e-4f5e-9d61-1a2b3c4d5e6f',
  'email': 'ana@mail.com',
  'name': 'Ana',
  'birthDate': '1990-05-04',
  'skinType': 'Dry',
  'skinTone': 'Tan',
  'preferences': ['Natural'],
  'vip': true,
  'premiumUntil': '2027-01-10T15:00:00.000Z',
  'createdAt': '2026-12-01T10:00:00.000Z',
};

const _tokens = {'accessToken': 'ga_1', 'refreshToken': 'gr_1', 'expiresIn': 3600};

void main() {
  late List<({String method, String path, Map<String, Object?>? body, String? bearer})> calls;
  final now = DateTime.utc(2026, 12, 10, 12);

  ServerAuthApi api(AiHttpResponse Function(String path) respond) {
    calls = [];
    final client = AiServerClient(Uri.parse('http://127.0.0.1:8790'), transport: (method, uri, {body, bearer, required timeout}) async {
      calls.add((method: method, path: uri.path, body: body, bearer: bearer));
      return respond(uri.path);
    });
    return ServerAuthApi(client, clock: () => now);
  }

  test('registro: manda el id local, el DNI, el perfil y la aceptación; lee cuenta y tokens', () async {
    final session = await api((_) => const AiHttpResponse(201, {'account': _account, ..._tokens})).register(RegisterRequest(
      id: '7f0c2a52-6a0e-4f5e-9d61-1a2b3c4d5e6f',
      email: ' Ana@Mail.com',
      password: 'secreta1234',
      profile: const UserProfile(name: 'Ana', skinType: 'Dry', skinTone: 'Tan', preferences: ['Natural']),
      dni: '30123456',
      birthDate: DateTime(1990, 5, 4),
    ));
    final call = calls.single;
    expect((call.method, call.path, call.bearer), ('POST', '/v1/auth/register', null));
    expect(call.body, {
      'id': '7f0c2a52-6a0e-4f5e-9d61-1a2b3c4d5e6f',
      'email': 'ana@mail.com',
      'password': 'secreta1234',
      'name': 'Ana',
      'birthDate': '1990-05-04',
      'dni': '30123456',
      'skinType': 'Dry',
      'skinTone': 'Tan',
      'preferences': ['Natural'],
      'acceptTerms': true,
    });
    expect(session.account.premiumUntil, DateTime.utc(2027, 1, 10, 15));
    expect(session.account.preferences, ['Natural']);
    expect(session.tokens.accessToken, 'ga_1');
    expect(session.tokens.accessExpiresAt, now.add(const Duration(hours: 1)));
  });

  test('rutas de la cuenta con Bearer', () async {
    final a = api((path) => switch (path) {
          '/v1/account/password' => const AiHttpResponse(200, _tokens),
          '/v1/account' => const AiHttpResponse(200, _account),
          _ => const AiHttpResponse(200, {'ok': true}),
        });
    expect((await a.fetchAccount('ga_1')).email, 'ana@mail.com');
    await a.updateAccount('ga_1', const UserProfile(name: 'Ana', skinTone: 'Tan'));
    expect((calls.last.method, calls.last.bearer, calls.last.body?['skinTone']), ('PATCH', 'ga_1', 'Tan'));
    expect(calls.last.body?.containsKey('dni'), isFalse);
    expect((await a.changePassword('ga_1', current: 'a', next: 'b')).refreshToken, 'gr_1');
    expect(calls.last.body, {'currentPassword': 'a', 'newPassword': 'b'});
    await a.deleteAccount('ga_1', password: 'secreta1234');
    expect(calls.last.method, 'DELETE');
    expect(calls.last.body, {'password': 'secreta1234'});
    await a.logout('gr_1');
    expect(calls.last.path, '/v1/auth/logout');
    expect(calls.last.body, {'refreshToken': 'gr_1'});
  });

  group('errores', () {
    Future<AuthServerError> errorOf(Future<Object?> Function(ServerAuthApi a) call, AiHttpResponse response) async {
      try {
        await call(api((_) => response));
      } on AuthServerException catch (e) {
        return e.error;
      }
      fail('no tiró');
    }

    Future<Object?> login(ServerAuthApi a) => a.login(email: 'ana@mail.com', password: 'x');
    Future<Object?> fetch(ServerAuthApi a) => a.fetchAccount('ga_1');
    Future<Object?> register(ServerAuthApi a) => a.register(RegisterRequest(
          id: 'x',
          email: 'ana@mail.com',
          password: 'secreta1234',
          profile: const UserProfile(name: 'Ana'),
          dni: '30123456',
          birthDate: DateTime(1990),
        ));

    test('401: credenciales en el login, sesión vencida en las demás', () async {
      expect(await errorOf(login, const AiHttpResponse(401, {'error': 'unauthorized'})), AuthServerError.invalidCredentials);
      expect(await errorOf(fetch, const AiHttpResponse(401, {'error': 'unauthorized'})), AuthServerError.sessionExpired);
      expect(await errorOf((a) => a.refresh('gr_1'), const AiHttpResponse(401, null)), AuthServerError.sessionExpired);
    });

    test('códigos del servidor', () async {
      expect(await errorOf(register, const AiHttpResponse(409, {'error': 'email_taken'})), AuthServerError.emailTaken);
      expect(await errorOf(register, const AiHttpResponse(409, {'error': 'dni_taken'})), AuthServerError.dniTaken);
      expect(await errorOf(register, const AiHttpResponse(409, {'error': 'conflict'})), AuthServerError.idTaken);
      expect(await errorOf(register, const AiHttpResponse(403, {'error': 'too_young'})), AuthServerError.tooYoung);
      expect(await errorOf(register, const AiHttpResponse(400, {'error': 'invalid_input'})), AuthServerError.invalid);
      expect(await errorOf(login, const AiHttpResponse(429, {'error': 'rate_limited'})), AuthServerError.rateLimited);
      expect(await errorOf(login, const AiHttpResponse(423, {'error': 'locked'})), AuthServerError.rateLimited);
      expect(await errorOf(login, const AiHttpResponse(503, null)), AuthServerError.unavailable);
      expect(await errorOf(login, const AiHttpResponse(200, {'account': _account})), AuthServerError.unknown);
    });

    test('sin red', () async {
      final a = ServerAuthApi(AiServerClient(Uri.parse('http://127.0.0.1:8790'),
          transport: (method, uri, {body, bearer, required timeout}) async => throw const SocketException('x')));
      await expectLater(
        a.login(email: 'ana@mail.com', password: 'x'),
        throwsA(isA<AuthServerException>().having((e) => e.error, 'error', AuthServerError.offline)),
      );
    });
  });
}
