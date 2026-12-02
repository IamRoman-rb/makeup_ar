import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Dónde se guarda el modo elegido (día, noche o el del sistema).
abstract interface class IThemePreferenceStore {
  /// El modo guardado, o null si nunca se eligió (o el archivo no se lee).
  Future<ThemeMode?> read();

  Future<void> write(ThemeMode mode);
}

/// [IThemePreferenceStore] en un archivo chico de la carpeta de la app: sin
/// dependencias nuevas ni cambios en la base (decisión del 2026-12-02). Es una
/// preferencia del teléfono, no de la cuenta.
final class FileThemePreferenceStore implements IThemePreferenceStore {
  FileThemePreferenceStore({Future<Directory> Function()? directory})
      : _directory = directory ?? getApplicationSupportDirectory;

  static const String fileName = 'theme.json';

  final Future<Directory> Function() _directory;

  Future<File> get _file async => File(p.join((await _directory()).path, fileName));

  @override
  Future<ThemeMode?> read() async {
    try {
      final file = await _file;
      if (!await file.exists()) return null;
      final json = jsonDecode(await file.readAsString());
      if (json is! Map<String, Object?>) return null;
      final name = json['mode'];
      for (final mode in ThemeMode.values) {
        if (mode.name == name) return mode;
      }
      return null;
    } on Object {
      // Archivo corrupto o carpeta ilegible: el modo del sistema.
      return null;
    }
  }

  @override
  Future<void> write(ThemeMode mode) async {
    final file = await _file;
    await file.parent.create(recursive: true);
    await file.writeAsString(jsonEncode({'mode': mode.name}), flush: true);
  }
}

/// El modo de la app. Arranca en el del sistema hasta que la usuaria elige;
/// cada elección se guarda en [IThemePreferenceStore].
final class ThemeController extends ChangeNotifier {
  ThemeController(this._store);

  final IThemePreferenceStore _store;
  ThemeMode _mode = ThemeMode.system;

  ThemeMode get mode => _mode;

  /// Lee el modo guardado. Si falla, queda el del sistema.
  Future<void> load() async {
    final saved = await _store.read();
    if (saved == null || saved == _mode) return;
    _mode = saved;
    notifyListeners();
  }

  /// Cambia el modo en el acto y lo guarda. Si no se puede guardar, el cambio
  /// vale igual para esta sesión.
  Future<void> setMode(ThemeMode mode) async {
    if (mode == _mode) return;
    _mode = mode;
    notifyListeners();
    try {
      await _store.write(mode);
    } on Object catch (e) {
      debugPrint('THEME no se pudo guardar: $e');
    }
  }
}
