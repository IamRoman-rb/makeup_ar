import 'package:flutter/material.dart';

/// Colores de la app con contraste WCAG verificado en los dos modos
/// (test/shared/app_colors_test.dart, docs/compliance/ACCESSIBILITY.md).
///
/// Las pantallas no usan colores fijos: piden `context.colors.<token>` y el
/// tema (día o noche) decide el valor. Texto chico (< 18 px, o < 14 px en
/// negrita) pide 4,5:1 sobre [background], [surface], [cream] y [chip].
@immutable
final class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.ink,
    required this.onInk,
    required this.muted,
    required this.background,
    required this.surface,
    required this.cream,
    required this.chip,
    required this.gold,
    required this.goldText,
    required this.onGold,
    required this.danger,
    required this.dangerSurface,
    required this.warning,
    required this.success,
    required this.warningSurface,
    required this.divider,
    required this.cameraBackdrop,
    required this.onCamera,
  });

  /// Texto principal y relleno de los botones principales.
  final Color ink;

  /// Texto e íconos sobre [ink].
  final Color onInk;

  /// Texto secundario.
  final Color muted;

  /// Fondo de las pantallas.
  final Color background;

  /// Barras, hojas y diálogos.
  final Color surface;

  /// Tarjetas (perfil, catálogo, ajustes).
  final Color cream;

  /// Fondo de los chips sin elegir.
  final Color chip;

  /// Dorado de la marca: solo íconos, bordes y rellenos (no sirve para texto
  /// chico sobre el fondo claro).
  final Color gold;

  /// Dorado para texto.
  final Color goldText;

  /// Texto e íconos sobre [gold].
  final Color onGold;

  /// Errores y acciones destructivas.
  final Color danger;

  /// Fondo de los avisos de peligro (borrar la cuenta): [danger] se lee encima.
  final Color dangerSurface;

  /// Avisos (borrador de los textos legales): [warning] sobre [warningSurface].
  final Color warning;

  /// Bien hecho (fases de la guía, QA del Studio).
  final Color success;
  final Color warningSurface;

  /// Líneas divisorias y bordes suaves.
  final Color divider;

  /// Fondo detrás del video de la cámara: negro en los dos modos (decisión
  /// del 2026-12-02: el video va sobre negro, los paneles siguen el tema).
  final Color cameraBackdrop;

  /// Texto e íconos sobre el video.
  final Color onCamera;

  static const AppColors light = AppColors(
    ink: Color(0xFF1A1A1A),
    onInk: Color(0xFFFFFFFF),
    muted: Color(0xFF616161),
    background: Color(0xFFFDF7F8),
    surface: Color(0xFFFFFFFF),
    cream: Color(0xFFF5EFE6),
    chip: Color(0xFFFEF7FF),
    gold: Color(0xFFD4AF37),
    goldText: Color(0xFF7A5C00),
    onGold: Color(0xFF1A1A1A),
    danger: Color(0xFFB3261E),
    dangerSurface: Color(0xFFFFEBEE),
    warning: Color(0xFF5C4800),
    success: Color(0xFF1E7B34),
    warningSurface: Color(0xFFFFF3CD),
    divider: Color(0xFFE6DEDF),
    cameraBackdrop: Color(0xFF000000),
    onCamera: Color(0xFFFFFFFF),
  );

  static const AppColors dark = AppColors(
    ink: Color(0xFFF3EDEE),
    onInk: Color(0xFF1A1A1A),
    muted: Color(0xFFB5ADAF),
    background: Color(0xFF141213),
    surface: Color(0xFF1E1B1C),
    cream: Color(0xFF262122),
    chip: Color(0xFF2A2527),
    gold: Color(0xFFD4AF37),
    goldText: Color(0xFFE2C46A),
    onGold: Color(0xFF1A1A1A),
    danger: Color(0xFFF2B8B5),
    dangerSurface: Color(0xFF3B1F21),
    warning: Color(0xFFF5D77A),
    success: Color(0xFF7BD88F),
    warningSurface: Color(0xFF3A3115),
    divider: Color(0xFF3A3335),
    cameraBackdrop: Color(0xFF000000),
    onCamera: Color(0xFFFFFFFF),
  );

  @override
  AppColors copyWith({
    Color? ink,
    Color? onInk,
    Color? muted,
    Color? background,
    Color? surface,
    Color? cream,
    Color? chip,
    Color? gold,
    Color? goldText,
    Color? onGold,
    Color? danger,
    Color? dangerSurface,
    Color? warning,
    Color? success,
    Color? warningSurface,
    Color? divider,
    Color? cameraBackdrop,
    Color? onCamera,
  }) =>
      AppColors(
        ink: ink ?? this.ink,
        onInk: onInk ?? this.onInk,
        muted: muted ?? this.muted,
        background: background ?? this.background,
        surface: surface ?? this.surface,
        cream: cream ?? this.cream,
        chip: chip ?? this.chip,
        gold: gold ?? this.gold,
        goldText: goldText ?? this.goldText,
        onGold: onGold ?? this.onGold,
        danger: danger ?? this.danger,
        dangerSurface: dangerSurface ?? this.dangerSurface,
        warning: warning ?? this.warning,
        success: success ?? this.success,
        warningSurface: warningSurface ?? this.warningSurface,
        divider: divider ?? this.divider,
        cameraBackdrop: cameraBackdrop ?? this.cameraBackdrop,
        onCamera: onCamera ?? this.onCamera,
      );

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t) ?? b;
    return AppColors(
      ink: mix(ink, other.ink),
      onInk: mix(onInk, other.onInk),
      muted: mix(muted, other.muted),
      background: mix(background, other.background),
      surface: mix(surface, other.surface),
      cream: mix(cream, other.cream),
      chip: mix(chip, other.chip),
      gold: mix(gold, other.gold),
      goldText: mix(goldText, other.goldText),
      onGold: mix(onGold, other.onGold),
      danger: mix(danger, other.danger),
      dangerSurface: mix(dangerSurface, other.dangerSurface),
      warning: mix(warning, other.warning),
      success: mix(success, other.success),
      warningSurface: mix(warningSurface, other.warningSurface),
      divider: mix(divider, other.divider),
      cameraBackdrop: mix(cameraBackdrop, other.cameraBackdrop),
      onCamera: mix(onCamera, other.onCamera),
    );
  }
}

extension AppColorsContext on BuildContext {
  /// Los colores del modo actual. Sin tema de la app (un test con un
  /// MaterialApp pelado), los del modo día según el brillo del tema.
  AppColors get colors {
    final theme = Theme.of(this);
    return theme.extension<AppColors>() ??
        (theme.brightness == Brightness.dark ? AppColors.dark : AppColors.light);
  }
}
