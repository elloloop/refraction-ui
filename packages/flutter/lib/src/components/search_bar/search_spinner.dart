import 'dart:math' as math;
import 'dart:ui' show SemanticsRole;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart';

/// The spinner of a search bar: a quarter of a ring that goes round over the
/// faint whole of it. It stands still for a person who asked for less motion.
///
/// Its drawing is that of the web: a ring of radius 9 and width 2 in a box of
/// 24, scaled to [size].
class SearchSpinner extends StatefulWidget {
  const SearchSpinner({super.key, required this.color, required this.label});

  final Color color;

  /// What a screen reader says of it.
  final String label;

  static const size = 16.0;

  @override
  State<SearchSpinner> createState() => _SearchSpinnerState();
}

class _SearchSpinnerState extends State<SearchSpinner>
    with SingleTickerProviderStateMixin {
  late final _turn = AnimationController(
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
    container: true,
    // It comes while a person types, so it is said as it comes. In a browser it
    // is a status, which is live by itself.
    liveRegion: !kIsWeb,
    role: kIsWeb ? SemanticsRole.status : null,
    label: widget.label,
    child: RotationTransition(
      turns: _turn,
      child: CustomPaint(
        size: const Size.square(SearchSpinner.size),
        painter: _SpinnerPainter(widget.color),
      ),
    ),
  );
}

class _SpinnerPainter extends CustomPainter {
  const _SpinnerPainter(this.color);

  final Color color;

  static const _box = 24.0;
  static const _radius = 9.0;
  static const _width = 2.0;
  static const _trackOpacity = 0.25;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / _box);
    final ring = Rect.fromCircle(
      center: const Offset(_box / 2, _box / 2),
      radius: _radius,
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _width
      ..strokeCap = StrokeCap.round
      ..color = color.withValues(alpha: color.a * _trackOpacity);
    canvas.drawOval(ring, paint);
    // From the top to the end side.
    canvas.drawArc(
      ring,
      -math.pi / 2,
      math.pi / 2,
      false,
      paint..color = color,
    );
  }

  @override
  bool shouldRepaint(_SpinnerPainter old) => color != old.color;
}
