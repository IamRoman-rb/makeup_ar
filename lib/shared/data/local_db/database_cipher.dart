import 'package:sqlite3/common.dart';

/// Cifrado de la base local con SQLite3MultipleCiphers (ChaCha20-Poly1305 por
/// página). Ver docs/ar_engine/LOCAL_DB.md §Cifrado.
///
/// Todo es Dart puro y corre en el isolate de la base (drift_flutter), así que
/// la clave viaja como texto hexadecimal.
abstract final class DatabaseCipher {
  static final RegExp _keyHex = RegExp(r'^[0-9a-f]{64}$');

  /// Clave válida: 32 bytes en hexadecimal en minúsculas.
  static bool isValidKey(String keyHex) => _keyHex.hasMatch(keyHex);

  /// Función de `setup` de drift: deja la conexión descifrada.
  ///
  /// - Archivo nuevo o en claro (abre sin clave): lo cifra en el lugar con
  ///   `PRAGMA rekey`. Así las bases de versiones viejas quedan cifradas en el
  ///   primer arranque, sin copiar el archivo.
  /// - Archivo cifrado: `PRAGMA key` y una lectura que comprueba la clave.
  ///
  /// Si la clave no abre la base lanza [DatabaseKeyMismatch].
  static void Function(CommonDatabase db) setup(String keyHex) {
    if (!isValidKey(keyHex)) throw ArgumentError('clave de la base inválida');
    return (CommonDatabase db) => open(db, keyHex);
  }

  /// Lo que hace [setup]; devuelve si el archivo estaba en claro.
  static bool open(CommonDatabase db, String keyHex) {
    _requireCipherBuild(db);
    final pragma = "\"x'$keyHex'\"";
    bool plain;
    try {
      db.select('SELECT count(*) FROM sqlite_master');
      plain = true;
    } on SqliteException catch (e) {
      if (e.resultCode != _notADatabase) rethrow;
      plain = false;
    }
    if (plain) {
      db.execute('PRAGMA rekey = $pragma');
    } else {
      db.execute('PRAGMA key = $pragma');
    }
    try {
      db.select('SELECT count(*) FROM sqlite_master');
    } on SqliteException catch (e) {
      if (e.resultCode == _notADatabase) throw const DatabaseKeyMismatch();
      rethrow;
    }
    return plain;
  }

  static const int _notADatabase = 26;

  /// Sin SQLite3MultipleCiphers `PRAGMA key` no hace nada y la base quedaría en
  /// claro sin que nadie se entere: mejor no abrir.
  static void _requireCipherBuild(CommonDatabase db) {
    final cipher = db.select('PRAGMA cipher');
    if (cipher.isEmpty) {
      throw StateError('SQLite sin cifrado: falta "hooks: user_defines: sqlite3: source: sqlite3mc" en pubspec.yaml');
    }
  }
}

/// La clave guardada no abre la base (por ejemplo, se perdió la clave del
/// Keystore o la base vino de otro teléfono).
final class DatabaseKeyMismatch implements Exception {
  const DatabaseKeyMismatch();

  static const String marker = 'DatabaseKeyMismatch';

  @override
  String toString() => '$marker: la clave guardada no abre la base local';
}
