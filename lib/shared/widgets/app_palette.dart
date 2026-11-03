import 'package:flutter/painting.dart';

/// Colores de la app con contraste WCAG verificado
/// (test/shared/app_palette_test.dart, docs/compliance/ACCESSIBILITY.md).
///
/// Texto chico (< 18 px, o < 14 px en negrita) pide 4,5:1 sobre su fondo;
/// texto grande, 3:1. Los fondos de referencia son [background], [chip] y
/// [cream].
abstract final class AppPalette {
  /// Texto principal y botones oscuros.
  static const ink = Color(0xFF1A1A1A);

  /// Fondo de las pantallas.
  static const background = Color(0xFFFDF7F8);

  /// Fondo de los chips sin elegir (Material 3).
  static const chip = Color(0xFFFEF7FF);

  /// Tarjetas crema del perfil.
  static const cream = Color(0xFFF5EFE6);

  /// Dorado de la marca: solo íconos, bordes y rellenos (2:1 sobre el fondo,
  /// no sirve para texto).
  static const gold = Color(0xFFD4AF37);

  /// Dorado para texto: 5,9:1 sobre [background] y 5,5:1 sobre [cream].
  static const goldText = Color(0xFF7A5C00);

  /// Texto secundario (gris 700): 5,85:1 sobre [background].
  static const muted = Color(0xFF616161);
}
