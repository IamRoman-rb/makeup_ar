// ignore_for_file: implementation_imports
import 'package:flutter/services.dart';
import 'package:google_fonts/src/google_fonts_base.dart' as google_fonts_base;

/// La guía de contraste de flutter_test mide sobre los píxeles del texto. Con
/// la fuente de test (bloques sólidos) mide el color tal cual; con las
/// fuentes reales empaquetadas (assets/google_fonts), el suavizado de los
/// trazos finos baja el valor medido aunque los colores no cambien. Esto
/// esconde las fuentes empaquetadas a google_fonts para que el test siga
/// midiendo colores, como antes de empaquetarlas.
void hideBundledFontsFromGoogleFonts() {
  google_fonts_base.assetManifest = const _EmptyAssetManifest();
}

final class _EmptyAssetManifest implements AssetManifest {
  const _EmptyAssetManifest();

  @override
  List<String> listAssets() => const [];

  @override
  List<AssetMetadata>? getAssetVariants(String key) => null;
}
