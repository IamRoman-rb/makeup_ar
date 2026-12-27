// Guarda del tema día/noche: las pantallas no usan colores fijos, piden
// `context.colors.<token>` (lib/shared/theme/app_colors.dart). Un color fijo
// nuevo rompe este test; si es un dato o una ilustración (no estilo), va a
// [_allowed] con su motivo.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Un color fijo permitido: archivo (sufijo de la ruta), patrón de la línea y
/// motivo.
typedef _Allowed = ({String file, RegExp line, String reason});

final List<_Allowed> _allowed = [
  (file: '', line: RegExp(r'Color\(0xFF000000 \| [\w.]*rgb\)'), reason: 'color de una receta (dato)'),
  (file: '', line: RegExp(r'BoxShadow\(color: Colors\.black'), reason: 'sombra: negro con alfa en los dos modos'),
  (file: '', line: RegExp(r'boxShadow: (const )?\[BoxShadow\(color: Colors\.black'), reason: 'sombra'),
  (file: 'ar/presentation/engine_spike_screen.dart', line: RegExp('.'), reason: 'spike del motor: herramienta de desarrollo, fuera de la navegación'),
  (file: 'ar/presentation/test_filter_view.dart', line: RegExp(r'Colors\.black54|Colors\.(orange|green)Accent'), reason: 'badge de FPS de depuración sobre el video'),
  (file: 'auth/presentation/signup_screen.dart', line: RegExp(r"'color': const Color\(0x"), reason: 'tonos de piel (dato)'),
  (file: 'profile/presentation/edit_profile_screen.dart', line: RegExp(r"'color': const Color\(0x"), reason: 'tonos de piel (dato)'),
  (file: 'catalog/presentation/look_cover.dart', line: RegExp('.'), reason: 'portada ilustrada de un look (sus colores)'),
  (file: 'catalog/presentation/step_illustration.dart', line: RegExp('.'), reason: 'ilustración del paso: piel del usuario, rasgos y colores del look'),
  (file: 'profile/presentation/profile_screen.dart', line: RegExp(r'_decorativeTile\(|Colors\.white\.withValues'), reason: 'ilustraciones del perfil'),
  (file: 'catalog/presentation/', line: RegExp(r'Color\(0xFFE91E63\)'), reason: 'corazón de favoritos: mismo rosa en los dos modos'),
];

final RegExp _hardcoded = RegExp(r'Color\(0x[0-9A-Fa-f]+|Colors\.(?!transparent\b)[a-z]\w*');

void main() {
  test('las pantallas no usan colores fijos (salvo los datos de _allowed)', () {
    final roots = [Directory('lib/features'), Directory('lib/shared/widgets')];
    final offenders = <String>[];
    for (final root in roots) {
      for (final entity in root.listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('.dart')) continue;
        final path = entity.path.replaceAll(r'\', '/');
        final inPresentation = path.contains('/presentation/') || path.contains('lib/shared/widgets/');
        if (!inPresentation) continue;
        final lines = entity.readAsLinesSync();
        for (var i = 0; i < lines.length; i++) {
          final line = lines[i];
          if (line.trimLeft().startsWith('//') || !_hardcoded.hasMatch(line)) continue;
          final ok = _allowed.any((a) => path.contains(a.file) && a.line.hasMatch(line));
          if (!ok) offenders.add('$path:${i + 1}: ${line.trim()}');
        }
      }
    }
    expect(offenders, isEmpty, reason: 'Usá context.colors.<token>:\n${offenders.join('\n')}');
  });
}
