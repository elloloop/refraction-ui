import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'widget_test_helper.dart';

void main() {
  testWidgets('large text makes the words of a tooltip as large', (
    tester,
  ) async {
    Future<double> height(double scale) async {
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: themed(
            const RefractionTooltip(message: Text('Hint'), child: Text('?')),
          ),
        ),
      );
      if (scale == 1) await hover(tester, find.text('?'));
      await tester.pumpAndSettle();
      return tester.getRect(find.text('Hint')).height;
    }

    final normal = await height(1);
    expect(await height(2), moreOrLessEquals(normal * 2, epsilon: 2));
  });
}
