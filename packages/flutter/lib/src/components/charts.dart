import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../internal/chart_layout.dart';
import '../internal/chart_look.dart';
import '../internal/chart_tooltip.dart';
import '../internal/funnel_math.dart';
import '../internal/interactive_chart.dart';
import '../internal/series_line_chart_math.dart';
import '../theme/refraction_colors.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The look of [RefractionLineChart], [RefractionBarChart],
/// [RefractionHistogram], [RefractionScatterPlot] and [RefractionPieChart].
/// What a field leaves out comes from the theme's tokens; a text style is laid
/// over the one they give.
///
/// The colour of the data is [RefractionColors.chart1], or the one the chart
/// or its data give. A pie takes its slices from all five chart colours.
class RefractionChartsStyle
    extends RefractionComponentStyle<RefractionChartsStyle> {
  /// The gridlines. Defaults to [RefractionColors.borderSubtle].
  final Color? gridColor;

  /// The line at zero, and the marks along an axis.
  final Color? baselineColor;

  /// The thickness of gridlines, zero line and the outline of the tooltip.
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

  /// The names under the bars and the numbers along the axes. Defaults to
  /// `caption` in [RefractionColors.mutedForeground].
  final TextStyle? axisStyle;

  /// The disc of a pie with nothing to show. Defaults to
  /// [RefractionColors.muted].
  final Color? emptyColor;

  /// Behind the tooltip. Defaults to [RefractionColors.popover].
  final Color? tooltipColor;

  /// The outline of the tooltip. Defaults to [RefractionColors.border].
  final Color? tooltipBorderColor;

  /// The corners of the tooltip.
  final BorderRadius? tooltipBorderRadius;

  /// The shadow of the tooltip.
  final List<BoxShadow>? tooltipShadow;

  /// The room around the content of the tooltip.
  final EdgeInsetsGeometry? tooltipPadding;

  /// The label and the value in the tooltip.
  final TextStyle? tooltipStyle;

  /// The name of the series in the tooltip.
  final TextStyle? tooltipNameStyle;

  /// The ring while the chart has the keyboard. Defaults to
  /// [RefractionColors.ring].
  final Color? focusRingColor;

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
    this.tooltipColor,
    this.tooltipBorderColor,
    this.tooltipBorderRadius,
    this.tooltipShadow,
    this.tooltipPadding,
    this.tooltipStyle,
    this.tooltipNameStyle,
    this.focusRingColor,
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
      tooltipColor: tooltipColor ?? other.tooltipColor,
      tooltipBorderColor: tooltipBorderColor ?? other.tooltipBorderColor,
      tooltipBorderRadius: tooltipBorderRadius ?? other.tooltipBorderRadius,
      tooltipShadow: tooltipShadow ?? other.tooltipShadow,
      tooltipPadding: tooltipPadding ?? other.tooltipPadding,
      tooltipStyle: other.tooltipStyle?.merge(tooltipStyle) ?? tooltipStyle,
      tooltipNameStyle:
          other.tooltipNameStyle?.merge(tooltipNameStyle) ?? tooltipNameStyle,
      focusRingColor: focusRingColor ?? other.focusRingColor,
    );
  }
}

/// What a chart is drawn with, once style, theme style and tokens are joined.
typedef _Look = ({
  RefractionColors colors,
  Color grid,
  Color baseline,
  double borderWidth,
  double lineWidth,
  double areaOpacity,
  Color pointBorder,
  double pointBorderWidth,
  BorderRadius barRadius,
  ChartAxisText text,
  Color empty,
});

_Look _lookOf(BuildContext context, RefractionChartsStyle? own) {
  final theme = context.refractionTheme;
  final colors = theme.colors;
  final style = RefractionComponentStyle.resolve(context, own);
  return (
    colors: colors,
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
          top: Radius.circular(math.min(4, theme.radiusMd)),
        ),
    text: ChartAxisText(
      DefaultTextStyle.of(context).style
          .merge(
            theme.resolvedTypography.caption.copyWith(
              color: colors.mutedForeground,
              fontFeatures: chartFigures,
            ),
          )
          // The axes are written in the font around the chart.
          .copyWith(fontFamily: DefaultTextStyle.of(context).style.fontFamily)
          .merge(style?.axisStyle),
      MediaQuery.textScalerOf(context),
    ),
    empty: style?.emptyColor ?? colors.muted,
  );
}

/// The drawing itself, which shows a value under the pointer. A chart whose
/// data have names, [named], is described to a screen reader without a
/// [semanticLabel] too.
Widget _interactive(
  BuildContext context, {
  required ChartPainter painter,
  required EdgeInsetsGeometry padding,
  required String? semanticLabel,
  required RefractionChartsStyle? style,
  bool named = false,
}) {
  final theme = context.refractionTheme;
  final colors = theme.colors;
  final resolved = RefractionComponentStyle.resolve(context, style);
  return InteractiveChart(
    painter: painter,
    padding: padding,
    semanticLabel: semanticLabel,
    described: named || semanticLabel != null,
    look: (
      pointBorder: resolved?.pointBorderColor ?? colors.card,
      pointBorderWidth: resolved?.pointBorderWidth ?? chartPointBorderWidth,
      tooltip: ChartTooltipLook.of(
        theme,
        borderWidth: resolved?.borderWidth ?? chartRuleWidth(theme),
        color: resolved?.tooltipColor,
        borderColor: resolved?.tooltipBorderColor,
        borderRadius: resolved?.tooltipBorderRadius,
        shadow: resolved?.tooltipShadow,
        padding: resolved?.tooltipPadding,
        style: resolved?.tooltipStyle,
        nameStyle: resolved?.tooltipNameStyle,
      ),
      focusRing: resolved?.focusRingColor ?? colors.ring,
      focusRingWidth: theme.focusRingWidth,
      focusRingRadius: BorderRadius.circular(theme.radiusSm),
    ),
  );
}

