import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/press_trigger.dart';

import 'widget_test_helper.dart';

void main() {
  for (final (name, onPressed, opens) in [
    ('turned on', () {}, 3),
    ('turned off', null, 0),
  ]) {
    testWidgets('a trigger whose button is $name, by mouse, keys and reader', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var opened = 0;
      await tester.pumpWidget(
        themed(
          PressTrigger(
            isOpen: false,
            onPressed: () => opened++,
            child: RefractionButton(
              onPressed: onPressed,
              child: const Text('Menu'),
            ),
          ),
        ),
      );
      // The keys first: a press would leave the focus on it.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.tap(find.text('Menu'));
      // A screen reader has nothing to tap on one that is turned off.
      if (onPressed != null) {
        // The one node a screen reader has for the trigger and its button.
        final whole = tester.getSemantics(find.text('Menu'));
        tester.semantics.tap(
          find.semantics.byPredicate((node) => node == whole),
        );
      }
      expect(opened, opens);
      handle.dispose();
    });
  }

  testWidgets('a child that is no button opens it', (tester) async {
    var opened = 0;
    await tester.pumpWidget(
      themed(
        PressTrigger(
          isOpen: false,
          onPressed: () => opened++,
          child: const Text('Menu'),
        ),
      ),
    );
    await tester.tap(find.text('Menu'));
    expect(opened, 1);
  });
}
