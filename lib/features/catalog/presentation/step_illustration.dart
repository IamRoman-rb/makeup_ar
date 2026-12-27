import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../domain/preset_tutorials.dart';
import '../../../shared/theme/app_colors.dart';
import 'svg_path.dart';

/// Ilustración de un paso del tutorial: una cara (o un ojo de cerca, si el
/// paso es de ojos o cejas) en el tono de piel del usuario, con la zona del
/// paso pintada del color del look y el movimiento que hay que hacer: un
/// trazo que recorre el camino y termina en una flecha.
///
/// Los dibujos son path data SVG escritos a mano (viewBox de [_faceSize] y
/// [_eyeSize]); se leen y se miden una sola vez. El movimiento se repite
/// sin parar (pincel del color del look que recorre el camino, pausa con la
/// flecha) mientras el paso está a la vista; después de [_playFor] queda
/// dibujado entero, y un toque lo vuelve a mover. Sin animación si el
/// sistema pide reducir el movimiento. Decorativa: el texto del paso ya lo
/// explica.
class StepIllustration extends StatefulWidget {
  const StepIllustration({super.key, required this.parts, required this.partColors, required this.skinRgb});

  /// Partes del paso (nombres de [TutorialPart]); las que no se conocen se
  /// ignoran.
  final List<String> parts;

  /// Color del look (0xRRGGBB) por parte; las que no tienen usan el dorado.
  final Map<TutorialPart, int> partColors;

  /// Tono de piel elegido (0xRRGGBB, `SkinTone.rgbFor`).
  final int skinRgb;

  /// Partes que tienen dibujo. Si [parts] no tiene ninguna, no hay
  /// ilustración.
  static bool canDraw(List<String> parts) => _known(parts).isNotEmpty;

  static List<TutorialPart> _known(List<String> parts) {
    final byName = TutorialPart.values.asNameMap();
    return [for (final name in parts) ?byName[name]];
  }

  @override
  State<StepIllustration> createState() => _StepIllustrationState();
}

const Size _faceSize = Size(200, 240);
const Size _eyeSize = Size(240, 160);

/// Una vuelta: [_strokeEnd] de la vuelta es el trazo y el resto, la pausa
/// con la flecha.
const Duration _loop = Duration(milliseconds: 2600);
const double _strokeEnd = 0.75;

/// Cuánto se mueve sin que nadie lo toque (y para que la batería no pague
/// una animación olvidada).
const Duration _playFor = Duration(seconds: 30);
const int _samples = 64;

class _StepIllustrationState extends State<StepIllustration> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: _loop);
  Timer? _stopTimer;
  bool _reduceMotion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduce == _reduceMotion && (_controller.isAnimating || _stopTimer != null || reduce)) return;
    _reduceMotion = reduce;
    if (reduce) {
      _rest();
    } else {
      _play();
    }
  }

  void _play() {
    if (_reduceMotion) return;
    _stopTimer?.cancel();
    _stopTimer = Timer(_playFor, _rest);
    _controller.repeat();
  }

  /// Quieto con el movimiento entero y la flecha.
  void _rest() {
    _stopTimer?.cancel();
    _stopTimer = null;
    _controller
      ..stop()
      ..value = 1;
  }

  @override
  void dispose() {
    _stopTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final parts = StepIllustration._known(widget.parts);
    final eyeView = parts.every(_eyeParts.contains);
    final drawing = eyeView ? _Drawing.eye : _Drawing.face;
    final skin = Color(0xFF000000 | widget.skinRgb);
    final gold = context.colors.gold;
    // Partes sin color en la receta: la base es la piel un poco más clara;
    // la máscara, casi negra; el resto, el dorado de la marca.
    Color colorFor(TutorialPart part) {
      final rgb = widget.partColors[part];
      if (rgb != null) return Color(0xFF000000 | rgb);
      return switch (part) {
        TutorialPart.prep => Color.lerp(skin, const Color(0xFFFFFFFF), 0.35) ?? skin,
        TutorialPart.lashes => const Color(0xFF1B1210),
        _ => gold,
      };
    }

    return ExcludeSemantics(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (!_controller.isAnimating) _play();
        },
        child: AspectRatio(
          aspectRatio: drawing.size.width / drawing.size.height,
          child: CustomPaint(
            painter: _StepPainter(
              drawing: drawing,
              zones: [
                for (final part in parts)
                  if (drawing.zones[part] case final zone?) (zone: zone, color: colorFor(part)),
              ],
              skin: skin,
              progress: _controller,
            ),
          ),
        ),
      ),
    );
  }
}

