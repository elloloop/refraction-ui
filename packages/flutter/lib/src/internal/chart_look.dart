import 'package:flutter/material.dart';

import '../theme/refraction_colors.dart';
import '../theme/refraction_theme_data.dart';
import 'funnel_math.dart';
import 'theme_measures.dart';

/// What every chart starts from, so that two on one screen look alike.
const double chartLineWidth = 2;

/// How solid the area right under a line is.
const double chartAreaOpacity = 0.16;

/// Half the width of a point, without the ring around it.
const double chartPointRadius = 4;

/// The ring that tells a point from what lies under it.
const double chartPointBorderWidth = 2;

/// Half the width of the point on the bar, point or slice that is looked at.
const double chartActivePointRadius = 6;

/// Numbers of one width each, so that those under one another line up.
const List<FontFeature> chartFigures = [FontFeature.tabularFigures()];

/// The colours of the series, in order.
List<Color> chartPalette(RefractionColors colors) => [
  colors.chart1,
  colors.chart2,
  colors.chart3,
  colors.chart4,
  colors.chart5,
];

/// Further rounds through the colours are paler, so that no two of the first
/// fifteen look the same.
const _roundOpacity = [1.0, 0.55, 0.3];

/// The colour of the slice at [index] without one of its own.
Color chartSliceColor(RefractionColors colors, int index) {
  final palette = chartPalette(colors);
  final color = palette[index % palette.length];
  final round = index ~/ palette.length % _roundOpacity.length;
  return color.withValues(alpha: color.a * _roundOpacity[round]);
}

/// What a value says without a format of its own: two decimals at most, and
/// never a small number as zero.
String chartValueText(double value) {
  if (!value.isFinite) return '—';
  // Rounded on the digits as written, halves up: 1.005 is 1.01, though the
  // nearest number in binary is a little less.
  var text = value.abs().toString();
  if (text.contains('e-')) {
    text = value.abs().toStringAsFixed(20);
  } else if (text.contains('e')) {
    return value.toStringAsFixed(0);
  }
  final point = text.indexOf('.');
  final whole = point < 0 ? text : text.substring(0, point);
  final fraction = point < 0 ? '' : text.substring(point + 1);
  // Two decimals, or three digits for a number below one.
  final zeros =
      fraction.length - fraction.replaceFirst(RegExp('^0+'), '').length;
  final decimals = value.abs() < 1 ? zeros + 3 : 2;
  var digits = BigInt.parse(
    '$whole${fraction.padRight(decimals + 1, '0').substring(0, decimals)}',
  );
  final next = fraction.length > decimals ? fraction[decimals] : '0';
  if (int.parse(next) >= 5) digits += BigInt.one;
  if (digits == BigInt.zero) return '0';
  final written = digits.toString().padLeft(decimals + 1, '0');
  final cut = written.length - decimals;
  final rest = written.substring(cut).replaceFirst(RegExp(r'0+$'), '');
  return '${value < 0 ? '-' : ''}${written.substring(0, cut)}'
      '${rest.isEmpty ? '' : '.$rest'}';
}

/// The same with commas between the thousands.
String groupedValueText(double value) => !value.isFinite || value.abs() < 1
    ? chartValueText(value)
    : groupThousands(value, decimals: 2);

/// The text along the axes of a chart. A painter does not take the font around
/// it over by itself, as a `Text` does, so [style] says all of it.
class ChartAxisText {
  final TextStyle style;
  final TextScaler scaler;

  const ChartAxisText(this.style, this.scaler);

  TextPainter _laidOut(String text, TextDirection direction, double maxWidth) =>
      TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: direction,
        textScaler: scaler,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: maxWidth);

  /// The room that [text] takes.
  Size measure(String text, {double maxWidth = double.infinity}) {
    final painter = _laidOut(text, TextDirection.ltr, maxWidth);
    final size = painter.size;
    painter.dispose();
    return size;
  }

  /// Draws [text] where [place] puts something of its size. A number is written
  /// from left to right in every language, and a name in the [direction] of its
  /// own.
  void paint(
    Canvas canvas,
    String text,
    Offset Function(Size size) place, {
    TextDirection direction = TextDirection.ltr,
    double maxWidth = double.infinity,
  }) {
    if (text.isEmpty) return;
    final painter = _laidOut(text, direction, maxWidth);
    painter.paint(canvas, place(painter.size));
    painter.dispose();
  }

  @override
  bool operator ==(Object other) =>
      other is ChartAxisText && style == other.style && scaler == other.scaler;

  @override
  int get hashCode => Object.hash(style, scaler);
}

/// The line at zero, a little stronger than the grid.
Color chartBaselineColor(RefractionThemeData theme) =>
    theme.colors.mutedForeground.withValues(alpha: 0.35);

/// The thickness of gridlines, which show in a theme without outlines too.
double chartRuleWidth(RefractionThemeData theme) => theme.lineWidth;

/// A straight line of the grid. Not smoothed, or it would blur over two rows
/// of pixels. A [width] of 0 is no line, where a canvas would draw a thin one.
void paintChartRule(
  Canvas canvas,
  Offset from,
  Offset to, {
  required Color color,
  required double width,
}) {
  if (width <= 0) return;
  canvas.drawLine(
    from,
    to,
    Paint()
      ..color = color
      ..strokeWidth = width
      ..style = PaintingStyle.stroke
      ..isAntiAlias = false,
  );
}

/// The line of a series, broken between its [runs] of points.
void paintChartLine(
  Canvas canvas,
  List<List<Offset>> runs, {
  required Color color,
  required double width,
}) {
  if (width <= 0 || runs.isEmpty) return;
  final line = Path();
  for (final run in runs) {
    line.addPolygon(run, false);
  }
  canvas.drawPath(
    line,
    Paint()
      ..color = color
      ..strokeWidth = width
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round,
  );
}

/// A wash of [color] between the [runs] of a line and [base], the height of
/// zero: [opacity] solid where the line is furthest from it, and clear there.
void paintChartArea(
  Canvas canvas,
  List<List<Offset>> runs, {
  required Color color,
  required double opacity,
  required double base,
}) {
  final area = Path();
  for (final run in runs) {
    area.addPolygon([
      ...run,
      Offset(run.last.dx, base),
      Offset(run.first.dx, base),
    ], true);
  }
  final bounds = area.getBounds();
  if (bounds.height <= 0) return;
  final solid = color.withValues(alpha: color.a * opacity);
  final zero = ((base - bounds.top) / bounds.height).clamp(0.0, 1.0);
  canvas.drawPath(
    area,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          if (zero > 0) solid,
          color.withValues(alpha: 0),
          if (zero < 1) solid,
        ],
        stops: [if (zero > 0) 0, zero, if (zero < 1) 1],
      ).createShader(bounds),
  );
}

/// A point of a series, with a ring in the colour of what is behind the chart.
void paintChartPoint(
  Canvas canvas,
  Offset at, {
  required double radius,
  required Color color,
  required Color borderColor,
  required double borderWidth,
}) {
  if (borderWidth > 0) {
    canvas.drawCircle(at, radius + borderWidth, Paint()..color = borderColor);
  }
  canvas.drawCircle(at, radius, Paint()..color = color);
}
