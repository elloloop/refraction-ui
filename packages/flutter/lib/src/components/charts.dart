import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../internal/chart_look.dart';
import '../internal/series_line_chart_math.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The look of [RefractionLineChart], [RefractionBarChart] and
/// [RefractionPieChart]. What a field leaves out comes from the theme's tokens.
///
/// The colour of the data is [RefractionColors.chart1], or the one the chart
/// or its data give.
class RefractionChartsStyle
    extends RefractionComponentStyle<RefractionChartsStyle> {
  /// The gridlines. Defaults to [RefractionColors.borderSubtle].
  final Color? gridColor;

  /// The line at zero.
  final Color? baselineColor;

  /// The thickness of the gridlines and the line at zero.
  final double? borderWidth;

  /// The thickness of a line that shows data. Defaults to 2.
  final double? lineWidth;

  /// How solid the area right under a line is, from 0 to 1.
  final double? areaOpacity;

  /// The ring around a point. Defaults to [RefractionColors.card]: give it the
  /// colour of what is behind the chart.
  final Color? pointBorderColor;

  /// The thickness of the ring around a point.
  final double? pointBorderWidth;

  /// The corners of a bar. By default those at its free end are round.
  final BorderRadius? barBorderRadius;

  /// The names under the bars. Defaults to `caption` in
  /// [RefractionColors.mutedForeground].
  final TextStyle? axisStyle;

  /// The disc of a pie with nothing to show. Defaults to
  /// [RefractionColors.muted].
  final Color? emptyColor;

  /// Creates a style. Everything is optional.
  const RefractionChartsStyle({
    this.gridColor,
    this.baselineColor,
    this.borderWidth,
    this.lineWidth,
    this.areaOpacity,
    this.pointBorderColor,
    this.pointBorderWidth,
    this.barBorderRadius,
    this.axisStyle,
    this.emptyColor,
  });

  @override
  RefractionChartsStyle merge(RefractionChartsStyle? other) {
    if (other == null) return this;
    return RefractionChartsStyle(
      gridColor: gridColor ?? other.gridColor,
      baselineColor: baselineColor ?? other.baselineColor,
      borderWidth: borderWidth ?? other.borderWidth,
      lineWidth: lineWidth ?? other.lineWidth,
      areaOpacity: areaOpacity ?? other.areaOpacity,
      pointBorderColor: pointBorderColor ?? other.pointBorderColor,
      pointBorderWidth: pointBorderWidth ?? other.pointBorderWidth,
      barBorderRadius: barBorderRadius ?? other.barBorderRadius,
      axisStyle: other.axisStyle?.merge(axisStyle) ?? axisStyle,
      emptyColor: emptyColor ?? other.emptyColor,
    );
  }
}

/// What a chart is drawn with, once style, theme style and tokens are joined.
typedef _Look = ({
  Color series,
  Color grid,
  Color baseline,
  double borderWidth,
  double lineWidth,
  double areaOpacity,
  Color pointBorder,
  double pointBorderWidth,
  BorderRadius barRadius,
  TextStyle axis,
  double labelGap,
  Color empty,
});

_Look _lookOf(BuildContext context, RefractionChartsStyle? own) {
  final theme = context.refractionTheme;
  final colors = theme.colors;
  final style = RefractionComponentStyle.resolve(context, own);
  return (
    series: colors.chart1,
    grid: style?.gridColor ?? colors.borderSubtle,
    baseline: style?.baselineColor ?? chartBaselineColor(theme),
    borderWidth: style?.borderWidth ?? chartRuleWidth(theme),
    lineWidth: style?.lineWidth ?? chartLineWidth,
    areaOpacity: style?.areaOpacity ?? chartAreaOpacity,
    pointBorder: style?.pointBorderColor ?? colors.card,
    pointBorderWidth: style?.pointBorderWidth ?? chartPointBorderWidth,
    barRadius:
        style?.barBorderRadius ??
        BorderRadius.vertical(
          top: Radius.circular(math.min(4, theme.radiusSm)),
        ),
    // A painter does not take the font around it over by itself.
    axis: DefaultTextStyle.of(context).style
        .merge(
          theme.resolvedTypography.caption.copyWith(
            color: colors.mutedForeground,
          ),
        )
        .merge(style?.axisStyle),
    labelGap: theme.spacingSm,
    empty: style?.emptyColor ?? colors.muted,
  );
}