const Set<TutorialPart> _eyeParts = {
  TutorialPart.lid,
  TutorialPart.crease,
  TutorialPart.outerV,
  TutorialPart.innerCorner,
  TutorialPart.lowerLid,
  TutorialPart.liner,
  TutorialPart.lashes,
  TutorialPart.glitter,
  TutorialPart.brows,
};

/// Cómo se pinta la zona de una parte.
enum _Fill {
  /// Relleno translúcido (sombras, rubor, base).
  soft,

  /// Relleno casi opaco (delineado, cejas, labios).
  solid,

  /// Trazos (pestañas).
  strokes,

  /// Destellos en los puntos del path.
  sparkles,
}

/// Zona de una parte en un dibujo: forma, cómo se pinta y el movimiento. Si
/// [mirror], se repite del otro lado de la cara.
final class _Zone {
  _Zone({required String shape, required String motion, this.fill = _Fill.soft, this.mirror = false, required double width})
    : shape = parseSvgPath(shape),
      shapeMirror = mirror ? mirrorPath(parseSvgPath(shape), width) : null,
      motion = parseSvgPath(motion),
      samples = samplePath(parseSvgPath(motion), _samples),
      samplesMirror = mirror ? samplePath(mirrorPath(parseSvgPath(motion), width), _samples) : null,
      motionMirror = mirror ? mirrorPath(parseSvgPath(motion), width) : null {
    arrow = _arrowHead(samples);
    arrowMirror = samplesMirror == null ? null : _arrowHead(samplesMirror ?? const []);
    sparkles = fill == _Fill.sparkles ? samplePath(this.shape, 9) : const [];
    final mirrored = shapeMirror;
    sparklesMirror = fill == _Fill.sparkles && mirrored != null ? samplePath(mirrored, 9) : const [];
  }

  final Path shape;
  final Path? shapeMirror;
  final Path motion;
  final Path? motionMirror;
  final List<Offset> samples;
  final List<Offset>? samplesMirror;
  final _Fill fill;
  final bool mirror;
  late final Path arrow;
  late final Path? arrowMirror;

  /// Puntos de los destellos ([_Fill.sparkles]), medidos una vez.
  late final List<Offset> sparkles;
  late final List<Offset> sparklesMirror;

  static Path _arrowHead(List<Offset> samples) {
    final path = Path();
    if (samples.length < 2) return path;
    final tip = samples.last;
    final from = samples[samples.length - 4 < 0 ? 0 : samples.length - 4];
    final angle = math.atan2(tip.dy - from.dy, tip.dx - from.dx);
    const length = 9.0;
    const spread = 0.5;
    path
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(tip.dx - length * math.cos(angle - spread), tip.dy - length * math.sin(angle - spread))
      ..lineTo(tip.dx - length * math.cos(angle + spread), tip.dy - length * math.sin(angle + spread))
      ..close();
    return path;
  }
}

