import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';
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
      await tester.pumpWidget(field(const RefractionPasswordInput()));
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
      isSemantics(label: 'Name', value: 'One', isButton: true),
    );
  });

  testWidgets('a press on the label of a select opens its list', (
    tester,
  ) async {
    await tester.pumpWidget(
      field(
        RefractionSelect<int>(
          value: 1,
          items: const [
            DropdownMenuItem(value: 1, child: Text('One')),
            DropdownMenuItem(value: 2, child: Text('Two')),
          ],
          onChanged: (_) {},
        ),
      ),
    );
    await tester.tap(find.text('Name'));
    await tester.pumpAndSettle();
    expect(find.text('Two'), findsOneWidget);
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

        // A press leaves the keyboard where it was, as one on the control does.
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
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
        Decoration? ring() => tester
            .widget<AnimatedContainer>(
              find.descendant(
                of: find.byType(RefractionField),
                matching: find.byType(AnimatedContainer),
              ),
            )
            .foregroundDecoration;
        await tester.pumpWidget(field(control(false, null, false)));
        expect(ring(), isNull);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(ring(), isNotNull);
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

  const words = 'A label or a hint that goes on for longer than one line is';

  expectReadableInEveryTheme(
    'fields in every layout',
    () => SizedBox(
      width: 300,
      child: Column(
        spacing: 16,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final tone in RefractionFieldLabelTone.values) ...[
            RefractionField(
              label: words,
              hint: words,
              labelTone: tone,
              child: const RefractionInput(placeholder: 'Name'),
            ),
            RefractionField(
              label: words,
              hint: words,
              labelTone: tone,
              layout: RefractionFieldLayout.inline,
              child: const RefractionCheckbox(value: true),
            ),
          ],
        ],
      ),
    ),
  );

  testWidgets('a control is in the middle of the first line beside it', (
    tester,
  ) async {
    for (final control in const [
      RefractionCheckbox(value: true),
      RefractionSwitch(value: true),
    ]) {
      await tester.pumpWidget(
        themed(
          RefractionField(
            label: words,
            layout: RefractionFieldLayout.inline,
            child: control,
          ),
          width: 300,
        ),
      );
      final text = tester.getRect(find.text(words));
      final line = tester.widget<Text>(find.text(words)).style!;
      final height = line.fontSize! * line.height!;
      expect(text.height, greaterThan(height * 1.5), reason: 'takes two lines');
      expect(
        tester.getCenter(find.byWidget(control)).dy,
        moreOrLessEquals(text.top + height / 2, epsilon: 0.5),
      );
    }
  });

  testWidgets('its own style wins over the theme\'s, and that over tokens', (
    tester,
  ) async {
    final light = RefractionThemeData.minimalLight();
    Future<TextStyle> labelIn(
      RefractionThemeData data, [
      RefractionFieldStyle? style,
    ]) async {
      await tester.pumpWidget(
        themed(
          RefractionField(
            label: 'Name',
            style: style,
            child: const RefractionInput(),
          ),
          theme: data,
          width: 300,
        ),
      );
      return tester.widget<Text>(find.text('Name')).style!;
    }

    final plain = await labelIn(light);
    expect(plain.fontSize, light.resolvedTypography.label.fontSize);
    expect(plain.color, light.colors.foreground);

    final branded = light.copyWith(
      componentStyles: const [
        RefractionFieldStyle(
          labelStyle: TextStyle(fontSize: 20, color: Colors.teal),
        ),
      ],
    );
    final own = await labelIn(
      branded,
      const RefractionFieldStyle(labelStyle: TextStyle(color: Colors.pink)),
    );
    expect(own.color, Colors.pink);
    expect(own.fontSize, 20);
    expect((await labelIn(branded)).color, Colors.teal);
  });

  testWidgets('its style sets the room above the hint of a label beside its '
      'control', (tester) async {
    for (final layout in [
      RefractionFieldLayout.inline,
      RefractionFieldLayout.horizontal,
    ]) {
      Future<double> room([RefractionFieldStyle? style]) async {
        await tester.pumpWidget(
          themed(
            RefractionField(
              label: 'Name',
              hint: 'As others see it.',
              layout: layout,
              style: style,
              child: const RefractionSwitch(value: true),
            ),
            width: 600,
          ),
        );
        return tester.getTopLeft(find.text('As others see it.')).dy -
            tester.getBottomLeft(find.text('Name')).dy;
      }

      expect(await room(), 2, reason: '$layout');
      expect(
        await room(const RefractionFieldStyle(hintGap: 9)),
        9,
        reason: '$layout',
      );
    }
  });

  /// A field in an app whose platform says announcements, or does not.
  Widget named({
    String? error,
    bool required = false,
    bool optional = false,
    bool announces = true,
    RefractionFieldStyle? style,
    RefractionThemeData? theme,
  }) => themed(
    Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(supportsAnnounce: announces),
        child: RefractionField(
          label: 'Name',
          hint: 'As others see it.',
          error: error,
          required: required,
          optional: optional,
          style: style,
          child: const RefractionInput(),
        ),
      ),
    ),
    theme: theme,
    width: 300,
  );

  testWidgets('an error takes the place of the hint and marks the control', (
    tester,
  ) async {
    await tester.pumpWidget(named());
    final before = tester.getRect(find.byType(RefractionField));

    await tester.pumpWidget(named(error: 'Enter a name.'));
    await tester.pumpAndSettle();
    expect(find.text('As others see it.'), findsNothing);
    expect(find.text('Enter a name.'), findsOneWidget);
    expect(tester.getRect(find.byType(RefractionField)), before);
    expect(
      tester.getSemantics(node),
      isSemantics(
        label: 'Name',
        hint: 'Enter a name.',
        isTextField: true,
        validationResult: SemanticsValidationResult.invalid,
      ),
    );
    final box =
        tester
                .widget<AnimatedContainer>(find.byType(AnimatedContainer))
                .decoration!
            as BoxDecoration;
    expect(
      box.border!.top.color,
      RefractionThemeData.minimalLight().colors.destructiveText,
    );

    // One without words is none.
    await tester.pumpWidget(named(error: ' '));
    expect(find.text('As others see it.'), findsOneWidget);
    expect(
      tester.getSemantics(node),
      isSemantics(validationResult: SemanticsValidationResult.none),
    );
  });

  testWidgets('a screen reader hears an error as it comes', (tester) async {
    await tester.pumpWidget(named());
    await tester.pumpWidget(named(error: 'Enter a name.'));
    await tester.pumpWidget(named(error: 'Enter a name.'));
    expect(
      [for (final said in tester.takeAnnouncements()) said.message],
      ['Enter a name.'],
    );

    await tester.pumpWidget(named(error: 'Enter a name.', announces: false));
    expect(tester.takeAnnouncements(), isEmpty);
    expect(
      tester.getSemantics(find.text('Enter a name.')),
      isSemantics(label: 'Enter a name.', isLiveRegion: true),
    );
  });

  testWidgets('its lines are as high as a browser draws them', (tester) async {
    await tester.pumpWidget(named());
    expect(tester.getSize(find.text('As others see it.')).height, 16);
    await tester.pumpWidget(named(required: true));
    // The asterisk stands 2 after the label, on its line.
    final label = find.textContaining('*');
    expect(tester.getSize(label).height, 20);

    await tester.pumpWidget(
      themed(
        const RefractionField(
          label: 'Name',
          labelTone: RefractionFieldLabelTone.eyebrow,
          child: RefractionInput(),
        ),
      ),
    );
    expect(tester.getSize(find.text('NAME')).height, 16);
    await tester.pumpWidget(
      themed(
        const RefractionField(
          label: 'Remember',
          layout: RefractionFieldLayout.inline,
          child: RefractionFieldControl(child: SizedBox.square(dimension: 16)),
        ),
      ),
    );
    expect(tester.getSize(find.text('Remember')).height, 20);
  });

  testWidgets('a press on its label presses a checkbox, without a ring, in '
      'either layout', (tester) async {
    for (final layout in [
      RefractionFieldLayout.stacked,
      RefractionFieldLayout.inline,
    ]) {
      bool? checked;
      await tester.pumpWidget(
        themed(
          RefractionField(
            key: ValueKey(layout),
            label: 'Remember',
            layout: layout,
            child: RefractionCheckbox(
              value: false,
              onChanged: (value) => checked = value,
            ),
          ),
        ),
      );
      await tester.tap(find.text('Remember'));
      await tester.pump();
      expect(checked, isTrue, reason: '$layout');
      expect(
        FocusManager.instance.primaryFocus,
        anyOf(isNull, isA<FocusScopeNode>()),
        reason: '$layout',
      );
    }
  });

  testWidgets('its error is an alert', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(named(error: 'Enter a name.'));
    expect(
      tester.getSemantics(find.text('Enter a name.')).getSemanticsData().role,
      SemanticsRole.alert,
    );
    semantics.dispose();
  });

  testWidgets('says whether a value is needed', (tester) async {
    await tester.pumpWidget(named(required: true));
    expect(find.textContaining('*'), findsOneWidget);
    expect(
      tester.getSemantics(node),
      isSemantics(label: 'Name', hasRequiredState: true, isRequired: true),
    );

    await tester.pumpWidget(named(optional: true));
    expect(find.text('Name (optional)'), findsOneWidget);
    expect(
      tester.getSemantics(node),
      isSemantics(label: 'Name (optional)', isRequired: false),
    );
  });

  group('with its control at the end of the row', () {
    Widget row(
      VoidCallback press, {
      double width = 500,
      TextDirection direction = TextDirection.ltr,
    }) => themed(
      RefractionField(
        label: 'Weekly summary',
        hint: 'Every Monday morning.',
        layout: RefractionFieldLayout.horizontal,
        child: RefractionSwitch(value: false, onChanged: (_) => press()),
      ),
      width: width,
      direction: direction,
    );
    final control = find.byType(RefractionSwitch);
    final label = find.text('Weekly summary');

    testWidgets('it is in the middle of the words, on either side', (
      tester,
    ) async {
      var presses = 0;
      await tester.pumpWidget(row(() => presses++));
      var all = tester.getRect(find.byType(RefractionField));
      expect(tester.getRect(label).left, all.left);
      expect(tester.getRect(control).right, all.right);
      expect(tester.getCenter(control).dy, moreOrLessEquals(all.center.dy));
      expect(
        tester.getSemantics(node),
        isSemantics(
          label: 'Weekly summary',
          hint: 'Every Monday morning.',
          hasToggledState: true,
        ),
      );
      await tester.tap(label);
      expect(presses, 1);

      await tester.pumpWidget(row(() {}, direction: TextDirection.rtl));
      all = tester.getRect(find.byType(RefractionField));
      expect(tester.getRect(label).right, all.right);
      expect(tester.getRect(control).left, all.left);
    });

    testWidgets('it goes below the words where these find no room', (
      tester,
    ) async {
      await tester.pumpWidget(row(() {}, width: 200));
      expect(
        tester.getRect(control).top,
        greaterThan(tester.getRect(find.text('Every Monday morning.')).bottom),
      );
      expect(tester.getRect(control).left, tester.getRect(label).left);
    });
  });

  expectReadableInEveryTheme(
    'fields with an error, a mark and a control at the end',
    () => SizedBox(
      width: 600,
      child: Column(
        spacing: 16,
        children: [
          const RefractionField(
            label: 'Name',
            error: 'Enter a name.',
            required: true,
            child: RefractionInput(placeholder: 'Ada'),
          ),
          for (final width in [200.0, 600.0])
            SizedBox(
              width: width,
              child: const RefractionField(
                label: 'Weekly summary',
                error: 'Could not be saved.',
                optional: true,
                layout: RefractionFieldLayout.horizontal,
                child: RefractionSwitch(value: true),
              ),
            ),
        ],
      ),
    ),
  );

  testWidgets('its own style of an error wins over the theme\'s, and that over '
      'tokens', (tester) async {
    final light = RefractionThemeData.minimalLight();
    Future<Color?> errorIn(
      RefractionThemeData data, [
      RefractionFieldStyle? style,
    ]) async {
      await tester.pumpWidget(
        named(error: 'Enter a name.', theme: data, style: style),
      );
      return tester.widget<Text>(find.text('Enter a name.')).style!.color;
    }

    expect(await errorIn(light), light.colors.destructiveText);
    final branded = light.copyWith(
      componentStyles: const [
        RefractionFieldStyle(errorStyle: TextStyle(color: Colors.teal)),
      ],
    );
    expect(await errorIn(branded), Colors.teal);
    expect(
      await errorIn(
        branded,
        const RefractionFieldStyle(errorStyle: TextStyle(color: Colors.pink)),
      ),
      Colors.pink,
    );
  });

  testWidgets('a pointer on the label is told to the control', (tester) async {
    bool? hovered;
    await tester.pumpWidget(
      themed(
        RefractionField(
          label: 'Terms',
          child: RefractionFieldControl(
            child: Builder(
              builder: (context) {
                hovered = RefractionFieldControl.labelHoveredOf(context);
                return const SizedBox(width: 16, height: 16);
              },
            ),
          ),
        ),
      ),
    );
    expect(hovered, isFalse);

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.text('Terms')));
    await tester.pump();
    expect(hovered, isTrue);

    await mouse.moveTo(Offset.zero);
    await tester.pump();
    expect(hovered, isFalse);
  });

  testWidgets('the label of a group does nothing when pressed, and the group '
      'says whether it can be used', (tester) async {
    final semantics = tester.ensureSemantics();
    var presses = 0;
    await tester.pumpWidget(
      themed(
        RefractionField(
          label: 'Plan',
          child: RefractionFieldControl.group(
            enabled: false,
            child: TextButton(
              onPressed: () => presses++,
              child: const Text('Free'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Plan'));
    await tester.pump();
    expect(presses, 0);
    expect(Focus.of(tester.element(find.text('Free'))).hasFocus, isFalse);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Plan')),
      isSemantics(hasEnabledState: true, isEnabled: false),
    );
    semantics.dispose();
  });
}