/// The drawing itself, with a name for a screen reader where it has one.
Widget _drawing(
  EdgeInsetsGeometry padding,
  String? semanticLabel,
  CustomPainter painter, {
  String? semanticValue,
}) {
  final drawing = Padding(
    padding: padding,
    child: CustomPaint(size: Size.infinite, painter: painter),
  );
  return semanticLabel == null && semanticValue == null
      ? drawing
      : Semantics(
          container: true,
          image: true,
          label: semanticLabel,
          value: semanticValue,
          child: drawing,
        );
}

/// The values that have a gridline: a fifth of the range apart, or round
/// numbers on both sides of zero where that lies within.
List<double> _gridValues(double min, double max) {
  if (min < 0 && max > 0) {
    return [
      for (final tick in niceScale(min, max).ticks)
        if (tick >= min && tick <= max) tick,
    ];
  }
  return [for (var i = 0; i <= 5; i++) min + (max - min) * i / 5];
}

void _paintGrid(Canvas canvas, Size size, _Look look, double min, double max) {
  for (final value in _gridValues(min, max)) {
    final y = size.height * (max - value) / (max - min);
    canvas.drawLine(
      Offset(0, y),
      Offset(size.width, y),
      chartRule(value == 0 ? look.baseline : look.grid, look.borderWidth),
    );
  }
}

/// A single data point for Refraction charts.
class RefractionChartDataPoint {
  /// Where the point is from left to right. A bar chart keeps the order given.
  final double x;

  /// The value.
  final double y;

  /// The colour of the bar. That of the chart by default.
  final Color? color;

  /// The name under the bar. A [RefractionLineChart] draws no text.
  final String? label;

  /// Creates a point.
  const RefractionChartDataPoint({
    required this.x,
    required this.y,
    this.color,
    this.label,
  });
}

/// A line over numbers on both axes.
///
/// It takes all the room it is given, so give it a height. It draws no text:
/// see [RefractionSeriesLineChart] for lines with axes, a legend and a tooltip.
class RefractionLineChart extends StatelessWidget {
  /// The points, in the order the line runs through them.
  final List<RefractionChartDataPoint> data;

  /// The left end. The smallest [RefractionChartDataPoint.x] by default.
  final double? minX;

  /// The right end. The largest [RefractionChartDataPoint.x] by default.
  final double? maxX;

  /// The bottom. The smallest [RefractionChartDataPoint.y] by default.
  final double? minY;

  /// The top. The largest [RefractionChartDataPoint.y] by default.
  final double? maxY;

  /// The line. Defaults to [RefractionColors.chart1].
  final Color? lineColor;

  /// The thickness of the line. Defaults to that of [style], and then to 2.
  final double? lineWidth;

  /// Whether there are lines across the values.
  final bool showGrid;

  /// Whether every point has a dot. A single one always has.
  final bool showDots;

  /// Whether the area between the line and zero is filled.
  final bool fillArea;

  /// The room around the chart.
  final EdgeInsetsGeometry padding;

  /// What the chart shows, for a screen reader.
  final String? semanticLabel;

  /// The look of this chart. What it leaves out comes from the
  /// [RefractionChartsStyle] of the theme, and then from its tokens.
  final RefractionChartsStyle? style;

  /// Creates a line chart.
  const RefractionLineChart({
    super.key,
    required this.data,
    this.minX,
    this.maxX,
    this.minY,
    this.maxY,
    this.lineColor,
    this.lineWidth,
    this.showGrid = true,
    this.showDots = false,
    this.fillArea = false,
    this.padding = const EdgeInsets.all(16.0),
    this.semanticLabel,
    this.style,
  });

  @override
  Widget build(BuildContext context) => _drawing(
    padding,
    semanticLabel,
    _LineChartPainter(this, _lookOf(context, style)),
  );
}

class _LineChartPainter extends CustomPainter {
  final RefractionLineChart chart;
  final _Look look;

