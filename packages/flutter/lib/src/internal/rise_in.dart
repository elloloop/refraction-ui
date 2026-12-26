import 'package:flutter/widgets.dart';

import '../theme/refraction_theme.dart';
import 'focus_ring.dart';

/// Fades [child] in while it moves the last [from] pixels up into its place.
/// A negative [from] comes from above.
///
/// A distance, not a share of its height: something tall would start off the
/// screen, where it cannot be pressed yet.
Widget riseTransition(
  Animation<double> animation,
  Widget child, {
  double from = 16,
}) => FadeTransition(
  opacity: animation,
  child: AnimatedBuilder(
    animation: animation,
    builder: (context, child) => Transform.translate(
      offset: Offset(0, from * (1 - animation.value)),
      child: child,
    ),
    child: child,
  ),
);

/// Brings [child] in with a [riseTransition] when it first appears; at once
/// for a person who asked for less motion.
class RiseIn extends StatefulWidget {
  /// Creates the entrance of [child].
  const RiseIn({super.key, this.from = 16, this.duration, required this.child});

  /// How far below its place it starts, in pixels.
  final double from;

  /// How long it takes. Defaults to the theme's motion.
  final Duration? duration;

  final Widget child;

  @override
  State<RiseIn> createState() => _RiseInState();
}

class _RiseInState extends State<RiseIn> with SingleTickerProviderStateMixin {
  late final AnimationController _entrance = AnimationController(vsync: this);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_entrance.isCompleted) return;
    _entrance.duration = motionOf(context, widget.duration);
    _entrance.forward();
  }

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => riseTransition(
    _entrance.drive(
      CurveTween(curve: RefractionTheme.of(context).data.motionCurve),
    ),
    widget.child,
    from: widget.from,
  );
}
