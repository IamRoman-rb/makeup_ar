import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../domain/auth_server.dart';

/// Tokens de la sesión del servidor en el Keystore (Android) / Keychain (iOS),
/// nunca en la base ni en SharedPreferences en claro.
///
/// - Android: AES-GCM con la clave envuelta por el Keystore (por defecto de
///   flutter_secure_storage 11). Si un backup restaurado no se puede
///   descifrar (la clave del Keystore no viaja), se borra y hay que volver a
///   entrar ([AndroidOptions] resetOnError).
/// - iOS: solo en este dispositivo y después del primer desbloqueo (como la
///   clave de la base, `makeup/db_key`).
final class SecureSessionTokenStore implements ISessionTokenStore {
  SecureSessionTokenStore({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock_this_device),
            );

  final FlutterSecureStorage _storage;

  static const String _key = 'makeup.session.v1';

  @override
  Future<SessionTokens?> read() async {
    final raw = await _storage.read(key: _key);
    if (raw == null) return null;
    try {
      return SessionTokens.tryFromJson(jsonDecode(raw));
    } on FormatException {
      return null;
    }
  }

  @override
  Future<void> write(SessionTokens tokens) => _storage.write(key: _key, value: jsonEncode(tokens.toJson()));

  @override
  Future<void> clear() => _storage.delete(key: _key);
}

/// En memoria: tests y builds sin servidor.
final class MemorySessionTokenStore implements ISessionTokenStore {
  MemorySessionTokenStore([this._tokens]);

  SessionTokens? _tokens;

  SessionTokens? get current => _tokens;

  @override
  Future<SessionTokens?> read() async => _tokens;

  @override
  Future<void> write(SessionTokens tokens) async => _tokens = tokens;

  @override
  Future<void> clear() async => _tokens = null;
}