  _LineChartPainter(this.chart, this.look);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final data = chart.data;
    if (data.isEmpty) {
      if (chart.showGrid) _paintGrid(canvas, size, look, 0, 1);
      return;
    }

    var minX = chart.minX ?? data.map((e) => e.x).reduce(math.min);
    var maxX = chart.maxX ?? data.map((e) => e.x).reduce(math.max);
    var minY = chart.minY ?? data.map((e) => e.y).reduce(math.min);
    var maxY = chart.maxY ?? data.map((e) => e.y).reduce(math.max);
    if (minX == maxX) {
      minX -= 1;
      maxX += 1;
    }
    if (minY == maxY) {
      minY -= 1;
      maxY += 1;
    }
    double up(double value) => size.height * (maxY - value) / (maxY - minY);
    if (chart.showGrid) _paintGrid(canvas, size, look, minY, maxY);

    final points = [
      for (final point in data)
        Offset(size.width * (point.x - minX) / (maxX - minX), up(point.y)),
    ];
    final color = chart.lineColor ?? look.series;
    final width = chart.lineWidth ?? look.lineWidth;
    final plot = Offset.zero & size;

    // What the given bounds leave out does not run over the chart's neighbours.
    canvas.save();
    canvas.clipRect(plot.inflate(width / 2));
    final line = Path()..addPolygon(points, false);
    if (chart.fillArea) {
      final base = up(0.0.clamp(math.min(minY, maxY), math.max(minY, maxY)));
      canvas.drawPath(
        Path.from(line)
          ..lineTo(points.last.dx, base)
          ..lineTo(points.first.dx, base)
          ..close(),
        chartArea(color, look.areaOpacity, plot, base),
      );
    }
    canvas.drawPath(line, chartStroke(color, width));
    canvas.restore();

    // A line through one point would not show.
    if (!chart.showDots && points.length > 1) return;
    for (final point in points) {
      if (!plot.inflate(0.5).contains(point)) continue;
      paintChartPoint(
        canvas,
        point,
        radius: math.max(chartPointRadius, width * 1.5),
        color: color,
        borderColor: look.pointBorder,
        borderWidth: look.pointBorderWidth,
      );
    }
  }

  @override
  bool shouldRepaint(_LineChartPainter oldDelegate) =>
      chart != oldDelegate.chart || look != oldDelegate.look;
}

/// Bars side by side, all standing on zero. A value below zero hangs from it.
///
/// It takes all the room it is given, so give it a height. The bars have their
/// [RefractionChartDataPoint.label] under them, as many as fit: every second
/// or third one where there are many.
class RefractionBarChart extends StatelessWidget {
  /// One point for each bar, from left to right.
  final List<RefractionChartDataPoint> data;

  /// The top. The largest [RefractionChartDataPoint.y] by default.
  final double? maxY;

  /// The bars without a colour of their own. Defaults to
  /// [RefractionColors.chart1].
  final Color? barColor;

  /// The least room between two bars. Many bars in little room have less, so
  /// that a bar is never narrower than the gap beside it.
  final double barSpacing;

  /// Whether there are lines across the values.
  final bool showGrid;

  /// The corners of a bar. By default those of [style], and then the upper two
  /// are round.
  final BorderRadius? borderRadius;

  /// The room around the chart.
  final EdgeInsetsGeometry padding;

  /// What the chart shows, for a screen reader.
  final String? semanticLabel;

  /// The look of this chart. What it leaves out comes from the
  /// [RefractionChartsStyle] of the theme, and then from its tokens.
  final RefractionChartsStyle? style;

  /// Creates a bar chart.
  const RefractionBarChart({
    super.key,
    required this.data,
    this.maxY,
    this.barColor,
    this.barSpacing = 8.0,
    this.showGrid = true,
    this.borderRadius,
    this.padding = const EdgeInsets.all(16.0),
    this.semanticLabel,
    this.style,
  });

  /// A screen reader reads all of it at once, so it has an end.
  static const int _mostRead = 50;

