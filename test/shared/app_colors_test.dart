import 'dart:math' as math;

import 'package:ar_makeup_app/shared/theme/app_colors.dart';
import 'package:ar_makeup_app/shared/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

/// Contraste WCAG 2.x entre dos colores opacos.
double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  for (final (mode, c) in [('día', AppColors.light), ('noche', AppColors.dark)]) {
    final backgrounds = {'fondo': c.background, 'superficie': c.surface, 'tarjeta': c.cream, 'chip': c.chip};
    for (final MapEntry(key: name, value: bg) in backgrounds.entries) {
      test('$mode: el texto se lee sobre $name (≥ 4,5:1)', () {
        expect(_contrast(c.ink, bg), greaterThanOrEqualTo(4.5));
        expect(_contrast(c.muted, bg), greaterThanOrEqualTo(4.5));
        expect(_contrast(c.goldText, bg), greaterThanOrEqualTo(4.5));
        expect(_contrast(c.danger, bg), greaterThanOrEqualTo(4.5));
        expect(_contrast(c.success, bg), greaterThanOrEqualTo(4.5));
        expect(_contrast(c.warning, bg), greaterThanOrEqualTo(4.5));
      });
    }

    test('$mode: texto sobre los botones principales y sobre el dorado', () {
      expect(_contrast(c.onInk, c.ink), greaterThanOrEqualTo(4.5));
      expect(_contrast(c.onGold, c.gold), greaterThanOrEqualTo(4.5));
      expect(_contrast(c.onCamera, c.cameraBackdrop), greaterThanOrEqualTo(4.5));
      expect(_contrast(c.danger, c.dangerSurface), greaterThanOrEqualTo(4.5));
      expect(_contrast(c.warning, c.warningSurface), greaterThanOrEqualTo(4.5));
    });
  }

  test('el dorado de la marca no alcanza para texto en el modo día: por eso existe goldText', () {
    expect(_contrast(AppColors.light.gold, AppColors.light.background), lessThan(3));
  });

  test('detrás del video es negro en los dos modos', () {
    expect(AppColors.light.cameraBackdrop, AppColors.dark.cameraBackdrop);
  });

  test('cada tema lleva sus colores y su brillo', () {
    final light = AppTheme.light();
    final dark = AppTheme.dark();
    expect(light.brightness, Brightness.light);
    expect(dark.brightness, Brightness.dark);
    expect(light.extension<AppColors>(), AppColors.light);
    expect(dark.extension<AppColors>(), AppColors.dark);
    expect(dark.scaffoldBackgroundColor, AppColors.dark.background);
  });

  test('lerp va de un modo al otro', () {
    expect(AppColors.light.lerp(AppColors.dark, 1).ink, AppColors.dark.ink);
    expect(AppColors.light.lerp(AppColors.dark, 0).ink, AppColors.light.ink);
  });
}
