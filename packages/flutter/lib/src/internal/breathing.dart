import 'package:flutter/widgets.dart';

/// Fades [child] to half and back, over and over, the same as `animate-pulse`
/// on the web. It stands still for someone who asked for less motion.
class Breathing extends StatefulWidget {
  /// How long the way there and back takes.
  final Duration duration;

  /// What breathes.
  final Widget child;

  /// Creates a [Breathing].
  const Breathing({
    super.key,
    this.duration = const Duration(seconds: 2),
    required this.child,
  });

  @override
  State<Breathing> createState() => _BreathingState();
}

class _BreathingState extends State<Breathing>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this);
  late final _opacity = Tween<double>(begin: 1, end: 0.5).animate(
    CurvedAnimation(parent: _controller, curve: const Cubic(0.4, 0, 0.6, 1)),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _matchMotion();
  }

  @override
  void didUpdateWidget(Breathing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.duration != oldWidget.duration) _matchMotion();
  }

  void _matchMotion() {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _controller.reset();
    } else {
      _controller.duration = widget.duration ~/ 2;
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      FadeTransition(opacity: _opacity, child: widget.child);
}
