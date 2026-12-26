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
}
