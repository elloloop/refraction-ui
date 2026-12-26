import 'package:flutter/widgets.dart';

/// Draws a dashed line just inside the edge of a box: the sign of a place that
/// something can be dropped on.
class DashedBorderPainter extends CustomPainter {
  /// The colour of the line.
  final Color color;

  /// The width of the line.
  final double width;

  /// The corners of the box.
  final BorderRadius borderRadius;

  const DashedBorderPainter({
    required this.color,
    required this.width,
    required this.borderRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (width <= 0) return;
    final outline = Path()
      ..addRRect(borderRadius.toRRect(Offset.zero & size).deflate(width / 2));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    for (final metric in outline.computeMetrics()) {
      // Whole dashes all the way round, so that no seam shows.
      final count = (metric.length / (3 + 4 * width)).round().clamp(1, 1000);
      final step = metric.length / count;
      for (var i = 0; i < count; i++) {
        canvas.drawPath(metric.extractPath(i * step, (i + 0.55) * step), paint);
      }
    }
  }

  @override
  bool shouldRepaint(DashedBorderPainter old) =>
      old.color != color ||
      old.width != width ||
      old.borderRadius != borderRadius;
}
