import 'package:flutter/services.dart';

import 'database_cipher.dart';

/// Guarda la clave de la base local fuera de la base.
abstract interface class IDatabaseKeyStore {
  /// La clave (64 caracteres hex); la crea la primera vez.
  Future<String> loadOrCreate();

  /// Borra la clave guardada (después de apartar una base que no abre).
  Future<void> reset();
}

/// La clave no se pudo leer: existe, pero el Keystore/Keychain ya no la
/// descifra. La base vieja no se puede abrir más.
final class DatabaseKeyLost implements Exception {
  const DatabaseKeyLost();

  @override
  String toString() => 'DatabaseKeyLost: el sistema ya no descifra la clave de la base local';
}

/// Android: 32 bytes aleatorios, cifrados con una clave AES del Android
/// Keystore (no exportable) en `noBackupFilesDir`. iOS: Keychain, solo en este
/// dispositivo. Código nativo en `MainActivity.kt` / `AppDelegate.swift`.
final class PlatformDatabaseKeyStore implements IDatabaseKeyStore {
  const PlatformDatabaseKeyStore();

  static const MethodChannel _channel = MethodChannel('makeup/db_key');

  @override
  Future<String> loadOrCreate() async {
    final String? key;
    try {
      key = await _channel.invokeMethod<String>('loadOrCreate');
    } on PlatformException catch (e) {
      if (e.code == 'key_lost') throw const DatabaseKeyLost();
      rethrow;
    }
    if (key == null || !DatabaseCipher.isValidKey(key)) {
      throw StateError('el sistema devolvió una clave de base inválida');
    }
    return key;
  }

  @override
  Future<void> reset() => _channel.invokeMethod<void>('reset');
}
