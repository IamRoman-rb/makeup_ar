import 'package:flutter/material.dart';

import 'package:ar_makeup_app/features/ar/domain/makeup_recipe.dart';

/// Ancho en píxeles físicos al que decodificar una portada que ocupa el
/// ancho disponible: sin esto una foto de 4000 px se decodifica entera (~64 MB
/// en RGBA) para una tarjeta de ~1000 px.
int coverDecodeWidth(BuildContext context, BoxConstraints constraints) {
  final width = constraints.maxWidth.isFinite ? constraints.maxWidth : MediaQuery.sizeOf(context).width;
  return (width * MediaQuery.devicePixelRatioOf(context)).round().clamp(1, 2048);
}

/// Portada de un look del catálogo: una foto empaquetada en la app
/// (`asset:covers/<id>.webp`, los filtros de la app), una URL `http(s)` o, si
/// no tiene (o no carga), un degradé con los colores de la receta. Las fotos
/// de los filtros van en la app a propósito: antes cada apertura del catálogo
/// le pedía una imagen a Unsplash.
class LookCover extends StatelessWidget {
  const LookCover({super.key, required this.imageUrl, required this.recipe, this.height = 350});

  final String? imageUrl;
  final MakeupRecipe? recipe;
  final double height;

  /// Prefijo de las portadas empaquetadas: `asset:covers/x.webp` es
  /// `assets/covers/x.webp`.
  static const String assetScheme = 'asset:';

  /// Ruta en el bundle de una portada `asset:`; null si no es una.
  static String? assetPath(String? image) {
    if (image == null || !image.startsWith(assetScheme)) return null;
    final path = image.substring(assetScheme.length);
    if (path.isEmpty || path.contains('..')) return null;
    return 'assets/$path';
  }

  /// Colores de la receta para el degradé: labios, rubor, sombras y delineado
  /// (hasta 3).
  static List<Color> coverColors(MakeupRecipe? recipe) {
    if (recipe == null) return const [];
    final colors = <RecipeColor>[
      ?recipe.lips?.color,
      ?recipe.cheeks?.color,
      for (final layer in recipe.eyes?.shadow ?? const <EyeShadowLayer>[]) layer.color,
      // Los filtros de solo delineado no traen otro color.
      ?recipe.eyes?.liner?.color,
    ];
    return [for (final color in colors.take(3)) Color(0xFF000000 | color.rgb)];
  }

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    final placeholder = _placeholder();
    final asset = assetPath(url);
    if (asset != null) {
      return LayoutBuilder(
        builder: (context, constraints) => Image.asset(
          asset,
          height: height,
          width: double.infinity,
          fit: BoxFit.cover,
          cacheWidth: coverDecodeWidth(context, constraints),
          errorBuilder: (_, _, _) => placeholder,
        ),
      );
    }
    if (url == null || !(url.startsWith('https://') || url.startsWith('http://'))) return placeholder;
    return LayoutBuilder(
      builder: (context, constraints) => Image.network(
        url,
        height: height,
        width: double.infinity,
        fit: BoxFit.cover,
        cacheWidth: coverDecodeWidth(context, constraints),
        errorBuilder: (_, _, _) => placeholder,
      ),
    );
  }

  Widget _placeholder() {
    final colors = coverColors(recipe);
    final gradient = switch (colors.length) {
      0 => const [Color(0xFFF5EFE6), Color(0xFFE8D9C5)],
      1 => [colors.first.withValues(alpha: 0.55), colors.first],
      _ => colors,
    };
    return Container(
      key: const ValueKey('look-cover-placeholder'),
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: gradient),
      ),
      child: Icon(Icons.auto_awesome, size: 48, color: Colors.white.withValues(alpha: 0.85)),
    );
  }
}
