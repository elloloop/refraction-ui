import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/src/internal/choice_keys.dart';

import 'widget_test_helper.dart';

void main() {
  testWidgets('a row of choices leaves up and down alone when asked to', (
    tester,
  ) async {
    final keys = ChoiceKeys()..update(count: 3, chosen: 0);
    addTearDown(keys.dispose);
    final moves = <int>[];
    var vertical = false;
    await tester.pumpWidget(
      themed(
        ChoiceKeyListener(
          onKeyEvent: (_, event) => keys.onKey(
            event,
            direction: TextDirection.ltr,
            onMove: moves.add,
            vertical: vertical,
          ),
          child: Row(
            children: [
              for (var i = 0; i < 3; i++)
                Focus(focusNode: keys[i], child: Text('$i')),
            ],
          ),
        ),
      ),
    );
    keys[0].requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    expect(moves, isEmpty);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(moves, [1]);
    vertical = true;
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    expect(moves, [1, 2]);
  });
}
