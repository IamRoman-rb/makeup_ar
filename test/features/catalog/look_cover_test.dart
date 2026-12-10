import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ar_makeup_app/features/ar/domain/makeup_recipe.dart';
import 'package:ar_makeup_app/features/ar/domain/recipe_presets.dart';
import 'package:ar_makeup_app/features/catalog/data/catalog_seed.dart';
import 'package:ar_makeup_app/features/catalog/presentation/look_cover.dart';

void main() {
  final recipe = MakeupRecipe(
    name: 'Rojo',
    lips: const LipsSpec(color: RecipeColor(0xB3122D), opacity: 0.8),
    cheeks: const CheeksSpec(color: RecipeColor(0xE07A7A), opacity: 0.4),
  );

  test('los colores de la portada salen de la receta (labios, rubor, sombras)', () {
    expect(LookCover.coverColors(recipe), const [Color(0xFFB3122D), Color(0xFFE07A7A)]);
    expect(LookCover.coverColors(null), isEmpty);
  });

  testWidgets('sin imagen: degradé local, sin pedir nada a la red', (tester) async {
    await tester.pumpWidget(MaterialApp(home: LookCover(imageUrl: null, recipe: recipe)));
    expect(find.byKey(const ValueKey('look-cover-placeholder')), findsOneWidget);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('la portada de red se decodifica al ancho en pantalla, no al de la foto', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: Center(
        child: SizedBox(width: 300, child: LookCover(imageUrl: 'https://example.com/a.jpg', recipe: recipe)),
      ),
    ));
    final image = tester.widget<Image>(find.byType(Image));
    final provider = image.image;
    expect(provider, isA<ResizeImage>());
    expect((provider as ResizeImage).width, 900);
  });

  testWidgets('una imagen que no es URL tampoco se pide', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LookCover(imageUrl: 'portada.jpg', recipe: null)));
    expect(find.byKey(const ValueKey('look-cover-placeholder')), findsOneWidget);
  });

  test('las portadas asset: apuntan al bundle y no salen de assets/', () {
    expect(LookCover.assetPath('asset:covers/gothic_black.webp'), 'assets/covers/gothic_black.webp');
    expect(LookCover.assetPath('asset:../secreto'), isNull);
    expect(LookCover.assetPath('https://x/a.jpg'), isNull);
    expect(LookCover.assetPath(null), isNull);
  });

  testWidgets('una portada asset: se carga del bundle, sin red', (tester) async {
    await tester.pumpWidget(MaterialApp(home: LookCover(imageUrl: 'asset:covers/day_champagne.webp', recipe: recipe)));
    final image = tester.widget<Image>(find.byType(Image));
    expect((image.image as ResizeImage).imageProvider, isA<AssetImage>());
  });

  test('cada preset tiene su portada empaquetada y su crédito', () {
    final credits = File('assets/covers/CREDITS.md').readAsStringSync();
    for (final preset in RecipePresets.all) {
      final path = LookCover.assetPath(CatalogSeed.coverFor(preset.id));
      expect(path, isNotNull);
      expect(File(path!).existsSync(), isTrue, reason: path);
      expect(credits, contains('`${preset.id}.webp`'), reason: 'falta el crédito de ${preset.id}');
    }
  });
}