/// Un dibujo base (cara o ojo) con las zonas de cada parte.
final class _Drawing {
  _Drawing({required this.size, required this.base, required this.zones})
    : clip = RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(16));

  final Size size;
  final RRect clip;

  /// Formas del dibujo base, en orden: cómo se pintan sale de [_BaseFill].
  final List<({Path path, _BaseFill fill})> base;
  final Map<TutorialPart, _Zone> zones;

  static List<({Path path, _BaseFill fill})> _shapes(List<(String, _BaseFill)> shapes, {double? mirrorWidth}) => [
    for (final (d, fill) in shapes) ...[
      (path: parseSvgPath(d), fill: fill),
      if (mirrorWidth != null && fill.mirrored) (path: mirrorPath(parseSvgPath(d), mirrorWidth), fill: fill),
    ],
  ];

  /// Cara de frente (viewBox 200 × 240). Lo de un lado se refleja al otro.
  static final _Drawing face = _Drawing(
    size: _faceSize,
    base: _shapes(const [
      ('M44 120 C30 40 70 10 100 10 C130 10 170 40 156 120 C170 70 140 30 100 30 C60 30 30 70 44 120 Z', _BaseFill.hair),
      ('M80 196 L78 240 L122 240 L120 196 Z', _BaseFill.skinShade),
      ('M40 100 C28 96 28 128 42 130 Z', _BaseFill.skinShadeMirror),
      ('M100 26 C142 26 162 60 162 104 C162 150 138 194 100 206 C62 194 38 150 38 104 C38 60 58 26 100 26 Z', _BaseFill.skin),
      ('M100 26 C70 26 46 44 40 74 C62 50 84 44 100 44 C116 44 138 50 160 74 C154 44 130 26 100 26 Z', _BaseFill.hair),
      ('M60 100 Q73 90 88 100 Q73 108 60 100 Z', _BaseFill.eyeWhiteMirror),
      ('M70 100 C70 94 79 94 79 100 C79 106 70 106 70 100 Z', _BaseFill.irisMirror),
      ('M60 100 Q73 90 88 100', _BaseFill.lineMirror),
      ('M58 86 Q72 77 88 82', _BaseFill.browMirror),
      ('M100 100 L95 132 Q100 137 106 132', _BaseFill.line),
      ('M80 160 Q90 153 100 157 Q110 153 120 160 Q100 164 80 160 Z', _BaseFill.lip),
      ('M80 160 Q100 164 120 160 Q112 174 100 174 Q88 174 80 160 Z', _BaseFill.lip),
    ], mirrorWidth: _faceSize.width),
    zones: {
      TutorialPart.prep: _Zone(
        shape: 'M100 34 C138 34 156 64 156 104 C156 146 134 186 100 198 C66 186 44 146 44 104 C44 64 62 34 100 34 Z',
        motion: 'M92 126 Q74 124 58 116',
        width: _faceSize.width,
        mirror: true,
      ),
      TutorialPart.cheeks: _Zone(
        shape: 'M50 128 C50 114 82 114 82 128 C82 142 50 142 50 128 Z',
        motion: 'M66 118 C80 118 80 138 66 138 C52 138 52 120 64 118',
        width: _faceSize.width,
        mirror: true,
      ),
      TutorialPart.contour: _Zone(
        shape: 'M42 110 Q60 128 84 140 Q60 140 40 124 Z',
        motion: 'M42 114 Q60 128 82 138',
        width: _faceSize.width,
        mirror: true,
      ),
      TutorialPart.highlight: _Zone(
        shape: 'M48 106 Q66 118 88 112 Q66 124 46 112 Z',
        motion: 'M86 113 Q66 118 50 106 Q44 96 52 82',
        width: _faceSize.width,
        mirror: true,
      ),
      TutorialPart.lips: _Zone(
        shape: 'M80 160 Q90 153 100 157 Q110 153 120 160 Q112 174 100 174 Q88 174 80 160 Z',
        motion: 'M100 158 Q92 155 82 160 Q90 171 100 172',
        fill: _Fill.solid,
        width: _faceSize.width,
        mirror: true,
      ),
    },
  );

  /// Un ojo de cerca (viewBox 240 × 160): lagrimal a la izquierda, borde de
  /// afuera a la derecha.
  static final _Drawing eye = _Drawing(
    size: _eyeSize,
    base: _shapes(const [
      ('M0 0 L240 0 L240 160 L0 160 Z', _BaseFill.skin),
      ('M48 90 Q120 40 202 84', _BaseFill.crease),
      ('M52 104 Q120 62 196 100 Q122 130 52 104 Z', _BaseFill.eyeWhite),
      ('M102 98 C102 72 142 72 142 98 C142 124 102 124 102 98 Z', _BaseFill.iris),
      ('M114 98 C114 90 130 90 130 98 C130 106 114 106 114 98 Z', _BaseFill.pupil),
      ('M52 104 Q120 62 196 100', _BaseFill.line),
      ('M40 50 Q100 18 192 36 Q110 32 44 58 Z', _BaseFill.brow),
    ]),
    zones: {
      TutorialPart.brows: _Zone(
        shape: 'M40 50 Q100 18 192 36 Q110 32 44 58 Z',
        motion: 'M52 52 Q100 28 184 38',
        fill: _Fill.solid,
        width: _eyeSize.width,
      ),
      TutorialPart.lid: _Zone(
        shape: 'M52 102 Q120 64 196 98 L198 88 Q120 46 50 92 Z',
        motion: 'M72 92 Q122 68 182 90',
        width: _eyeSize.width,
      ),
      TutorialPart.crease: _Zone(
        shape: 'M48 92 Q120 42 202 86 Q122 28 46 82 Z',
        motion: 'M70 80 Q124 40 192 74 Q124 50 76 84',
        width: _eyeSize.width,
      ),
      TutorialPart.outerV: _Zone(
        shape: 'M160 76 Q192 72 208 88 Q202 102 192 104 Q178 92 160 76 Z',
        motion: 'M196 100 L174 86 L194 70',
        width: _eyeSize.width,
      ),
      TutorialPart.innerCorner: _Zone(
        shape: 'M44 100 C44 92 64 92 64 100 C64 108 44 108 44 100 Z',
        motion: 'M54 93 C62 93 62 107 54 107 C47 107 47 95 54 93',
        width: _eyeSize.width,
      ),
      TutorialPart.lowerLid: _Zone(
        shape: 'M70 112 Q130 132 194 104 Q132 142 70 118 Z',
        motion: 'M190 110 Q132 132 74 116',
        width: _eyeSize.width,
      ),
      TutorialPart.liner: _Zone(
        shape: 'M52 104 Q120 62 196 98 L220 80 L200 104 Q122 72 54 106 Z',
        motion: 'M58 102 Q120 66 194 98 L216 82',
        fill: _Fill.solid,
        width: _eyeSize.width,
      ),
      TutorialPart.lashes: _Zone(
        shape: 'M78 90 L72 70 M98 80 L94 58 M120 76 L120 52 M142 78 L146 56 M164 84 L172 64 M184 94 L196 78',
        motion: 'M120 78 L114 64 L126 60 L120 46',
        fill: _Fill.strokes,
        width: _eyeSize.width,
      ),
      TutorialPart.glitter: _Zone(
        shape: 'M96 84 L104 80 L116 76 L128 76 L140 78 L152 82 L110 86 L134 84',
        motion: 'M120 76 C128 76 130 88 120 88 C112 88 112 78 120 76',
        fill: _Fill.sparkles,
        width: _eyeSize.width,
      ),
    },
  );
}

