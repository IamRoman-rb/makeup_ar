import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// Por qué falló un pedido al servidor de IA (server/, docs/ar_engine/AI_SERVER.md).
enum AiServerError {
  /// La persona no tiene el VIP (402): hay que mostrar el paywall.
  notVip,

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

  /// El servidor, Claude o RevenueCat no respondieron (5xx).
  unavailable,

  /// Sin conexión con el servidor (sin red, timeout).
  offline,

  /// Respuesta inesperada.
  unknown,
}

final class AiServerException implements Exception {
  const AiServerException(this.error, {this.status});

  final AiServerError error;
  final int? status;

  @override
  String toString() => 'AiServerException(${error.name}, $status)';
}

/// Respuesta HTTP ya decodificada (null si el cuerpo no era JSON).
final class AiHttpResponse {
  const AiHttpResponse(this.status, this.json);

  final int status;
  final Object? json;
}

/// Transporte HTTP: en la app, `dart:io`; en los tests, uno falso.
typedef AiHttpTransport = Future<AiHttpResponse> Function(
  String method,
  Uri uri, {
  Map<String, Object?>? body,
  required Duration timeout,
});

/// Cliente del servidor de IA. La app nunca tiene la key de Claude: solo
/// habla con nuestro servidor, que verifica el VIP y las cuotas.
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

  Future<Map<String, Object?>> get(String path, {Map<String, String>? query, Duration timeout = const Duration(seconds: 15)}) =>
      _send('GET', _uri(path, query), null, timeout);

  Future<Map<String, Object?>> post(String path, Map<String, Object?> body,
          {Duration timeout = const Duration(seconds: 60)}) =>
      _send('POST', _uri(path), body, timeout);

  Future<Map<String, Object?>> delete(String path, {Duration timeout = const Duration(seconds: 15)}) =>
      _send('DELETE', _uri(path), null, timeout);

  Future<Map<String, Object?>> _send(String method, Uri uri, Map<String, Object?>? body, Duration timeout) async {
    final AiHttpResponse response;
    try {
      response = await _transport(method, uri, body: body, timeout: timeout);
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
    if (response.status == 200) {
      if (json is Map<String, Object?>) return json;
      throw AiServerException(AiServerError.unknown, status: response.status);
    }
    throw AiServerException(errorFor(response.status, json), status: response.status);
  }

  /// Status y código del servidor -> error de la app.
  static AiServerError errorFor(int status, Object? json) {
    final code = json is Map<String, Object?> ? json['error'] : null;
    return switch ((status, code)) {
      (402, _) => AiServerError.notVip,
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
    required Duration timeout,
  }) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
    try {
      return await () async {
        final request = await client.openUrl(method, uri);
        request.headers.set(HttpHeaders.acceptHeader, 'application/json');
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
