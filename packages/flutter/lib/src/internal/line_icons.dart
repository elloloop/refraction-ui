import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

part 'line_icon_shapes.dart';

/// The drawing of one of the package's own icons, on a square.
///
/// The named drawings are in [RefractionIcons]; a [RefractionIcon] draws one.
@immutable
class RefractionIconShape {
  const RefractionIconShape._(
    this.name, {
    List<String> strokes = const [],
    List<String> fills = const [],
    List<String> faint = const [],
    double strokeWidth = 2,
    double box = 24,
    double turn = 0,
  }) : _strokes = strokes,
       _fills = fills,
       _faint = faint,
       _strokeWidth = strokeWidth,
       _box = box,
       _turn = turn;

  /// Its name in [RefractionIcons].
  final String name;

  /// SVG path data drawn as lines with round ends and corners.
  final List<String> _strokes;

  /// SVG path data drawn filled.
  final List<String> _fills;

  /// Lines drawn at a quarter of the colour: the track of a turning ring.
  final List<String> _faint;

  /// The width of a line, in units of [_box].
  final double _strokeWidth;

  /// The width and height of the square the paths are drawn on.
  final double _box;

  /// Degrees the drawing is turned by about its middle.
  final double _turn;

  static const double _faintOpacity = 0.25;

  /// What the drawing covers, lines included, in its square of [boxSize].
  @visibleForTesting
  Rect get bounds {
    Rect? all;
    void add(List<String> data, double reach) {
      for (final each in data) {
        // Points along the line: the bounds a path reports take in the points
        // that steer its curves, which lie outside what is drawn.
        for (final metric in _turned(_path(each)).computeMetrics()) {
          for (var at = 0.0; ; at += _boundsStep) {
            final point = metric.getTangentForOffset(
              math.min(at, metric.length),
            )!;
            final dot = Rect.fromCircle(center: point.position, radius: reach);
            all = all?.expandToInclude(dot) ?? dot;
            if (at >= metric.length) break;
          }
        }
      }
    }

    add(_strokes, _strokeWidth / 2);
    add(_faint, _strokeWidth / 2);
    add(_fills, 0);
    return all!;
  }

  static const double _boundsStep = 0.25;

  /// The side of the square the drawing is made on.
  @visibleForTesting
  double get boxSize => _box;

  Path _turned(Path path) {
    if (_turn == 0) return path;
    final middle = _box / 2;
    final angle = _turn * math.pi / 180;
    final matrix = Matrix4.identity()
      ..translateByDouble(middle, middle, 0, 1)
      ..rotateZ(angle)
      ..translateByDouble(-middle, -middle, 0, 1);
    return path.transform(matrix.storage);
  }

  @override
  String toString() => 'RefractionIcons.$name';
}

/// One of the package's own line icons, sized and coloured as an [Icon] is.
///
/// The size, the colour and the opacity come from the [IconTheme] unless given.
/// A screen reader passes over it unless it has a [semanticLabel].
class RefractionIcon extends StatelessWidget {
  const RefractionIcon(
    this.shape, {
    super.key,
    this.size,
    this.color,
    this.strokeWidth,
    this.semanticLabel,
    this.mirrorsInRtl = false,
  });

  /// What it draws.
  final RefractionIconShape shape;

  /// The width and height.
  final double? size;

  final Color? color;

  /// The width of a line on the drawing's own square of 24 units (that of the
  /// drawing by default), so it grows with [size].
  final double? strokeWidth;

  /// What a screen reader says.
  final String? semanticLabel;

