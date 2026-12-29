import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/src/internal/choice_area.dart';

import 'widget_test_helper.dart';

void main() {
  testWidgets('a mouse press gives it the focus without a ring', (
    tester,
  ) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    var shown = false;
    await tester.pumpWidget(
      themed(
        ChoiceArea(
          focusNode: focus,
          onPressed: () {},
          builder: (context, hovered, focused) {
            shown = focused;
            return const Text('One');
          },
        ),
      ),
    );
    // A key first: the app then draws rings, as after any use of the keyboard.
    await tester.sendKeyEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pump();
    await tester.tap(find.text('One'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(focus.hasFocus, isTrue);
    expect(shown, isFalse);
    // The keys bring it back.
    await tester.sendKeyEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pumpAndSettle();
    expect(shown, isTrue);
  });

  testWidgets('a held Space presses once, a held Enter again and again', (
    tester,
  ) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    var presses = 0;
    await tester.pumpWidget(
      themed(
        ChoiceArea(
          focusNode: focus,
          onPressed: () => presses++,
          builder: (context, hovered, focused) => const Text('One'),
        ),
      ),
    );
    focus.requestFocus();
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.space);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.space);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
    expect(presses, 1);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
    expect(presses, 3);
  });
}
