import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'choice_helper.dart';
import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  Widget radio({
    int group = 0,
    ValueChanged<int?>? onChanged,
    bool disabled = false,
    RefractionRadioStyle? style,
  }) => RefractionRadio<int>(
    value: 1,
    groupValue: group,
    onChanged: onChanged,
    disabled: disabled,
    style: style,
  );

  expectReadableInEveryTheme(
    'a radio button beside its label',
    () => Column(
      children: [
        for (final group in [0, 1])
          Row(
            children: [
              radio(group: group, onChanged: (_) {}),
              Text('Choice $group'),
            ],
          ),
      ],
    ),
  );

  testWidgets('is one of a group, and is chosen by a tap', (tester) async {
    final handle = tester.ensureSemantics();
    final chosen = <int?>[];
    await tester.pumpWidget(themed(radio(onChanged: chosen.add)));
    expect(
      tester.getSemantics(find.byType(AnimatedContainer)),
      isSemantics(
        isInMutuallyExclusiveGroup: true,
        hasCheckedState: true,
        isChecked: false,
        isEnabled: true,
        isFocusable: true,
        hasTapAction: true,
      ),
    );
    await tester.tap(find.byType(RefractionRadio<int>));
    expect(chosen, [1]);
    handle.dispose();
  });

  testWidgets('is reached, ringed and chosen with the keyboard', (
    tester,
  ) async {
    final chosen = <int?>[];
    await tester.pumpWidget(themed(radio(onChanged: chosen.add)));
    expect(ring(drawnBox(tester)), isNull);
    await press(tester, LogicalKeyboardKey.tab);
    expect(
      ring(drawnBox(tester))!.color,
      RefractionThemeData.minimalLight().colors.ring,
    );
    await press(tester, LogicalKeyboardKey.space);
    expect(chosen, [1]);
  });

  testWidgets('answers the pointer', (tester) async {
    await tester.pumpWidget(themed(radio(onChanged: (_) {})));
    final before = outline(drawnBox(tester));
    final mouse = await hover(tester, find.byType(RefractionRadio<int>));
    expect(outline(drawnBox(tester)), isNot(before));
    await mouse.moveTo(Offset.zero);
    await tester.pump();
    expect(outline(drawnBox(tester)), before);
  });

  testWidgets('does nothing when disabled', (tester) async {
    final handle = tester.ensureSemantics();
    final chosen = <int?>[];
    await tester.pumpWidget(
      themed(radio(onChanged: chosen.add, disabled: true)),
    );
    await tester.tap(find.byType(RefractionRadio<int>));
    await press(tester, LogicalKeyboardKey.tab);
    await press(tester, LogicalKeyboardKey.space);
    expect(chosen, isEmpty);
    expect(
      tester.getSemantics(find.byType(AnimatedContainer)),
      isSemantics(hasEnabledState: true, isEnabled: false),
    );
    handle.dispose();
  });

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const brand = Color(0xFF445566);
    final data = RefractionThemeData.light().copyWith(
      componentStyles: const [
        RefractionRadioStyle(checkedBackground: brand, size: 22),
      ],
    );
    await tester.pumpWidget(themed(radio(group: 1), theme: data));
    expect(look(drawnBox(tester)).color, brand);
    expect(
      tester.getSize(find.byType(RefractionRadio<int>)),
      const Size(22, 22),
    );

    await tester.pumpWidget(
      themed(
        radio(
          group: 1,
          style: const RefractionRadioStyle(checkedBackground: own),
        ),
        theme: data,
      ),
    );
    expect(look(drawnBox(tester)).color, own);
    expect(
      tester.getSize(find.byType(RefractionRadio<int>)),
      const Size(22, 22),
    );

    await tester.pumpWidget(themed(radio(group: 1)));
    expect(
      look(drawnBox(tester)).color,
      RefractionThemeData.minimalLight().colors.primary,
    );
  });

  testWidgets('a wrong choice has the outline and the words of an error', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    const own = Color(0xFF123456);
    Widget wrong({RefractionRadioStyle? style}) => themed(
      RefractionRadio<int>(
        value: 1,
        groupValue: 0,
        invalid: true,
        onChanged: (_) {},
        style: style,
      ),
    );
    await tester.pumpWidget(wrong());
    expect(
      outline(drawnBox(tester)).color,
      RefractionThemeData.minimalLight().colors.destructiveText,
    );
    expect(
      tester
          .getSemantics(find.byType(AnimatedContainer))
          .getSemanticsData()
          .validationResult,
      SemanticsValidationResult.invalid,
    );
    await tester.pumpWidget(
      wrong(style: const RefractionRadioStyle(invalidColor: own)),
    );
    expect(outline(drawnBox(tester)).color, own);
    handle.dispose();
  });

  testWidgets('a style sets the time a change takes and how dim it gets', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        radio(
          disabled: true,
          style: const RefractionRadioStyle(
            duration: Duration(milliseconds: 10),
            disabledOpacity: 0.3,
          ),
        ),
      ),
    );
    expect(drawnBox(tester).duration, const Duration(milliseconds: 10));
    expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 0.3);
  });

  testWidgets('the focus ring is seen around a chosen one in every theme', (
    tester,
  ) async {
    for (final MapEntry(key: name, value: data) in themeSweep.entries) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        themed(radio(group: 1, onChanged: (_) {}), theme: data),
      );
      await press(tester, LogicalKeyboardKey.tab);
      final line = ring(drawnBox(tester))!;
      // In many themes it has the color of the chosen circle. The page between
      // the two tells them apart.
      expect(line.strokeInset, lessThanOrEqualTo(-2), reason: name);
      expect(line.width, greaterThanOrEqualTo(2), reason: name);
    }
  });

  testWidgets('has the name it is given', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      themed(
        const RefractionRadio<int>(
          value: 1,
          groupValue: 1,
          onChanged: null,
          semanticLabel: 'Ada',
        ),
      ),
    );
    expect(
      tester.getSemantics(find.byType(AnimatedContainer)),
      isSemantics(label: 'Ada', isChecked: true),
    );
    handle.dispose();
  });

  testWidgets('in a set they are one Tab stop with arrow, Home and End keys', (
    tester,
  ) async {
    int? chosen = 2;
    var count = 3;
    var off = false;
    late StateSetter redraw;
    await tester.pumpWidget(
      themed(
        StatefulBuilder(
          builder: (context, setState) {
            redraw = setState;
            return Column(
              children: [
                RefractionRadioSet(
                  semanticLabel: 'Owner',
                  disabled: off,
                  child: Column(
                    children: [
                      for (var i = 1; i <= count; i++)
                        RefractionRadio<int>(
                          value: i,
                          groupValue: chosen,
                          onChanged: (value) => setState(() => chosen = value),
                          semanticLabel: '$i',
                        ),
                    ],
                  ),
                ),
                TextButton(onPressed: () {}, child: const Text('after')),
              ],
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await press(tester, LogicalKeyboardKey.tab);
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(chosen, 3);
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(chosen, 1, reason: 'around the end');
    await press(tester, LogicalKeyboardKey.end);
    expect(chosen, 3);
    await press(tester, LogicalKeyboardKey.home);
    expect(chosen, 1);
    // One Tab leaves the set.
    await press(tester, LogicalKeyboardKey.tab);
    await press(tester, LogicalKeyboardKey.space);
    expect(chosen, 1);

    redraw(() => count = 2);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    redraw(() => off = true);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(RefractionRadio<int>).last);
    expect(chosen, 1);
  });

  testWidgets('a set says that it is a group, and its name', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      themed(
        const RefractionRadioSet(
          semanticLabel: 'Owner',
          child: RefractionRadio<int>(value: 1, groupValue: 1, onChanged: null),
        ),
      ),
    );
    final node = tester.getSemantics(find.bySemanticsLabel('Owner'));
    expect(node.role, SemanticsRole.radioGroup);
    handle.dispose();
  });
}