/// Cómo se pinta una forma del dibujo base. Las `*Mirror` se repiten del
/// otro lado de la cara.
enum _BaseFill {
  skin,
  skinShade,
  skinShadeMirror(mirrored: true),
  hair,
  eyeWhite,
  eyeWhiteMirror(mirrored: true),
  iris,
  irisMirror(mirrored: true),
  pupil,
  line,
  lineMirror(mirrored: true),
  crease,
  brow,
  browMirror(mirrored: true),
  lip;

  const _BaseFill({this.mirrored = false});

  final bool mirrored;
}

class _StepPainter extends CustomPainter {
  _StepPainter({required this.drawing, required this.zones, required Color skin, required this.progress})
    : _skin = Paint()..color = skin,
      _skinShade = Paint()..color = Color.lerp(skin, const Color(0xFF000000), 0.12) ?? skin,
      _hair = Paint()..color = const Color(0xFF3A2A22),
      _white = Paint()..color = const Color(0xFFFAF7F5),
      _iris = Paint()..color = const Color(0xFF5B3A26),
      _pupil = Paint()..color = const Color(0xFF1B1210),
      _line = Paint()
        ..color = _lineColor(skin)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round,
      _crease = Paint()
        ..color = Color.lerp(skin, _lineColor(skin), 0.4) ?? skin
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
      _brow = Paint()
        ..color = _browColor(skin)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
      _browFill = Paint()..color = _browColor(skin).withValues(alpha: 0.6),
      _lip = Paint()..color = Color.lerp(skin, const Color(0xFFB0525A), 0.45) ?? skin,
      _zonePaints = [
        for (final zone in zones)
          switch (zone.zone.fill) {
            _Fill.soft => Paint()..color = zone.color.withValues(alpha: 0.5),
            _Fill.solid => Paint()..color = zone.color.withValues(alpha: 0.9),
            _Fill.strokes =>
              Paint()
                ..color = zone.color
                ..style = PaintingStyle.stroke
                ..strokeWidth = 2.6
                ..strokeCap = StrokeCap.round,
            _Fill.sparkles => Paint()..color = zone.color,
          },
      ],
      _brushPaints = [for (final zone in zones) Paint()..color = zone.color.withValues(alpha: 0.85)],
      super(repaint: progress);

