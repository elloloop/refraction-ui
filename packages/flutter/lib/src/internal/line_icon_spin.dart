import 'package:flutter/material.dart';

import 'line_icons.dart';

/// A [RefractionIcon] that goes round at an even pace, once a second. It stands
/// still for a person who asked for less motion.
class SpinningLineIcon extends StatefulWidget {
  const SpinningLineIcon(
    this.shape, {
    super.key,
    this.size,
    this.color,
    this.strokeWidth,
    this.semanticLabel,
  });

  final RefractionIconShape shape;
  final double? size;
  final Color? color;
  final double? strokeWidth;
  final String? semanticLabel;

  @override
  State<SpinningLineIcon> createState() => _SpinningLineIconState();
}

class _SpinningLineIconState extends State<SpinningLineIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _turn.stop();
      _turn.value = 0;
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
  Widget build(BuildContext context) => Semantics(
    // A thing of its own for a screen reader, as a progress indicator is, not
    // words added to what is around it.
    container: widget.semanticLabel != null,
    label: widget.semanticLabel,
    child: RotationTransition(
      turns: _turn,
      child: RefractionIcon(
        widget.shape,
        size: widget.size,
        color: widget.color,
        strokeWidth: widget.strokeWidth,
      ),
    ),
  );
}
