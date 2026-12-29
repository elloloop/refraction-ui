import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/src/internal/segment_row.dart';

void main() {
  testWidgets(
    'a segment is as wide as its content, also to a part of a pixel',
    (tester) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: Align(
            alignment: Alignment.topLeft,
            child: SegmentRow(
              spacing: 4,
              children: [
                SizedBox(key: ValueKey('a'), width: 20.5, height: 10),
                SizedBox(key: ValueKey('b'), width: 30.25, height: 10),
              ],
            ),
          ),
        ),
      );
      expect(tester.getSize(find.byKey(const ValueKey('a'))).width, 20.5);
      expect(tester.getSize(find.byType(SegmentRow)).width, 54.75);
    },
  );
}
