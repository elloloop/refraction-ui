import 'package:flutter/widgets.dart';

/// Three dots that swell one after the other while somebody writes. They stand
/// still for a person who asked for less motion.
class TypingDots extends StatefulWidget {
  const TypingDots({super.key, required this.color, this.size = 6});

  final Color color;

  /// The height and width of a dot.
  final double size;

  @override
  State<TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<TypingDots>
    with SingleTickerProviderStateMixin {
  static final _swell = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0.35, end: 1), weight: 1),
    TweenSequenceItem(tween: Tween(begin: 1, end: 0.35), weight: 1),
  ]);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  late final List<Animation<double>> _dots = [
    for (var i = 0; i < 3; i++)
      _controller.drive(
        _swell.chain(CurveTween(curve: Interval(i * 0.15, i * 0.15 + 0.6))),
      ),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        for (final dot in _dots)
          FadeTransition(
            opacity: still ? const AlwaysStoppedAnimation(1) : dot,
            child: Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                color: widget.color,
                shape: BoxShape.circle,
              ),
            ),
          ),
      ],
    );
  }
}
