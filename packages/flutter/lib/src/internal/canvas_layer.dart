import 'package:flutter/widgets.dart';

import '../components/infinite_canvas.dart';

/// Lines and, over them, nodes on a [RefractionInfiniteCanvas], all in the
/// coordinates of that canvas.
///
/// It is as large as [bounds] and lies where they are. A box that started at
/// the corner of the canvas would draw a node left of it or above it, but no
/// tap would reach that node.
class CanvasLayer extends StatelessWidget {
  final CanvasBounds bounds;

  /// Draws the lines, in the coordinates of the canvas.
  final CustomPainter lines;

  /// Each with its place on the canvas.
  final List<({Offset at, Key? key, Widget child})> nodes;

  const CanvasLayer({
    super.key,
    required this.bounds,
    required this.lines,
    required this.nodes,
  });

  @override
  Widget build(BuildContext context) {
    final corner = Offset(bounds.minX, bounds.minY);
    return Transform.translate(
      offset: corner,
      child: SizedBox(
        width: bounds.maxX - bounds.minX,
        height: bounds.maxY - bounds.minY,
        child: Stack(
          // From left to right on every page: coordinates are not words.
          alignment: Alignment.topLeft,
          clipBehavior: Clip.none,
          children: [
            Transform.translate(
              offset: -corner,
              child: CustomPaint(painter: lines),
            ),
            for (final node in nodes)
              Positioned(
                key: node.key,
                left: node.at.dx - corner.dx,
                top: node.at.dy - corner.dy,
                child: node.child,
              ),
          ],
        ),
      ),
    );
  }
}
