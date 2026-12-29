import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../internal/chart_look.dart';
import '../internal/chart_tooltip.dart';
import '../internal/focus_ring.dart';
import '../internal/interactive_chart.dart';
import '../internal/series_line_chart_math.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The look of a [RefractionSeriesLineChart]. What a field leaves out comes
/// from the theme's tokens; a text style is laid over the one they give.
///
/// The colours of the lines are the theme's chart colours, or those of the
/// series.
class RefractionSeriesLineChartStyle
    extends RefractionComponentStyle<RefractionSeriesLineChartStyle> {
  /// The gridlines. Defaults to [RefractionColors.borderSubtle].
  final Color? gridColor;

  /// The line at zero.
  final Color? baselineColor;

  /// The line through the values that are shown.
  final Color? crosshairColor;

  /// The thickness of gridlines, zero line, crosshair and the outline of the
  /// tooltip.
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

  /// The text along the axes.
  final TextStyle? axisStyle;

  /// The names of the lines under the chart.
  final TextStyle? legendStyle;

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

  /// The category and the values in the tooltip.
  final TextStyle? tooltipStyle;

  /// The names of the lines in the tooltip.
  final TextStyle? tooltipNameStyle;

  /// The ring while the chart has the keyboard. Defaults to
  /// [RefractionColors.ring].
  final Color? focusRingColor;

  /// Creates a style. Everything is optional.
  const RefractionSeriesLineChartStyle({
    this.gridColor,
    this.baselineColor,
    this.crosshairColor,
    this.borderWidth,
    this.lineWidth,
    this.areaOpacity,
    this.pointBorderColor,
    this.pointBorderWidth,
    this.axisStyle,
    this.legendStyle,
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
  RefractionSeriesLineChartStyle merge(RefractionSeriesLineChartStyle? other) {
    if (other == null) return this;
    return RefractionSeriesLineChartStyle(
      gridColor: gridColor ?? other.gridColor,
      baselineColor: baselineColor ?? other.baselineColor,
      crosshairColor: crosshairColor ?? other.crosshairColor,
      borderWidth: borderWidth ?? other.borderWidth,
      lineWidth: lineWidth ?? other.lineWidth,
      areaOpacity: areaOpacity ?? other.areaOpacity,
      pointBorderColor: pointBorderColor ?? other.pointBorderColor,
      pointBorderWidth: pointBorderWidth ?? other.pointBorderWidth,
      axisStyle: other.axisStyle?.merge(axisStyle) ?? axisStyle,
      legendStyle: other.legendStyle?.merge(legendStyle) ?? legendStyle,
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

/// One line of a [RefractionSeriesLineChart].
@immutable
class RefractionLineSeries {
  /// The name in the legend and the tooltip.
  final String name;

  /// One value per label, in the order of the labels. A null leaves a gap.
  final List<double?> data;

  /// The line's colour. The theme's chart colours, in order, by default.
  final Color? color;

  /// Creates a line.
  const RefractionLineSeries({
    required this.name,
    required this.data,
    this.color,
  });

  double? _at(int index) {
    final value = index < data.length ? data[index] : null;
    return value != null && value.isFinite ? value : null;
  }
}

/// Lines over named categories on one shared y axis, with gridlines, a legend
/// and the values of one category on demand.
///
/// A pointer over the chart, a tap, a sideways drag or the arrow keys, Home and
/// End choose the category, and Escape lets it go. A screen reader reads every
/// category with all its values.
///
/// Like every chart it runs from left to right, in a right-to-left page too.
///
/// ```dart
/// RefractionSeriesLineChart(
///   semanticLabel: 'Visitors and sign-ups by month',
///   labels: const ['Jan', 'Feb', 'Mar'],
///   series: const [
///     RefractionLineSeries(name: 'Visitors', data: [820, 932, 901]),
///     RefractionLineSeries(name: 'Sign-ups', data: [120, 132, 171]),
///   ],
/// )
/// ```
///
/// See also:
///
///  * [RefractionLineChart], one line over numbers on both axes.
class RefractionSeriesLineChart extends StatefulWidget {
  /// The lines.
  final List<RefractionLineSeries> series;

  /// One name per category along the x axis.
  final List<String> labels;

  /// What the chart shows, for a screen reader.
  final String semanticLabel;

  /// The height of the chart without its legend.
  final double height;

  /// Writes a value in the tooltip. At most two decimals by default, and more
  /// for a number below one.
  final String Function(double value)? formatValue;

  /// Writes a value on the y axis. [formatValue] by default; without either,
  /// the round numbers of the axis as they are.
  final String Function(double value)? formatTick;

  /// Whether the area under each line is filled. By default only for one line.
  final bool? area;

  /// Whether the names of the lines show under the chart.
  final bool showLegend;

  /// What stands for a category that a line has no value in.
  final String noValueLabel;

  /// The look of this chart. What it leaves out comes from the
  /// [RefractionSeriesLineChartStyle] of the theme, and then from its tokens.
  final RefractionSeriesLineChartStyle? style;

  /// Creates a chart.
  const RefractionSeriesLineChart({
    super.key,
    required this.series,
    required this.labels,
    required this.semanticLabel,
    this.height = 230,
    this.formatValue,
    this.formatTick,
    this.area,
    this.showLegend = true,
    this.noValueLabel = '—',
    this.style,
  }) : assert(height > 0, 'height must be more than 0');

  @override
  State<RefractionSeriesLineChart> createState() =>
      _RefractionSeriesLineChartState();
}

class _RefractionSeriesLineChartState extends State<RefractionSeriesLineChart> {
  late final _focusNode = FocusNode(debugLabel: 'RefractionSeriesLineChart')
    ..addListener(_onFocusChange);
  int? _active;

  /// Whether a press gave the focus: no ring shows then.
  bool _pressed = false;

  /// The room above the plot and on its right, for half a point or number.
  static const double _edge = 14;

  /// The least room for the numbers, so that the plots of charts under one
  /// another start at one line.
  static const double _leastGutter = 40;

  /// The room beside a text along an axis.
  static const double _textGap = 12;

  int get _count => widget.labels.length;

  /// A screen reader reads all of it at once, so it has an end.
  static const int _mostRead = 50;

  /// About how wide [text] is along an axis, the same wherever the chart is
  /// drawn, so that its plot starts at the same place.
  static double _estimate(String text) => text.runes.fold(
    0,
    // From the first of the scripts whose characters are square.
    (sum, rune) => sum + (rune > 0x2e7f ? 12 : 7),
  );

  void _onFocusChange() {
    setState(() {
      if (!_focusNode.hasFocus) {
        _active = null;
        _pressed = false;
      }
    });
  }

  void _show(int? index) {
    if (index != _active) setState(() => _active = index);
  }

  @override
  void didUpdateWidget(RefractionSeriesLineChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_active != null && _active! >= _count) _active = null;
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  String _value(RefractionLineSeries series, int index) {
    final value = series._at(index);
    if (value == null) return widget.noValueLabel;
    return (widget.formatValue ?? chartValueText)(value);
  }

  String _column(int index) =>
      '${widget.labels[index]}: ${[for (final s in widget.series) '${s.name} ${_value(s, index)}'].join(', ')}';

  String _tick(double value) {
    final format = widget.formatTick ?? widget.formatValue;
    if (format != null) return format(value);
    return value == value.roundToDouble() ? '${value.round()}' : '$value';
  }

  _Geometry _geometry(Size size, _Look look) {
    final values = [
      for (final series in widget.series)
        for (var i = 0; i < _count; i++) ?series._at(i),
    ];
    // Headroom, so that the highest point is not on the edge.
    final scale = niceScale(
      values.fold(0.0, math.min) * 1.08,
      values.fold(0.0, math.max) * 1.08,
    );
    // Without values there is nothing the numbers could be of.
    final tickLabels = [
      for (final tick in scale.ticks) values.isEmpty ? '' : _tick(tick),
    ];
    double widthOf(String text) => look.axis.scaler.scale(_estimate(text));
    final widestTick = tickLabels.fold(
      0.0,
      (width, label) => math.max(width, widthOf(label)),
    );
    final lineHeight = look.axis.measure('0').height;
    final plot = Rect.fromLTRB(
      math.min(math.max(_leastGutter, widestTick + _textGap), size.width / 2),
      math.max(_edge, lineHeight / 2),
      size.width - _edge,
      math.max(_edge, size.height - lineHeight - look.labelGap),
    );
    return _Geometry(
      plot: plot,
      scale: scale,
      tickLabels: tickLabels,
      labelSpans: [
        for (final (i, label) in widget.labels.indexed)
          labelSpan(
            _Geometry.along(plot, i, _count),
            widthOf(label),
            size.width,
          ),
      ],
      tickEvery: math.max(
        1,
        (lineHeight * (scale.ticks.length - 1) / math.max(1, plot.height))
            .ceil(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final look = _Look.of(context, widget.style, widget.series);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: widget.height,
          child: LayoutBuilder(
            builder: (context, constraints) =>
                _plot(context, _geometry(constraints.biggest, look), look),
          ),
        ),
        if (widget.showLegend) _legend(look),
      ],
    );
  }

  Widget _plot(BuildContext context, _Geometry geometry, _Look look) {
    final active = _active;

    return TapRegion(
      onTapOutside: (_) => _show(null),
      child: Focus(
        focusNode: _focusNode,
        onKeyEvent: (_, event) {
          if (_pressed) setState(() => _pressed = false);
          return onChartKey(event, count: _count, active: _active, show: _show);
        },
        includeSemantics: false,
        // The tooltip is beside the image, not in it: an image that holds
        // anything is read by its name twice on the web.
        child: Stack(
          fit: StackFit.expand,
          children: [
            Semantics(
              container: true,
              image: true,
              focusable: true,
              focused: _focusNode.hasFocus,
              label: widget.semanticLabel,
              value: [
                for (var i = 0; i < math.min(_count, _mostRead); i++)
                  _column(i),
                if (_count > _mostRead) '…',
              ].join('; '),
              child: MouseRegion(
                onHover: (event) =>
                    _show(geometry.indexAt(event.localPosition.dx)),
                onExit: (_) => _show(null),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  excludeFromSemantics: true,
                  onTapDown: (details) {
                    if (!_focusNode.hasFocus) setState(() => _pressed = true);
                    _focusNode.requestFocus();
                    _show(geometry.indexAt(details.localPosition.dx));
                  },
                  onHorizontalDragUpdate: (details) =>
                      _show(geometry.indexAt(details.localPosition.dx)),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _SeriesPainter(
                            geometry: geometry,
                            series: widget.series,
                            labels: widget.labels,
                            active: active,
                            area: widget.area ?? widget.series.length == 1,
                            look: look,
                          ),
                        ),
                      ),
                      // Outside, or it would run over the text along the axes.
                      if (focusRing(
                            // Only for focus that came from the keyboard.
                            shown:
                                _focusNode.hasFocus &&
                                !_pressed &&
                                FocusManager.instance.highlightMode ==
                                    FocusHighlightMode.traditional,
                            color: look.focusRing,
                            width: look.focusRingWidth,
                            borderRadius: look.focusRingRadius,
                          )
                          case final ring?)
                        Positioned.fill(
                          child: IgnorePointer(
                            child: DecoratedBox(decoration: ring),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            if (active != null)
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomSingleChildLayout(
                    delegate: ChartTooltipPlace(
                      (_) => (
                        x: geometry.x(active),
                        y: null,
                        gap: look.tooltipGap,
                      ),
                    ),
                    child: ChartTooltip(
                      look: look.tooltip,
                      semanticLabel: _column(active),
                      label: widget.labels[active],
                      rows: [
                        for (final (i, series) in widget.series.indexed)
                          (
                            color: look.series[i],
                            name: series.name,
                            value: _value(series, active),
                          ),
                      ],
                      lines: true,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// The name of a line, beside a piece of it.
  Widget _named(_Look look, int index) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: ChartSwatch.gap,
    children: [
      ChartSwatch(look.series[index], line: true),
      Flexible(child: Text(widget.series[index].name, style: look.legend)),
    ],
  );

  Widget _legend(_Look look) => Padding(
    padding: EdgeInsets.only(top: look.legendGap),
    child: Wrap(
      spacing: look.legendItemGap,
      runSpacing: 6,
      children: [
        for (var i = 0; i < widget.series.length; i++) _named(look, i),
      ],
    ),
  );
}

/// What a chart is drawn with, once style, theme style and tokens are joined.
class _Look {
  final List<Color> series;
  final Color grid;
  final Color baseline;
  final Color crosshair;
  final double borderWidth;
  final double lineWidth;
  final double areaOpacity;
  final Color pointBorder;
  final double pointBorderWidth;
  final ChartAxisText axis;
  final double labelGap;
  final TextStyle legend;
  final double legendGap;
  final double legendItemGap;
  final ChartTooltipLook tooltip;
  final double tooltipGap;
  final Color focusRing;
  final double focusRingWidth;
  final BorderRadius focusRingRadius;

  const _Look({
    required this.series,
    required this.grid,
    required this.baseline,
    required this.crosshair,
    required this.borderWidth,
    required this.lineWidth,
    required this.areaOpacity,
    required this.pointBorder,
    required this.pointBorderWidth,
    required this.axis,
    required this.labelGap,
    required this.legend,
    required this.legendGap,
    required this.legendItemGap,
    required this.tooltip,
    required this.tooltipGap,
    required this.focusRing,
    required this.focusRingWidth,
    required this.focusRingRadius,
  });

  factory _Look.of(
    BuildContext context,
    RefractionSeriesLineChartStyle? own,
    List<RefractionLineSeries> series,
  ) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final style = RefractionComponentStyle.resolve(context, own);
    final palette = chartPalette(colors);
    final muted = theme.resolvedTypography.caption.copyWith(
      color: colors.mutedForeground,
    );
    final borderWidth = style?.borderWidth ?? chartRuleWidth(theme);
    return _Look(
      series: [
        for (final (i, line) in series.indexed)
          line.color ?? palette[i % palette.length],
      ],
      grid: style?.gridColor ?? colors.borderSubtle,
      baseline: style?.baselineColor ?? chartBaselineColor(theme),
      crosshair:
          style?.crosshairColor ??
          colors.mutedForeground.withValues(alpha: 0.6),
      borderWidth: borderWidth,
      lineWidth: style?.lineWidth ?? chartLineWidth,
      areaOpacity: style?.areaOpacity ?? chartAreaOpacity,
      pointBorder: style?.pointBorderColor ?? colors.card,
      pointBorderWidth: style?.pointBorderWidth ?? chartPointBorderWidth,
      axis: ChartAxisText(
        // In the family of the text around the chart, as a page's chart is.
        DefaultTextStyle.of(context).style
            .merge(muted.copyWith(fontFeatures: chartFigures))
            .copyWith(fontFamily: DefaultTextStyle.of(context).style.fontFamily)
            .merge(style?.axisStyle),
        MediaQuery.textScalerOf(context),
      ),
      labelGap: theme.spacingSm,
      legend: muted.merge(style?.legendStyle),
      legendGap: theme.spacingMd,
      legendItemGap: theme.spacingLg,
      tooltip: ChartTooltipLook.of(
        theme,
        borderWidth: borderWidth,
        color: style?.tooltipColor,
        borderColor: style?.tooltipBorderColor,
        borderRadius: style?.tooltipBorderRadius,
        shadow: style?.tooltipShadow,
        padding: style?.tooltipPadding,
        style: style?.tooltipStyle,
        nameStyle: style?.tooltipNameStyle,
      ),
      tooltipGap: theme.spacingMd,
      focusRing: style?.focusRingColor ?? colors.ring,
      focusRingWidth: theme.focusRingWidth,
      focusRingRadius: BorderRadius.circular(theme.radiusSm),
    );
  }
}

/// Where everything in the chart goes, in its own coordinates.
class _Geometry {
  final Rect plot;
  final ChartScale scale;

  /// What stands at each of the ticks of [scale].
  final List<String> tickLabels;

  /// Where the name of each category goes, if it has room.
  final List<LabelSpan> labelSpans;
  final int tickEvery;

  const _Geometry({
    required this.plot,
    required this.scale,
    required this.tickLabels,
    required this.labelSpans,
    required this.tickEvery,
  });

  int get count => labelSpans.length;

  /// Where one of [count] categories is; one alone is in the middle.
  static double along(Rect plot, int index, int count) =>
      plot.left + (count > 1 ? index / (count - 1) : 0.5) * plot.width;

  double x(int index) => along(plot, index, count);

  double y(double value) =>
      plot.bottom - (value - scale.min) / (scale.max - scale.min) * plot.height;

  int? indexAt(double dx) {
    if (count == 0) return null;
    var nearest = 0;
    for (var i = 1; i < count; i++) {
      if ((x(i) - dx).abs() < (x(nearest) - dx).abs()) nearest = i;
    }
    return nearest;
  }
}

class _SeriesPainter extends CustomPainter {
  /// A browser sets the names this far above the lower edge.
  static const double _labelLift = 2;

  final _Geometry geometry;
  final List<RefractionLineSeries> series;
  final List<String> labels;
  final int? active;
  final bool area;
  final _Look look;

  const _SeriesPainter({
    required this.geometry,
    required this.series,
    required this.labels,
    required this.active,
    required this.area,
    required this.look,
  });

  void _across(Canvas canvas, double y, Color color) => paintChartRule(
    canvas,
    Offset(geometry.plot.left, y),
    Offset(geometry.plot.right, y),
    color: color,
    width: look.borderWidth,
  );

  /// Each run of values without a gap, which is drawn on its own.
  List<List<Offset>> _runs(RefractionLineSeries line) {
    final runs = <List<Offset>>[[]];
    for (var i = 0; i < geometry.count; i++) {
      final value = line._at(i);
      if (value == null) {
        runs.add([]);
      } else {
        runs.last.add(Offset(geometry.x(i), geometry.y(value)));
      }
    }
    return runs.where((run) => run.isNotEmpty).toList();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final plot = geometry.plot;
    final ticks = geometry.scale.ticks;
    final zero = geometry.y(0);

    for (var i = 0; i < ticks.length; i += geometry.tickEvery) {
      final y = geometry.y(ticks[i]);
      if (ticks[i] != 0) _across(canvas, y, look.grid);
      look.axis.paint(
        canvas,
        geometry.tickLabels[i],
        (text) =>
            Offset(plot.left - look.labelGap - text.width, y - text.height / 2),
      );
    }
    _across(canvas, zero, look.baseline);

    for (final i in fittingLabels(geometry.labelSpans)) {
      look.axis.paint(
        canvas,
        labels[i],
        (text) =>
            // Where the estimate is off, the text stays in the middle of
            // its room, or inside the chart at its ends.
            Offset(
              ((geometry.labelSpans[i].start + geometry.labelSpans[i].end) / 2 -
                      text.width / 2)
                  .clamp(0.0, math.max(0.0, size.width - text.width)),
              size.height - text.height - _labelLift,
            ),
      );
    }

    final chosen = active;
    if (chosen != null) {
      final x = geometry.x(chosen);
      paintChartRule(
        canvas,
        Offset(x, plot.top),
        Offset(x, plot.bottom),
        color: look.crosshair,
        width: look.borderWidth,
      );
    }

    final runs = [for (final line in series) _runs(line)];
    for (final (i, own) in runs.indexed) {
      final color = look.series[i];
      final lines = [
        for (final run in own)
          if (run.length > 1) run,
      ];
      if (area && lines.isNotEmpty) {
        paintChartArea(
          canvas,
          lines,
          color: color,
          opacity: look.areaOpacity,
          base: zero,
        );
      }
      paintChartLine(canvas, lines, color: color, width: look.lineWidth);
    }

    // Over every line, or one would run through the point of another.
    for (final (i, own) in runs.indexed) {
      final value = chosen == null ? null : series[i]._at(chosen);
      for (final at in {
        // A value with a gap on both sides would otherwise not show.
        for (final run in own)
          if (run.length == 1) run.single,
        if (value != null) Offset(geometry.x(chosen!), geometry.y(value)),
      }) {
        paintChartPoint(
          canvas,
          at,
          radius: chartPointRadius,
          color: look.series[i],
          borderColor: look.pointBorder,
          borderWidth: look.pointBorderWidth,
        );
      }
    }
  }

  // A rebuild means something changed, and the lists are new every time.
  @override
  bool shouldRepaint(_SeriesPainter oldDelegate) => true;
}
