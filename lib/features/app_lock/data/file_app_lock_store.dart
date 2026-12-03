import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../domain/app_lock.dart';

/// [IAppLockPreferenceStore] en un archivo chico de la carpeta de la app, como
/// el modo día/noche (`FileThemePreferenceStore`): sin cambios en la base. Es
/// una preferencia del teléfono, no de la cuenta.
final class FileAppLockStore implements IAppLockPreferenceStore {
  FileAppLockStore({Future<Directory> Function()? directory}) : _directory = directory ?? getApplicationSupportDirectory;

  static const String fileName = 'app_lock.json';

  final Future<Directory> Function() _directory;

  Future<File> get _file async => File(p.join((await _directory()).path, fileName));

  @override
  Future<bool?> read() async {
    try {
      final file = await _file;
      if (!await file.exists()) return null;
      final json = jsonDecode(await file.readAsString());
      if (json is! Map<String, Object?>) return null;
      final enabled = json['enabled'];
      return enabled is bool ? enabled : null;
    } on Object {
      // Archivo corrupto o carpeta ilegible: el valor por defecto (prendido).
      return null;
    }
  }

  @override
  Future<void> write(bool enabled) async {
    final file = await _file;
    await file.parent.create(recursive: true);
    await file.writeAsString(jsonEncode({'enabled': enabled}), flush: true);
  }
}