/// The range of [values], unless its ends are given. One value alone sits in
/// the middle of it.
({double min, double max}) _rangeOf(
  Iterable<double> values, [
  double? from,
  double? to,
]) {
  final min = from ?? (values.isEmpty ? 0.0 : values.reduce(math.min));
  final max = to ?? (values.isEmpty ? 1.0 : values.reduce(math.max));
  return min == max ? (min: min - 1, max: max + 1) : (min: min, max: max);
}

/// A number or a name along an axis, at its value.
typedef _Tick = ({double value, String text});

/// The ends of an axis, and what stands along it.
typedef _Axis = ({double min, double max, List<_Tick> ticks});

/// An axis in round numbers. Without data there is nothing they could be of.
_Axis _roundAxis(ChartScale scale, {required bool empty}) => (
  min: scale.min,
  max: scale.max,
  ticks: [
    for (final tick in scale.ticks)
      (
        value: tick,
        text: empty ? '' : groupThousands(tick, decimals: scale.decimals),
      ),
  ],
);

/// The room around the plot of a chart with axes, where their text stands.
const _axisMargin = EdgeInsets.fromLTRB(75, 40, 30, 40);

/// Where the plot of a chart is in its drawing, with the numbers around it.
/// They stand in the [room] around the drawing, and the plot gives way only
/// where that is too small for them.
class _Frame {
  /// The room between the plot and the numbers on its left.
  static const double _besideGap = 8;

  /// The room between the plot, or the marks under it, and the text there.
  static const double _belowGap = 2;

  /// The least room between two texts under the plot.
  static const double _textGap = 12;

  /// How long the marks under the plot are.
  static const double _markLength = 4;

  final Size size;
  final Rect plot;
  final _Axis x;
  final _Axis y;

  /// The ticks of both axes that have room for their text.
  final List<_Tick> across;
  final List<_Tick> up;

  /// The padding around the drawing.
  final EdgeInsets room;

  const _Frame._(
    this.size,
    this.plot,
    this.x,
    this.y,
    this.across,
    this.up,
    this.room,
  );

  /// Lays out a drawing of [size], where the height of the plot decides on [y],
  /// and its width on [x]. The text under the plot has [marks] above it.
  factory _Frame(
    Size size,
    ChartAxisText text, {
    required _Axis Function(double height) y,
    required _Axis Function(double width) x,
    required bool hasTextBeside,
    required bool hasTextBelow,
    bool marks = true,
    EdgeInsets room = EdgeInsets.zero,
  }) {
    final line = text.measure('0').height;
    // Half a line of the number at an end of the axis beside the plot.
    final half = hasTextBeside ? line / 2 : 0.0;
    final above = math.max(0.0, half - room.top);
    final below = math.max(
      0.0,
      (hasTextBelow ? (marks ? _markLength : 0) + _belowGap + line : half) -
          room.bottom,
    );
    final extent = size.width + room.horizontal;
    // In a very low chart the data matter more than the text around them.
    if (above + below > size.height / 2) {
      return _Frame._(
        size,
        Offset.zero & size,
        x(size.width),
        y(size.height),
        const [],
        const [],
        room,
      );
    }
    final yAxis = y(size.height - above - below);
    final widest = yAxis.ticks.fold(
      0.0,
      (width, tick) => math.max(width, text.measure(tick.text).width),
    );
    final left = widest == 0
        ? 0.0
        : math.min(
            math.max(0.0, widest + _besideGap - room.left),
            size.width / 2,
          );
    final plot = Rect.fromLTRB(left, above, size.width, size.height - below);
    final xAxis = x(plot.width);
    List<_Tick> fitting(
      _Axis axis,
      LabelSpan Function(double at, String text) span,
      double gap,
    ) {
      // From the lower end of the axis, wherever the caller put a tick.
      double at(_Tick tick) => (tick.value - axis.min) / (axis.max - axis.min);
      final inside = [
        for (final tick in axis.ticks)
          if (at(tick) >= -1e-9 && at(tick) <= 1 + 1e-9) tick,
      ]..sort((a, b) => at(a).compareTo(at(b)));
      final shown = fittingLabels([
        for (final tick in inside) span(at(tick), tick.text),
      ], gap: gap);
      return [for (final i in shown) inside[i]];
    }

    return _Frame._(
      size,
      plot,
      xAxis,
      yAxis,
      fitting(xAxis, (at, name) {
        final width = text.measure(name, maxWidth: extent).width;
        return labelSpan(
          room.left + plot.left + at * plot.width,
          width,
          extent,
        );
      }, _textGap),
      fitting(yAxis, (at, _) {
        final middle = at * plot.height;
        return (start: middle - line / 2, end: middle + line / 2);
      }, 0),
      room,
    );
  }

