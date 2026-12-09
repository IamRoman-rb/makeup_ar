import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../../tool/catalog/export_presets.dart' as export_presets;

void main() {
  test('server/seed/presets.json está al día con los presets de la app', () {
    final current = File(export_presets.seedPath).readAsStringSync().replaceAll('\r\n', '\n');
    expect(
      current,
      export_presets.buildSeed(),
      reason: 'Corré: dart run tool/catalog/export_presets.dart',
    );
  });
}
