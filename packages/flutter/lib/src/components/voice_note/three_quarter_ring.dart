import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A ring with a quarter left open that goes round, once a second. It stands
/// still for a person who asked for less motion, and says nothing to a screen
/// reader.
class ThreeQuarterRing extends StatefulWidget {
  /// The width and height.
  final double size;

  /// How thick the ring is.
  final double strokeWidth;

  /// The colour of the ring.
  final Color color;

  const ThreeQuarterRing({
    super.key,
    required this.size,
    required this.strokeWidth,
    required this.color,
  });

  /// How much of the ring is drawn.
  static const arc = 0.75;

  /// One turn.
  static const turn = Duration(seconds: 1);

  @override
  State<ThreeQuarterRing> createState() => _ThreeQuarterRingState();
}

class _ThreeQuarterRingState extends State<ThreeQuarterRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(
    vsync: this,
    duration: ThreeQuarterRing.turn,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _turn.reset();
    } else if (!_turn.isAnimating) {
      _turn.repeat();
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: widget.size,
      child: RepaintBoundary(
        child: RotationTransition(
          turns: _turn,
          // The open quarter is at the top.
          child: Transform.rotate(
            angle: math.pi / 4,
            child: CircularProgressIndicator(
              value: ThreeQuarterRing.arc,
              color: widget.color,
              strokeWidth: widget.strokeWidth,
              strokeAlign: CircularProgressIndicator.strokeAlignInside,
            ),
          ),
        ),
      ),
    ),
  );
}
