import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// Por qué falló un pedido al servidor (docs/ar_engine/AI_SERVER.md).
enum AiServerError {
  /// La persona no tiene el VIP (402). La app no lleva a pagar: solo avisa.
  notVip,

  /// Sin sesión válida (401): token vencido o revocado, o login incorrecto.
  unauthorized,

  /// El servidor no lo permite (403; por ejemplo, too_young).
  forbidden,

  /// Se agotó el cupo (429): filtros de la semana o preguntas del día.
  quotaExhausted,

  /// El servidor rechazó la entrada (400/413).
  invalidInput,

  /// El recurso ya es de otra cuenta (409; por ejemplo, el DNI).
  conflict,

  /// La IA no quiso o no pudo responder eso (422 refused).
  refused,

  /// La IA respondió, pero ninguna receta validó (422).
  noValidVariants,

  /// El servidor o Claude no respondieron (5xx).
  unavailable,

  /// Sin conexión con el servidor (sin red, timeout).
  offline,

  /// Respuesta inesperada.
  unknown,
}

final class AiServerException implements Exception {
  const AiServerException(this.error, {this.status, this.code});

  final AiServerError error;
  final int? status;

  /// Código del servidor (`{error: "email_taken", ...}`), si vino.
  final String? code;

  @override
  String toString() => 'AiServerException(${error.name}, $status, $code)';
}

/// Respuesta HTTP ya decodificada (null si el cuerpo no era JSON).
final class AiHttpResponse {
  const AiHttpResponse(this.status, this.json);

  final int status;
  final Object? json;
}

/// Transporte HTTP: en la app, `dart:io`; en los tests, uno falso.
/// [bearer] va en `Authorization: Bearer` (null en rutas públicas).
typedef AiHttpTransport = Future<AiHttpResponse> Function(
  String method,
  Uri uri, {
  Map<String, Object?>? body,
  String? bearer,
  required Duration timeout,
});

/// Cliente del servidor (cuentas, VIP y guía con IA). La app nunca tiene la
/// key de Claude: solo habla con nuestro servidor, que verifica la sesión, el
/// VIP y las cuotas.
///
/// La dirección entra al compilar: `--dart-define=AI_SERVER_URL=https://...`.
/// Sin ella no hay IA ([fromEnvironment] devuelve null) y todo sigue local.
final class AiServerClient {
  AiServerClient(Uri baseUrl, {AiHttpTransport? transport})
      : _base = baseUrl,
        _transport = transport ?? _ioTransport;

  static const String _url = String.fromEnvironment('AI_SERVER_URL');

  /// El cliente de la dirección compilada, o null si no hay servidor.
  static AiServerClient? fromEnvironment() {
    if (_url.isEmpty) return null;
    final uri = Uri.tryParse(_url);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) return null;
    return AiServerClient(uri);
  }

  final Uri _base;
  final AiHttpTransport _transport;

  Uri _uri(String path, [Map<String, String>? query]) {
    final basePath = _base.path.endsWith('/') ? _base.path.substring(0, _base.path.length - 1) : _base.path;
    return _base.replace(path: '$basePath$path', queryParameters: query);
  }

  /// Dirección absoluta de [path] en el servidor (las portadas `/thumbs/...`).
  Uri resolve(String path) => _uri(path);

  Future<Map<String, Object?>> get(String path,
          {Map<String, String>? query, String? bearer, Duration timeout = const Duration(seconds: 15)}) =>
      _send('GET', _uri(path, query), null, bearer, timeout);

  Future<Map<String, Object?>> post(String path, Map<String, Object?> body,
          {String? bearer, Duration timeout = const Duration(seconds: 60)}) =>
      _send('POST', _uri(path), body, bearer, timeout);

  Future<Map<String, Object?>> patch(String path, Map<String, Object?> body,
          {String? bearer, Duration timeout = const Duration(seconds: 15)}) =>
      _send('PATCH', _uri(path), body, bearer, timeout);

  /// [body] para las rutas que lo piden (borrar la cuenta pide la contraseña).
  Future<Map<String, Object?>> delete(String path,
          {Map<String, Object?>? body, String? bearer, Duration timeout = const Duration(seconds: 15)}) =>
      _send('DELETE', _uri(path), body, bearer, timeout);

  Future<Map<String, Object?>> _send(
      String method, Uri uri, Map<String, Object?>? body, String? bearer, Duration timeout) async {
    final AiHttpResponse response;
    try {
      response = await _transport(method, uri, body: body, bearer: bearer, timeout: timeout);
    } on TimeoutException {
      throw const AiServerException(AiServerError.offline);
    } on SocketException {
      throw const AiServerException(AiServerError.offline);
    } on HttpException {
      throw const AiServerException(AiServerError.offline);
    } on HandshakeException {
      throw const AiServerException(AiServerError.offline);
    }
    final json = response.json;
    // 200 y 201 (registro).
    if (response.status >= 200 && response.status < 300) {
      if (json is Map<String, Object?>) return json;
      throw AiServerException(AiServerError.unknown, status: response.status);
    }
    final code = json is Map<String, Object?> ? json['error'] : null;
    throw AiServerException(errorFor(response.status, json),
        status: response.status, code: code is String ? code : null);
  }

  /// Status y código del servidor -> error de la app.
  static AiServerError errorFor(int status, Object? json) {
    final code = json is Map<String, Object?> ? json['error'] : null;
    return switch ((status, code)) {
      (401, _) => AiServerError.unauthorized,
      (402, _) => AiServerError.notVip,
      (403, _) => AiServerError.forbidden,
      (429, _) => AiServerError.quotaExhausted,
      (400 || 413, _) => AiServerError.invalidInput,
      (409, _) => AiServerError.conflict,
      (422, 'no_valid_variants') => AiServerError.noValidVariants,
      (422, _) => AiServerError.refused,
      (>= 500, _) => AiServerError.unavailable,
      _ => AiServerError.unknown,
    };
  }

  static Future<AiHttpResponse> _ioTransport(
    String method,
    Uri uri, {
    Map<String, Object?>? body,
    String? bearer,
    required Duration timeout,
  }) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
    try {
      return await () async {
        final request = await client.openUrl(method, uri);
        request.headers.set(HttpHeaders.acceptHeader, 'application/json');
        if (bearer != null) request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $bearer');
        if (body != null) {
          final bytes = utf8.encode(jsonEncode(body));
          request.headers.contentType = ContentType.json;
          request.contentLength = bytes.length;
          request.add(bytes);
        }
        final response = await request.close();
        final text = await response.transform(utf8.decoder).join();
        Object? json;
        try {
          json = text.isEmpty ? null : jsonDecode(text);
        } on FormatException {
          json = null;
        }
        return AiHttpResponse(response.statusCode, json);
      }()
          .timeout(timeout);
    } finally {
      client.close(force: true);
    }
  }
}
