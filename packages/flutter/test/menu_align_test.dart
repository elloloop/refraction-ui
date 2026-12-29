import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'widget_test_helper.dart';

void main() {
  for (final direction in TextDirection.values) {
    for (final left in [true, false]) {
      testWidgets(
        'a menu keeps its distance from the ${left ? 'left' : 'right'}'
        ' side, ${direction.name}',
        (tester) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = const Size(400, 600);
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            themed(
              direction: direction,
              Align(
                alignment: left ? Alignment.topLeft : Alignment.topRight,
                child: RefractionDropdownMenu(
                  trigger: const Text('Open'),
                  items: [
                    RefractionDropdownItem(label: 'Edit', onSelected: () {}),
                  ],
                ),
              ),
            ),
          );
          await tester.tap(find.text('Open'));
          await tester.pumpAndSettle();
          final row = tester.getRect(find.byType(MenuItemButton));
          expect(row.left, greaterThanOrEqualTo(8));
          expect(row.right, lessThanOrEqualTo(392));
        },
      );
    }
  }
}
