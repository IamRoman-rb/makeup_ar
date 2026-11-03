import 'dart:math' as math;

import 'package:ar_makeup_app/shared/widgets/app_palette.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

/// Contraste WCAG 2.x entre dos colores opacos.
double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  const backgrounds = {
    'fondo': AppPalette.background,
    'chip': AppPalette.chip,
    'crema': AppPalette.cream,
  };

  for (final MapEntry(key: name, value: bg) in backgrounds.entries) {
    test('el texto se lee sobre $name (≥ 4,5:1)', () {
      expect(_contrast(AppPalette.ink, bg), greaterThanOrEqualTo(4.5));
      expect(_contrast(AppPalette.muted, bg), greaterThanOrEqualTo(4.5));
      expect(_contrast(AppPalette.goldText, bg), greaterThanOrEqualTo(4.5));
    });
  }

  test('el dorado de la marca no alcanza para texto: por eso existe goldText', () {
    expect(_contrast(AppPalette.gold, AppPalette.background), lessThan(3));
  });
}
