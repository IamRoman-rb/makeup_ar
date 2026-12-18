import '../../../shared/data/ai_server_client.dart';
import '../../../shared/data/local_db/json_columns.dart';
import '../domain/app_user.dart';
import '../domain/auth_server.dart';

/// [IAuthServer] sobre las rutas `/v1/auth` y `/v1/account` del servidor
/// (docs/ar_engine/AI_SERVER.md §Cuentas y tokens).
final class ServerAuthApi implements IAuthServer {
  ServerAuthApi(this._client, {this._clock = DateTime.now});

  final AiServerClient _client;
  final DateTime Function() _clock;

  static const Duration _timeout = Duration(seconds: 20);

  @override
  Future<AuthSession> register(RegisterRequest request) async {
    final profile = request.profile;
    final json = await _call(() => _client.post(
          '/v1/auth/register',
          {
            'id': request.id,
            'email': AuthRules.normalizeEmail(request.email),
            'password': request.password,
            'name': profile.name,
            'birthDate': formatIsoDate(request.birthDate),
            'skinType': profile.skinType,
            'preferences': profile.preferences,
            // Solo se llama después de la casilla de aceptación del registro.
            'acceptTerms': true,
            if (request.policyVersion case final version? when version.trim().isNotEmpty) 'policyVersion': version.trim(),
          },
          timeout: _timeout,
        ));
    return _session(json);
  }

  @override
  Future<AuthSession> login({required String email, required String password}) async {
    final json = await _call(
      () => _client.post('/v1/auth/login', {'email': AuthRules.normalizeEmail(email), 'password': password}, timeout: _timeout),
      unauthorized: AuthServerError.invalidCredentials,
    );
    return _session(json);
  }

  @override
  Future<SessionTokens> refresh(String refreshToken) async {
    final json = await _call(() => _client.post('/v1/auth/refresh', {'refreshToken': refreshToken}, timeout: _timeout));
    return _tokens(json);
  }

  @override
  Future<void> logout(String refreshToken) async {
    await _call(() => _client.post('/v1/auth/logout', {'refreshToken': refreshToken}, timeout: _timeout));
  }

  @override
  Future<RemoteAccount> fetchAccount(String accessToken) async =>
      _account(await _call(() => _client.get('/v1/account', bearer: accessToken, timeout: _timeout)));

  @override
  Future<RemoteAccount> updateAccount(String accessToken, UserProfile profile) async {
    final json = await _call(() => _client.patch(
          '/v1/account',
          {
            'name': profile.name,
            'skinType': profile.skinType,
            'preferences': profile.preferences,
          },
          bearer: accessToken,
          timeout: _timeout,
        ));
    return _account(json);
  }

  @override
  Future<SessionTokens> changePassword(String accessToken, {required String current, required String next}) async {
    final json = await _call(
      () => _client.post('/v1/account/password', {'currentPassword': current, 'newPassword': next},
          bearer: accessToken, timeout: _timeout),
      // 401 con un access válido: la contraseña actual no es (lo distingue
      // el código; un token vencido llega como "unauthorized" también, y
      // ServerSession lo refresca antes de llegar acá).
      unauthorized: AuthServerError.invalidCredentials,
    );
    return _tokens(json);
  }

  @override
  Future<void> deleteAccount(String accessToken, {required String password}) async {
    await _call(
      () => _client.delete('/v1/account', body: {'password': password}, bearer: accessToken, timeout: _timeout),
      unauthorized: AuthServerError.invalidCredentials,
    );
  }

  @override
  Future<void> requestPasswordReset({required String email, required String locale}) async {
    await _call(() => _client.post(
          '/v1/auth/password/forgot',
          {'email': AuthRules.normalizeEmail(email), 'locale': locale},
          timeout: _timeout,
        ));
  }

  @override
  Future<void> resetPassword({required String email, required String code, required String newPassword}) async {
    await _call(() => _client.post(
          '/v1/auth/password/reset',
          {'email': AuthRules.normalizeEmail(email), 'code': code, 'newPassword': newPassword},
          timeout: _timeout,
        ));
  }

  /// Traduce los errores del cliente. [unauthorized]: qué significa un 401
  /// en esa ruta (credenciales en login; sesión vencida en las demás).
  Future<Map<String, Object?>> _call(
    Future<Map<String, Object?>> Function() request, {
    AuthServerError unauthorized = AuthServerError.sessionExpired,
  }) async {
    try {
      return await request();
    } on AiServerException catch (e) {
      throw AuthServerException(errorFor(e, unauthorized: unauthorized));
    }
  }

  static AuthServerError errorFor(AiServerException e, {AuthServerError unauthorized = AuthServerError.sessionExpired}) =>
      switch ((e.error, e.code)) {
        (_, 'email_taken') => AuthServerError.emailTaken,
        (_, 'too_young') => AuthServerError.tooYoung,
        (_, 'invalid_code') => AuthServerError.invalidCode,
        (_, 'locked' || 'rate_limited') => AuthServerError.rateLimited,
        (AiServerError.unauthorized, _) => unauthorized,
        (AiServerError.conflict, _) => AuthServerError.idTaken,
        (AiServerError.invalidInput, _) => AuthServerError.invalid,
        (AiServerError.quotaExhausted, _) => AuthServerError.rateLimited,
        (AiServerError.offline, _) => AuthServerError.offline,
        (AiServerError.unavailable || AiServerError.forbidden, _) => AuthServerError.unavailable,
        _ => AuthServerError.unknown,
      };

  AuthSession _session(Map<String, Object?> json) {
    final account = RemoteAccount.tryFromJson(json['account']);
    if (account == null) throw const AuthServerException(AuthServerError.unknown);
    return AuthSession(account, _tokens(json));
  }

  RemoteAccount _account(Map<String, Object?> json) =>
      RemoteAccount.tryFromJson(json) ?? (throw const AuthServerException(AuthServerError.unknown));

  SessionTokens _tokens(Map<String, Object?> json) {
    final access = json['accessToken'];
    final refresh = json['refreshToken'];
    final expiresIn = json['expiresIn'];
    if (access is! String || refresh is! String || expiresIn is! int || access.isEmpty || refresh.isEmpty) {
      throw const AuthServerException(AuthServerError.unknown);
    }
    return SessionTokens.fromServer(accessToken: access, refreshToken: refresh, expiresIn: expiresIn, now: _clock());
  }
}
