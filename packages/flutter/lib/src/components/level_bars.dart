import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../internal/focus_ring.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The look of a [RefractionLevelBars] and a [RefractionLiveLevelBars]. What a
/// field leaves out comes from the theme's tokens.
class RefractionLevelBarsStyle
    extends RefractionComponentStyle<RefractionLevelBarsStyle> {
  /// The bars. Defaults to [RefractionColors.primary].
  final Color? color;

  /// The height of the row, which a level of 1 fills.
  final double? height;

  /// The width of one bar.
  final double? barWidth;

  /// The space between two bars.
  final double? gap;

  /// The ends of a bar. They are round by default.
  final BorderRadius? borderRadius;

  /// How long a live bar takes to its next height. Defaults to two thirds
  /// of [RefractionThemeData.motionDuration], and to nothing under reduced
  /// motion.
  final Duration? duration;

  /// Creates a style. Everything is optional.
  const RefractionLevelBarsStyle({
    this.color,
    this.height,
    this.barWidth,
    this.gap,
    this.borderRadius,
    this.duration,
  });

  @override
  RefractionLevelBarsStyle merge(RefractionLevelBarsStyle? other) {
    if (other == null) return this;
    return RefractionLevelBarsStyle(
      color: color ?? other.color,
      height: height ?? other.height,
      barWidth: barWidth ?? other.barWidth,
      gap: gap ?? other.gap,
      borderRadius: borderRadius ?? other.borderRadius,
      duration: duration ?? other.duration,
    );
  }
}

/// Audio level bars for recording and microphone checks: one bar for each of
/// the [levels], from left to right, drawn exactly as given.
///
/// A level of 1 fills the [height] and 0 draws nothing. Levels outside 0 to 1
/// are clamped, and a missing reading (`NaN`) counts as silence.
///
/// With a [label] a screen reader says it with the loudest level as a percent.
/// Without one the bars are decorative.
///
/// ```dart
/// RefractionLevelBars(
///   levels: const [0.2, 0.6, 1, 0.5, 0.3],
///   taper: true,
///   label: 'Recording level',
/// )
/// ```
///
/// See also:
///
///  * [RefractionLiveLevelBars], which keeps a history of one live level.
///  * [RefractionWaveform], the waveform of a whole recording.
class RefractionLevelBars extends StatelessWidget {
  /// The levels to draw, from 0 to 1, one bar each.
  final List<double> levels;

  /// Whether the bars get lower towards both ends of the row.
  final bool taper;

  /// The bars' colour, from the theme. Defaults to that of [style], and then to
  /// [RefractionColors.primary].
  final Color? color;

  /// The height of the row, which a level of 1 fills. Defaults to that of
  /// [style], and then to 24.
  final double? height;

  /// The width of one bar. Defaults to that of [style], and then to 3.
  final double? barWidth;

  /// The space between two bars. Defaults to that of [style], and then to 2.
  final double? gap;

  /// The look of these bars. What it leaves out comes from the
  /// [RefractionLevelBarsStyle] of the theme, and then from its tokens.
  final RefractionLevelBarsStyle? style;

  /// What a screen reader calls the level, such as "Microphone level".
  final String? label;

  /// Creates one bar for each of the [levels].
  const RefractionLevelBars({
    super.key,
    required this.levels,
    this.taper = false,
    this.color,
    this.height,
    this.barWidth,
    this.gap,
    this.style,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    final drawn = [for (final level in levels) _clampLevel(level)];
    return _Bars(
      levels: [
        for (final (index, level) in drawn.indexed)
          taper ? level * _taperAt(index, drawn.length) : level,
      ],
      value: drawn.fold(0, math.max),
      color: color,
      height: height,
      barWidth: barWidth,
      gap: gap,
      style: style,
      label: label,
      live: false,
    );
  }

  /// How high the end bars of a tapered row still are.
  static const double _taperFloor = 0.35;

  /// 1 in the middle of the row, easing down to [_taperFloor] at both ends.
  static double _taperAt(int index, int count) => count <= 1
      ? 1
      : _taperFloor +
            (1 - _taperFloor) * math.sin(index / (count - 1) * math.pi);
}

/// Level bars that follow one live [level]: every [interval] the level now
/// joins the row at the end and the oldest one leaves it.
///
/// Give it the newest reading of the microphone as often as you have one.
/// Silence is a row of dots, so that a quiet row does not look like none.
/// Where the platform asks for reduced motion the bars change without easing.
///
/// ```dart
/// RefractionLiveLevelBars(level: micLevel, label: 'Microphone level')
/// ```
///
/// See also:
///
///  * [RefractionLevelBars], which draws the levels it is given.
class RefractionLiveLevelBars extends StatefulWidget {
  /// The level now, from 0 to 1. `NaN` counts as silence.
  final double level;

  /// How many readings the row keeps.
  final int bars;

  /// How often [level] is read into the row.
  final Duration interval;

  /// The bars' colour, from the theme. Defaults to that of [style], and then to
  /// [RefractionColors.primary].
  final Color? color;

