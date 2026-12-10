import 'dart:async';

import 'package:ar_makeup_app/features/auth/data/secure_session_token_store.dart';
import 'package:ar_makeup_app/features/auth/data/server_session.dart';
import 'package:ar_makeup_app/features/auth/domain/auth_server.dart';
import 'package:ar_makeup_app/shared/data/ai_server_client.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_auth_server.dart';

void main() {
  late FakeAuthServer server;
  late MemorySessionTokenStore store;
  late DateTime now;
  late ServerSession session;

  setUp(() async {
    now = DateTime(2026, 12, 10, 12);
    server = FakeAuthServer(now: () => now)..seed(id: 'user-0001', email: 'ana@mail.com', password: 'secreta1234');
    store = MemorySessionTokenStore();
    session = ServerSession(server, store, clock: () => now);
    await session.start((await server.login(email: 'ana@mail.com', password: 'secreta1234')).tokens);
  });

  tearDown(() => session.dispose());

  test('usa el access vigente sin refrescar y lo guarda en el almacén', () async {
    final used = await session.authorized((access) async => access);
    expect(used, store.current?.accessToken);
    expect(server.refreshCount, 0);
  });

  test('refresca antes de usar un access que vence en menos de un minuto', () async {
    final before = store.current?.accessToken;
    now = now.add(const Duration(minutes: 59, seconds: 30));
    final used = await session.authorized((access) async => access);
    expect(server.refreshCount, 1);
    expect(used, isNot(before));
    expect(store.current?.accessToken, used);
  });

  test('single-flight: dos pedidos que refrescan a la vez gastan un solo refresh', () async {
    server.revokeAccess();
    final gate = Completer<void>();
    server.refreshGate = gate;
    Future<String> call() => session.authorized((access) => server.fetchAccount(access).then((a) => a.id));
    final first = call();
    final second = call();
    await pumpEventQueue();
    gate.complete();
    expect(await Future.wait([first, second]), ['user-0001', 'user-0001']);
    // Con dos refresh el segundo reusaría el viejo y el servidor cerraría la sesión.
    expect(server.refreshCount, 1);
    expect(session.hasTokens, isTrue);
  });

  test('un 401 del cliente HTTP también refresca y reintenta una vez', () async {
    var attempts = 0;
    final result = await session.authorized((access) async {
      attempts++;
      if (attempts == 1) throw const AiServerException(AiServerError.unauthorized, status: 401);
      return access;
    });
    expect(attempts, 2);
    expect(result, store.current?.accessToken);
  });

  test('refresh rechazado: borra los tokens y avisa que venció', () async {
    server.revokeAll();
    var expired = 0;
    final sub = session.expired.listen((_) => expired++);
    await expectLater(
      session.authorized((access) => server.fetchAccount(access)),
      throwsA(isA<AuthServerException>().having((e) => e.error, 'error', AuthServerError.sessionExpired)),
    );
    await pumpEventQueue();
    expect(expired, 1);
    expect(session.hasTokens, isFalse);
    expect(store.current, isNull);
    await sub.cancel();
  });

  test('sin red al refrescar: la sesión sigue guardada', () async {
    now = now.add(const Duration(hours: 2));
    server.failAll = AuthServerError.offline;
    await expectLater(
      session.authorized((access) async => access),
      throwsA(isA<AuthServerException>().having((e) => e.error, 'error', AuthServerError.offline)),
    );
    expect(session.hasTokens, isTrue);
    expect(store.current, isNotNull);
  });

  test('sin sesión: sessionExpired sin llamar al servidor', () async {
    await session.clear();
    await expectLater(session.authorized((access) async => access), throwsA(isA<AuthServerException>()));
    expect(server.refreshCount, 0);
  });

  test('carga los tokens guardados al arrancar', () async {
    final restarted = ServerSession(server, store, clock: () => now);
    await restarted.load();
    expect(restarted.hasTokens, isTrue);
    expect(restarted.refreshToken, store.current?.refreshToken);
    await restarted.dispose();
  });

  test('SessionTokens: JSON ida y vuelta; JSON roto = sin sesión', () {
    final tokens = SessionTokens(accessToken: 'ga_1', refreshToken: 'gr_1', accessExpiresAt: DateTime.utc(2026, 12, 10, 13));
    final back = SessionTokens.tryFromJson(tokens.toJson());
    expect((back?.accessToken, back?.refreshToken, back?.accessExpiresAt), ('ga_1', 'gr_1', DateTime.utc(2026, 12, 10, 13)));
    expect(SessionTokens.tryFromJson({'accessToken': 'x'}), isNull);
    expect(SessionTokens.tryFromJson('nada'), isNull);
  });
}