  /// Rasgos (ojos, nariz): oscuros sobre piel clara y claros sobre piel
  /// oscura, para que se vean en los cuatro tonos.
  static Color _lineColor(Color skin) => skin.computeLuminance() < 0.08
      ? Color.lerp(skin, const Color(0xFFFFFFFF), 0.35) ?? skin
      : Color.lerp(skin, const Color(0xFF1B1210), 0.6) ?? skin;

  static Color _browColor(Color skin) => skin.computeLuminance() < 0.08 ? const Color(0xFF140C08) : const Color(0xFF4A3426);

  final _Drawing drawing;
  final List<({_Zone zone, Color color})> zones;
  final Animation<double> progress;

  final Paint _skin;
  final Paint _skinShade;
  final Paint _hair;
  final Paint _white;
  final Paint _iris;
  final Paint _pupil;
  final Paint _line;
  final Paint _crease;
  final Paint _brow;
  final Paint _browFill;
  final Paint _lip;
  final List<Paint> _zonePaints;
  final List<Paint> _brushPaints;

  /// Guía del movimiento (el camino entero, tenue), el trazo que lo
  /// recorre, su borde oscuro (se ve en cualquier tono de piel) y el punto.
  final Paint _guide = Paint()
    ..color = const Color(0x99FFFFFF)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.4
    ..strokeCap = StrokeCap.round;
  final Paint _trailEdge = Paint()
    ..color = const Color(0x66000000)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 5
    ..strokeCap = StrokeCap.round;
  final Paint _trail = Paint()
    ..color = const Color(0xFFFFFFFF)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.6
    ..strokeCap = StrokeCap.round;
  final Paint _arrow = Paint()..color = const Color(0xFFFFFFFF);
  final Paint _arrowEdge = Paint()
    ..color = const Color(0x66000000)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2
    ..strokeJoin = StrokeJoin.round;
  final Paint _dot = Paint()..color = const Color(0xFFFFFFFF);

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width / drawing.size.width, size.height / drawing.size.height);
    canvas
      ..save()
      ..translate((size.width - drawing.size.width * scale) / 2, (size.height - drawing.size.height * scale) / 2)
      ..scale(scale)
      ..clipRRect(drawing.clip);

    for (final shape in drawing.base) {
      canvas.drawPath(shape.path, _paintFor(shape.fill));
    }

    for (var i = 0; i < zones.length; i++) {
      final zone = zones[i].zone;
      final paint = _zonePaints[i];
      _drawZone(canvas, zone.shape, zone.sparkles, zone.fill, paint);
      final mirror = zone.shapeMirror;
      if (mirror != null) _drawZone(canvas, mirror, zone.sparklesMirror, zone.fill, paint);
    }

    // La vuelta: trazo hasta _strokeEnd, después pausa con la flecha.
    final t = math.min(progress.value / _strokeEnd, 1.0);
    for (var i = 0; i < zones.length; i++) {
      final zone = zones[i].zone;
      final brush = _brushPaints[i];
      _drawMotion(canvas, zone.motion, zone.samples, zone.arrow, t, brush);
      final motionMirror = zone.motionMirror;
      final samplesMirror = zone.samplesMirror;
      final arrowMirror = zone.arrowMirror;
      if (motionMirror != null && samplesMirror != null && arrowMirror != null) {
        _drawMotion(canvas, motionMirror, samplesMirror, arrowMirror, t, brush);
      }
    }
    canvas.restore();
  }

  Paint _paintFor(_BaseFill fill) => switch (fill) {
    _BaseFill.skin => _skin,
    _BaseFill.skinShade || _BaseFill.skinShadeMirror => _skinShade,
    _BaseFill.hair => _hair,
    _BaseFill.eyeWhite || _BaseFill.eyeWhiteMirror => _white,
    _BaseFill.iris || _BaseFill.irisMirror => _iris,
    _BaseFill.pupil => _pupil,
    _BaseFill.line || _BaseFill.lineMirror => _line,
    _BaseFill.crease => _crease,
    _BaseFill.brow => _browFill,
    _BaseFill.browMirror => _brow,
    _BaseFill.lip => _lip,
  };

  void _drawZone(Canvas canvas, Path shape, List<Offset> sparkles, _Fill fill, Paint paint) {
    if (fill != _Fill.sparkles) {
      canvas.drawPath(shape, paint);
      return;
    }
    // Destellos: un rombo chico en cada punto.
    for (final point in sparkles) {
      canvas
        ..save()
        ..translate(point.dx, point.dy)
        ..rotate(math.pi / 4)
        ..drawRect(const Rect.fromLTWH(-2.2, -2.2, 4.4, 4.4), paint)
        ..restore();
    }
  }

  void _drawMotion(Canvas canvas, Path guide, List<Offset> samples, Path arrow, double t, Paint brush) {
    if (samples.length < 2) return;
    canvas.drawPath(guide, _guide);
    final last = (t * (samples.length - 1)).round();
    for (var k = 0; k < last; k++) {
      canvas.drawLine(samples[k], samples[k + 1], _trailEdge);
    }
    for (var k = 0; k < last; k++) {
      canvas.drawLine(samples[k], samples[k + 1], _trail);
    }
    if (t >= 1) {
      canvas
        ..drawPath(arrow, _arrowEdge)
        ..drawPath(arrow, _arrow);
    } else {
      // El pincel: una mancha del color del producto con la punta blanca.
      final head = samples[last];
      canvas
        ..drawCircle(head, 9, brush)
        ..drawCircle(head, 5.5, _trailEdge)
        ..drawCircle(head, 4.5, _dot);
    }
  }

  @override
  bool shouldRepaint(_StepPainter oldDelegate) =>
      oldDelegate.drawing != drawing ||
      oldDelegate.zones != zones ||
      oldDelegate.progress != progress ||
      oldDelegate._skin.color != _skin.color;
}
