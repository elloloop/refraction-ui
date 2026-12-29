import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/src/internal/button_look.dart';

import 'widget_test_helper.dart';

void main() {
  testWidgets('the ring stands as far off the button as it is told', (
    tester,
  ) async {
    for (final gap in <double>[0, -2]) {
      await tester.pumpWidget(
        themed(
          ButtonBox(
            key: ValueKey(gap),
            decoration: const BoxDecoration(),
            focusRing: const Color(0xFF0000FF),
            ringGap: gap,
            child: const SizedBox(width: 20, height: 20),
          ),
        ),
      );
      final ring = tester
          .widgetList<DecoratedBox>(
            find.descendant(
              of: find.byType(ButtonBox),
              matching: find.byType(DecoratedBox),
            ),
          )
          .first
          .decoration;
      final side = ((ring as BoxDecoration).border! as Border).top;
      // The inner edge of the line is the gap away from the box's edge.
      expect(side.strokeAlign, 1 + 2 * gap / side.width, reason: '$gap');
    }
  });
}
