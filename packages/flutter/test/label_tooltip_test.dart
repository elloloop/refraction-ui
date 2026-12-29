import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/src/internal/label_tooltip.dart';

import 'widget_test_helper.dart';

void main() {
  testWidgets('it stands its gap from the child', (tester) async {
    final tops = <double>[];
    for (final gap in <double>[6, 1]) {
      await tester.pumpWidget(
        themed(
          Center(
            key: ValueKey(gap),
            child: LabelTooltip(
              label: 'Docs',
              gap: gap,
              child: const SizedBox(width: 40, height: 40),
            ),
          ),
        ),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.byType(LabelTooltip)));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      tops.add(
        tester.getTopLeft(find.text('Docs', findRichText: true).last).dy,
      );
      await mouse.removePointer();
      await tester.pumpWidget(const SizedBox());
    }
    expect(tops[1] - tops[0], 5);
  });
}
