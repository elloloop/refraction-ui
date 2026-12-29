import 'dart:math' as math;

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

  /// From this width on, the dashes are shorter for their width.
  static const double _thick = 3;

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
    // The dashes a browser draws for a dashed border.
    final thick = width >= _thick;
    final dash = width * (thick ? 2 : 3);
    final room = width * (thick ? 1 : 2);
    for (final metric in outline.computeMetrics()) {
      // Whole dashes all the way round, so that no seam shows.
      final count = math.max(1, (metric.length / (dash + room)).round());
      final step = metric.length / count;
      for (var i = 0; i < count; i++) {
        canvas.drawPath(metric.extractPath(i * step, i * step + dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(DashedBorderPainter old) =>
      old.color != color ||
      old.width != width ||
      old.borderRadius != borderRadius;
}
