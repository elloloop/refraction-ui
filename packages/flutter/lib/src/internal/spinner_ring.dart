import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The ring of a spinner: a third of it goes round at an even pace over the
/// whole of it. It stands still for a person who asked for less motion, and
/// says nothing to a screen reader.
class SpinnerRing extends StatefulWidget {
  /// The width and height.
  final double size;

  /// The part that goes round, drawn at [arcOpacity].
  final Color color;

  /// The whole ring behind it.
  final Color trackColor;

  /// How thick the ring is. Defaults to a sixth of [size].
  final double? strokeWidth;

  /// One turn.
  final Duration duration;

  const SpinnerRing({
    super.key,
    required this.size,
    required this.color,
    required this.trackColor,
    this.strokeWidth,
    this.duration = const Duration(seconds: 1),
  });

  /// How long the part that goes round is, of a whole turn.
  static const arc = 0.365;

  /// How much of the color that part is drawn with, over the ring behind it.
  static const arcOpacity = 0.75;

  @override
  State<SpinnerRing> createState() => _SpinnerRingState();
}

class _SpinnerRingState extends State<SpinnerRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(vsync: this);

  void _sync() {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _turn.stop();
      _turn.value = 0;
    } else if (!_turn.isAnimating || _turn.duration != widget.duration) {
      _turn.duration = widget.duration;
      _turn.repeat();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(SpinnerRing old) {
    super.didUpdateWidget(old);
    _sync();
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: widget.size,
        // It moves all the time, and what is around it does not.
        child: RepaintBoundary(
          child: RotationTransition(
            turns: _turn,
            // At rest the part ends at the top.
            child: Transform.rotate(
              angle: -SpinnerRing.arc * 2 * math.pi,
              child: CircularProgressIndicator(
                value: SpinnerRing.arc,
                color: color.withValues(
                  alpha: color.a * SpinnerRing.arcOpacity,
                ),
                backgroundColor: widget.trackColor,
                strokeWidth: widget.strokeWidth ?? widget.size / 6,
                strokeAlign: CircularProgressIndicator.strokeAlignInside,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
