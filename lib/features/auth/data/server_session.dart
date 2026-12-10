import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../shared/data/ai_server_client.dart';
import '../domain/auth_server.dart';

/// Dueña de los tokens de la sesión del servidor.
///
/// - Antes de cada pedido, si el access vence en menos de un minuto, lo
///   refresca.
/// - Un 401 en un pedido autenticado refresca una vez y reintenta.
/// - El refresh es **single-flight**: el servidor rota el refresh token y
///   reusar uno viejo revoca toda la sesión, así que dos pedidos que
///   refrescan a la vez comparten el mismo refresh.
/// - Si el refresh es rechazado, borra los tokens y avisa por [expired]. Sin
///   red, no borra nada: la sesión sigue para cuando vuelva.
final class ServerSession {
  ServerSession(this._server, this._store, {this._clock = DateTime.now});

  final IAuthServer _server;
  final ISessionTokenStore _store;
  final DateTime Function() _clock;

  SessionTokens? _tokens;
  Future<void>? _loading;
  Future<SessionTokens>? _refreshing;
  final StreamController<void> _expired = StreamController<void>.broadcast();

  /// La sesión venció o la revocó el servidor: hay que volver a entrar.
  Stream<void> get expired => _expired.stream;

  /// Lee los tokens guardados (una vez).
  Future<void> load() => _loading ??= _store.read().then((t) => _tokens = t, onError: (Object e) {
        // Keystore ilegible: sin sesión (se vuelve a entrar), nunca un crash.
        debugPrint('makeup_auth: tokens ilegibles (${e.runtimeType})');
        _tokens = null;
      });

  bool get hasTokens => _tokens != null;

  String? get refreshToken => _tokens?.refreshToken;

  Future<void> start(SessionTokens tokens) async {
    _tokens = tokens;
    _loading ??= Future<void>.value();
    await _store.write(tokens);
  }

  Future<void> clear() async {
    _tokens = null;
    _loading ??= Future<void>.value();
    await _store.clear();
  }

  /// Corre [call] con un access válido. Lanza [AuthServerException]
  /// (sessionExpired sin sesión) o lo que lance [call].
  Future<T> authorized<T>(Future<T> Function(String accessToken) call) async {
    await load();
    var tokens = _tokens;
    if (tokens == null) throw const AuthServerException(AuthServerError.sessionExpired);
    if (tokens.expiresSoon(_clock())) tokens = await _refresh(tokens);
    try {
      return await call(tokens.accessToken);
    } catch (e) {
      if (!_isUnauthorized(e)) rethrow;
      final fresh = await _refresh(tokens);
      return call(fresh.accessToken);
    }
  }

  static bool _isUnauthorized(Object e) =>
      (e is AiServerException && e.error == AiServerError.unauthorized) ||
      (e is AuthServerException && e.error == AuthServerError.sessionExpired);

  Future<SessionTokens> _refresh(SessionTokens used) {
    final current = _tokens;
    if (current == null) return Future.error(const AuthServerException(AuthServerError.sessionExpired));
    // Otro pedido ya lo refrescó: se usa el nuevo, sin gastar otro refresh.
    if (current.refreshToken != used.refreshToken) return Future.value(current);
    return _refreshing ??= _doRefresh(current.refreshToken).whenComplete(() => _refreshing = null);
  }

  Future<SessionTokens> _doRefresh(String refreshToken) async {
    try {
      final fresh = await _server.refresh(refreshToken);
      await start(fresh);
      return fresh;
    } on AuthServerException catch (e) {
      if (e.error == AuthServerError.sessionExpired || e.error == AuthServerError.invalid) {
        await clear();
        _expired.add(null);
      }
      rethrow;
    }
  }

  @visibleForTesting
  Future<void> dispose() => _expired.close();
}