  /// The height of the row, which a level of 1 fills. Defaults to that of
  /// [style], and then to 24.
  final double? height;

  /// The width of one bar. Defaults to that of [style], and then to 3.
  final double? barWidth;

  /// The space between two bars. Defaults to that of [style], and then to 2.
  final double? gap;

  /// The look of these bars. What it leaves out comes from the
  /// [RefractionLevelBarsStyle] of the theme, and then from its tokens.
  final RefractionLevelBarsStyle? style;

  /// What a screen reader calls the level, such as "Microphone level". It says
  /// the level now as a percent.
  final String? label;

  /// Creates a row of bars that follows [level].
  const RefractionLiveLevelBars({
    super.key,
    required this.level,
    this.bars = _defaultBars,
    this.interval = _RefractionLiveLevelBarsState._defaultInterval,
    this.color,
    this.height,
    this.barWidth,
    this.gap,
    this.style,
    this.label,
  });

  static const int _defaultBars = 16;

  @override
  State<RefractionLiveLevelBars> createState() =>
      _RefractionLiveLevelBarsState();
}

class _RefractionLiveLevelBarsState extends State<RefractionLiveLevelBars> {
  /// About one frame: a faster history could not be followed by eye.
  static const Duration _shortestInterval = Duration(milliseconds: 16);
  static const Duration _defaultInterval = Duration(milliseconds: 100);

  /// The readings, the oldest first.
  late List<double> _history;
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _history = _fit([_clampLevel(widget.level)]);
    _start();
  }

  @override
  void didUpdateWidget(RefractionLiveLevelBars oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.bars != oldWidget.bars) _history = _fit(_history);
    if (widget.interval != oldWidget.interval) {
      _timer.cancel();
      _start();
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _start() {
    final interval = widget.interval <= Duration.zero
        ? _defaultInterval
        : widget.interval < _shortestInterval
        ? _shortestInterval
        : widget.interval;
    _timer = Timer.periodic(interval, (_) {
      setState(() => _history = _fit([..._history, _clampLevel(widget.level)]));
    });
  }

  /// The newest readings, with silence before them where there are too few.
  List<double> _fit(List<double> readings) {
    final bars = widget.bars > 0
        ? widget.bars
        : RefractionLiveLevelBars._defaultBars;
    final extra = readings.length - bars;
    return extra >= 0
        ? readings.sublist(extra)
        : [...List.filled(-extra, 0), ...readings];
  }

  @override
  Widget build(BuildContext context) {
    return _Bars(
      levels: _history,
      value: _clampLevel(widget.level),
      color: widget.color,
      height: widget.height,
      barWidth: widget.barWidth,
      gap: widget.gap,
      style: widget.style,
      label: widget.label,
      live: true,
    );
  }
}

/// Draws the bars of both widgets.
class _Bars extends StatelessWidget {
  final List<double> levels;
  final double value;
  final Color? color;
  final double? height;
  final double? barWidth;
  final double? gap;
  final RefractionLevelBarsStyle? style;
  final String? label;
  final bool live;

  const _Bars({
    required this.levels,
    required this.value,
    required this.color,
    required this.height,
    required this.barWidth,
    required this.gap,
    required this.style,
    required this.label,
    required this.live,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final style = RefractionComponentStyle.resolve(context, this.style);
    // A size that cannot be drawn is as if it were left out.
    final height = _atLeast(this.height ?? style?.height, 24);
    final barWidth = _atLeast(this.barWidth ?? style?.barWidth, 3);
    final gap = _atLeast(this.gap ?? style?.gap, 2, allowsZero: true);
    final ease = live
        ? motionOf(context, style?.duration ?? theme.motionDuration * (2 / 3))
        : Duration.zero;
    final decoration = BoxDecoration(
      color: color ?? style?.color ?? theme.colors.primary,
      borderRadius:
          style?.borderRadius ?? BorderRadius.circular(theme.radiusPill),
    );
    final row = SizedBox(
      height: height,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        // Sound runs from left to right in every language.
        textDirection: TextDirection.ltr,
        spacing: gap,
        children: [
          for (final level in levels)
            AnimatedContainer(
              duration: ease,
              curve: Curves.easeOut,
              width: barWidth,
              height: math.max(level * height, live ? barWidth : 0),
              decoration: decoration,
            ),
        ],
      ),
    );

    final name = label?.trim() ?? '';
    return name.isEmpty
        ? ExcludeSemantics(child: row)
        : Semantics(
            container: true,
            label: name,
            value: '${(value * 100).round()}%',
            child: row,
          );
  }
}

/// [size] where it can be drawn, else [fallback].
double _atLeast(double? size, double fallback, {bool allowsZero = false}) =>
    size != null && size.isFinite && (size > 0 || (allowsZero && size == 0))
    ? size
    : fallback;

/// A level from 0 to 1. A missing reading counts as silence: a full bar would
/// claim a sound that is not there.
double _clampLevel(double level) => level.isFinite ? level.clamp(0, 1) : 0;
