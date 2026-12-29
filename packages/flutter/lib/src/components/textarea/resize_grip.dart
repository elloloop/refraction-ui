import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The room the grip takes in its corner.
const double _side = 12;

/// Where its two lines end, from the start of its box: the edge they run to,
/// and how far in the longer and the shorter one begin.
const double _end = 11;
const double _long = 3;
const double _short = 7;

/// Whether fields of several lines have a [ResizeGrip]: where a mouse is what
/// points, as in a browser.
bool get hasResizeGrip => switch (defaultTargetPlatform) {
  TargetPlatform.linux ||
  TargetPlatform.macOS ||
  TargetPlatform.windows => true,
  TargetPlatform.android ||
  TargetPlatform.fuchsia ||
  TargetPlatform.iOS => false,
};

/// The handle in the end corner of a field of several lines that is dragged to
/// make it higher or lower, as a browser's text area has it.
///
/// For the package's own widgets. It is for a pointer only: a screen reader and
/// the keyboard have the whole text without it.
class ResizeGrip extends StatelessWidget {
  final Color color;

  /// A drag began.
  final VoidCallback onStart;

  /// The pointer is this far below where the drag began.
  final ValueChanged<double> onDrag;

  const ResizeGrip({
    super.key,
    required this.color,
    required this.onStart,
    required this.onDrag,
  });

  @override
  Widget build(BuildContext context) {
    var from = 0.0;
    return MouseRegion(
      cursor: SystemMouseCursors.resizeUpDown,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onVerticalDragDown: (details) => from = details.globalPosition.dy,
        onVerticalDragStart: (_) => onStart(),
        onVerticalDragUpdate: (details) =>
            onDrag(details.globalPosition.dy - from),
        child: CustomPaint(
          size: const Size.square(_side),
          painter: _GripPainter(color, Directionality.of(context)),
        ),
      ),
    );
  }
}

class _GripPainter extends CustomPainter {
  const _GripPainter(this.color, this.direction);

  final Color color;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    if (direction == TextDirection.rtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final line = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (final from in const [_long, _short]) {
      canvas.drawLine(Offset(from, _end), Offset(_end, from), line);
    }
  }

  @override
  bool shouldRepaint(_GripPainter old) =>
      color != old.color || direction != old.direction;
}
