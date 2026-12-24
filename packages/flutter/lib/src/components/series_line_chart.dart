import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../internal/series_line_chart_math.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';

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

  /// Writes a value in the tooltip. Rounded to a whole number by default.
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
    return widget.formatValue?.call(value) ?? '${value.round()}';
  }

  String _column(int index) =>
      '${widget.labels[index]}: ${[for (final s in widget.series) '${s.name} ${_value(s, index)}'].join(', ')}';

  String _tick(double value) {
    final format = widget.formatTick ?? widget.formatValue;
    if (format != null) return format(value);
    return value == value.roundToDouble() ? '${value.round()}' : '$value';
  }

  _Geometry _geometry(Size size, TextStyle style) {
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
        text: TextSpan(text: text, style: style),
        textDirection: direction,
        textScaler: scaler,
      )..layout();
      final result = painter.size;
      painter.dispose();
      return result;
    }

    final tickSizes = [for (final tick in scale.ticks) measure(_tick(tick))];
    final labelSizes = [for (final label in widget.labels) measure(label)];
    final lineHeight = measure('0').height;
    final gutter = math.min(
      tickSizes.fold(0.0, (w, s) => math.max(w, s.width)) + 8,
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
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final palette = [
      colors.chart1,
      colors.chart2,
      colors.chart3,
      colors.chart4,
      colors.chart5,
    ];
    final seriesColors = [
      for (final (i, series) in widget.series.indexed)
        series.color ?? palette[i % palette.length],
    ];
    final axisStyle = theme.textStyle.copyWith(
      color: colors.mutedForeground,
      fontSize: 10,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: widget.height,
          child: LayoutBuilder(
            builder: (context, constraints) => _plot(
              context,
              _geometry(constraints.biggest, axisStyle),
              axisStyle,
              seriesColors,
            ),
          ),
        ),
        if (widget.showLegend)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: _legend(theme, seriesColors),
          ),
      ],
    );
  }

  Widget _plot(
    BuildContext context,
    _Geometry geometry,
    TextStyle axisStyle,
    List<Color> seriesColors,
  ) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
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
                        colors: seriesColors,
                        labels: widget.labels,
                        ticks: [
                          for (final tick in geometry.scale.ticks) _tick(tick),
                        ],
                        active: active,
                        area: widget.area ?? widget.series.length == 1,
                        style: axisStyle,
                        grid: colors.border,
                        marker: colors.card,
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
                  if (_focusNode.hasFocus)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(theme.radiusSm),
                            border: Border.all(color: colors.ring, width: 2),
                          ),
                        ),
                      ),
                    ),
                  if (active != null)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: CustomSingleChildLayout(
                          delegate: _TooltipPlace(geometry.x(active)),
                          child: _tooltip(theme, active, seriesColors),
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

  Widget _tooltip(
    RefractionThemeData theme,
    int index,
    List<Color> seriesColors,
  ) {
    final colors = theme.colors;
    final style = theme.textStyle.copyWith(
      color: colors.tertiaryForeground,
      fontSize: 11,
    );
    return Semantics(
      container: true,
      liveRegion: true,
      label: _column(index),
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.tertiary,
          borderRadius: BorderRadius.circular(theme.radiusMd),
          boxShadow: theme.heavyShadow,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          // Large text in a short chart is cut off rather than overflowing.
          child: SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            child: IntrinsicWidth(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(widget.labels[index], style: style),
                  const SizedBox(height: 4),
                  for (final (i, series) in widget.series.indexed)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      spacing: 8,
                      children: [
                        Flexible(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 4,
                            children: [
                              _swatch(seriesColors[i]),
                              Flexible(child: Text(series.name, style: style)),
                            ],
                          ),
                        ),
                        Text(
                          _value(series, index),
                          style: style.copyWith(fontWeight: FontWeight.w700),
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
  }

  Widget _swatch(Color color) => Container(
    width: 10,
    height: 3,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(2),
    ),
  );

  Widget _legend(RefractionThemeData theme, List<Color> seriesColors) => Wrap(
    spacing: 14,
    runSpacing: 6,
    children: [
      for (final (i, series) in widget.series.indexed)
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            _swatch(seriesColors[i]),
            Flexible(
              child: Text(
                series.name,
                style: theme.textStyle.copyWith(
                  color: theme.colors.mutedForeground,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
    ],
  );
}

/// Where everything in the chart goes, in its own coordinates.
class _Geometry {
  final Rect plot;
  final ChartScale scale;
  final int count;
  final bool rtl;
  final int labelEvery;
  final int tickEvery;

  const _Geometry({
    required this.plot,
    required this.scale,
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

/// Puts the tooltip at the top, over its category, inside the chart.
class _TooltipPlace extends SingleChildLayoutDelegate {
  final double x;

  const _TooltipPlace(this.x);

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size childSize) => Offset(
    (x - childSize.width / 2).clamp(0, size.width - childSize.width),
    math.min(8, size.height - childSize.height),
  );

  @override
  bool shouldRelayout(_TooltipPlace oldDelegate) => x != oldDelegate.x;
}

class _SeriesPainter extends CustomPainter {
  final _Geometry geometry;
  final List<RefractionLineSeries> series;
  final List<Color> colors;
  final List<String> labels;
  final List<String> ticks;
  final int? active;
  final bool area;
  final TextStyle style;
  final Color grid;
  final Color marker;
  final TextScaler textScaler;
  final TextDirection textDirection;

  const _SeriesPainter({
    required this.geometry,
    required this.series,
    required this.colors,
    required this.labels,
    required this.ticks,
    required this.active,
    required this.area,
    required this.style,
    required this.grid,
    required this.marker,
    required this.textScaler,
    required this.textDirection,
  });

  void _text(Canvas canvas, String text, Offset Function(Size) place) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: textDirection,
      textScaler: textScaler,
    )..layout();
    painter.paint(canvas, place(painter.size));
    painter.dispose();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final plot = geometry.plot;
    final gridPaint = Paint()..color = grid;

    for (var i = 0; i < ticks.length; i += geometry.tickEvery) {
      final y = geometry.y(geometry.scale.ticks[i]);
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), gridPaint);
      _text(
        canvas,
        ticks[i],
        (text) => Offset(
          geometry.rtl ? plot.right + 8 : plot.left - 8 - text.width,
          y - text.height / 2,
        ),
      );
    }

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
      final color = colors[index];
      final stroke = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      for (final run in runs) {
        if (run.isEmpty) continue;
        // A value with a gap on both sides would otherwise not show.
        if (run.length == 1) {
          canvas.drawCircle(run.single, 2.2, Paint()..color = color);
          continue;
        }
        final path = Path()..addPolygon(run, false);
        if (area) {
          canvas.drawPath(
            Path.from(path)
              ..lineTo(run.last.dx, base)
              ..lineTo(run.first.dx, base)
              ..close(),
            Paint()
              ..shader = LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  color.withValues(alpha: 0.22),
                  color.withValues(alpha: 0),
                ],
              ).createShader(plot),
          );
        }
        canvas.drawPath(path, stroke);
      }
    }

    final chosen = active;
    if (chosen == null) return;
    final x = geometry.x(chosen);
    for (var y = plot.top; y < plot.bottom; y += 6) {
      canvas.drawLine(
        Offset(x, y),
        Offset(x, math.min(y + 3, plot.bottom)),
        gridPaint,
      );
    }
    for (final (index, line) in series.indexed) {
      final value = line._at(chosen);
      if (value == null) continue;
      final at = Offset(x, geometry.y(value));
      canvas.drawCircle(at, 4.25, Paint()..color = marker);
      canvas.drawCircle(at, 2.75, Paint()..color = colors[index]);
    }
  }

  // A rebuild means something changed, and the lists are new every time.
  @override
  bool shouldRepaint(_SeriesPainter oldDelegate) => true;
}