  /// The names with their values, as a screen reader cannot see the bars.
  String? get _semanticValue {
    final named = [
      for (final point in data)
        if (point.label case final label? when label.isNotEmpty)
          '$label: ${chartValueText(point.y)}',
    ];
    if (named.isEmpty) return null;
    return [
      ...named.take(_mostRead),
      if (named.length > _mostRead) '…',
    ].join('; ');
  }

  @override
  Widget build(BuildContext context) => _drawing(
    padding,
    semanticLabel,
    _BarChartPainter(
      this,
      _lookOf(context, style),
      MediaQuery.textScalerOf(context),
      Directionality.of(context),
    ),
    semanticValue: _semanticValue,
  );
}

class _BarChartPainter extends CustomPainter {
  /// A wider bar looks like a block, not like a value.
  static const double maxBarWidth = 40;

  /// The least room between two names.
  static const double nameGap = 8;

  final RefractionBarChart chart;
  final _Look look;
  final TextScaler textScaler;
  final TextDirection textDirection;

  _BarChartPainter(this.chart, this.look, this.textScaler, this.textDirection);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final names = [
      for (final (i, point) in chart.data.indexed)
        if (point.label case final label? when label.isNotEmpty)
          (
            bar: i,
            text: TextPainter(
              text: TextSpan(text: label, style: look.axis),
              textDirection: textDirection,
              textScaler: textScaler,
              maxLines: 1,
              ellipsis: '…',
            )..layout(maxWidth: size.width),
          ),
    ];
    final tallest = names.fold(0.0, (h, name) => math.max(h, name.text.height));
    final room = names.isEmpty ? 0.0 : tallest + look.labelGap;
    // In a very low chart the bars matter more than their names.
    final fits = room <= size.height / 2;
    final plot = Size(size.width, size.height - (fits ? room : 0));
    _paintBars(canvas, plot);
    if (fits) _paintNames(canvas, plot, names);
    for (final name in names) {
      name.text.dispose();
    }
  }

  ({double gap, double band}) _bands(double width) {
    final count = chart.data.length;
    final gap = math.min(chart.barSpacing, width / (2 * count - 1));
    return (gap: gap, band: (width - gap * (count - 1)) / count);
  }

  void _paintNames(
    Canvas canvas,
    Size plot,
    List<({int bar, TextPainter text})> names,
  ) {
    if (names.isEmpty) return;
    final (:gap, :band) = _bands(plot.width);
    // Under the middle of its bar, and never past the edge of the chart.
    final starts = [
      for (final name in names)
        (name.bar * (band + gap) + (band - name.text.width) / 2)
            .clamp(0.0, math.max(0.0, plot.width - name.text.width))
            .toDouble(),
    ];
    bool meet(List<int> drawn) {
      for (var i = 1; i < drawn.length; i++) {
        final before = drawn[i - 1];
        final end = starts[before] + names[before].text.width;
        if (starts[drawn[i]] < end + nameGap) return true;
      }
      return false;
    }

    var every = 1;
    var drawn = thinnedIndices(names.length, every);
    while (meet(drawn)) {
      drawn = thinnedIndices(names.length, ++every);
    }
    for (final i in drawn) {
      names[i].text.paint(
        canvas,
        Offset(starts[i], plot.height + look.labelGap),
      );
    }
  }

  void _paintBars(Canvas canvas, Size size) {
    final data = chart.data;
    var top =
        chart.maxY ??
        data.fold<double>(0, (highest, point) => math.max(highest, point.y));
    final bottom = data.fold<double>(
      0,
      (lowest, point) => math.min(lowest, point.y),
    );
    top = math.max(top, 0);
    if (top == bottom) top = 1;
    if (chart.showGrid) _paintGrid(canvas, size, look, bottom, top);
    if (data.isEmpty) return;

    final (:gap, :band) = _bands(size.width);
    final width = math.min(band, maxBarWidth);
    final radius = chart.borderRadius ?? look.barRadius;
    // A bar below zero hangs from the zero line, its rounded end down.
    final hanging = BorderRadius.only(
      topLeft: radius.bottomLeft,
      topRight: radius.bottomRight,
      bottomLeft: radius.topLeft,
      bottomRight: radius.topRight,
    );
    double up(double value) => size.height * (top - value) / (top - bottom);
    final zero = up(0);
    for (final (i, point) in data.indexed) {
      final end = up(math.min(point.y, top));
      if (end == zero) continue;
      final left = i * (band + gap) + (band - width) / 2;
      canvas.drawRRect(
        (end < zero ? radius : hanging).toRRect(
          Rect.fromLTRB(
            left,
            math.min(end, zero),
            left + width,
            math.max(end, zero),
          ),
        ),
        Paint()..color = point.color ?? chart.barColor ?? look.series,
      );
    }
  }

  @override
  bool shouldRepaint(_BarChartPainter oldDelegate) =>
      chart != oldDelegate.chart ||
      look != oldDelegate.look ||
      textScaler != oldDelegate.textScaler ||
      textDirection != oldDelegate.textDirection;
}

