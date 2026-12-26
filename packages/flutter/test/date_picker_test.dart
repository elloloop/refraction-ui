import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'choice_helper.dart';
import 'open_sweep.dart';
import 'theme_sweep.dart';
import 'widget_test_helper.dart';

void main() {
  Widget buildTestApp({required Widget child}) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.light(),
        child: Scaffold(body: Center(child: child)),
      ),
    );
  }

  group('RefractionDatePicker', () {
    testWidgets('renders placeholder when no value is provided', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          child: const RefractionDatePicker(
            placeholder: 'Select your birthday',
          ),
        ),
      );

      expect(find.text('Select your birthday'), findsOneWidget);
    });

    testWidgets('renders formatted date when value is provided', (
      WidgetTester tester,
    ) async {
      final date = DateTime(2023, 10, 5); // October 5, 2023
      await tester.pumpWidget(
        buildTestApp(child: RefractionDatePicker(value: date)),
      );

      expect(find.text('2023-10-05'), findsOneWidget);
    });

    testWidgets('renders formatted date with time when showTime is true', (
      WidgetTester tester,
    ) async {
      final date = DateTime(2023, 10, 5, 14, 30); // October 5, 2023, 14:30
      await tester.pumpWidget(
        buildTestApp(child: RefractionDatePicker(value: date, showTime: true)),
      );

      expect(find.text('2023-10-05 14:30'), findsOneWidget);
    });

    testWidgets('opens dropdown when tapped', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestApp(child: const RefractionDatePicker()),
      );

      // Dropdown should not be visible initially
      expect(find.text('Su'), findsNothing);

      // Tap trigger
      await tester.tap(find.byIcon(Icons.calendar_today));
      await tester.pumpAndSettle();

      // Dropdown should be visible
      expect(find.text('Su'), findsOneWidget); // Days header
    });

    testWidgets('long month headers fit between navigation buttons', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(child: RefractionDatePicker(value: DateTime(2026, 9, 15))),
      );
      await tester.tap(find.byIcon(Icons.calendar_today));
      await tester.pumpAndSettle();
      expect(find.text('September 2026'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byIcon(Icons.chevron_right));
      await tester.pumpAndSettle();
      expect(find.text('October 2026'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('can select a date and it calls onChanged', (
      WidgetTester tester,
    ) async {
      DateTime? selectedDate;

      // Use a fixed initial date so the calendar is predictable
      final initialDate = DateTime(2023, 10, 15);

      await tester.pumpWidget(
        buildTestApp(
          child: StatefulBuilder(
            builder: (context, setState) {
              return RefractionDatePicker(
                value: selectedDate ?? initialDate,
                onChanged: (date) {
                  setState(() => selectedDate = date);
                },
              );
            },
          ),
        ),
      );

      // Open the picker
      await tester.tap(find.byType(RefractionDatePicker));
      await tester.pumpAndSettle();

      // Tap on day '20'
      await tester.tap(find.text('20').first);
      await tester.pumpAndSettle();

      expect(selectedDate, isNotNull);
      expect(selectedDate!.year, 2023);
      expect(selectedDate!.month, 10);
      expect(selectedDate!.day, 20);

      // Picker should be closed
      expect(find.text('Su'), findsNothing);
    });

    testWidgets('disabled dates cannot be selected', (
      WidgetTester tester,
    ) async {
      DateTime? selectedDate = DateTime(2023, 10, 15);
      final minDate = DateTime(2023, 10, 10);

      await tester.pumpWidget(
        buildTestApp(
          child: StatefulBuilder(
            builder: (context, setState) {
              return RefractionDatePicker(
                value: selectedDate,
                minDate: minDate,
                onChanged: (date) {
                  setState(() => selectedDate = date);
                },
              );
            },
          ),
        ),
      );

      // Open the picker
      await tester.tap(find.byType(RefractionDatePicker));
      await tester.pumpAndSettle();

      // Tap on day '5' which is before minDate
      await tester.tap(find.text('5').first);
      await tester.pumpAndSettle();

      // Should not have changed
      expect(selectedDate!.day, 15);

      // Picker should still be open (click was ignored)
      expect(find.text('Su'), findsOneWidget);

      // Close the picker to clean up
      await tester.tap(find.byType(RefractionDatePicker));
      await tester.pumpAndSettle();
    });
  });

  final june18 = DateTime(2026, 6, 18, 9, 30);
  final trigger = find.byIcon(Icons.calendar_today);
  final open = find.text('Su');

  AnimatedContainer field(WidgetTester tester) => drawnBox(tester, trigger);

  /// A picker that keeps what is chosen, beside a button to go on to.
  Widget picker({
    DateTime? value,
    bool showTime = false,
    ValueChanged<DateTime>? onChanged,
    RefractionDatePickerStyle? style,
  }) => StatefulBuilder(
    builder: (context, setState) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        RefractionDatePicker(
          value: value,
          showTime: showTime,
          style: style,
          onChanged: (date) {
            setState(() => value = date);
            onChanged?.call(date);
          },
        ),
        const SizedBox(height: 400),
        TextButton(onPressed: () {}, child: const Text('Next')),
      ],
    ),
  );

  expectReadableInEveryTheme(
    'a date picker',
    () => Column(
      spacing: 8,
      children: [
        const RefractionDatePicker(),
        RefractionDatePicker(value: june18),
        RefractionDatePicker(value: june18, showTime: true),
      ],
    ),
  );

  expectReadableWhenOpen(
    'an open date picker',
    () => RefractionDatePicker(
      value: june18,
      showTime: true,
      // Days that can be chosen only: the guideline is not for the others.
    ),
    (tester) async {
      await tester.tap(trigger);
      await tester.pump();
    },
  );

  testWidgets('looks like the other fields', (tester) async {
    final theme = RefractionThemeData.refractionLight();
    await tester.pumpWidget(themed(picker(value: june18), theme: theme));
    final box = field(tester);
    expect(look(box).color, theme.colors.background);
    expect(outline(box).color, theme.colors.input);
    expect(look(box).borderRadius, BorderRadius.circular(theme.radiusSm));
    expect(
      tester.getSize(find.byType(RefractionDatePicker)).height,
      theme.controlHeightMd,
    );
    expect(ring(box), isNull);

    await tester.tap(trigger);
    await tester.pumpAndSettle();
    expect(ring(field(tester))!.color, theme.colors.ring);
    expect(ring(field(tester))!.width, theme.focusRingWidth);
  });

  testWidgets('its style goes before the theme, and that before the tokens', (
    tester,
  ) async {
    const own = RefractionDatePickerStyle(
      background: Color(0xff112233),
      panel: RefractionPopoverStyle(background: Color(0xff445566)),
    );
    final theme = RefractionThemeData.refractionLight().copyWith(
      componentStyles: const [
        RefractionDatePickerStyle(
          background: Color(0xff000001),
          borderColor: Color(0xff000002),
          height: 50,
        ),
        RefractionPopoverStyle(
          background: Color(0xff000003),
          borderColor: Color(0xff000004),
        ),
        RefractionCalendarStyle(selectedBackground: Color(0xff000005)),
      ],
    );
    await tester.pumpWidget(
      themed(
        picker(value: june18, style: own),
        theme: theme,
      ),
    );
    expect(look(field(tester)).color, own.background);
    expect(outline(field(tester)).color, const Color(0xff000002));
    expect(tester.getSize(find.byType(RefractionDatePicker)).height, 50);

    await tester.tap(trigger);
    await tester.pumpAndSettle();
    final surface = tester.widget<Material>(
      find.ancestor(of: open, matching: find.byType(Material)).first,
    );
    expect(surface.color, own.panel!.background);
    expect(
      (surface.shape! as RoundedRectangleBorder).side.color,
      const Color(0xff000004),
    );
    expect(
      look(drawnBox(tester, find.text('18'))).color,
      const Color(0xff000005),
    );
  });

  testWidgets('a hover outline left out follows the one it is set with', (
    tester,
  ) async {
    const outer = RefractionDatePickerStyle(
      hoverBorderColor: Color(0xff000001),
    );
    const own = RefractionDatePickerStyle(borderColor: Color(0xff000002));
    expect(own.merge(outer).hoverBorderColor, own.borderColor);

    final theme = RefractionThemeData.refractionLight();
    await tester.pumpWidget(themed(picker(), theme: theme));
    await hover(tester, trigger);
    expect(
      outline(field(tester)).color,
      theme.colors.foreground.withValues(alpha: 0.25),
    );
  });

  testWidgets('works with the keyboard alone', (tester) async {
    DateTime? chosen;
    await tester.pumpWidget(
      themed(picker(value: june18, onChanged: (date) => chosen = date)),
    );
    await press(tester, LogicalKeyboardKey.tab);
    expect(ring(field(tester)), isNotNull);
    await press(tester, LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(open, findsOneWidget);

    // The focus is on the chosen day.
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.arrowRight);
    await press(tester, LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(chosen, DateTime(2026, 6, 26, 9, 30));
    expect(open, findsNothing);

    // And back on the field, to open it again.
    await press(tester, LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(open, findsOneWidget);
    await press(tester, LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(open, findsNothing);
    expect(ring(field(tester)), isNotNull);
  });

  testWidgets('the keys go on into another month and choose there', (
    tester,
  ) async {
    DateTime? chosen;
    await tester.pumpWidget(
      themed(picker(value: june18, onChanged: (date) => chosen = date)),
    );
    await press(tester, LogicalKeyboardKey.tab);
    await press(tester, LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    await press(tester, LogicalKeyboardKey.pageDown);
    await tester.pumpAndSettle();
    expect(find.text('July 2026'), findsOneWidget);
    for (var week = 0; week < 2; week++) {
      await press(tester, LogicalKeyboardKey.arrowDown);
    }
    await tester.pumpAndSettle();
    expect(find.text('August 2026'), findsOneWidget);
    expect(open, findsOneWidget);
    await press(tester, LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(chosen, DateTime(2026, 8, 1, 9, 30));
    expect(open, findsNothing);
  });

  testWidgets('closes when something else is pressed', (tester) async {
    await tester.pumpWidget(themed(picker()));
    await tester.tap(trigger);
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(open, findsNothing);
  });

  testWidgets('closes when the Tab key goes on', (tester) async {
    await tester.pumpWidget(themed(picker(value: june18)));
    await tester.tap(trigger);
    await tester.pumpAndSettle();
    for (var i = 0; i < 6 && open.evaluate().isNotEmpty; i++) {
      await press(tester, LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
    }
    expect(open, findsNothing);
  });

  testWidgets('takes the time that is typed, and stays open for it', (
    tester,
  ) async {
    DateTime? chosen;
    await tester.pumpWidget(
      themed(
        picker(
          value: june18,
          showTime: true,
          onChanged: (date) => chosen = date,
        ),
      ),
    );
    await tester.tap(trigger);
    await tester.pumpAndSettle();
    final parts = find.byType(TextField);
    expect(tester.widget<TextField>(parts.first).controller!.text, '09');
    final typed = tester.widget<EditableText>(find.byType(EditableText).first);
    expect(typed.style.letterSpacing, 0);

    await tester.enterText(parts.first, '7');
    await tester.pump();
    expect(chosen, DateTime(2026, 6, 18, 7, 30));
    // Not turned into "07" while it is typed.
    expect(tester.widget<TextField>(parts.first).controller!.text, '7');

    await tester.enterText(parts.last, '75');
    await tester.pump();
    expect(chosen, DateTime(2026, 6, 18, 7, 59));

    await tester.tap(find.text('20'));
    await tester.pumpAndSettle();
    expect(chosen, DateTime(2026, 6, 20, 7, 59));
    expect(open, findsOneWidget);
  });

  testWidgets('says that it opens something, and whether it is open', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(themed(picker(value: june18)));
    SemanticsNode node() => tester.getSemantics(find.text('2026-06-18'));
    expect(
      node(),
      isSemantics(
        isButton: true,
        hasExpandedState: true,
        isExpanded: false,
        hasTapAction: true,
      ),
    );
    await tester.tap(trigger);
    await tester.pumpAndSettle();
    expect(node(), isSemantics(isExpanded: true));
    handle.dispose();
  });

  testWidgets('the date is written the way the app writes it', (tester) async {
    await tester.pumpWidget(
      themed(
        RefractionDatePicker(
          value: june18,
          showTime: true,
          formatDate: (date) => '${date.day} juin, ${date.hour} h',
        ),
      ),
    );
    expect(find.text('18 juin, 9 h'), findsOneWidget);

    // Not the words for no date.
    await tester.pumpWidget(
      themed(RefractionDatePicker(formatDate: (date) => 'never')),
    );
    expect(find.text('Select date...'), findsOneWidget);
  });

  testWidgets('opens on the day given as today, in weeks from Monday', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        RefractionDatePicker(
          today: DateTime(2031, 3, 5),
          weekStartsOn: DateTime.monday,
          onChanged: (_) {},
        ),
      ),
    );
    await tester.tap(trigger);
    await tester.pumpAndSettle();
    expect(find.text('March 2031'), findsOneWidget);
    expect(
      tester.getCenter(find.text('Mo')).dx,
      lessThan(tester.getCenter(find.text('Su')).dx),
    );
    // The 5th has the focus: a Wednesday, two days after the week's first.
    await press(tester, LogicalKeyboardKey.home);
    await tester.pumpAndSettle();
    final focused = primaryFocus!.context!;
    final text = tester.widget<Text>(
      find.descendant(
        of: find.byElementPredicate((element) => element == focused),
        matching: find.byType(Text),
      ),
    );
    expect(text.semanticsLabel, 'Monday, March 3, 2031');
  });

  testWidgets('fits a narrow place and a low window', (tester) async {
    tester.view.physicalSize = const Size(400, 260);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      themed(RefractionDatePicker(value: june18, showTime: true), width: 90),
    );
    expect(tester.takeException(), isNull);
    await tester.tap(trigger);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final surface = tester.getRect(find.byType(SingleChildScrollView));
    expect(surface.bottom, lessThanOrEqualTo(260));
    expect(surface.top, greaterThanOrEqualTo(0));
  });
  testWidgets('a wrong date has the outline and the words of an error', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    const own = Color(0xFF123456);
    final colors = RefractionThemeData.minimalLight().colors;
    Widget due({
      bool invalid = false,
      String? error,
      RefractionDatePickerStyle? style,
    }) => themed(
      RefractionField(
        label: 'Due date',
        error: error,
        child: RefractionDatePicker(
          value: june18,
          invalid: invalid,
          style: style,
          onChanged: (_) {},
        ),
      ),
      width: 240,
    );
    SemanticsValidationResult said() =>
        tester.getSemantics(trigger).getSemanticsData().validationResult;

    await tester.pumpWidget(due());
    expect(outline(field(tester)).color, colors.input);
    expect(said(), SemanticsValidationResult.none);
    for (final wrong in [
      due(invalid: true),
      due(error: 'Choose a day after today.'),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(wrong);
      expect(outline(field(tester)).color, colors.destructiveText);
      expect(said(), SemanticsValidationResult.invalid);
    }
    await tester.pumpWidget(
      due(
        invalid: true,
        style: const RefractionDatePickerStyle(invalidColor: own),
      ),
    );
    expect(outline(field(tester)).color, own);
    handle.dispose();
  });

  testWidgets('the app can move the focus to it', (tester) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    await tester.pumpWidget(
      themed(RefractionDatePicker(value: june18, focusNode: node)),
    );
    node.requestFocus();
    await tester.pump();
    await press(tester, LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(open, findsOneWidget);
    await press(tester, LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(node.hasFocus, isTrue);
  });

  testWidgets('a part of the time that is left shows what was taken', (
    tester,
  ) async {
    DateTime? chosen;
    await tester.pumpWidget(
      themed(
        picker(
          value: june18,
          showTime: true,
          onChanged: (date) => chosen = date,
        ),
      ),
    );
    await tester.tap(trigger);
    await tester.pumpAndSettle();
    final parts = find.byType(TextField);
    String shown(Finder part) =>
        tester.widget<TextField>(part).controller!.text;

    // Without hours the ones from before still count, so they are there again.
    await tester.enterText(parts.first, '');
    await tester.pump();
    expect(shown(parts.first), '');
    await tester.tap(parts.last);
    await tester.pump();
    expect(shown(parts.first), '09');

    await tester.enterText(parts.last, '75');
    await tester.pump();
    expect(chosen, DateTime(2026, 6, 18, 9, 59));
    await tester.tap(parts.first);
    await tester.pump();
    expect(shown(parts.last), '59');
  });
}
