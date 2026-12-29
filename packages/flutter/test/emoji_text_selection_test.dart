import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'widget_test_helper.dart';

void main() {
  testWidgets('a text can be selected', (tester) async {
    await tester.pumpWidget(themed(const RefractionEmojiText('a 🎉 b')));
    expect(
      find.ancestor(
        of: find.text('a 🎉 b'),
        matching: find.byType(SelectionArea),
      ),
      findsOneWidget,
    );
  });
}
