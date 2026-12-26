import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'widget_test_helper.dart';

void main() {
  for (final (name, control) in [
    (
      'a checkbox',
      (VoidCallback press) =>
          RefractionCheckbox(value: false, onChanged: (_) => press()),
    ),
    (
      'a switch',
      (VoidCallback press) =>
          RefractionSwitch(value: false, onChanged: (_) => press()),
    ),
    (
      'a radio button',
      (VoidCallback press) => RefractionRadio<int>(
        value: 1,
        groupValue: 0,
        onChanged: (_) => press(),
      ),
    ),
  ]) {
    testWidgets('$name takes the press of a finger 44 wide and high', (
      tester,
    ) async {
      var presses = 0;
      await tester.pumpWidget(themed(control(() => presses++)));
      final middle = tester.getCenter(find.byType(AnimatedContainer));
      for (final beside in const [
        Offset(21, 0),
        Offset(-21, 0),
        Offset(0, 21),
        Offset(0, -21),
      ]) {
        await tester.tapAt(middle + beside);
      }
      expect(presses, 4);
      for (final beyond in const [Offset(23, 0), Offset(0, 23)]) {
        await tester.tapAt(middle + beyond);
      }
      expect(presses, 4);
    });

    testWidgets('$name is as large as it looks for a mouse', (tester) async {
      var presses = 0;
      await tester.pumpWidget(themed(control(() => presses++)));
      final middle = tester.getCenter(find.byType(AnimatedContainer));
      await tester.tapAt(middle + const Offset(0, 21));
      expect(presses, 0);
      await tester.tapAt(middle);
      expect(presses, 1);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }

  testWidgets('a press between two is for the nearer one', (tester) async {
    final pressed = <String>[];
    await tester.pumpWidget(
      themed(
        Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            for (final name in ['first', 'second'])
              RefractionCheckbox(
                key: ValueKey(name),
                value: false,
                onChanged: (_) => pressed.add(name),
              ),
          ],
        ),
      ),
    );
    final first = tester.getRect(find.byKey(const ValueKey('first')));
    final second = tester.getRect(find.byKey(const ValueKey('second')));
    await tester.tapAt(first.bottomCenter + const Offset(0, 3));
    await tester.tapAt(second.topCenter - const Offset(0, 3));
    expect(pressed, ['first', 'second']);
  });

  testWidgets('what is beside it keeps its own press', (tester) async {
    final pressed = <String>[];
    await tester.pumpWidget(
      themed(
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => pressed.add('other'),
              child: const SizedBox.square(dimension: 40),
            ),
            RefractionCheckbox(
              value: false,
              onChanged: (_) => pressed.add('box'),
            ),
            const SizedBox(width: 8),
          ],
        ),
      ),
    );
    final box = tester.getRect(find.byType(RefractionCheckbox));
    await tester.tapAt(box.centerLeft - const Offset(4, 0));
    await tester.tapAt(box.centerRight + const Offset(4, 0));
    expect(pressed, ['other', 'box']);
  });

  testWidgets('a line with a label beside its checkbox is 44 high too', (
    tester,
  ) async {
    var presses = 0;
    await tester.pumpWidget(
      themed(
        RefractionField(
          label: 'Send me a copy',
          layout: RefractionFieldLayout.inline,
          child: RefractionCheckbox(value: false, onChanged: (_) => presses++),
        ),
      ),
    );
    // As high as its line, however much room there is.
    expect(tester.getSize(find.byType(RefractionField)).height, lessThan(44));
    final label = tester.getRect(find.text('Send me a copy'));
    await tester.tapAt(label.topCenter - const Offset(0, 8));
    await tester.tapAt(label.bottomCenter + const Offset(0, 8));
    expect(presses, 2);
  });
}