  double xOf(double value) =>
      plot.left + plot.width * (value - x.min) / (x.max - x.min);

  double yOf(double value) =>
      plot.top + plot.height * (y.max - value) / (y.max - y.min);

  /// A line across the plot at each of [values], a stronger one at [baseline].
  void paintGrid(
    Canvas canvas,
    _Look look,
    Iterable<double> values, {
    double baseline = 0,
  }) {
    for (final value in values) {
      paintChartRule(
        canvas,
        Offset(plot.left, yOf(value)),
        Offset(plot.right, yOf(value)),
        color: value == baseline ? look.baseline : look.grid,
        width: look.borderWidth,
      );
    }
  }

  /// The text beside and under the plot, with [marks] at the latter.
  void paintText(Canvas canvas, _Look look, {bool marks = true}) {
    for (final tick in up) {
      look.text.paint(
        canvas,
        tick.text,
        (text) => Offset(
          plot.left - _besideGap - text.width,
          yOf(tick.value) - text.height / 2,
        ),
      );
    }
    for (final tick in across) {
      final x = xOf(tick.value);
      if (marks) {
        paintChartRule(
          canvas,
          Offset(x, plot.bottom),
          Offset(x, plot.bottom + _markLength),
          color: look.baseline,
          width: look.borderWidth,
        );
      }
      look.text.paint(
        canvas,
        tick.text,
        (text) => Offset(
          labelSpan(
                room.left + x,
                text.width,
                size.width + room.horizontal,
              ).start -
              room.left,
          plot.bottom + (marks ? _markLength : 0) + _belowGap,
        ),
        maxWidth: size.width + room.horizontal,
      );
    }
  }
}

/// Draws a chart whose values stand in a [_Frame].
abstract class _FramePainter extends ChartPainter {
  final _Look look;

  _FramePainter(this.look);

  Size? _framed;
  late _Frame _frame;

  /// The frame for [size], worked out once for each.
  _Frame frame(Size size) {
    if (size != _framed) {
      _frame = layout(size);
      _framed = size;
    }
    return _frame;
  }

  _Frame layout(Size size);
}

/// A bar between zero and the value of its free end.
typedef _Bar = ({double middle, double end});

/// Bars that stand on the zero line of [frame], or hang from it with their
/// rounded end down.
void _paintBars(
  Canvas canvas,
  _Frame frame,
  List<_Bar> bars, {
  required double width,
  required BorderRadius radius,
  required Color Function(int index) color,
}) {
  final hanging = BorderRadius.only(
    topLeft: radius.bottomLeft,
    topRight: radius.bottomRight,
    bottomLeft: radius.topLeft,
    bottomRight: radius.topRight,
  );
  final zero = frame.yOf(0);
  for (final (i, bar) in bars.indexed) {
    final end = frame.yOf(bar.end);
    if (end == zero) continue;
    canvas.drawRRect(
      (end < zero ? radius : hanging).toRRect(
        Rect.fromLTRB(
          frame.xOf(bar.middle) - width / 2,
          math.min(end, zero),
          frame.xOf(bar.middle) + width / 2,
          math.max(end, zero),
        ),
      ),
      Paint()..color = color(i),
    );
  }
}

/// The free ends of [bars]. Anywhere over or under a bar finds it, however low
/// it is.
List<ChartPlace> _barPlaces(_Frame frame, List<_Bar> bars, double width) => [
  for (final bar in bars)
    (
      at: Offset(frame.xOf(bar.middle), frame.yOf(bar.end)),
      reach: Size(width / 2, frame.plot.height),
    ),
];

/// A number along an axis of a chart.
@immutable
class RefractionChartTick {
  /// Where it stands.
  final double value;

  /// What it says. The [value], with commas between the thousands, by default.
  final String? label;

  /// Creates a tick.
  const RefractionChartTick(this.value, [this.label]);

  _Tick get _tick => (value: value, text: label ?? groupedValueText(value));
}

/// A single data point for Refraction charts.
class RefractionChartDataPoint {
  /// Where the point is from left to right. A bar chart keeps the order given.
  final double x;

  /// The value.
  final double y;

  /// The colour of the bar or the point. That of the chart by default. A
  /// [RefractionLineChart] has one colour.
  final Color? color;

  /// What this is the value of: the name under a bar, and what the tooltip and
  /// a screen reader say before the value. A [RefractionLineChart] says [x]
  /// without it.
  final String? label;

  /// Creates a point.
  const RefractionChartDataPoint({
    required this.x,
    required this.y,
    this.color,
    this.label,
  });
}

bool _anyNamed(Iterable<String?> labels) =>
    labels.any((label) => label != null && label.isNotEmpty);

