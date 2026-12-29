import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/src/internal/select_field.dart';

import 'widget_test_helper.dart';

void main() {
  const fruit = ['Apple', 'Banana', 'Blueberry', 'Cherry'];

  Future<List<String>> pumpFocused(WidgetTester tester) async {
    final chosen = <String>[];
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await tester.pumpWidget(
      themed(
        SelectField(
          focusNode: focus,
          style: null,
          empty: true,
          choices: [
            for (final name in fruit)
              SelectChoice(
                label: name,
                chosen: false,
                onChosen: () => chosen.add(name),
                build: (_) => Text(name),
              ),
          ],
          child: const Text('Fruit'),
        ),
      ),
    );
    focus.requestFocus();
    await tester.pump();
    return chosen;
  }

  testWidgets('typing opens the list at the row, and Enter chooses it', (
    tester,
  ) async {
    final chosen = await pumpFocused(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyC, character: 'c');
    await tester.pumpAndSettle();
    expect(find.text('Cherry'), findsOneWidget);
    expect(chosen, isEmpty);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(chosen, ['Cherry']);
  });

  testWidgets('a repeated letter moves on, and a pause starts again', (
    tester,
  ) async {
    final chosen = await pumpFocused(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyB, character: 'b');
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.keyB, character: 'b');
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));
    await tester.sendKeyEvent(LogicalKeyboardKey.keyA, character: 'a');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(chosen, ['Apple']);
  });

  testWidgets('the arrows wrap around, as in the list on the web', (
    tester,
  ) async {
    final chosen = await pumpFocused(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(chosen, ['Cherry']);
  });

  testWidgets('one that cannot open says so to the pointer', (tester) async {
    await tester.pumpWidget(
      themed(
        const SelectField(
          style: null,
          canOpen: false,
          dimmed: true,
          choices: [],
          child: Text('Fruit'),
        ),
      ),
    );
    await hover(tester, find.text('Fruit'));
    expect(
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
      SystemMouseCursors.forbidden,
    );
  });
}