/// A single data point for pie charts.
class RefractionPieChartDataPoint {
  /// The size of the slice, next to that of the others.
  final double value;

  /// The colour of the slice.
  final Color color;

  /// The name of the slice.
  final String? label;

  /// Creates a slice.
  const RefractionPieChartDataPoint({
    required this.value,
    required this.color,
    this.label,
  });
}

/// A pie, or a ring with a [holeRadius].
///
/// It takes all the room it is given, so give it a height.
class RefractionPieChart extends StatelessWidget {
  /// The slices, clockwise from the top.
  final List<RefractionPieChartDataPoint> data;

  /// The size of the hole in the middle.
  final double holeRadius;

  /// The room around the chart.
  final EdgeInsetsGeometry padding;

  /// What the chart shows, for a screen reader.
  final String? semanticLabel;

  /// The look of this chart. What it leaves out comes from the
  /// [RefractionChartsStyle] of the theme, and then from its tokens.
  final RefractionChartsStyle? style;

  /// Creates a pie chart.
  const RefractionPieChart({
    super.key,
    required this.data,
    this.holeRadius = 0.0,
    this.padding = const EdgeInsets.all(16.0),
    this.semanticLabel,
    this.style,
  });

  @override
  Widget build(BuildContext context) => _drawing(
    padding,
    semanticLabel,
    _PieChartPainter(this, _lookOf(context, style)),
  );
}

class _PieChartPainter extends CustomPainter {
  /// What is between two slices.
  static const double sliceGap = 2;

  final RefractionPieChart chart;
  final _Look look;

  _PieChartPainter(this.chart, this.look);

  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.shortestSide / 2;
    final hole = math.max(0.0, chart.holeRadius);
    if (radius <= 0 || hole >= radius) return;

    final center = size.center(Offset.zero);
    final slices = [
      for (final slice in chart.data)
        if (slice.value > 0) slice,
    ];
    final paint = Paint();
    // A ring is a thick line through its middle.
    if (hole > 0) {
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = radius - hole;
    }
    final middle = hole > 0 ? (radius + hole) / 2 : radius;
    if (slices.length < 2) {
      paint.color = slices.isEmpty ? look.empty : slices.single.color;
      canvas.drawCircle(center, middle, paint);
      return;
    }

    final total = slices.fold(0.0, (sum, slice) => sum + slice.value);
    final sweeps = [
      for (final slice in slices) slice.value / total * 2 * math.pi,
    ];
    // The gaps are cut out of the slices, so that what is behind shows.
    canvas.saveLayer(Offset.zero & size, Paint());
    var angle = -math.pi / 2;
    for (final (i, slice) in slices.indexed) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: middle),
        angle,
        sweeps[i],
        hole == 0,
        paint..color = slice.color,
      );
      angle += sweeps[i];
    }
    for (final (i, sweep) in sweeps.indexed) {
      final before = sweeps[(i - 1) % sweeps.length];
      final direction = Offset.fromDirection(angle);
      canvas.drawLine(
        center + direction * math.max(0, hole - 1),
        center + direction * (radius + 1),
        Paint()
          ..blendMode = BlendMode.clear
          // A sliver keeps half its width.
          ..strokeWidth = math.min(
            sliceGap,
            radius * math.min(before, sweep) / 2,
          ),
      );
      angle += sweep;
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PieChartPainter oldDelegate) =>
      chart != oldDelegate.chart || look != oldDelegate.look;
}
