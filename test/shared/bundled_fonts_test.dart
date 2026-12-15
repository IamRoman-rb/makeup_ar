import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Las fuentes de la marca van empaquetadas (main.dart apaga la descarga de
/// google_fonts). Un peso sin su archivo cae a la fuente del sistema sin
/// avisar: lo regenera tools/fonts/fetch_google_fonts.py (WEIGHTS).
void main() {
  const families = ['Inter', 'PlayfairDisplay'];
  const bundled = {'Regular': 400, 'Medium': 500, 'SemiBold': 600, 'Bold': 700};

  test('cada familia trae todos los pesos empaquetados y su licencia OFL', () {
    for (final family in families) {
      for (final name in bundled.keys) {
        expect(File('assets/google_fonts/$family-$name.ttf').existsSync(), isTrue, reason: '$family-$name.ttf');
      }
      expect(File('assets/google_fonts/OFL-$family.txt').readAsStringSync(), contains('SIL Open Font License'));
    }
    expect(File('pubspec.yaml').readAsStringSync(), contains('- assets/google_fonts/'));
  });

  test('main.dart no deja que google_fonts baje fuentes de la red', () {
    expect(File('lib/main.dart').readAsStringSync(), contains('GoogleFonts.config.allowRuntimeFetching = false'));
  });

  test('la app solo usa pesos empaquetados', () {
    final allowed = {...bundled.values, 400, 700};
    final weight = RegExp(r'FontWeight\.w(\d00)');
    final offenders = <String>[];
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      for (final match in weight.allMatches(entity.readAsStringSync())) {
        final value = int.parse(match.group(1) ?? '0');
        if (!allowed.contains(value)) offenders.add('${entity.path}: w$value');
      }
    }
    expect(offenders, isEmpty, reason: 'agregar el peso a tools/fonts/fetch_google_fonts.py (WEIGHTS)');
  });
}
