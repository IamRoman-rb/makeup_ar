import 'dart:typed_data';
import 'dart:ui';

/// Lector mínimo de path data SVG (atributo `d`) para las ilustraciones de
/// la app: comandos absolutos M, L, H, V, Q, C y Z, números separados por
/// espacios o comas. Los dibujos se escriben a mano con esos comandos; lo
/// que no se entiende es un error de programación (lo atrapan los tests).
Path parseSvgPath(String d) {
  final path = Path();
  final tokens = RegExp(r'[MLHVQCZ]|-?\d*\.?\d+').allMatches(d).map((m) => m.group(0) ?? '').toList();
  var i = 0;
  var command = '';
  var x = 0.0;
  var y = 0.0;

  double next() {
    if (i >= tokens.length) throw FormatException('Faltan números en "$d"');
    final value = double.tryParse(tokens[i]);
    if (value == null) throw FormatException('Se esperaba un número en "$d", llegó "${tokens[i]}"');
    i++;
    return value;
  }

  while (i < tokens.length) {
    final token = tokens[i];
    if (RegExp(r'^[MLHVQCZ]$').hasMatch(token)) {
      command = token;
      i++;
      if (command == 'Z') {
        path.close();
        continue;
      }
    } else if (command.isEmpty || command == 'Z') {
      throw FormatException('Número sin comando en "$d"');
    }
    switch (command) {
      case 'M':
        x = next();
        y = next();
        path.moveTo(x, y);
        // Como en SVG: los pares que siguen a un M son líneas.
        command = 'L';
      case 'L':
        x = next();
        y = next();
        path.lineTo(x, y);
      case 'H':
        x = next();
        path.lineTo(x, y);
      case 'V':
        y = next();
        path.lineTo(x, y);
      case 'Q':
        final cx = next();
        final cy = next();
        x = next();
        y = next();
        path.quadraticBezierTo(cx, cy, x, y);
      case 'C':
        final c1x = next();
        final c1y = next();
        final c2x = next();
        final c2y = next();
        x = next();
        y = next();
        path.cubicTo(c1x, c1y, c2x, c2y, x, y);
    }
  }
  return path;
}

/// [path] reflejado sobre el eje vertical x = [width] / 2 (el otro lado de
/// la cara).
Path mirrorPath(Path path, double width) =>
    path.transform(Float64List.fromList([-1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, width, 0, 0, 1]));

/// [count] puntos a la misma distancia sobre [path] (el primero en el
/// inicio, el último en el final): el recorrido del movimiento, calculado una
/// sola vez para no medir el path en cada cuadro.
List<Offset> samplePath(Path path, int count) {
  final points = <Offset>[];
  final metrics = path.computeMetrics().toList();
  final total = metrics.fold<double>(0, (sum, m) => sum + m.length);
  if (total == 0 || count < 2) return points;
  for (var k = 0; k < count; k++) {
    var distance = total * k / (count - 1);
    for (final metric in metrics) {
      if (distance <= metric.length + 1e-6) {
        final tangent = metric.getTangentForOffset(distance);
        if (tangent != null) points.add(tangent.position);
        break;
      }
      distance -= metric.length;
    }
  }
  return points;
}
