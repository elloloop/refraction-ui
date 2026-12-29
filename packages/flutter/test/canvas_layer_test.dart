import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/canvas_layer.dart';

class _Lines extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {}

  @override
  bool shouldRepaint(_Lines oldDelegate) => false;
}

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('draws its lines where the nodes are, $direction', (
      tester,
    ) async {
      final painter = _Lines();
      await tester.pumpWidget(
        Directionality(
          textDirection: direction,
          child: Align(
            alignment: Alignment.topLeft,
            child: CanvasLayer(
              bounds: const CanvasBounds(
                minX: 0,
                minY: 0,
                maxX: 300,
                maxY: 200,
              ),
              lines: painter,
              nodes: const [
                (at: Offset(20, 30), key: null, child: Text('node')),
              ],
            ),
          ),
        ),
      );
      final lines = find.byWidgetPredicate(
        (widget) => widget is CustomPaint && widget.painter == painter,
      );
      expect(tester.getTopLeft(lines), Offset.zero);
      expect(tester.getTopLeft(find.text('node')), const Offset(20, 30));
    });
  }
}
