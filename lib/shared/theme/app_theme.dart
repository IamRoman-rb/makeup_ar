import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// El tema de toda la app, día y noche, armado desde [AppColors]. Lo que antes
/// cada pantalla pintaba a mano (barra, botones, campos, chips, navegación)
/// sale de acá.
abstract final class AppTheme {
  /// Íconos de la barra de estado legibles sobre el fondo del modo: oscuros
  /// de día, claros de noche. Barra de navegación del sistema del color de la
  /// superficie.
  static SystemUiOverlayStyle overlayFor(Brightness brightness) {
    final colors = brightness == Brightness.dark ? AppColors.dark : AppColors.light;
    final base = brightness == Brightness.dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark;
    return base.copyWith(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: colors.surface,
      systemNavigationBarIconBrightness: brightness == Brightness.dark ? Brightness.light : Brightness.dark,
    );
  }

  static ThemeData? _light;
  static ThemeData? _dark;

  /// Se arman una vez: cambiar de modo no reconstruye los temas.
  static ThemeData light() => _light ??= _build(AppColors.light, Brightness.light);

  static ThemeData dark() => _dark ??= _build(AppColors.dark, Brightness.dark);

  static ThemeData _build(AppColors c, Brightness brightness) {
    final scheme = ColorScheme.fromSeed(seedColor: c.gold, brightness: brightness).copyWith(
      primary: c.goldText,
      onPrimary: brightness == Brightness.light ? c.onInk : c.onGold,
      secondary: c.gold,
      onSecondary: c.onGold,
      surface: c.surface,
      onSurface: c.ink,
      onSurfaceVariant: c.muted,
      surfaceContainerLowest: c.background,
      surfaceContainerLow: c.chip,
      surfaceContainer: c.cream,
      surfaceContainerHigh: c.cream,
      surfaceContainerHighest: c.chip,
      outline: c.muted,
      outlineVariant: c.divider,
      error: c.danger,
      inverseSurface: c.ink,
      onInverseSurface: c.onInk,
    );
    final base = ThemeData(useMaterial3: true, brightness: brightness, colorScheme: scheme);
    final text = GoogleFonts.interTextTheme(base.textTheme).apply(bodyColor: c.ink, displayColor: c.ink);
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(30));
    return base.copyWith(
      extensions: [c],
      scaffoldBackgroundColor: c.background,
      canvasColor: c.background,
      dividerColor: c.divider,
      textTheme: text,
      primaryTextTheme: text,
      iconTheme: IconThemeData(color: c.ink),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: c.ink,
        elevation: 0,
        centerTitle: true,
        systemOverlayStyle: overlayFor(brightness),
        iconTheme: IconThemeData(color: c.ink),
        titleTextStyle: GoogleFonts.playfairDisplay(fontSize: 22, fontWeight: FontWeight.bold, color: c.ink),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.ink,
          foregroundColor: c.onInk,
          disabledBackgroundColor: c.divider,
          disabledForegroundColor: c.muted,
          shape: shape,
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: c.ink,
          foregroundColor: c.onInk,
          disabledBackgroundColor: c.divider,
          disabledForegroundColor: c.muted,
          elevation: 0,
          shape: shape,
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.ink,
          side: BorderSide(color: c.ink),
          shape: shape,
        ),
      ),
      textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: c.goldText)),
      inputDecorationTheme: InputDecorationTheme(
        labelStyle: TextStyle(color: c.muted),
        hintStyle: TextStyle(color: c.muted),
        floatingLabelStyle: TextStyle(color: c.ink),
        // Sin enabledBorder/focusedBorder: tendrían prioridad sobre el border
        // de cada campo (el buscador sin borde, el contorno de Mis looks).
        // Los colores salen del esquema: muted en reposo, goldText enfocado.
        errorStyle: TextStyle(color: c.danger),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: c.chip,
        selectedColor: c.gold.withValues(alpha: 0.28),
        checkmarkColor: c.ink,
        labelStyle: GoogleFonts.inter(color: c.ink),
        side: BorderSide(color: c.divider),
        shape: shape,
      ),
      cardTheme: CardThemeData(color: c.cream, surfaceTintColor: Colors.transparent, elevation: 0),
      listTileTheme: ListTileThemeData(iconColor: c.ink, textColor: c.ink),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.onGold : c.muted),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.gold : c.chip),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: c.gold.withValues(alpha: 0.28),
          selectedForegroundColor: c.ink,
          foregroundColor: c.ink,
          side: BorderSide(color: c.divider),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(backgroundColor: c.surface, surfaceTintColor: Colors.transparent),
      dialogTheme: DialogThemeData(backgroundColor: c.surface, surfaceTintColor: Colors.transparent),
      snackBarTheme: SnackBarThemeData(backgroundColor: c.ink, contentTextStyle: TextStyle(color: c.onInk)),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: c.gold),
      sliderTheme: SliderThemeData(activeTrackColor: c.gold, thumbColor: c.gold, inactiveTrackColor: c.divider),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: c.surface,
        selectedItemColor: c.goldText,
        unselectedItemColor: c.muted,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: c.gold.withValues(alpha: 0.28),
      ),
    );
  }
}
