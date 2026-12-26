import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/refraction_colors.dart';
import '../theme/refraction_theme_data.dart';

/// What every chart starts from, so that two on one screen look alike.
const double chartLineWidth = 2;

/// How solid the area right under a line is.
const double chartAreaOpacity = 0.16;

/// Half the width of a point, without the ring around it.
const double chartPointRadius = 4;

/// The ring that tells a point from what lies under it.
const double chartPointBorderWidth = 2;

/// The colours of the series, in order.
List<Color> chartPalette(RefractionColors colors) => [
  colors.chart1,
  colors.chart2,
  colors.chart3,
  colors.chart4,
  colors.chart5,
];

/// What a value says without a format of its own: two decimals at most, and
/// never a small number as zero.
String chartValueText(double value) {
  if (!value.isFinite) return '—';
  final short = double.parse(
    value.abs() < 1 ? value.toStringAsPrecision(3) : value.toStringAsFixed(2),
  );
  if (short == 0) return '0';
  return short == short.truncateToDouble()
      ? short.toStringAsFixed(0)
      : '$short';
}

/// The line at zero, a little stronger than the grid.
Color chartBaselineColor(RefractionThemeData theme) =>
    theme.colors.mutedForeground.withValues(alpha: 0.35);

/// The thickness of gridlines, which show in a theme without outlines too.
double chartRuleWidth(RefractionThemeData theme) =>
    math.max(1, theme.borderWidth);

/// A straight line of the grid. Not smoothed, or it would blur over two rows
/// of pixels.
Paint chartRule(Color color, double width) => Paint()
  ..color = color
  ..strokeWidth = width
  ..style = PaintingStyle.stroke
  ..isAntiAlias = false;

/// The line of a series.
Paint chartStroke(Color color, double width) => Paint()
  ..color = color
  ..strokeWidth = width
  ..style = PaintingStyle.stroke
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

/// A wash of [color] that is [opacity] solid at the ends of [plot] and fades
/// out towards [base], the height of the zero line.
Paint chartArea(Color color, double opacity, Rect plot, double base) {
  final solid = color.withValues(alpha: color.a * opacity);
  final middle = plot.height <= 0
      ? 1.0
      : ((base - plot.top) / plot.height).clamp(0.0, 1.0);
  return Paint()
    ..shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [solid, color.withValues(alpha: 0), solid],
      stops: [0, middle, 1],
    ).createShader(plot);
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
  canvas.drawCircle(at, radius + borderWidth, Paint()..color = borderColor);
  canvas.drawCircle(at, radius, Paint()..color = color);
}
