import 'dart:io';

import 'package:ar_makeup_app/shared/theme/theme_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final class _MemoryStore implements IThemePreferenceStore {
  ThemeMode? saved;
  bool failWrite = false;

  @override
  Future<ThemeMode?> read() async => saved;

  @override
  Future<void> write(ThemeMode mode) async {
    if (failWrite) throw const FileSystemException('sin espacio');
    saved = mode;
  }
}

void main() {
  test('arranca en el modo del sistema y carga el guardado', () async {
    final store = _MemoryStore()..saved = ThemeMode.dark;
    final controller = ThemeController(store);
    expect(controller.mode, ThemeMode.system);
    var notified = 0;
    controller.addListener(() => notified++);
    await controller.load();
    expect(controller.mode, ThemeMode.dark);
    expect(notified, 1);
  });

  test('setMode avisa, guarda y no repite el mismo modo', () async {
    final store = _MemoryStore();
    final controller = ThemeController(store);
    var notified = 0;
    controller.addListener(() => notified++);
    await controller.setMode(ThemeMode.light);
    await controller.setMode(ThemeMode.light);
    expect(controller.mode, ThemeMode.light);
    expect(store.saved, ThemeMode.light);
    expect(notified, 1);
  });

  test('si no se puede guardar, el cambio vale igual', () async {
    final store = _MemoryStore()..failWrite = true;
    final controller = ThemeController(store);
    await controller.setMode(ThemeMode.dark);
    expect(controller.mode, ThemeMode.dark);
  });

  group('FileThemePreferenceStore', () {
    late Directory dir;
    setUp(() async => dir = await Directory.systemTemp.createTemp('theme_test'));
    tearDown(() async => dir.delete(recursive: true));

    test('sin archivo: null; escribe y vuelve a leer', () async {
      final store = FileThemePreferenceStore(directory: () async => dir);
      expect(await store.read(), isNull);
      await store.write(ThemeMode.dark);
      expect(await FileThemePreferenceStore(directory: () async => dir).read(), ThemeMode.dark);
    });

    test('archivo corrupto o con un modo desconocido: null', () async {
      final file = File('${dir.path}/${FileThemePreferenceStore.fileName}');
      final store = FileThemePreferenceStore(directory: () async => dir);
      await file.writeAsString('{no es json');
      expect(await store.read(), isNull);
      await file.writeAsString('{"mode": "sepia"}');
      expect(await store.read(), isNull);
    });
  });
}
