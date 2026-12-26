import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../internal/chart_look.dart';
import '../internal/focus_ring.dart';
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
/// category with all its values. In right-to-left the first category is on the
/// right.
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

  int get _count => widget.labels.length;

  void _onFocusChange() {
    setState(() {
      if (!_focusNode.hasFocus) _active = null;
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

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent || _count == 0) return KeyEventResult.ignored;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final forward = rtl
        ? LogicalKeyboardKey.arrowLeft
        : LogicalKeyboardKey.arrowRight;
    final backward = rtl
        ? LogicalKeyboardKey.arrowRight
        : LogicalKeyboardKey.arrowLeft;
    final key = event.logicalKey;
    final active = _active;
    if (key == LogicalKeyboardKey.escape && active != null) {
      _show(null);
    } else if (key == forward) {
      _show(active == null ? 0 : math.min(active + 1, _count - 1));
    } else if (key == backward) {
      _show(active == null ? _count - 1 : math.max(active - 1, 0));
    } else if (key == LogicalKeyboardKey.home) {
      _show(0);
    } else if (key == LogicalKeyboardKey.end) {
      _show(_count - 1);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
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
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    Size measure(String text) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: look.axis),
        textDirection: direction,
        textScaler: scaler,
      )..layout();
      final result = painter.size;
      painter.dispose();
      return result;
    }

    // Without values there is nothing the numbers could be of.
    final tickLabels = [
      for (final tick in scale.ticks) values.isEmpty ? '' : _tick(tick),
    ];
    final tickSizes = [for (final label in tickLabels) measure(label)];
    final labelSizes = [for (final label in widget.labels) measure(label)];
    final lineHeight = measure('0').height;
    final gutter = math.min(
      tickSizes.fold(0.0, (w, s) => math.max(w, s.width)) + look.labelGap,
      size.width / 2,
    );
    final rtl = direction == TextDirection.rtl;
    final plot = Rect.fromLTRB(
      rtl ? 14 : gutter,
      math.max(14, lineHeight / 2),
      size.width - (rtl ? gutter : 14),
      math.max(14, size.height - lineHeight - 10),
    );
    final widest = labelSizes.fold(0.0, (w, s) => math.max(w, s.width)) + 8;
    final spacing = _count > 1 ? plot.width / (_count - 1) : plot.width;
    return _Geometry(
      plot: plot,
      scale: scale,
      tickLabels: tickLabels,
      count: _count,
      rtl: rtl,
      labelEvery: math.max(1, (widest / math.max(1, spacing)).ceil()),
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
        onKeyEvent: _onKeyEvent,
        includeSemantics: false,
        child: Semantics(
          container: true,
          explicitChildNodes: true,
          focusable: true,
          focused: _focusNode.hasFocus,
          label: widget.semanticLabel,
          child: MouseRegion(
            onHover: (event) => _show(geometry.indexAt(event.localPosition.dx)),
            onExit: (_) => _show(null),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTapDown: (details) {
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
                        textScaler: MediaQuery.textScalerOf(context),
                        textDirection: Directionality.of(context),
                      ),
                    ),
                  ),
                  for (var i = 0; i < _count; i++)
                    Positioned.fromRect(
                      rect: geometry.column(i),
                      child: Semantics(container: true, label: _column(i)),
                    ),
                  // Outside, or it would run over the text along the axes.
                  if (focusRing(
                        // Not after a touch.
                        shown:
                            _focusNode.hasFocus &&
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
                  if (active != null)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: CustomSingleChildLayout(
                          delegate: _TooltipPlace(
                            geometry.x(active),
                            look.tooltipGap,
                          ),
                          child: _tooltip(look, active),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tooltip(_Look look, int index) => Semantics(
    container: true,
    liveRegion: true,
    label: _column(index),
    excludeSemantics: true,
    child: DecoratedBox(
      decoration: look.tooltip,
      child: Padding(
        padding: look.tooltipPadding,
        // Large text in a short chart is cut off rather than overflowing.
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          child: IntrinsicWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: look.tooltipLineGap,
              children: [
                Text(widget.labels[index], style: look.tooltipValue),
                if (widget.series.isNotEmpty)
                  Table(
                    defaultColumnWidth: const IntrinsicColumnWidth(),
                    children: [
                      for (final (i, series) in widget.series.indexed)
                        TableRow(
                          children: [
                            Padding(
                              padding: EdgeInsetsDirectional.only(
                                end: look.tooltipGap,
                              ),
                              child: _named(look, i, look.tooltipName),
                            ),
                            Text(
                              _value(series, index),
                              textAlign: TextAlign.end,
                              style: look.tooltipValue,
                            ),
                          ],
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  /// The name of a line, beside a piece of it.
  Widget _named(_Look look, int index, TextStyle style) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 6,
    children: [
      Container(
        width: 12,
        height: 3,
        decoration: ShapeDecoration(
          color: look.series[index],
          shape: const StadiumBorder(),
        ),
      ),
      Flexible(child: Text(widget.series[index].name, style: style)),
    ],
  );

  Widget _legend(_Look look) => Padding(
    padding: EdgeInsets.only(top: look.legendGap),
    child: Wrap(
      spacing: look.legendItemGap,
      runSpacing: 6,
      children: [
        for (var i = 0; i < widget.series.length; i++)
          _named(look, i, look.legend),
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
  final TextStyle axis;
  final double labelGap;
  final TextStyle legend;
  final double legendGap;
  final double legendItemGap;
  final Decoration tooltip;
  final EdgeInsetsGeometry tooltipPadding;
  final double tooltipGap;
  final double tooltipLineGap;
  final TextStyle tooltipValue;
  final TextStyle tooltipName;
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
    required this.tooltipPadding,
    required this.tooltipGap,
    required this.tooltipLineGap,
    required this.tooltipValue,
    required this.tooltipName,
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
    final text = theme.resolvedTypography.caption;
    final muted = text.copyWith(color: colors.mutedForeground);
    // Numbers under one another line up.
    const figures = [FontFeature.tabularFigures()];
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
      // A painter does not take the font around it over by itself, as the text
      // of the legend does.
      axis: DefaultTextStyle.of(context).style
          .merge(muted.copyWith(fontFeatures: figures))
          .merge(style?.axisStyle),
      labelGap: theme.spacingSm,
      legend: muted.merge(style?.legendStyle),
      legendGap: theme.spacingMd,
      legendItemGap: theme.spacingLg,
      tooltip: BoxDecoration(
        color: style?.tooltipColor ?? colors.popover,
        border: Border.all(
          color: style?.tooltipBorderColor ?? colors.border,
          width: borderWidth,
        ),
        borderRadius:
            style?.tooltipBorderRadius ?? BorderRadius.circular(theme.radiusMd),
        boxShadow: style?.tooltipShadow ?? theme.elevationMd,
      ),
      tooltipPadding:
          style?.tooltipPadding ??
          EdgeInsets.symmetric(
            horizontal: theme.spacingMd,
            vertical: theme.spacingSm,
          ),
      tooltipGap: theme.spacingMd,
      tooltipLineGap: theme.spacingXs,
      tooltipValue: text
          .copyWith(
            color: colors.popoverForeground,
            fontWeight: FontWeight.w500,
            fontFeatures: figures,
          )
          .merge(style?.tooltipStyle),
      tooltipName: muted.merge(style?.tooltipNameStyle),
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
  final int count;
  final bool rtl;
  final int labelEvery;
  final int tickEvery;

  const _Geometry({
    required this.plot,
    required this.scale,
    required this.tickLabels,
    required this.count,
    required this.rtl,
    required this.labelEvery,
    required this.tickEvery,
  });

  double x(int index) {
    final fraction = count > 1 ? index / (count - 1) : 0.5;
    return plot.left + (rtl ? 1 - fraction : fraction) * plot.width;
  }

  double y(double value) =>
      plot.bottom - (value - scale.min) / (scale.max - scale.min) * plot.height;

  double get _columnWidth => count > 1 ? plot.width / (count - 1) : plot.width;

  /// The part of the plot nearest to the category.
  Rect column(int index) => Rect.fromLTRB(
    math.max(plot.left, x(index) - _columnWidth / 2),
    plot.top,
    math.min(plot.right, x(index) + _columnWidth / 2),
    plot.bottom,
  );

  int? indexAt(double dx) {
    if (count == 0) return null;
    var nearest = 0;
    for (var i = 1; i < count; i++) {
      if ((x(i) - dx).abs() < (x(nearest) - dx).abs()) nearest = i;
    }
    return nearest;
  }
}

/// Puts the tooltip at the top beside the crosshair, on the side with more
/// room: over the points it would hide what it is about.
class _TooltipPlace extends SingleChildLayoutDelegate {
  final double x;
  final double gap;

  const _TooltipPlace(this.x, this.gap);

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen().copyWith(
        maxWidth: math.max(0, math.max(x, constraints.maxWidth - x) - gap),
      );

  @override
  Offset getPositionForChild(Size size, Size childSize) => Offset(
    x > size.width / 2 ? x - gap - childSize.width : x + gap,
    math.min(8, size.height - childSize.height),
  );

  @override
  bool shouldRelayout(_TooltipPlace oldDelegate) =>
      x != oldDelegate.x || gap != oldDelegate.gap;
}

class _SeriesPainter extends CustomPainter {
  final _Geometry geometry;
  final List<RefractionLineSeries> series;
  final List<String> labels;
  final int? active;
  final bool area;
  final _Look look;
  final TextScaler textScaler;
  final TextDirection textDirection;

  const _SeriesPainter({
    required this.geometry,
    required this.series,
    required this.labels,
    required this.active,
    required this.area,
    required this.look,
    required this.textScaler,
    required this.textDirection,
  });

  void _text(Canvas canvas, String text, Offset Function(Size) place) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: look.axis),
      textDirection: textDirection,
      textScaler: textScaler,
    )..layout();
    painter.paint(canvas, place(painter.size));
    painter.dispose();
  }

  void _across(Canvas canvas, double y, Color color) => canvas.drawLine(
    Offset(geometry.plot.left, y),
    Offset(geometry.plot.right, y),
    chartRule(color, look.borderWidth),
  );

  void _point(Canvas canvas, Offset at, Color color) => paintChartPoint(
    canvas,
    at,
    radius: chartPointRadius,
    color: color,
    borderColor: look.pointBorder,
    borderWidth: look.pointBorderWidth,
  );

  @override
  void paint(Canvas canvas, Size size) {
    final plot = geometry.plot;
    final ticks = geometry.scale.ticks;

    for (var i = 0; i < ticks.length; i += geometry.tickEvery) {
      final y = geometry.y(ticks[i]);
      _across(canvas, y, look.grid);
      _text(
        canvas,
        geometry.tickLabels[i],
        (text) => Offset(
          geometry.rtl
              ? plot.right + look.labelGap
              : plot.left - look.labelGap - text.width,
          y - text.height / 2,
        ),
      );
    }
    _across(canvas, geometry.y(0), look.baseline);

    for (final i in thinnedIndices(labels.length, geometry.labelEvery)) {
      _text(
        canvas,
        labels[i],
        (text) => Offset(
          (geometry.x(i) - text.width / 2).clamp(
            0,
            math.max(0, size.width - text.width),
          ),
          size.height - text.height,
        ),
      );
    }

    final base = geometry.y(0);
    for (final (index, line) in series.indexed) {
      // Each run of values without a gap is drawn on its own.
      final runs = <List<Offset>>[[]];
      for (var i = 0; i < geometry.count; i++) {
        final value = line._at(i);
        if (value == null) {
          runs.add([]);
        } else {
          runs.last.add(Offset(geometry.x(i), geometry.y(value)));
        }
      }
      final color = look.series[index];
      for (final run in runs) {
        if (run.isEmpty) continue;
        // A value with a gap on both sides would otherwise not show.
        if (run.length == 1) {
          _point(canvas, run.single, color);
          continue;
        }
        final path = Path()..addPolygon(run, false);
        if (area) {
          canvas.drawPath(
            Path.from(path)
              ..lineTo(run.last.dx, base)
              ..lineTo(run.first.dx, base)
              ..close(),
            chartArea(color, look.areaOpacity, plot, base),
          );
        }
        canvas.drawPath(path, chartStroke(color, look.lineWidth));
      }
    }

    final chosen = active;
    if (chosen == null) return;
    final x = geometry.x(chosen);
    canvas.drawLine(
      plot.topLeft.translate(x - plot.left, 0),
      plot.bottomLeft.translate(x - plot.left, 0),
      chartRule(look.crosshair, look.borderWidth),
    );
    for (final (index, line) in series.indexed) {
      final value = line._at(chosen);
      if (value == null) continue;
      _point(canvas, Offset(x, geometry.y(value)), look.series[index]);
    }
  }

  // A rebuild means something changed, and the lists are new every time.
  @override
  bool shouldRepaint(_SeriesPainter oldDelegate) => true;
}