/// A line over numbers on both axes.
///
/// It takes all the room it is given, so give it a height. It has no text of
/// its own: [xTicks] and [yTicks] put numbers along the axes, and a pointer, a
/// tap or the arrow keys show the value of a point. For several lines on one
/// scale with a legend, see [RefractionSeriesLineChart].
///
/// Like every chart it runs from left to right, in a right-to-left page too.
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

  /// The numbers under the plot, as many as fit. None by default.
  final List<RefractionChartTick>? xTicks;

  /// The numbers beside the plot, each with a gridline. None by default.
  final List<RefractionChartTick>? yTicks;

  /// The line. Defaults to [RefractionColors.chart1].
  final Color? lineColor;

  /// The thickness of the line. Defaults to that of [style], and then to 2.
  final double? lineWidth;

  /// Whether there are lines across at the numbers of [yTicks].
  final bool showGrid;

  /// Whether every point has a dot. A single one always has.
  final bool showDots;

  /// Whether the area between the line and zero is filled.
  final bool area;

  /// Whether the area between the line and zero is filled.
  @Deprecated('Use area')
  final bool fillArea;

  /// What the line is of. It is said with its values.
  final String? name;

  /// Writes a value in the tooltip and for a screen reader. At most two
  /// decimals by default, and more for a number below one.
  final String Function(double value)? formatValue;

  /// The room around the plot. The text along the axes stands in it; where it
  /// is too small for that text, the plot gives way. Give a small chart less.
  final EdgeInsetsGeometry padding;

  /// What the chart shows, for a screen reader. With it, or with labels in
  /// [data], the values are read too, and the keyboard gets to them.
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
    this.xTicks,
    this.yTicks,
    this.lineColor,
    this.lineWidth,
    this.showGrid = true,
    this.showDots = false,
    this.area = false,
    @Deprecated('Use area') this.fillArea = false,
    this.name,
    this.formatValue,
    this.padding = _axisMargin,
    this.semanticLabel,
    this.style,
  });

  @override
  Widget build(BuildContext context) => _interactive(
    context,
    painter: _LineChartPainter(this, _lookOf(context, style)),
    padding: padding,
    semanticLabel: semanticLabel,
    style: style,
    named: _anyNamed(data.map((point) => point.label)),
  );
}

class _LineChartPainter extends _FramePainter {
  final RefractionLineChart chart;

  _LineChartPainter(this.chart, super.look);

  late final _x = _rangeOf(chart.data.map((e) => e.x), chart.minX, chart.maxX);
  late final _y = _rangeOf(chart.data.map((e) => e.y), chart.minY, chart.maxY);
  late final _color = chart.lineColor ?? look.colors.chart1;

  /// The points that the bounds do not leave out.
  late final _shown = [
    for (final point in chart.data)
      if (_holds(_x, point.x) && _holds(_y, point.y)) point,
  ];

  static bool _holds(({double min, double max}) range, double value) {
    final at = (value - range.min) / (range.max - range.min);
    return at >= -1e-9 && at <= 1 + 1e-9;
  }

  @override
  late final List<ChartMark> marks = [
    for (final point in _shown)
      (
        color: _color,
        name: chart.name,
        label: point.label ?? groupedValueText(point.x),
        value: (chart.formatValue ?? groupedValueText)(point.y),
      ),
  ];

  @override
  List<ChartPlace> places(Size size) {
    final frame = this.frame(size);
    return [
      for (final point in _shown)
        (
          at: Offset(frame.xOf(point.x), frame.yOf(point.y)),
          reach: const Size.square(chartPointRadius),
        ),
    ];
  }

  static List<_Tick> _ticks(List<RefractionChartTick>? ticks) => [
    for (final tick in ticks ?? const <RefractionChartTick>[]) tick._tick,
  ];

  @override
  _Frame layout(Size size) => _Frame(
    size,
    look.text,
    room: room,
    x: (_) => (min: _x.min, max: _x.max, ticks: _ticks(chart.xTicks)),
    y: (_) => (min: _y.min, max: _y.max, ticks: _ticks(chart.yTicks)),
    hasTextBelow: chart.xTicks?.isNotEmpty ?? false,
    hasTextBeside: chart.yTicks?.isNotEmpty ?? false,
  );

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final frame = this.frame(size);
    // Gridlines are those of the numbers beside them.
    if (chart.showGrid && chart.yTicks != null) {
      frame.paintGrid(canvas, look, frame.up.map((tick) => tick.value));
    }
    frame.paintText(canvas, look);
    if (chart.data.isEmpty) return;

    final width = chart.lineWidth ?? look.lineWidth;
    final run = [
      for (final point in chart.data)
        Offset(frame.xOf(point.x), frame.yOf(point.y)),
    ];
    // What the given bounds leave out does not run over the chart's neighbours.
    canvas.save();
    canvas.clipRect(frame.plot.inflate(width / 2));
    // ignore: deprecated_member_use_from_same_package
    if (chart.area || chart.fillArea) {
      final zero = 0.0
          .clamp(math.min(_y.min, _y.max), math.max(_y.min, _y.max))
          .toDouble();
      paintChartArea(
        canvas,
        [run],
        color: _color,
        opacity: look.areaOpacity,
        base: frame.yOf(zero),
      );
    }
    paintChartLine(canvas, [run], color: _color, width: width);
    canvas.restore();