  /// Whether it is flipped where text is read from right to left, as an arrow
  /// that means "back" or "forward" is.
  final bool mirrorsInRtl;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final asked = size ?? theme.size ?? kDefaultFontSize * 24 / 14;
    final side = theme.applyTextScaling ?? false
        ? MediaQuery.textScalerOf(context).scale(asked)
        : asked;
    var ink = color ?? theme.color ?? const Color(0xFF000000);
    final opacity = theme.opacity ?? 1;
    if (opacity != 1) ink = ink.withValues(alpha: ink.a * opacity);
    return Semantics(
      label: semanticLabel,
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: side,
          child: Center(
            child: CustomPaint(
              size: Size.square(side),
              painter: _LineIconPainter(
                shape: shape,
                color: ink,
                strokeWidth: strokeWidth ?? shape._strokeWidth,
                mirrored:
                    mirrorsInRtl &&
                    Directionality.of(context) == TextDirection.rtl,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RefractionIconShape>('shape', shape))
      ..add(DoubleProperty('size', size, defaultValue: null))
      ..add(ColorProperty('color', color, defaultValue: null));
  }
}

class _LineIconPainter extends CustomPainter {
  const _LineIconPainter({
    required this.shape,
    required this.color,
    required this.strokeWidth,
    required this.mirrored,
  });

  final RefractionIconShape shape;
  final Color color;
  final double strokeWidth;
  final bool mirrored;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    if (mirrored) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    canvas.scale(size.width / shape._box);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color.withValues(
        alpha: color.a * RefractionIconShape._faintOpacity,
      );
    for (final data in shape._faint) {
      canvas.drawPath(shape._turned(_path(data)), line);
    }
    line.color = color;
    final fill = Paint()..color = color;
    for (final data in shape._fills) {
      canvas.drawPath(shape._turned(_path(data)), fill);
    }
    for (final data in shape._strokes) {
      canvas.drawPath(shape._turned(_path(data)), line);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LineIconPainter old) =>
      old.shape != shape ||
      old.color != color ||
      old.strokeWidth != strokeWidth ||
      old.mirrored != mirrored;
}

/// Paths are read once, the first time they are drawn.
final Map<String, Path> _paths = {};

Path _path(String data) => _paths[data] ??= _SvgPathReader(data).read();

/// Reads the path data of an SVG `d` attribute.
class _SvgPathReader {
  _SvgPathReader(this.data);

  final String data;
  int _at = 0;

  static final _number = RegExp(r'[+-]?(\d+\.?\d*|\.\d+)(e[+-]?\d+)?');
  static final _letter = RegExp('[A-Za-z]');

  void _skip() {
    while (_at < data.length && (data[_at] == ' ' || data[_at] == ',')) {
      _at++;
    }
  }

  double _next() {
    _skip();
    final match = _number.matchAsPrefix(data, _at);
    if (match == null) throw FormatException('A number is missing', data, _at);
    _at = match.end;
    return double.parse(match[0]!);
  }

  /// A flag of an arc is one digit, which needs nothing after it.
  bool _flag() {
    _skip();
    return data[_at++] == '1';
  }

  Path read() {
    final path = Path();
    var here = Offset.zero;
    var start = Offset.zero;
    // The second control point of the curve before, which S and T mirror.
    Offset? cubic;
    Offset? quadratic;
    var command = '';
    for (_skip(); _at < data.length; _skip()) {
      if (_letter.hasMatch(data[_at])) command = data[_at++];
      final relative = command == command.toLowerCase();
      final origin = relative ? here : Offset.zero;
      Offset point() => origin + Offset(_next(), _next());
      Offset? keptCubic;
      Offset? keptQuadratic;
      switch (command.toUpperCase()) {
        case 'M':
          here = start = point();
          path.moveTo(here.dx, here.dy);
          // Further pairs are lines.
          command = relative ? 'l' : 'L';
        case 'L':
          here = point();
          path.lineTo(here.dx, here.dy);
        case 'H':
          here = Offset(origin.dx + _next(), here.dy);
          path.lineTo(here.dx, here.dy);
        case 'V':
          here = Offset(here.dx, origin.dy + _next());
          path.lineTo(here.dx, here.dy);
        case 'C' || 'S':
          final first = command.toUpperCase() == 'C'
              ? point()
              : here * 2 - (cubic ?? here);
          final second = point();
          here = point();
          keptCubic = second;
          path.cubicTo(
            first.dx,
            first.dy,
            second.dx,
            second.dy,
            here.dx,
            here.dy,
          );
        case 'Q' || 'T':
          final control = command.toUpperCase() == 'Q'
              ? point()
              : here * 2 - (quadratic ?? here);
          here = point();
          keptQuadratic = control;
          path.quadraticBezierTo(control.dx, control.dy, here.dx, here.dy);
        case 'A':
          final radius = Radius.elliptical(_next(), _next());
          final rotation = _next();
          final large = _flag();
          final sweep = _flag();
          here = point();
          path.arcToPoint(
            here,
            radius: radius,
            rotation: rotation,
            largeArc: large,
            clockwise: sweep,
          );
        case 'Z':
          path.close();
          here = start;
          command = '';
        default:
          throw FormatException('Unknown path command', data, _at);
      }
      cubic = keptCubic;
      quadratic = keptQuadratic;
    }
    return path;
  }
}
