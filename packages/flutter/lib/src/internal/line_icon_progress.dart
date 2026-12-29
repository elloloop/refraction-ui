import 'dart:math' as math;

import 'package:flutter/material.dart';

/// How far a file has got, as a small ring: a faint whole one, and over it the
/// part that is done, from the top. Without [value] a third of it goes round.
class LineIconProgress extends StatefulWidget {
  const LineIconProgress({
    super.key,
    required this.value,
    required this.color,
    this.size = 14,
    this.semanticLabel,
  });

  /// From 0 to 1, or null while that is not known.
  final double? value;
  final Color color;
  final double size;
  final String? semanticLabel;

  /// The part that goes round while [value] is not known.
  static const double unknownArc = 1 / 3;

  @override
  State<LineIconProgress> createState() => _LineIconProgressState();
}

class _LineIconProgressState extends State<LineIconProgress>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  );

  void _sync() {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (widget.value != null || still) {
      _turn.stop();
      _turn.value = 0;
    } else if (!_turn.isAnimating) {
      _turn.repeat();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(LineIconProgress oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final value = widget.value;
    return Semantics(
      label: widget.semanticLabel,
      value: value == null ? null : '${(value * 100).round()}%',
      child: RotationTransition(
        turns: _turn,
        child: CustomPaint(
          size: Size.square(widget.size),
          painter: _RingPainter(
            value ?? LineIconProgress.unknownArc,
            widget.color,
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.done, this.color);

  final double done;
  final Color color;

  // A ring of radius 9 and width 3 on a square of 24.
  static const double _box = 24;
  static const double _radius = 9;
  static const double _width = 3;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width / _box;
    final ring = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: _radius * unit,
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _width * unit
      ..color = color.withValues(alpha: color.a * 0.25);
    canvas.drawOval(ring, paint);
    if (done <= 0) return;
    paint.color = color;
    canvas.drawArc(
      ring,
      -math.pi / 2,
      2 * math.pi * math.min(done, 1),
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.done != done || old.color != color;
}
