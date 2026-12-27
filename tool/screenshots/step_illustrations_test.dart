// Hoja de las ilustraciones del paso a paso: cada combinación de partes de
// los tutoriales en los 4 tonos de piel, con el movimiento ya dibujado.
//
//   flutter test tool/screenshots/step_illustrations_test.dart --dart-define=SHOTS_DIR=<carpeta>
//
// Fuera de test/: no corre en la suite.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:ar_makeup_app/features/ar/domain/recipe_presets.dart';
import 'package:ar_makeup_app/features/auth/domain/app_user.dart';
import 'package:ar_makeup_app/features/catalog/domain/preset_tutorials.dart';
import 'package:ar_makeup_app/features/catalog/presentation/step_illustration.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('hoja de ilustraciones', (tester) async {
    const dir = String.fromEnvironment('SHOTS_DIR');
    if (dir.isEmpty) {
      markTestSkipped('Falta --dart-define=SHOTS_DIR=<carpeta>');
      return;
    }
    // Una fila por combinación de partes (con los colores del primer preset
    // que la usa), una columna por tono.
    final rows = <String, ({List<String> parts, Map<TutorialPart, int> colors})>{};
    for (final presetId in PresetTutorials.presetIds) {
      final recipe = RecipePresets.byId(presetId).recipe;
      for (final parts in PresetTutorials.partsFor(presetId)) {
        final key = parts.map((p) => p.name).join('+');
        rows.putIfAbsent(key, () => (
              parts: [for (final p in parts) p.name],
              colors: {
                for (final p in parts)
                  if (PresetTutorials.colorsFor(recipe, [p]) case [final rgb, ...]) p: rgb,
              },
            ));
      }
    }
    final key = GlobalKey();
    const cell = 0.0 + int.fromEnvironment('CELL', defaultValue: 150);
    await tester.binding.setSurfaceSize(Size(cell * 4 + 160, cell * rows.length));
    await tester.pumpWidget(MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: RepaintBoundary(
          key: key,
          child: ColoredBox(
            color: Colors.white,
            child: Column(children: [
              for (final MapEntry(key: name, value: row) in rows.entries)
                SizedBox(
                  height: cell,
                  child: Row(children: [
                    SizedBox(width: 160, child: Text(name, style: const TextStyle(fontSize: 10, color: Colors.black))),
                    for (final tone in SkinTone.values)
                      SizedBox(
                        width: cell,
                        height: cell,
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: StepIllustration(parts: row.parts, partColors: row.colors, skinRgb: SkinTone.rgbFor(tone)),
                        ),
                      ),
                  ]),
                ),
            ]),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      final boundary = key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) throw StateError('sin boundary');
      final image = await boundary.toImage();
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      if (bytes == null) throw StateError('sin PNG');
      File('$dir/step_illustrations.png').writeAsBytesSync(bytes.buffer.asUint8List());
    });
  });
}
