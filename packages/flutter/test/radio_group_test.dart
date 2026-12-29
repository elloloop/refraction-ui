import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'choice_helper.dart';
import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  Widget buildTestApp(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.minimalLight(),
        child: Scaffold(body: child),
      ),
    );
  }

  testWidgets('RefractionRadioGroup renders correctly and handles selection', (
    WidgetTester tester,
  ) async {
    String? selectedValue = 'item1';

    await tester.pumpWidget(
      buildTestApp(
        StatefulBuilder(
          builder: (context, setState) {
            return RefractionRadioGroup<String>(
              groupValue: selectedValue,
              onChanged: (val) {
                setState(() {
                  selectedValue = val;
                });
              },
              items: const [
                RefractionRadioItem(value: 'item1', label: 'Item 1'),
                RefractionRadioItem(
                  value: 'item2',
                  label: 'Item 2',
                  description: 'Desc 2',
                ),
              ],
            );
          },
        ),
      ),
    );

    expect(find.text('Item 1'), findsOneWidget);
    expect(find.text('Item 2'), findsOneWidget);
    expect(find.text('Desc 2'), findsOneWidget);

    await tester.tap(find.text('Item 2'));
    await tester.pumpAndSettle();

    expect(selectedValue, 'item2');
  });

  const plans = [
    RefractionRadioItem(value: 'day', label: 'Daily'),
    RefractionRadioItem(value: 'week', label: 'Weekly', disabled: true),
    RefractionRadioItem(
      value: 'month',
      label: 'Monthly',
      description: 'On the first of the month.',
    ),
  ];

  /// A group that keeps what was chosen, as an app does.
  Widget group({
    String? value,
    List<String?>? chosen,
    RefractionRadioGroupStyle? style,
  }) {
    var current = value;
    return StatefulBuilder(
      builder: (context, setState) => RefractionRadioGroup<String>(
        groupValue: current,
        items: plans,
        style: style,
        onChanged: (next) {
          chosen?.add(next);
          setState(() => current = next);
        },
      ),
    );
  }

  expectReadableInEveryTheme(
    'a radio group',
    () => RefractionRadioGroup<String>(
      groupValue: 'day',
      items: [
        for (final plan in plans)
          if (!plan.disabled) plan,
      ],
      onChanged: (_) {},
    ),
  );

  testWidgets('says that it is a group, and what is chosen in it', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(themed(group(value: 'month')));
    expect(
      tester
          .getSemantics(
            find
                .descendant(
                  of: find.byType(RefractionRadioGroup<String>),
                  matching: find.byType(Column),
                )
                .first,
          )
          .role,
      SemanticsRole.radioGroup,
    );
    expect(
      tester.getSemantics(find.text('Monthly')),
      isSemantics(
        label: 'Monthly\nOn the first of the month.',
        isInMutuallyExclusiveGroup: true,
        isChecked: true,
        isEnabled: true,
        hasTapAction: true,
      ),
    );
    expect(
      tester.getSemantics(find.text('Weekly')),
      isSemantics(hasEnabledState: true, isEnabled: false),
    );
    handle.dispose();
  });

  testWidgets('with nothing chosen Tab reaches the first option', (
    tester,
  ) async {
    final chosen = <String?>[];
    await tester.pumpWidget(themed(group(chosen: chosen)));
    await press(tester, LogicalKeyboardKey.tab);
    await press(tester, LogicalKeyboardKey.space);
    expect(chosen, ['day']);
  });

  testWidgets('the arrow keys choose, past what cannot be chosen', (
    tester,
  ) async {
    final chosen = <String?>[];
    await tester.pumpWidget(themed(group(value: 'day', chosen: chosen)));
    await press(tester, LogicalKeyboardKey.tab);
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.arrowUp);
    await press(tester, LogicalKeyboardKey.home);
    await press(tester, LogicalKeyboardKey.end);
    expect(chosen, ['month', 'day', 'month', 'day', 'month']);
  });

  testWidgets('a circle is in the middle of the first line of its text', (
    tester,
  ) async {
    for (final scale in [1.0, 2.0]) {
      await tester.pumpWidget(
        themed(
          Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(scale)),
              child: group(),
            ),
          ),
        ),
      );
      final circles = find.byType(AnimatedContainer);
      for (final (index, label) in ['Daily', 'Weekly', 'Monthly'].indexed) {
        expect(
          tester.getCenter(circles.at(index)).dy,
          closeTo(tester.getCenter(find.text(label)).dy, 0.51),
          reason: '$label, $scale',
        );
      }
    }
  });

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const brand = Color(0xFF445566);
    final data = RefractionThemeData.light().copyWith(
      componentStyles: const [
        RefractionRadioStyle(size: 22),
        RefractionRadioGroupStyle(
          foreground: brand,
          itemGap: 30,
          radio: RefractionRadioStyle(checkedBackground: brand),
        ),
      ],
    );
    Color? ink() => tester.widget<Text>(find.text('Daily')).style?.color;
    double room() =>
        tester.getTopLeft(find.text('Weekly')).dy -
        tester.getBottomLeft(find.text('Daily')).dy;

    await tester.pumpWidget(themed(group(value: 'day'), theme: data));
    expect(ink(), brand);
    expect(look(drawnBoxes(tester).first).color, brand);
    // The circles of a group follow the theme's radio buttons.
    expect(
      tester.getSize(find.byType(AnimatedContainer).first),
      const Size(22, 22),
    );
    expect(room(), greaterThanOrEqualTo(30));

    await tester.pumpWidget(
      themed(
        group(
          value: 'day',
          style: const RefractionRadioGroupStyle(foreground: own),
        ),
        theme: data,
      ),
    );
    expect(ink(), own);
    expect(look(drawnBoxes(tester).first).color, brand);
    expect(room(), greaterThanOrEqualTo(30));

    await tester.pumpWidget(themed(group(value: 'day')));
    expect(ink(), RefractionThemeData.minimalLight().colors.foreground);
  });
  testWidgets('a finger that is a little beside an option still takes it', (
    tester,
  ) async {
    final chosen = <String?>[];
    await tester.pumpWidget(
      themed(
        RefractionRadioGroup<String>(
          groupValue: null,
          items: const [
            RefractionRadioItem(value: 'day', label: 'Daily'),
            RefractionRadioItem(value: 'month', label: 'Monthly'),
          ],
          onChanged: chosen.add,
        ),
      ),
    );
    final first = tester.getRect(find.text('Daily'));
    final last = tester.getRect(find.text('Monthly'));
    // The options stand as close as they are drawn.
    expect(
      last.top - first.bottom,
      closeTo(RefractionThemeData.minimalLight().spacingMd, 0.01),
    );
    for (final y in [
      first.top - 10,
      first.bottom + 4,
      last.top - 4,
      last.bottom + 10,
    ]) {
      await tester.tapAt(Offset(first.left + 4, y));
    }
    expect(chosen, ['day', 'day', 'month', 'month']);

    await tester.tapAt(Offset(first.left + 4, first.top - 40));
    expect(chosen, hasLength(4));
  });

  testWidgets('keeps the choice by itself with an initial value', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final chosen = <String?>[];
    Widget own({ValueChanged<String?>? onChanged, bool disabled = false}) =>
        themed(
          RefractionRadioGroup<String>(
            initialValue: 'day',
            items: plans,
            onChanged: onChanged,
            disabled: disabled,
          ),
        );
    Matcher checked(bool value) => isSemantics(isChecked: value);

    // Nobody has to listen.
    await tester.pumpWidget(own());
    expect(tester.getSemantics(find.text('Daily')), checked(true));
    await tester.tap(find.text('Monthly'));
    await tester.pump();
    expect(tester.getSemantics(find.text('Monthly')), checked(true));
    expect(tester.getSemantics(find.text('Daily')), checked(false));

    await tester.pumpWidget(own(onChanged: chosen.add));
    await tester.tap(find.text('Daily'));
    await tester.pump();
    expect(chosen, ['day']);

    await tester.pumpWidget(own(onChanged: chosen.add, disabled: true));
    await tester.tap(find.text('Monthly'));
    await press(tester, LogicalKeyboardKey.tab);
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(chosen, ['day']);
    expect(
      tester.getSemantics(find.text('Monthly')),
      isSemantics(hasEnabledState: true, isEnabled: false, isChecked: false),
    );
    handle.dispose();
  });

  testWidgets('has the name, the hint and the error of its field', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final colors = RefractionThemeData.minimalLight().colors;
    Widget asked({String? error}) => themed(
      RefractionField(label: 'Repeat', error: error, child: group()),
      width: 300,
    );
    SemanticsNode node() =>
        tester.getSemantics(find.byType(RefractionFieldControl));

    await tester.pumpWidget(asked());
    expect(node().label, 'Repeat');
    expect(node().role, SemanticsRole.radioGroup);
    expect(
      node().getSemanticsData().validationResult,
      SemanticsValidationResult.none,
    );
    // An option keeps its own name.
    expect(tester.getSemantics(find.text('Daily')).label, 'Daily');

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(asked(error: 'Choose one.'));
    expect(
      node().getSemanticsData().validationResult,
      SemanticsValidationResult.invalid,
    );
    for (final circle in drawnBoxes(tester)) {
      expect(outline(circle).color, colors.destructiveText);
    }
    handle.dispose();
  });

  testWidgets('says its own name and that its choice is wrong', (tester) async {
    final handle = tester.ensureSemantics();
    const own = Color(0xFF123456);
    await tester.pumpWidget(
      themed(
        const RefractionRadioGroup<String>(
          items: plans,
          semanticLabel: 'Repeat',
          invalid: true,
          style: RefractionRadioGroupStyle(
            radio: RefractionRadioStyle(invalidColor: own),
          ),
        ),
      ),
    );
    final node = tester.getSemantics(find.byType(RefractionFieldControl));
    expect(node.label, 'Repeat');
    expect(
      node.getSemanticsData().validationResult,
      SemanticsValidationResult.invalid,
    );
    expect(outline(drawnBoxes(tester).first).color, own);
    handle.dispose();
  });

  testWidgets('stands side by side, and goes on in the next line', (
    tester,
  ) async {
    Widget row({double? width, RefractionRadioGroupStyle? style}) => themed(
      RefractionRadioGroup<String>(
        orientation: Axis.horizontal,
        items: const [
          RefractionRadioItem(value: 'low', label: 'Low'),
          RefractionRadioItem(value: 'high', label: 'High'),
        ],
        onChanged: (_) {},
        style: style,
      ),
      width: width,
    );
    Rect circle(int index) =>
        tester.getRect(find.byType(AnimatedContainer).at(index));
    double room() => circle(1).left - tester.getRect(find.text('Low')).right;

    await tester.pumpWidget(row());
    expect(circle(1).top, circle(0).top);
    expect(room(), closeTo(20, 0.01));

    await tester.pumpWidget(
      row(style: const RefractionRadioGroupStyle(horizontalItemGap: 32)),
    );
    expect(room(), closeTo(32, 0.01));

    await tester.pumpWidget(row(width: 90));
    expect(circle(1).left, circle(0).left);
    expect(circle(1).top, greaterThan(circle(0).bottom));
  });

  testWidgets('keeps the choice by itself while it is given none', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    Widget own([String? value]) =>
        themed(RefractionRadioGroup<String>(groupValue: value, items: plans));
    await tester.pumpWidget(own());
    await tester.tap(find.text('Monthly'));
    await tester.pump();
    expect(
      tester.getSemantics(find.text('Monthly')),
      isSemantics(isChecked: true, isEnabled: true),
    );
    // With a value and nobody to tell, it can only be read, and is not dimmed.
    await tester.pumpWidget(own('day'));
    await tester.tap(find.text('Monthly'));
    await tester.pump();
    expect(
      tester.getSemantics(find.text('Daily')),
      isSemantics(isChecked: true, isEnabled: true),
    );
    // The owner takes its choice back.
    await tester.pumpWidget(own());
    expect(
      tester.getSemantics(find.text('Daily')),
      isSemantics(isChecked: false),
    );
    handle.dispose();
  });

  testWidgets('an option may be drawn, and lines are as high as the web', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        const RefractionRadioGroup<int>(
          items: [
            RefractionRadioItem(value: 1, label: 'One', description: 'Words'),
            RefractionRadioItem(
              value: 2,
              child: Text('Drawn'),
              descriptionChild: Text('More'),
            ),
          ],
        ),
      ),
    );
    for (final words in ['One', 'Words', 'Drawn', 'More']) {
      expect(tester.getSize(find.text(words)).height, 20, reason: words);
    }
  });
}
