import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import '../theme/refraction_theme.dart';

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

  /// The bars' colour, from the theme. Defaults to [RefractionColors.primary].
  final Color? color;

  /// The height of the row, which a level of 1 fills.
  final double height;

  /// The width of one bar.
  final double barWidth;

  /// The space between two bars.
  final double gap;

  /// What a screen reader calls the level, such as "Microphone level".
  final String? label;

  /// Creates one bar for each of the [levels].
  const RefractionLevelBars({
    super.key,
    required this.levels,
    this.taper = false,
    this.color,
    this.height = 24,
    this.barWidth = 3,
    this.gap = 2,
    this.label,
  }) : assert(height > 0, 'height must be more than 0'),
       assert(barWidth > 0, 'barWidth must be more than 0'),
       assert(gap >= 0, 'gap must be 0 or more');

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
      label: label,
      ease: Duration.zero,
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

  /// The bars' colour, from the theme. Defaults to [RefractionColors.primary].
  final Color? color;

  /// The height of the row, which a level of 1 fills.
  final double height;

  /// The width of one bar.
  final double barWidth;

  /// The space between two bars.
  final double gap;

  /// What a screen reader calls the level, such as "Microphone level". It says
  /// the level now as a percent.
  final String? label;

  /// Creates a row of bars that follows [level].
  const RefractionLiveLevelBars({
    super.key,
    required this.level,
    this.bars = 16,
    this.interval = const Duration(milliseconds: 100),
    this.color,
    this.height = 24,
    this.barWidth = 3,
    this.gap = 2,
    this.label,
  }) : assert(bars > 0, 'bars must be more than 0'),
       assert(height > 0, 'height must be more than 0'),
       assert(barWidth > 0, 'barWidth must be more than 0'),
       assert(gap >= 0, 'gap must be 0 or more');

  @override
  State<RefractionLiveLevelBars> createState() =>
      _RefractionLiveLevelBarsState();
}

class _RefractionLiveLevelBarsState extends State<RefractionLiveLevelBars> {
  /// About one frame: a faster history could not be followed by eye.
  static const Duration _shortestInterval = Duration(milliseconds: 16);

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
    final interval = widget.interval < _shortestInterval
        ? _shortestInterval
        : widget.interval;
    _timer = Timer.periodic(interval, (_) {
      setState(() => _history = _fit([..._history, _clampLevel(widget.level)]));
    });
  }

  /// The newest readings, with silence before them where there are too few.
  List<double> _fit(List<double> readings) {
    final extra = readings.length - widget.bars;
    return extra >= 0
        ? readings.sublist(extra)
        : [...List.filled(-extra, 0), ...readings];
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return _Bars(
      levels: _history,
      value: _clampLevel(widget.level),
      color: widget.color,
      height: widget.height,
      barWidth: widget.barWidth,
      gap: widget.gap,
      label: widget.label,
      ease: reduceMotion ? Duration.zero : const Duration(milliseconds: 100),
    );
  }
}

/// Draws the bars of both widgets.
class _Bars extends StatelessWidget {
  final List<double> levels;
  final double value;
  final Color? color;
  final double height;
  final double barWidth;
  final double gap;
  final String? label;
  final Duration ease;

  const _Bars({
    required this.levels,
    required this.value,
    required this.color,
    required this.height,
    required this.barWidth,
    required this.gap,
    required this.label,
    required this.ease,
  });

  @override
  Widget build(BuildContext context) {
    final decoration = BoxDecoration(
      color: color ?? context.refractionColors.primary,
      borderRadius: BorderRadius.circular(barWidth / 2),
    );
    final row = SizedBox(
      height: height,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: gap,
        children: [
          for (final level in levels)
            AnimatedContainer(
              duration: ease,
              curve: Curves.easeOut,
              width: barWidth,
              height: level * height,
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

/// A level from 0 to 1. A missing reading counts as silence: a full bar would
/// claim a sound that is not there.
double _clampLevel(double level) => level.isFinite ? level.clamp(0, 1) : 0;
