import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'widget_test_helper.dart';

void main() {
  // A chip in the control has a node of its own.
  final node = find
      .descendant(
        of: find.byType(RefractionFieldControl),
        matching: find.byType(MergeSemantics),
      )
      .first;

  Widget field(Widget child, {RefractionFieldLayout? layout}) => themed(
    RefractionField(
      label: 'Name',
      hint: 'As others see it.',
      layout: layout ?? RefractionFieldLayout.stacked,
      child: child,
    ),
    width: 300,
  );

  group('a text field', () {
    for (final (name, control) in [
      ('input', const RefractionInput()),
      ('text area', const RefractionTextarea()),
      ('time picker', RefractionTimePicker(value: null, onChanged: (_) {})),
      (
        'multi combobox',
        const RefractionMultiCombobox(
          options: [],
          value: [
            RefractionMultiComboboxOption(value: 'ada', label: 'Ada Lovelace'),
          ],
        ),
      ),
    ]) {
      testWidgets('$name has the name and the hint of the field', (
        tester,
      ) async {
        await tester.pumpWidget(field(control));
        expect(
          tester.getSemantics(node),
          isSemantics(
            label: 'Name',
            hint: 'As others see it.',
            isTextField: true,
          ),
        );
        await tester.tap(find.text('Name'));
        await tester.pump();
        expect(
          tester.widget<EditableText>(find.byType(EditableText)).focusNode,
          isA<FocusNode>().having((n) => n.hasFocus, 'hasFocus', isTrue),
        );
      });
    }

    testWidgets('keeps the buttons in it apart from its name', (tester) async {
      await tester.pumpWidget(field(const RefractionPasswordField()));
      expect(
        tester.getSemantics(node),
        isSemantics(label: 'Name', isTextField: true),
      );
      expect(
        find.semantics.byLabel('Show password'),
        isSemantics(isButton: true, isTextField: false),
      );
    });
  });

  testWidgets('a select has the name of the field', (tester) async {
    await tester.pumpWidget(
      field(
        RefractionSelect<int>(
          value: 1,
          items: const [DropdownMenuItem(value: 1, child: Text('One'))],
          onChanged: (_) {},
        ),
      ),
    );
    expect(
      tester.getSemantics(node),
      isSemantics(label: 'Name\nOne', isButton: true),
    );
  });

  group('beside its label', () {
    for (final (name, control, state) in [
      (
        'checkbox',
        (bool value, VoidCallback? press, bool disabled) => RefractionCheckbox(
          value: value,
          disabled: disabled,
          onChanged: (_) => press?.call(),
        ),
        (bool value) => isSemantics(
          label: 'Name',
          hint: 'As others see it.',
          hasCheckedState: true,
          isChecked: value,
          isFocusable: true,
          hasTapAction: true,
        ),
      ),
      (
        'switch',
        (bool value, VoidCallback? press, bool disabled) => RefractionSwitch(
          value: value,
          disabled: disabled,
          onChanged: (_) => press?.call(),
        ),
        (bool value) => isSemantics(
          label: 'Name',
          hint: 'As others see it.',
          hasToggledState: true,
          isToggled: value,
          isFocusable: true,
          hasTapAction: true,
        ),
      ),
    ]) {
      testWidgets('a $name is pressed by its label and by the keyboard', (
        tester,
      ) async {
        var value = false;
        Widget build() => field(
          control(value, () => value = !value, false),
          layout: RefractionFieldLayout.inline,
        );
        await tester.pumpWidget(build());
        expect(tester.getSemantics(node), state(false));

        await tester.tap(find.text('Name'));
        expect(value, isTrue);
        await tester.pumpWidget(build());
        expect(tester.getSemantics(node), state(true));

        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        expect(value, isFalse);
      });

      testWidgets('a disabled $name does nothing', (tester) async {
        var presses = 0;
        await tester.pumpWidget(
          field(
            control(false, () => presses++, true),
            layout: RefractionFieldLayout.inline,
          ),
        );
        await tester.tap(find.text('Name'));
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        expect(presses, 0);
        expect(tester.getSemantics(node), isSemantics(isEnabled: false));
      });

      testWidgets('a $name shows the focus of the keyboard', (tester) async {
        BoxDecoration decoration() =>
            tester
                    .widget<AnimatedContainer>(
                      find.descendant(
                        of: find.byType(RefractionField),
                        matching: find.byType(AnimatedContainer),
                      ),
                    )
                    .decoration!
                as BoxDecoration;
        await tester.pumpWidget(field(control(false, null, false)));
        expect(decoration().boxShadow, isNull);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(decoration().boxShadow, isNotNull);
      });

      testWidgets('a $name answers the pointer', (tester) async {
        BoxDecoration decoration() =>
            tester
                    .widget<AnimatedContainer>(find.byType(AnimatedContainer))
                    .decoration!
                as BoxDecoration;
        await tester.pumpWidget(themed(control(false, null, false)));
        final before = decoration();
        final mouse = await hover(tester, find.byType(AnimatedContainer));
        expect(decoration(), isNot(before));
        await mouse.moveTo(Offset.zero);
        await tester.pump();
        expect(decoration(), before);
      });
    }
  });

  testWidgets('an eyebrow is in capitals, but is read as it is written', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        const RefractionField(
          label: 'Name',
          labelTone: RefractionFieldLabelTone.eyebrow,
          child: RefractionInput(),
        ),
      ),
    );
    expect(find.text('NAME'), findsOneWidget);
    expect(tester.getSemantics(node), isSemantics(label: 'Name', hint: ''));
  });

  testWidgets('reports a control that does not take the label', (tester) async {
    final reports = <String?>[];
    final print = debugPrint;
    debugPrint = (message, {wrapWidth}) => reports.add(message);
    await tester.pumpWidget(field(const Text('?')));
    await tester.pumpWidget(themed(const SizedBox()));
    await tester.pumpWidget(
      field(const RefractionFieldControl(child: Text('?'))),
    );
    debugPrint = print;
    expect(reports.single, contains('nothing in "Name" takes the label'));
    expect(tester.getSemantics(node).label, 'Name\n?');
    await tester.tap(find.text('Name'));
  });

  testWidgets('a control inside another has the label once', (tester) async {
    await tester.pumpWidget(
      field(const RefractionFieldControl(child: RefractionInput())),
    );
    expect(tester.getSemantics(node.first).label, 'Name');
  });

  testWidgets('follows a new label', (tester) async {
    for (final label in ['One', 'Two']) {
      await tester.pumpWidget(
        themed(RefractionField(label: label, child: const RefractionInput())),
      );
      expect(tester.getSemantics(node).label, label);
    }
  });
}
