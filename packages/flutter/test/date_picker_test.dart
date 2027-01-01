import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/field_frame.dart';

import 'choice_helper.dart';
import 'open_sweep.dart';
import 'theme_sweep.dart';
import 'widget_test_helper.dart';

import 'line_icon_find.dart';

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

      expect(find.text('10/05/2023'), findsOneWidget);
    });

    testWidgets('renders formatted date with time when showTime is true', (
      WidgetTester tester,
    ) async {
      final date = DateTime(2023, 10, 5, 14, 30); // October 5, 2023, 14:30
      await tester.pumpWidget(
        buildTestApp(child: RefractionDatePicker(value: date, showTime: true)),
      );

      expect(find.text('10/05/2023 2:30 PM'), findsOneWidget);
    });

    testWidgets('opens dropdown when tapped', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestApp(child: const RefractionDatePicker()),
      );

      // Dropdown should not be visible initially
      expect(find.text('Su'), findsNothing);

      // Tap trigger
      await tester.tap(findLineIcon(RefractionIcons.calendar));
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
      await tester.tap(findLineIcon(RefractionIcons.calendar));
      await tester.pumpAndSettle();
      expect(find.text('September 2026'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(findLineIcon(RefractionIcons.chevronRight));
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
    });
  });

  final june18 = DateTime(2026, 6, 18, 9, 30);
  final trigger = findLineIcon(RefractionIcons.calendar);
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
    await hover(tester, find.byType(TextField));
    expect(
      outline(field(tester)).color,
      theme.colors.foreground.withValues(alpha: 0.25),
    );
  });

  testWidgets('its month arrows take the names they are given', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      themed(
        const RefractionDatePicker(
          previousMonthLabel: 'Earlier',
          nextMonthLabel: 'Later',
        ),
      ),
    );
    await tester.tap(trigger);
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Earlier'), findsOneWidget);
    expect(find.bySemanticsLabel('Later'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('a press on the label of its field opens it', (tester) async {
    await tester.pumpWidget(
      themed(
        const RefractionField(label: 'Due', child: RefractionDatePicker()),
      ),
    );
    await tester.tap(find.text('Due'));
    await tester.pumpAndSettle();
    expect(open, findsOneWidget);
  });

  testWidgets('works with the keyboard alone', (tester) async {
    DateTime? chosen;
    await tester.pumpWidget(
      themed(picker(value: june18, onChanged: (date) => chosen = date)),
    );
    await press(tester, LogicalKeyboardKey.tab);
    expect(ring(field(tester)), isNotNull);
    // Nothing to take: these are for the form and for the text.
    await press(tester, LogicalKeyboardKey.enter);
    await press(tester, LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(open, findsNothing);

    await press(tester, LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(open, findsOneWidget);

    // The focus is on the chosen day.
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.arrowRight);
    await press(tester, LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(chosen, DateTime(2026, 6, 26));
    expect(open, findsNothing);

    // And back on the field, to open it again.
    await press(tester, LogicalKeyboardKey.arrowDown);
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
    await press(tester, LogicalKeyboardKey.arrowDown);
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
    expect(chosen, DateTime(2026, 8, 1));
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

  testWidgets('the Tab key goes on from the field, and round in the calendar', (
    tester,
  ) async {
    await tester.pumpWidget(themed(picker(value: june18)));
    await tester.tap(trigger, kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(open, findsOneWidget);
    await press(tester, LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(open, findsNothing);
    expect(Focus.of(tester.element(find.text('Next'))).hasFocus, isTrue);

    await tester.tap(trigger);
    await tester.pumpAndSettle();
    for (var i = 0; i < 6; i++) {
      await press(tester, LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(open, findsOneWidget);
    }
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
    final time = find.byType(TextField).last;
    String shown() => tester.widget<TextField>(time).controller!.text;
    expect(shown(), '9:30 AM');
    final typed = tester.widget<EditableText>(find.byType(EditableText).last);
    expect(typed.style.letterSpacing, 0);

    // Not turned into "7:00 AM" while it is typed.
    await tester.tap(time);
    await tester.enterText(time, '7');
    await tester.pump();
    expect(shown(), '7');
    expect(chosen, isNull);

    await tester.tap(find.text('20'));
    await tester.pumpAndSettle();
    expect(chosen, DateTime(2026, 6, 20, 7));
    expect(find.text('06/20/2026 7:00 AM'), findsOneWidget);
    expect(open, findsOneWidget);

    await tester.tap(time);
    await press(tester, LogicalKeyboardKey.arrowUp);
    expect(chosen, DateTime(2026, 6, 20, 7, 15));
    await press(tester, LogicalKeyboardKey.arrowDown);
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(chosen, DateTime(2026, 6, 20, 6, 45));

    await tester.enterText(time, '1830');
    await press(tester, LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(chosen, DateTime(2026, 6, 20, 18, 30));
    expect(open, findsNothing);
  });

  testWidgets('a time that is none is refused, or dropped with Escape', (
    tester,
  ) async {
    final reasons = <RefractionDateInvalidReason?>[];
    await tester.pumpWidget(
      themed(
        RefractionDatePicker(
          initialValue: june18,
          // The example in the refusal is the last day of this day's year.
          today: june18,
          showTime: true,
          onInvalidChanged: reasons.add,
        ),
        width: 320,
      ),
    );
    Future<void> type(String text) async {
      if (open.evaluate().isEmpty) await tester.tap(trigger);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(TextField).last);
      await tester.enterText(find.byType(TextField).last, text);
    }

    await type('later');
    await press(tester, LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('06/18/2026 9:30 AM'), findsOneWidget);
    expect(reasons, isEmpty);

    await type('later');
    await press(tester, LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('06/18/2026 later'), findsOneWidget);
    expect(find.text('Enter a date like 12/31/2026 9:30 AM.'), findsOneWidget);
    expect(reasons, [RefractionDateInvalidReason.unparseable]);

    await type('10');
    await press(tester, LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('06/18/2026 10:00 AM'), findsOneWidget);
    expect(reasons, [RefractionDateInvalidReason.unparseable, null]);
  });

  testWidgets('says what it is, and whether it is open', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(themed(picker(value: june18)));
    SemanticsNode node() =>
        tester.getSemantics(find.byType(EditableText).first);
    expect(
      node(),
      isSemantics(
        value: '06/18/2026',
        isTextField: true,
        hasExpandedState: true,
        isExpanded: false,
      ),
    );
    expect(find.bySemanticsLabel(RegExp('^Date')), findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Choose date')),
      isSemantics(isButton: true, hasTapAction: true),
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
    expect(find.text('MM/DD/YYYY'), findsOneWidget);
  });

  testWidgets('its calendar is a dialog with a table of days', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(themed(picker(value: june18)));
    await tester.tap(trigger);
    await tester.pumpAndSettle();
    Finder role(SemanticsRole role) => find.byWidgetPredicate(
      (widget) => widget is Semantics && widget.properties.role == role,
    );
    expect(role(SemanticsRole.dialog), findsOneWidget);
    expect(role(SemanticsRole.table), findsOneWidget);
    expect(role(SemanticsRole.columnHeader), findsNWidgets(7));
    expect(role(SemanticsRole.cell), findsNWidgets(42));
    expect(tester.takeException(), isNull);
    handle.dispose();
  });

  testWidgets('shows a moment given as UTC as the day it is here', (
    tester,
  ) async {
    final moment = DateTime(2026, 6, 18, 0, 30);
    await tester.pumpWidget(themed(picker(value: moment.toUtc())));
    expect(find.text('06/18/2026'), findsOneWidget);
  });

  testWidgets('takes the focus at once when asked, with the calendar shut', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(const RefractionDatePicker(autofocus: true)),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus,
      isTrue,
    );
    expect(open, findsNothing);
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
    SemanticsValidationResult said() => tester
        .getSemantics(find.byType(EditableText))
        .getSemanticsData()
        .validationResult;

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
    await press(tester, LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(open, findsOneWidget);
    await press(tester, LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(node.hasFocus, isTrue);
  });

  group('typing', () {
    final june = DateTime(2026, 6, 18);
    final input = find.byType(TextField).first;

    /// One that keeps the date itself.
    Future<List<Object?>> show(
      WidgetTester tester, {
      DateTime? initialValue,
      DateTime? minDate,
      DateTime? maxDate,
      bool enabled = true,
      bool readOnly = false,
      List<RefractionDatePreset> presets = const [],
      TextDirection direction = TextDirection.ltr,
      RefractionDatePickerStyle? style,
    }) async {
      final told = <Object?>[];
      await tester.pumpWidget(
        themed(
          direction: direction,
          width: 320,
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RefractionDatePicker(
                initialValue: initialValue,
                today: june,
                minDate: minDate,
                maxDate: maxDate,
                enabled: enabled,
                readOnly: readOnly,
                presets: presets,
                style: style,
                onChanged: told.add,
                onClear: () => told.add('cleared'),
                onInvalidChanged: told.add,
              ),
              TextButton(onPressed: () {}, child: const Text('Save')),
            ],
          ),
        ),
      );
      return told;
    }

    String text(WidgetTester tester) =>
        tester.widget<TextField>(input).controller!.text;

    testWidgets('a date is taken with Enter, and written in full', (
      tester,
    ) async {
      final told = await show(tester);
      await tester.enterText(input, 'dec 24');
      await tester.pump();
      expect(told, isEmpty);
      await press(tester, LogicalKeyboardKey.enter);
      expect(told, [DateTime(2026, 12, 24)]);
      expect(text(tester), '12/24/2026');
      // Once is enough.
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(told, hasLength(1));
    });

    testWidgets('one written in full is taken at once', (tester) async {
      final told = await show(tester);
      await tester.enterText(input, '2026-12-24');
      expect(told, [DateTime(2026, 12, 24)]);
      expect(text(tester), '12/24/2026');
    });

    testWidgets('the open calendar follows', (tester) async {
      await show(tester);
      await tester.tap(trigger, kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(input).focusNode!.hasFocus, isTrue);
      await tester.enterText(input, '9/7');
      await tester.pumpAndSettle();
      expect(find.text('September 2026'), findsOneWidget);
      expect(
        look(drawnBox(tester, find.text('7').first)).color,
        RefractionThemeData.minimalLight().colors.primary,
      );
    });

    testWidgets('what is no date stays, and is refused in words', (
      tester,
    ) async {
      final told = await show(tester, initialValue: june);
      await tester.enterText(input, 'soon');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(text(tester), 'soon');
      expect(told, [RefractionDateInvalidReason.unparseable]);
      expect(find.text('Enter a date like 12/31/2026.'), findsOneWidget);
      expect(
        outline(field(tester)).color,
        RefractionThemeData.minimalLight().colors.destructiveText,
      );

      // Escape goes back to the date.
      await tester.tap(input, kind: PointerDeviceKind.mouse);
      await press(tester, LogicalKeyboardKey.escape);
      await press(tester, LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(text(tester), '06/18/2026');
      expect(told, [RefractionDateInvalidReason.unparseable, null]);
    });

    testWidgets('a day outside the range is refused with its ends', (
      tester,
    ) async {
      final told = await show(
        tester,
        minDate: DateTime(2026, 6, 10, 12),
        maxDate: DateTime(2026, 6, 20),
      );
      await tester.enterText(input, '6/9/2026');
      await press(tester, LogicalKeyboardKey.enter);
      expect(told, [RefractionDateInvalidReason.outOfRange]);
      expect(
        find.text('Choose a date between 06/10/2026 and 06/20/2026.'),
        findsOneWidget,
      );
      await tester.enterText(input, '6/10/2026');
      await press(tester, LogicalKeyboardKey.enter);
      expect(told.last, DateTime(2026, 6, 10));
      expect(find.textContaining('Choose a date'), findsNothing);
    });

    testWidgets('an empty field is no date', (tester) async {
      final told = await show(tester, initialValue: june);
      await tester.enterText(input, '');
      await press(tester, LogicalKeyboardKey.enter);
      expect(told, ['cleared']);
      expect(text(tester), '');
      expect(find.text('MM/DD/YYYY'), findsOneWidget);
    });

    testWidgets('a date that the app does not take is gone again', (
      tester,
    ) async {
      await tester.pumpWidget(
        themed(RefractionDatePicker(value: june, onChanged: (_) {})),
      );
      await tester.enterText(input, '12/24/2026');
      await tester.pumpAndSettle();
      expect(text(tester), '06/18/2026');
    });

    testWidgets('a finger opens the days without a keyboard on the screen', (
      tester,
    ) async {
      await show(tester);
      await tester.tap(input);
      await tester.pumpAndSettle();
      expect(open, findsOneWidget);
      expect(tester.widget<TextField>(input).focusNode!.hasFocus, isFalse);
      expect(tester.widget<TextField>(input).keyboardType, TextInputType.none);

      // Another press is for typing.
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(input);
      await tester.pumpAndSettle();
      expect(open, findsOneWidget);
      expect(tester.widget<TextField>(input).focusNode!.hasFocus, isTrue);
      expect(tester.widget<TextField>(input).keyboardType, TextInputType.text);
    });

    testWidgets('presets are one press, and off outside the range', (
      tester,
    ) async {
      final told = await show(
        tester,
        maxDate: DateTime(2026, 6, 19),
        presets: RefractionDatePreset.defaults(),
      );
      await tester.tap(trigger);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<RefractionButton>(
              find.widgetWithText(RefractionButton, 'Next week'),
            )
            .onPressed,
        isNull,
      );
      await tester.tap(find.text('Tomorrow'));
      await tester.pumpAndSettle();
      expect(told, [DateTime(2026, 6, 19)]);
      expect(open, findsNothing);
    });

    testWidgets('one that can only be read is filled and does not open', (
      tester,
    ) async {
      const own = RefractionDatePickerStyle(
        readOnlyBackground: Color(0xff112233),
      );
      await show(tester, initialValue: june, readOnly: true);
      final theme = RefractionThemeData.minimalLight();
      expect(look(field(tester)).color, theme.colors.muted);
      expect(look(field(tester)).boxShadow, isNull);
      await tester.tap(input);
      await press(tester, LogicalKeyboardKey.arrowDown);
      await tester.tap(trigger, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(open, findsNothing);

      await tester.pumpWidget(const SizedBox());
      await show(tester, initialValue: june, readOnly: true, style: own);
      expect(look(field(tester)).color, own.readOnlyBackground);
    });

    testWidgets('one that is off takes nothing', (tester) async {
      await show(
        tester,
        initialValue: june,
        enabled: false,
        style: const RefractionDatePickerStyle(disabledOpacity: 0.3),
      );
      await tester.tap(trigger, warnIfMissed: false);
      await tester.tap(input, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(open, findsNothing);
      expect(tester.widget<TextField>(input).focusNode!.hasFocus, isFalse);
      expect(
        tester
            .widget<Opacity>(
              find.ancestor(of: input, matching: find.byType(Opacity)).first,
            )
            .opacity,
        0.3,
      );
    });

    testWidgets('is as wide as it is told, and turned round in Arabic', (
      tester,
    ) async {
      await show(tester, direction: TextDirection.rtl);
      expect(tester.getSize(find.byType(FieldFrame)).width, 280);
      expect(
        tester.getCenter(trigger).dx,
        lessThan(tester.getCenter(input).dx),
      );
      await show(tester, style: const RefractionDatePickerStyle(width: 200));
      expect(tester.getSize(find.byType(FieldFrame)).width, 200);
    });
  });

  test('a preset counts from today, and to the next weekday', () {
    final thursday = DateTime(2026, 6, 18, 15);
    DateTime at(RefractionDatePreset preset) => preset.resolve(thursday);
    final [today, tomorrow, nextWeek] = RefractionDatePreset.defaults();
    expect(at(today), DateTime(2026, 6, 18));
    expect(at(tomorrow), DateTime(2026, 6, 19));
    expect(at(nextWeek), DateTime(2026, 6, 22));
    expect(
      at(const RefractionDatePreset(label: '', weekday: DateTime.thursday)),
      DateTime(2026, 6, 25),
    );
    expect(
      at(const RefractionDatePreset(label: '', weekday: 5, days: 7)),
      DateTime(2026, 6, 26),
    );
  });
}