    // A line through one point would not show.
    if (!chart.showDots && run.length > 1) return;
    for (final place in places(size)) {
      paintChartPoint(
        canvas,
        place.at,
        radius: math.max(chartPointRadius, width * 1.5),
        color: _color,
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
/// or third one where there are many. A pointer, a tap or the arrow keys show
/// the value of a bar.
///
/// Like every chart it runs from left to right, in a right-to-left page too.
class RefractionBarChart extends StatelessWidget {
  /// One point for each bar, from left to right.
  final List<RefractionChartDataPoint> data;

  /// The bottom, which is never above zero. The smallest
  /// [RefractionChartDataPoint.y] by default.
  final double? minY;

  /// The top, which is never below zero. The largest
  /// [RefractionChartDataPoint.y] by default.
  final double? maxY;

  /// The numbers beside the plot, each with a gridline. None by default.
  final List<RefractionChartTick>? yTicks;

  /// The bars without a colour of their own. Defaults to
  /// [RefractionColors.chart1].
  final Color? barColor;

  /// The least room between two bars. Many bars in little room have less, so
  /// that a bar is never narrower than the gap beside it. By default the bars
  /// take a little less than two thirds of the room, at most 40 each.
  final double? barSpacing;

  /// Whether there are lines across at the numbers of [yTicks].
  final bool showGrid;

  /// Whether the names of the bars show under them.
  final bool showLabels;

  /// What the bars are of. It is said with their values.
  final String? name;

  /// Writes a value in the tooltip and for a screen reader. At most two
  /// decimals by default, and more for a number below one.
  final String Function(double value)? formatValue;

  /// The corners of a bar. By default those of [style], and then the upper two
  /// are round.
  final BorderRadius? borderRadius;

  /// The room around the plot. The text along the axes stands in it; where it
  /// is too small for that text, the plot gives way. Give a small chart less.
  final EdgeInsetsGeometry padding;

  /// What the chart shows, for a screen reader. With it, or with labels in
  /// [data], the values are read too, and the keyboard gets to them.
  final String? semanticLabel;

  /// The look of this chart. What it leaves out comes from the
  /// [RefractionChartsStyle] of the theme, and then from its tokens.
  final RefractionChartsStyle? style;

  /// Creates a bar chart.
  const RefractionBarChart({
    super.key,
    required this.data,
    this.minY,
    this.maxY,
    this.yTicks,
    this.barColor,
    this.barSpacing,
    this.showGrid = true,
    this.showLabels = true,
    this.name,
    this.formatValue,
    this.borderRadius,
    this.padding = _axisMargin,
    this.semanticLabel,
    this.style,
  });

  @override
  Widget build(BuildContext context) => _interactive(
    context,
    painter: _BarChartPainter(this, _lookOf(context, style)),
    padding: padding,
    semanticLabel: semanticLabel,
    style: style,
    named: _anyNamed(data.map((point) => point.label)),
  );
}

class _BarChartPainter extends _FramePainter {
  final RefractionBarChart chart;

  _BarChartPainter(this.chart, super.look);

  /// Bars stand on zero, so the plot always holds it.
  late final ({double min, double max}) _y = () {
    final values = chart.data.map((point) => point.y);
    final min = math.min(0.0, chart.minY ?? values.fold<double>(0, math.min));
    final max = math.max(0.0, chart.maxY ?? values.fold<double>(0, math.max));
    return (min: min, max: min == max ? 1.0 : max);
  }();

  /// The middle of each bar and how wide they are, once the frame is laid out.
  late List<double> _centers;
  late double _barWidth;

  Color _color(int index) =>
      chart.data[index].color ?? chart.barColor ?? look.colors.chart1;

  @override
  late final List<ChartMark> marks = [
    for (final (i, point) in chart.data.indexed)
      (
        color: _color(i),
        name: chart.name,
        label: point.label,
        value: (chart.formatValue ?? groupedValueText)(point.y),
      ),
  ];

  @override
  _Frame layout(Size size) {
    final names = [
      if (chart.showLabels)
        for (final (i, point) in chart.data.indexed)
          if (point.label case final label? when label.isNotEmpty) (i, label),
    ];
    return _Frame(
      size,
      look.text,
      room: room,
      y: (_) => (
        min: _y.min,
        max: _y.max,
        ticks: [
          for (final tick in chart.yTicks ?? const <RefractionChartTick>[])
            tick._tick,
        ],
      ),
      x: (width) {
        final (:centers, :barWidth) = barBands(
          chart.data.length,
          width,
          chart.barSpacing,
        );
        _barWidth = barWidth;
        _centers = centers;
        return (
          min: 0,
          max: width,
          ticks: [
            for (final (i, name) in names) (value: centers[i], text: name),
          ],
        );
      },
      hasTextBelow: names.isNotEmpty,
      hasTextBeside: chart.yTicks?.isNotEmpty ?? false,
      marks: false,
    );
  }

  List<_Bar> get _bars => [
    for (final (i, point) in chart.data.indexed)
      (middle: _centers[i], end: point.y.clamp(_y.min, _y.max)),
  ];

  @override
  List<ChartPlace> places(Size size) {
    final frame = this.frame(size);
    return _barPlaces(frame, _bars, _barWidth);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final frame = this.frame(size);
    // Gridlines are those of the numbers beside them.
    final lines = chart.showGrid && chart.yTicks != null;
    if (lines) {
      frame.paintGrid(canvas, look, frame.up.map((tick) => tick.value));
    }
    _paintBars(
      canvas,
      frame,
      _bars,
      width: _barWidth,
      radius: chart.borderRadius ?? look.barRadius,
      color: _color,
    );
    // The line the bars stand on, where no gridline is there already.
    if (!lines || !frame.up.any((tick) => tick.value == 0)) {
      paintChartRule(
        canvas,
        Offset(frame.plot.left, frame.yOf(0)),
        Offset(frame.plot.right, frame.yOf(0)),
        color: look.baseline,
        width: look.borderWidth,
      );
    }
    frame.paintText(canvas, look, marks: false);
  }

  @override
  bool shouldRepaint(_BarChartPainter oldDelegate) =>
      chart != oldDelegate.chart || look != oldDelegate.look;
}

/// How often the values of [data] lie between one number and the next, in bars
/// with the numbers along both axes.
///
/// It takes all the room it is given, so give it a height. A pointer, a tap or
/// the arrow keys show what a bar counts.
///
/// ```dart
/// SizedBox(
///   height: 240,
///   child: RefractionHistogram(
///     semanticLabel: 'Response times in milliseconds',
///     data: durations,
///     bins: 12,
///   ),
/// )
/// ```
class RefractionHistogram extends StatelessWidget {
  /// The values, in any order.
  final List<double> data;

  /// Into how many bars the range of the values is cut. Values that are all the
  /// same are one bar.
  final int bins;

  /// The bars. Defaults to [RefractionColors.chart1].
  final Color? barColor;

  /// The room around the plot. The text along the axes stands in it; where it
  /// is too small for that text, the plot gives way. Give a small chart less.
  final EdgeInsetsGeometry padding;

  /// What the chart shows, for a screen reader. With it the counts are read
  /// too, and the keyboard gets to them.
  final String? semanticLabel;

  /// The look of this chart. What it leaves out comes from the
  /// [RefractionChartsStyle] of the theme, and then from its tokens.
  final RefractionChartsStyle? style;

  /// Creates a histogram.
  const RefractionHistogram({
    super.key,
    required this.data,
    this.bins = 10,
    this.barColor,
    this.padding = _axisMargin,
    this.semanticLabel,
    this.style,
  }) : assert(bins > 0, 'bins must be more than 0');

  @override
  Widget build(BuildContext context) => _interactive(
    context,
    painter: _HistogramPainter(this, _lookOf(context, style)),
    padding: padding,
    semanticLabel: semanticLabel,
    style: style,
  );
}

class _HistogramPainter extends _FramePainter {
  final RefractionHistogram chart;

  _HistogramPainter(this.chart, super.look);

  late final _bins = histogramBins(chart.data, chart.bins);
  late final _empty = chart.data.isEmpty;

  /// Whether all values are the same: one bar in the middle.
  late final _single = _bins.first.start == _bins.last.end;

  late final Color _color = chart.barColor ?? look.colors.chart1;

  /// The numbers between the bars.
  late final List<String> _edges = () {
    final decimals = edgeDecimals(_bins.first.end - _bins.first.start);
    return [
      for (final edge in [
        for (final bin in _bins) bin.start,
        if (!_single) _bins.last.end,
      ])
        groupThousands(edge, decimals: decimals),
    ];
  }();

  @override
  late final List<ChartMark> marks = [
    if (!_empty)
      for (final (i, bin) in _bins.indexed)
        (
          color: _color,
          name: null,
          label: _single ? _edges.single : '${_edges[i]} – ${_edges[i + 1]}',
          value: groupThousands(bin.count),
        ),
  ];

  late final List<_Bar> _bars = [
    if (!_empty)
      for (final (i, bin) in _bins.indexed)
        (middle: i + 0.5, end: bin.count.toDouble()),
  ];

  /// Next to each other, with a little room between them.
  double _barWidth(_Frame frame) {
    final band = frame.plot.width / _bins.length;
    return _single
        ? math.min(maxBarWidth, band)
        : math.max(band / 2, band - markGap);
  }

  @override
  _Frame layout(Size size) => _Frame(
    size,
    look.text,
    room: room,
    y: (height) => _roundAxis(
      fittingScale(
        0,
        _bins.map((bin) => bin.count).reduce(math.max).toDouble(),
        length: height,
        room: (_) => look.text.measure('0').height,
        integers: true,
      ),
      empty: _empty,
    ),
    x: (_) => (
      min: 0,
      max: _bins.length.toDouble(),
      ticks: [
        if (!_empty)
          for (final (i, edge) in _edges.indexed)
            (value: _single ? 0.5 : i.toDouble(), text: edge),
      ],
    ),
    hasTextBelow: true,
    hasTextBeside: true,
  );

  @override
  List<ChartPlace> places(Size size) {
    final frame = this.frame(size);
    return _barPlaces(frame, _bars, _barWidth(frame));
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final frame = this.frame(size);
    frame.paintGrid(canvas, look, frame.y.ticks.map((tick) => tick.value));
    frame.paintText(canvas, look);
    _paintBars(
      canvas,
      frame,
      _bars,
      width: _barWidth(frame),
      radius: look.barRadius,
      color: (_) => _color,
    );
  }

  @override
  bool shouldRepaint(_HistogramPainter oldDelegate) =>
      chart != oldDelegate.chart || look != oldDelegate.look;
}

/// Points over two numbers each, with round numbers along both axes.
///
/// It takes all the room it is given, so give it a height. A pointer, a tap or
/// the arrow keys show the two numbers of a point.
///
/// ```dart
/// SizedBox(
///   height: 240,
///   child: RefractionScatterPlot(
///     semanticLabel: 'Price by floor area',
///     data: const [
///       RefractionChartDataPoint(x: 42, y: 310, label: 'Mill Lane 3'),
///       RefractionChartDataPoint(x: 65, y: 450, label: 'High Street 12'),
///     ],
///   ),
/// )
/// ```
class RefractionScatterPlot extends StatelessWidget {
  /// The points. The arrow keys go through them in this order.
  final List<RefractionChartDataPoint> data;

  /// Half the width of a point.
  final double pointRadius;

  /// The points without a colour of their own. Defaults to
  /// [RefractionColors.chart1].
  final Color? pointColor;

  /// The room around the plot. The text along the axes stands in it; where it
  /// is too small for that text, the plot gives way. Give a small chart less.
  final EdgeInsetsGeometry padding;

  /// What the chart shows, for a screen reader. With it, or with labels in
  /// [data], the values are read too, and the keyboard gets to them.
  final String? semanticLabel;

  /// The look of this chart. What it leaves out comes from the
  /// [RefractionChartsStyle] of the theme, and then from its tokens.
  final RefractionChartsStyle? style;

  /// Creates a scatter plot.
  const RefractionScatterPlot({
    super.key,
    required this.data,
    this.pointRadius = chartPointRadius,
    this.pointColor,
    this.padding = _axisMargin,
    this.semanticLabel,
    this.style,
  }) : assert(pointRadius > 0, 'pointRadius must be more than 0');

  @override
  Widget build(BuildContext context) => _interactive(
    context,
    painter: _ScatterPlotPainter(this, _lookOf(context, style)),
    padding: padding,
    semanticLabel: semanticLabel,
    style: style,
    named: _anyNamed(data.map((point) => point.label)),
  );
}

class _ScatterPlotPainter extends _FramePainter {
  /// The least room between two numbers under the plot.
  static const double _numberGap = 12;

  final RefractionScatterPlot chart;

  _ScatterPlotPainter(this.chart, super.look);

  Color _color(int index) =>
      chart.data[index].color ?? chart.pointColor ?? look.colors.chart1;

  @override
  late final List<ChartMark> marks = [
    for (final (i, point) in chart.data.indexed)
      (
        color: _color(i),
        name: null,
        label: point.label,
        value: '${groupedValueText(point.x)}, ${groupedValueText(point.y)}',
      ),
  ];

  @override
  _Frame layout(Size size) {
    final empty = chart.data.isEmpty;
    final x = _rangeOf(chart.data.map((point) => point.x));
    final y = _rangeOf(chart.data.map((point) => point.y));
    double widest(ChartScale scale) =>
        _roundAxis(scale, empty: false).ticks
            .map((tick) => look.text.measure(tick.text).width)
            .reduce(math.max) +
        _numberGap;
    return _Frame(
      size,
      look.text,
      room: room,
      y: (height) => _roundAxis(
        fittingScale(
          y.min,
          y.max,
          length: height,
          room: (_) => look.text.measure('0').height,
        ),
        empty: empty,
      ),
      x: (width) => _roundAxis(
        fittingScale(x.min, x.max, length: width, room: widest),
        empty: empty,
      ),
      hasTextBelow: true,
      hasTextBeside: true,
    );
  }

  @override
  List<ChartPlace> places(Size size) {
    final frame = this.frame(size);
    return [
      for (final point in chart.data)
        (
          at: Offset(frame.xOf(point.x), frame.yOf(point.y)),
          reach: Size.square(chart.pointRadius),
        ),
    ];
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final frame = this.frame(size);
    frame.paintGrid(
      canvas,
      look,
      frame.y.ticks.map((tick) => tick.value),
      baseline: frame.y.min,
    );
    frame.paintText(canvas, look);
    for (final (i, place) in places(size).indexed) {
      paintChartPoint(
        canvas,
        place.at,
        radius: chart.pointRadius,
        color: _color(i),
        borderColor: look.pointBorder,
        borderWidth: look.pointBorderWidth,
      );
    }
  }

  @override
  bool shouldRepaint(_ScatterPlotPainter oldDelegate) =>
      chart != oldDelegate.chart || look != oldDelegate.look;
}

/// A single data point for pie charts.
class RefractionPieChartDataPoint {
  /// The size of the slice, next to that of the others.
  final double value;

  /// The colour of the slice. By default the theme's chart colours in order,
  /// and paler ones from the sixth slice on.
  final Color? color;

  /// The name of the slice, which is said with its value.
  final String? label;

  /// Creates a slice.
  const RefractionPieChartDataPoint({
    required this.value,
    this.color,
    this.label,
  });
}

/// A pie, or a ring with a [holeRadius].
///
/// It takes all the room it is given, so give it a height. A pointer, a tap or
/// the arrow keys show the value of a slice.
class RefractionPieChart extends StatelessWidget {
  /// The slices, clockwise from the top.
  final List<RefractionPieChartDataPoint> data;

  /// The radius of the hole in the middle of a pie [meantSize] across.
  final double holeRadius;

  /// The width and height that [holeRadius] is given for. In a smaller or a
  /// larger box the ring keeps its share of the pie.
  final double meantSize;

  /// Writes a value in the tooltip and for a screen reader. At most two
  /// decimals by default, and more for a number below one.
  final String Function(double value)? formatValue;

  /// The room around the chart.
  final EdgeInsetsGeometry padding;

  /// What the chart shows, for a screen reader. With it, or with labels in
  /// [data], the values are read too, and the keyboard gets to them.
  final String? semanticLabel;

  /// The look of this chart. What it leaves out comes from the
  /// [RefractionChartsStyle] of the theme, and then from its tokens.
  final RefractionChartsStyle? style;

  /// Creates a pie chart.
  const RefractionPieChart({
    super.key,
    required this.data,
    this.holeRadius = 0.0,
    this.meantSize = 300.0,
    this.formatValue,
    this.padding = const EdgeInsets.all(10.0),
    this.semanticLabel,
    this.style,
  });

  @override
  Widget build(BuildContext context) => _interactive(
    context,
    painter: _PieChartPainter(this, _lookOf(context, style)),
    padding: padding,
    semanticLabel: semanticLabel,
    style: style,
    named: _anyNamed(data.map((slice) => slice.label)),
  );
}

class _PieChartPainter extends ChartPainter {
  /// How far out the middle of a slice is, where there is no hole.
  static const double _sliceMiddle = 0.65;

  final RefractionPieChart chart;
  final _Look look;

  _PieChartPainter(this.chart, this.look);

  late final _slices = pieSlices([for (final slice in chart.data) slice.value]);

  Color _color(int index) =>
      chart.data[index].color ?? chartSliceColor(look.colors, index);

  /// The pie in a drawing of [size], and the hole in it.
  ({Offset center, double radius, double hole}) _pie(Size size) {
    final radius = size.shortestSide / 2;
    final meant = chart.meantSize / 2 - chart.padding.vertical / 2;
    return (
      center: size.center(Offset.zero),
      radius: radius,
      hole: meant > 0 ? math.max(0, chart.holeRadius) * radius / meant : 0,
    );
  }

  @override
  late final List<ChartMark> marks = [
    for (final (i, slice) in chart.data.indexed)
      (
        color: _color(i),
        name: null,
        label: slice.label,
        value: (chart.formatValue ?? groupedValueText)(slice.value),
      ),
  ];

  @override
  List<ChartPlace> places(Size size) {
    final (:center, :radius, :hole) = _pie(size);
    final middle = hole > 0 ? (radius + hole) / 2 : radius * _sliceMiddle;
    return [
      for (final (:start, :sweep) in _slices)
        (
          at: center + Offset.fromDirection(start + sweep / 2, middle),
          reach: Size.zero,
        ),
    ];
  }

  @override
  int? markAt(Size size, Offset at) {
    final (:center, :radius, :hole) = _pie(size);
    final from = at - center;
    // The middle belongs to no slice.
    if (from.distance == 0) return null;
    if (from.distance <= radius && from.distance >= hole) {
      // From the top, as the slices go.
      final angle =
          (from.direction + math.pi / 2) % (2 * math.pi) - math.pi / 2;
      for (final (i, (:start, :sweep)) in _slices.indexed) {
        if (angle >= start && angle < start + sweep) return i;
      }
    }
    return super.markAt(size, at);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final (:center, :radius, :hole) = _pie(size);
    if (radius <= 0 || hole >= radius) return;

    final slices = [
      for (final (i, slice) in _slices.indexed)
        if (slice.sweep > 0) (color: _color(i), slice: slice),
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

    // The gaps are cut out of the slices, so that what is behind shows.
    canvas.saveLayer(Offset.zero & size, Paint());
    for (final (:color, :slice) in slices) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: middle),
        slice.start,
        slice.sweep,
        hole == 0,
        paint..color = color,
      );
    }
    for (final (i, (color: _, :slice)) in slices.indexed) {
      final before = slices[(i - 1) % slices.length].slice.sweep;
      final direction = Offset.fromDirection(slice.start);
      canvas.drawLine(
        center + direction * math.max(0, hole - 1),
        center + direction * (radius + 1),
        Paint()
          ..blendMode = BlendMode.clear
          // A sliver keeps half its width.
          ..strokeWidth = math.min(
            markGap,
            radius * math.min(before, slice.sweep) / 2,
          ),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PieChartPainter oldDelegate) =>
      chart != oldDelegate.chart || look != oldDelegate.look;
}
