import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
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
    String? day,
    String? firstDay,
    ValueChanged<String>? onDaySelected,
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
    selectedDayId: day,
    initialSelectedDayId: firstDay,
    onDaySelected: onDaySelected,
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
    expect(chosen, const [SlotSelection(dayId: 'd2', slot: 'Ten')]);

    chosen.clear();
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      themed(picker(onChange: chosen.add, taken: const ['Ten'])),
    );
    await tester.tap(find.text('Tue'));
    await tester.pumpAndSettle();
    // There is no time on it yet, so there is nothing to tell.
    expect(find.text('One'), findsOneWidget);
    expect(chosen, isEmpty);
  });

  testWidgets('shows a day picked before a time, also with a selection that '
      'the app holds', (tester) async {
    final chosen = <SlotSelection>[];
    Widget held(SlotSelection value) => themed(
      RefractionSlotPicker(
        days: testDays,
        slotsByDay: testSlots,
        value: value,
        onChange: chosen.add,
      ),
    );
    await tester.pumpWidget(
      held(const SlotSelection(dayId: 'd1', slot: '09:00 AM')),
    );
    await tester.tap(find.text('Tue'));
    await tester.pumpAndSettle();
    expect(find.text('11:00 AM'), findsOneWidget);
    expect(find.text('09:00 AM'), findsNothing);
    await tester.tap(find.text('11:00 AM'));
    expect(chosen, const [SlotSelection(dayId: 'd2', slot: '11:00 AM')]);

    // Another selection shows its own day.
    await tester.pumpWidget(
      held(const SlotSelection(dayId: 'd1', slot: '10:00 AM')),
    );
    expect(find.text('10:00 AM'), findsOneWidget);
  });

  testWidgets('opens on a day of your choice, and tells which day is picked', (
    tester,
  ) async {
    final days = <String>[];
    final chosen = <SlotSelection>[];
    await tester.pumpWidget(
      themed(
        picker(
          selected: null,
          firstDay: 'd2',
          onDaySelected: days.add,
          onChange: chosen.add,
        ),
      ),
    );
    expect(find.text('One'), findsOneWidget);
    await tester.tap(find.text('Mon'));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Mon'));
    await tester.pump();
    expect(find.text('Noon'), findsOneWidget);
    expect(days, ['d1']);
    expect(chosen, isEmpty);
  });

  testWidgets('shows the day that the app holds', (tester) async {
    final days = <String>[];
    Widget held(String day) =>
        themed(picker(selected: null, day: day, onDaySelected: days.add));
    await tester.pumpWidget(held('d1'));
    await tester.tap(find.text('Tue'));
    await tester.pump();
    expect(days, ['d2']);
    expect(find.text('Noon'), findsOneWidget);
    await tester.pumpWidget(held('d2'));
    expect(find.text('Noon'), findsNothing);
    expect(find.text('One'), findsOneWidget);
  });

  testWidgets('speaks the language of the app', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      themed(
        RefractionSlotPicker(
          days: testDays,
          slotsByDay: const {},
          initialSelectedDayId: 'd1',
          dayLabel: 'Tag wählen',
          timeLabel: 'Uhrzeit wählen',
          emptyLabel: 'Keine Zeiten an diesem Tag.',
        ),
      ),
    );
    expect(find.text('Tag wählen'), findsOneWidget);
    expect(find.text('Uhrzeit wählen'), findsOneWidget);
    expect(find.text('Keine Zeiten an diesem Tag.'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.role == SemanticsRole.radioGroup &&
            widget.properties.label == 'Tag wählen',
      ),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('is as high as a control, and higher under a finger', (
    tester,
  ) async {
    final theme = RefractionThemeData.minimalLight();
    double height() => tester
        .getSize(find.byWidget(drawnBox(tester, find.text('Nine'))))
        .height;
    for (final (platform, least) in [
      (TargetPlatform.macOS, theme.controlHeightMd),
      (TargetPlatform.android, theme.controlHeightLg),
    ]) {
      await tester.pumpWidget(
        themed(
          Builder(
            builder: (context) => Theme(
              data: Theme.of(context).copyWith(platform: platform),
              child: picker(),
            ),
          ),
          theme: theme,
        ),
      );
      await tester.pumpAndSettle();
      expect(height(), least);
    }
    expect(
      look(drawnBox(tester, find.text('Mon'))).borderRadius,
      BorderRadius.circular(theme.radiusMd),
    );
  });

  testWidgets('has room and a dimming of your own', (tester) async {
    await tester.pumpWidget(
      themed(
        picker(
          taken: const ['Noon'],
          style: const RefractionSlotPickerStyle(
            slotPadding: EdgeInsets.all(20),
            disabledOpacity: 0.3,
          ),
        ),
      ),
    );
    expect(
      drawnBox(tester, find.text('Nine')).padding,
      const EdgeInsets.all(20),
    );
    final faded = tester.widget<Opacity>(
      find
          .ancestor(of: find.text('Noon'), matching: find.byType(Opacity))
          .first,
    );
    expect(faded.opacity, 0.3);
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

  testWidgets('makes the times of a row as high as its longest', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        const RefractionSlotPicker(
          days: [SlotDay(id: 'd1', weekday: 'Mon', dayNum: '1')],
          slotsByDay: {
            'd1': ['Nine', 'Right after the lunch break'],
          },
          initialSelectedDayId: 'd1',
        ),
        width: 200,
      ),
    );
    final short = find.byWidget(drawnBox(tester, find.text('Nine')));
    final long = find.byWidget(
      drawnBox(tester, find.text('Right after the lunch break')),
    );
    expect(tester.getSize(short).height, tester.getSize(long).height);
    expect(
      tester.getSize(short).height,
      greaterThan(RefractionThemeData.minimalLight().controlHeightMd),
    );
    expect(tester.getSize(short).width, tester.getSize(long).width);
  });

  testWidgets('keeps a time of your own height big enough for a finger', (
    tester,
  ) async {
    for (final (platform, height) in [
      (TargetPlatform.macOS, 36.0),
      (TargetPlatform.android, 44.0),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        themed(
          Builder(
            builder: (context) => Theme(
              data: Theme.of(context).copyWith(platform: platform),
              child: picker(
                style: const RefractionSlotPickerStyle(slotHeight: 36),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .getSize(find.byWidget(drawnBox(tester, find.text('Nine'))))
            .height,
        height,
      );
    }
  });

  testWidgets('shows a scrollbar under days that do not fit, for a mouse', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        Builder(
          builder: (context) => Theme(
            data: Theme.of(context).copyWith(platform: TargetPlatform.macOS),
            child: picker(),
          ),
        ),
        width: 100,
      ),
    );
    await tester.pumpAndSettle();
    final bar = tester.widget<RawScrollbar>(find.byType(RawScrollbar));
    expect(bar.thumbVisibility, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reads the heading and the time zone as one', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      themed(
        const RefractionSlotPicker(
          days: [SlotDay(id: 'd1', weekday: 'Mon', dayNum: '1')],
          slotsByDay: {},
          initialSelectedDayId: 'd1',
          timeLabel: 'Time',
          timezoneLabel: 'Eastern',
        ),
      ),
    );
    expect(find.bySemanticsLabel('Time Eastern'), findsOneWidget);
    semantics.dispose();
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
