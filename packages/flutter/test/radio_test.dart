import 'package:flutter/material.dart';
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
}
