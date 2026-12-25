import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'choice_helper.dart';
import 'theme_sweep.dart';
import 'widget_test_helper.dart' show hover, themed;

void main() {
  Widget buildTestApp(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.minimalLight(),
        child: Scaffold(body: child),
      ),
    );
  }

  final testDays = [
    const SlotDay(id: 'd1', weekday: 'Mon', dayNum: '1'),
    const SlotDay(id: 'd2', weekday: 'Tue', dayNum: '2'),
  ];

  final testSlots = {
    'd1': ['09:00 AM', '10:00 AM'],
    'd2': ['11:00 AM', '12:00 PM'],
  };

  testWidgets(
    'RefractionSlotPicker renders days and displays slots on selection',
    (WidgetTester tester) async {
      SlotSelection? selectedValue;

      await tester.pumpWidget(
        buildTestApp(
          RefractionSlotPicker(
            days: testDays,
            slotsByDay: testSlots,
            onChange: (val) {
              selectedValue = val;
            },
          ),
        ),
      );

      // Days are displayed
      expect(find.text('Mon'), findsOneWidget);
      expect(find.text('Tue'), findsOneWidget);

      // No slots displayed yet because no day is selected
      expect(find.text('09:00 AM'), findsNothing);

      // Select first day
      await tester.tap(find.text('Mon'));
      await tester.pumpAndSettle();

      // Now slots should render
      expect(find.text('09:00 AM'), findsOneWidget);
      expect(find.text('10:00 AM'), findsOneWidget);

      // Select a slot
      await tester.tap(find.text('09:00 AM'));
      await tester.pumpAndSettle();

      expect(selectedValue, isNotNull);
      expect(selectedValue!.dayId, equals('d1'));
      expect(selectedValue!.slot, equals('09:00 AM'));
    },
  );

  testWidgets('RefractionSlotPicker disabled slots are not clickable', (
    WidgetTester tester,
  ) async {
    SlotSelection? selectedValue;

    await tester.pumpWidget(
      buildTestApp(
        RefractionSlotPicker(
          days: testDays,
          slotsByDay: testSlots,
          defaultValue: const SlotSelection(dayId: 'd1', slot: ''),
          disabledSlots: const ['09:00 AM'],
          onChange: (val) {
            selectedValue = val;
          },
        ),
      ),
    );

    // Slots are visible because dayId 'd1' is preselected
    expect(find.text('09:00 AM'), findsOneWidget);

    // Try tapping the disabled slot
    await tester.tap(find.text('09:00 AM'));
    await tester.pumpAndSettle();

    // The callback should not have been called with that slot
    expect(selectedValue, isNull);

    // Tap the enabled slot
    await tester.tap(find.text('10:00 AM'));
    await tester.pumpAndSettle();

    expect(selectedValue, isNotNull);
    expect(selectedValue!.slot, equals('10:00 AM'));
  });

  Widget picker({
    SlotSelection? selected = const SlotSelection(dayId: 'd1', slot: 'Ten'),
    List<String> taken = const [],
    ValueChanged<SlotSelection>? onChange,
    RefractionSlotPickerStyle? style,
  }) => RefractionSlotPicker(
    days: [
      ...testDays,
      const SlotDay(id: 'd3', weekday: 'Wed', dayNum: 3),
    ],
    slotsByDay: const {
      'd1': ['Nine', 'Ten', 'Noon'],
      'd2': ['Ten', 'One'],
    },
    defaultValue: selected,
    disabledSlots: taken,
    timezoneLabel: 'Eastern Time',
    onChange: onChange,
    style: style,
  );

  expectReadableInEveryTheme(
    'a picker, chosen, open and without times',
    () => Column(
      spacing: 24,
      children: [
        picker(),
        picker(selected: null),
        picker(
          selected: const SlotSelection(dayId: 'd3', slot: ''),
        ),
      ],
    ),
  );

  testWidgets('says when a day has no times', (tester) async {
    await tester.pumpWidget(themed(picker()));
    expect(find.text('No times on this day.'), findsNothing);
    await tester.tap(find.text('Wed'));
    await tester.pumpAndSettle();
    expect(find.text('No times on this day.'), findsOneWidget);
    expect(find.text('Nine'), findsNothing);
  });

  testWidgets('takes the time along to a day that has it free', (tester) async {
    final chosen = <SlotSelection>[];
    await tester.pumpWidget(themed(picker(onChange: chosen.add)));
    await tester.tap(find.text('Tue'));
    expect(chosen.last, const SlotSelection(dayId: 'd2', slot: 'Ten'));

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      themed(picker(onChange: chosen.add, taken: const ['Ten'])),
    );
    await tester.tap(find.text('Tue'));
    expect(chosen.last, const SlotSelection(dayId: 'd2', slot: ''));
  });

  testWidgets('stops once at the days and once at the times, and the arrow '
      'keys choose what is free', (tester) async {
    final chosen = <SlotSelection>[];
    await tester.pumpWidget(
      themed(picker(onChange: chosen.add, taken: const ['Noon'])),
    );
    await press(tester, LogicalKeyboardKey.tab);
    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(chosen.last, const SlotSelection(dayId: 'd2', slot: 'Ten'));
    await press(tester, LogicalKeyboardKey.arrowLeft);
    await press(tester, LogicalKeyboardKey.tab);
    await press(tester, LogicalKeyboardKey.arrowRight);
    // Round to the first, past the one that is taken.
    expect(chosen.last, const SlotSelection(dayId: 'd1', slot: 'Nine'));
    await tester.pumpAndSettle();
    expect(ring(drawnBox(tester, find.text('Nine'))), isNotNull);
  });

  testWidgets('tells a screen reader what is chosen and what is taken', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(themed(picker(taken: const ['Noon'])));
    expect(
      tester.getSemantics(find.text('Mon')),
      isSemantics(
        label: 'Mon 1',
        isChecked: true,
        isInMutuallyExclusiveGroup: true,
        hasTapAction: true,
      ),
    );
    expect(
      tester.getSemantics(find.text('Noon')),
      isSemantics(
        label: 'Noon',
        isChecked: false,
        hasEnabledState: true,
        isEnabled: false,
        hasTapAction: false,
      ),
    );
    semantics.dispose();
  });

  testWidgets('keeps its size when chosen, and lights up under the mouse', (
    tester,
  ) async {
    final colors = RefractionThemeData.minimalLight().colors;
    await tester.pumpWidget(themed(picker()));
    expect(
      tester.getSize(find.byWidget(drawnBox(tester, find.text('Mon')))),
      tester.getSize(find.byWidget(drawnBox(tester, find.text('Tue')))),
    );
    await hover(tester, find.text('Nine'));
    expect(look(drawnBox(tester, find.text('Nine'))).color, colors.accent);
    expect(look(drawnBox(tester, find.text('Ten'))).color, colors.primary);
  });

  testWidgets('fits a narrow place and large text', (tester) async {
    for (final scale in [1.0, 3.0]) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        themed(
          Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(scale)),
              child: SingleChildScrollView(child: picker()),
            ),
          ),
          width: 200,
        ),
      );
      expect(tester.takeException(), isNull);
      // Two side by side in 200 px, one where the text is large.
      final nine = tester.getTopLeft(find.text('Nine')).dy;
      final ten = tester.getTopLeft(find.text('Ten')).dy;
      expect(ten, scale == 1 ? nine : greaterThan(nine));
    }
  });

  testWidgets('takes its own style first, then the theme\'s, then the tokens', (
    tester,
  ) async {
    const red = Color(0xffff0000);
    const green = Color(0xff00ff00);
    BoxDecoration day() => look(drawnBox(tester, find.text('Mon')));
    BoxDecoration slot() => look(drawnBox(tester, find.text('Nine')));
    final plain = RefractionThemeData.minimalLight();
    final theme = plain.copyWith(
      componentStyles: const [
        RefractionSlotPickerStyle(
          background: red,
          selectedBackground: red,
          slotBorderRadius: BorderRadius.zero,
        ),
      ],
    );

    await tester.pumpWidget(themed(picker(), theme: plain));
    expect(day().color, plain.colors.primary);
    expect(slot().color, plain.colors.background);
    expect(slot().borderRadius, BorderRadius.circular(plain.radiusMd));

    await tester.pumpWidget(themed(picker(), theme: theme));
    await tester.pumpAndSettle();
    expect(day().color, red);
    expect(slot().color, red);
    expect(slot().borderRadius, BorderRadius.zero);

    await tester.pumpWidget(
      themed(
        picker(style: const RefractionSlotPickerStyle(background: green)),
        theme: theme,
      ),
    );
    await tester.pumpAndSettle();
    expect(day().color, red);
    expect(slot().color, green);
    expect(slot().borderRadius, BorderRadius.zero);
  });
}
