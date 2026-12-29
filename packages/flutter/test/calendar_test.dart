import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/theme/hsl_color.dart';

import 'choice_helper.dart';
import 'theme_sweep.dart';
import 'widget_test_helper.dart';

import 'line_icon_find.dart';

class TestCalendarWrapper extends StatefulWidget {
  final DateTime? initialMonth;
  final DateTime? minDate;
  final DateTime? maxDate;
  final RefractionCalendarSelectionMode selectionMode;
  final DateTime? initialSelectedDate;
  final ValueChanged<DateTime?>? onDateSelected;
  final List<DateTime>? initialSelectedDates;
  final ValueChanged<List<DateTime>>? onDatesSelected;
  final DateTimeRange? initialSelectedRange;
  final ValueChanged<DateTimeRange?>? onRangeSelected;
  final ValueChanged<DateTime>? onMonthChanged;
  final bool showOutsideDays;
  final Widget Function(BuildContext, DateTime, RefractionCalendarDayState)?
  dayBuilder;
  final List<Widget> Function(BuildContext, DateTime)? eventMarkersBuilder;

  const TestCalendarWrapper({
    super.key,
    this.initialMonth,
    this.minDate,
    this.maxDate,
    this.selectionMode = RefractionCalendarSelectionMode.single,
    this.initialSelectedDate,
    this.onDateSelected,
    this.initialSelectedDates,
    this.onDatesSelected,
    this.initialSelectedRange,
    this.onRangeSelected,
    this.onMonthChanged,
    this.showOutsideDays = true,
    this.dayBuilder,
    this.eventMarkersBuilder,
  });

  @override
  State<TestCalendarWrapper> createState() => _TestCalendarWrapperState();
}

class _TestCalendarWrapperState extends State<TestCalendarWrapper> {
  DateTime? _selectedDate;
  List<DateTime>? _selectedDates;
  DateTimeRange? _selectedRange;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialSelectedDate;
    _selectedDates = widget.initialSelectedDates;
    _selectedRange = widget.initialSelectedRange;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.light(),
        child: Scaffold(
          body: SingleChildScrollView(
            child: RefractionCalendar(
              initialMonth: widget.initialMonth,
              minDate: widget.minDate,
              maxDate: widget.maxDate,
              selectionMode: widget.selectionMode,
              selectedDate: _selectedDate,
              onDateSelected: (d) {
                setState(() => _selectedDate = d);
                widget.onDateSelected?.call(d);
              },
              selectedDates: _selectedDates,
              onDatesSelected: (d) {
                setState(() => _selectedDates = d);
                widget.onDatesSelected?.call(d);
              },
              selectedRange: _selectedRange,
              onRangeSelected: (r) {
                setState(() => _selectedRange = r);
                widget.onRangeSelected?.call(r);
              },
              onMonthChanged: widget.onMonthChanged,
              showOutsideDays: widget.showOutsideDays,
              dayBuilder: widget.dayBuilder,
              eventMarkersBuilder: widget.eventMarkersBuilder,
            ),
          ),
        ),
      ),
    );
  }
}

void main() {
  testWidgets('the month arrows can be named', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.light(),
          child: const Scaffold(
            body: RefractionCalendar(
              previousMonthLabel: 'Earlier',
              nextMonthLabel: 'Later',
            ),
          ),
        ),
      ),
    );
    expect(find.bySemanticsLabel('Earlier'), findsOneWidget);
    expect(find.bySemanticsLabel('Later'), findsOneWidget);
    handle.dispose();
  });

  group('RefractionCalendar Navigation', () {
    testWidgets('renders initial month correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        TestCalendarWrapper(initialMonth: DateTime(2023, 10, 15)),
      );
      expect(find.text('October 2023'), findsOneWidget);
    });

    testWidgets('navigates to next month', (WidgetTester tester) async {
      DateTime? changedMonth;
      await tester.pumpWidget(
        TestCalendarWrapper(
          initialMonth: DateTime(2023, 10, 15),
          onMonthChanged: (m) => changedMonth = m,
        ),
      );

      final nextButton = findLineIcon(RefractionIcons.chevronRight);
      await tester.tap(nextButton);
      await tester.pumpAndSettle();

      expect(find.text('November 2023'), findsOneWidget);
      expect(changedMonth, isNotNull);
      expect(changedMonth!.month, 11);
      expect(changedMonth!.year, 2023);
    });

    testWidgets('navigates to prev month', (WidgetTester tester) async {
      DateTime? changedMonth;
      await tester.pumpWidget(
        TestCalendarWrapper(
          initialMonth: DateTime(2023, 10, 15),
          onMonthChanged: (m) => changedMonth = m,
        ),
      );

      final prevButton = findLineIcon(RefractionIcons.chevronLeft);
      await tester.tap(prevButton);
      await tester.pumpAndSettle();

      expect(find.text('September 2023'), findsOneWidget);
      expect(changedMonth, isNotNull);
      expect(changedMonth!.month, 9);
      expect(changedMonth!.year, 2023);
    });

    for (int i = 1; i <= 12; i++) {
      testWidgets('renders month $i correctly', (WidgetTester tester) async {
        await tester.pumpWidget(
          TestCalendarWrapper(initialMonth: DateTime(2023, i, 15)),
        );
        final monthLabels = [
          'January',
          'February',
          'March',
          'April',
          'May',
          'June',
          'July',
          'August',
          'September',
          'October',
          'November',
          'December',
        ];
        expect(find.text('${monthLabels[i - 1]} 2023'), findsOneWidget);
      });
    }

    testWidgets('respects selectedDate to set initial month', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        TestCalendarWrapper(initialSelectedDate: DateTime(2022, 5, 20)),
      );
      expect(find.text('May 2022'), findsOneWidget);
    });

    testWidgets('shows weekdays', (WidgetTester tester) async {
      await tester.pumpWidget(
        TestCalendarWrapper(initialMonth: DateTime(2023, 10, 15)),
      );
      for (final d in ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa']) {
        expect(find.text(d), findsOneWidget);
      }
    });

    testWidgets('handles leap year correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        TestCalendarWrapper(initialMonth: DateTime(2024, 2, 1)),
      );
      expect(find.text('February 2024'), findsOneWidget);
      expect(find.text('29'), findsWidgets);
    });
  });

  group('RefractionCalendar Single Selection', () {
    testWidgets('selects date when tapped', (WidgetTester tester) async {
      DateTime? selected;
      await tester.pumpWidget(
        TestCalendarWrapper(
          initialMonth: DateTime(2023, 10, 1),
          onDateSelected: (d) => selected = d,
        ),
      );

      final day15 = find.text('15').first;
      await tester.tap(day15);
      await tester.pumpAndSettle();

      expect(selected, isNotNull);
      expect(selected!.year, 2023);
      expect(selected!.month, 10);
      expect(selected!.day, 15);
    });

    testWidgets('unselects date when tapped again', (
      WidgetTester tester,
    ) async {
      DateTime? selected;
      bool called = false;
      await tester.pumpWidget(
        TestCalendarWrapper(
          initialMonth: DateTime(2023, 10, 1),
          initialSelectedDate: DateTime(2023, 10, 15),
          onDateSelected: (d) {
            called = true;
            selected = d;
          },
        ),
      );

      final day15 = find.text('15').first;
      await tester.tap(day15);
      await tester.pumpAndSettle();

      expect(called, isTrue);
      expect(selected, isNull);
    });

    testWidgets('changes selected date when new date tapped', (
      WidgetTester tester,
    ) async {
      DateTime? selected;
      await tester.pumpWidget(
        TestCalendarWrapper(
          initialMonth: DateTime(2023, 10, 1),
          initialSelectedDate: DateTime(2023, 10, 15),
          onDateSelected: (d) => selected = d,
        ),
      );

      final day20 = find.text('20').first;
      await tester.tap(day20);
      await tester.pumpAndSettle();

      expect(selected, isNotNull);
      expect(selected!.day, 20);
    });

    for (int day = 1; day <= 5; day++) {
      testWidgets('selects single day $day', (WidgetTester tester) async {
        DateTime? selected;
        await tester.pumpWidget(
          TestCalendarWrapper(
            initialMonth: DateTime(2023, 10, 1),
            onDateSelected: (d) => selected = d,
          ),
        );
        await tester.tap(find.text('$day').first);
        await tester.pumpAndSettle();
        expect(selected!.day, day);
      });
    }
  });

  group('RefractionCalendar Multiple Selection', () {
    testWidgets('selects multiple dates', (WidgetTester tester) async {
      List<DateTime>? selected;
      await tester.pumpWidget(
        TestCalendarWrapper(
          initialMonth: DateTime(2023, 10, 1),
          selectionMode: RefractionCalendarSelectionMode.multiple,
          initialSelectedDates: const [],
          onDatesSelected: (dates) => selected = dates,
        ),
      );

      await tester.tap(find.text('10').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('15').first);
      await tester.pumpAndSettle();

      expect(selected, isNotNull);
      expect(selected!.length, 2);
      expect(selected![0].day, 10);
      expect(selected![1].day, 15);
    });

    testWidgets('deselects date when already selected', (
      WidgetTester tester,
    ) async {
      List<DateTime>? selected;
      await tester.pumpWidget(
        TestCalendarWrapper(
          initialMonth: DateTime(2023, 10, 1),
          selectionMode: RefractionCalendarSelectionMode.multiple,
          initialSelectedDates: [
            DateTime(2023, 10, 10),
            DateTime(2023, 10, 15),
          ],
          onDatesSelected: (dates) => selected = dates,
        ),
      );

      await tester.tap(find.text('10').first);
      await tester.pumpAndSettle();

      expect(selected!.length, 1);
      expect(selected![0].day, 15);
    });

    testWidgets('can select three dates', (WidgetTester tester) async {
      List<DateTime>? selected;
      await tester.pumpWidget(
        TestCalendarWrapper(
          initialMonth: DateTime(2023, 10, 1),
          selectionMode: RefractionCalendarSelectionMode.multiple,
          initialSelectedDates: const [],
          onDatesSelected: (dates) => selected = dates,
        ),
      );

      await tester.tap(find.text('5').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('15').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('25').first);
      await tester.pumpAndSettle();

      expect(selected!.length, 3);
      expect(selected!.map((d) => d.day).toList(), [5, 15, 25]);
    });

    for (int i = 0; i < 5; i++) {
      testWidgets('deselect multiple date flow $i', (
        WidgetTester tester,
      ) async {
        List<DateTime>? selected;
        await tester.pumpWidget(
          TestCalendarWrapper(
            initialMonth: DateTime(2023, 10, 1),
            selectionMode: RefractionCalendarSelectionMode.multiple,
            initialSelectedDates: [DateTime(2023, 10, i + 1)],
            onDatesSelected: (dates) => selected = dates,
          ),
        );
        await tester.tap(find.text('${i + 1}').first);
        await tester.pumpAndSettle();
        expect(selected!.isEmpty, isTrue);
      });
    }
  });

  group('RefractionCalendar Range Selection', () {
    testWidgets('selects range', (WidgetTester tester) async {
      DateTimeRange? range;
      await tester.pumpWidget(
        TestCalendarWrapper(
          initialMonth: DateTime(2023, 10, 1),
          selectionMode: RefractionCalendarSelectionMode.range,
          onRangeSelected: (r) => range = r,
        ),
      );

      await tester.tap(find.text('10').first); // start
      await tester.pumpAndSettle();
      expect(range, isNotNull);
      expect(range!.start.day, 10);
      expect(range!.end.day, 10); // temporary end

      await tester.tap(find.text('15').first); // end
      await tester.pumpAndSettle();
      expect(range!.start.day, 10);
      expect(range!.end.day, 15);
    });

    testWidgets('selects backwards range correctly', (
      WidgetTester tester,
    ) async {
      DateTimeRange? range;
      await tester.pumpWidget(
        TestCalendarWrapper(
          initialMonth: DateTime(2023, 10, 1),
          selectionMode: RefractionCalendarSelectionMode.range,
          onRangeSelected: (r) => range = r,
        ),
      );

      await tester.tap(find.text('15').first); // start
      await tester.pumpAndSettle();
      await tester.tap(find.text('10').first); // new start
      await tester.pumpAndSettle();

      expect(range!.start.day, 10);
      expect(range!.end.day, 10);
    });

    testWidgets('starts new range if range already selected', (
      WidgetTester tester,
    ) async {
      DateTimeRange? range;
      await tester.pumpWidget(
        TestCalendarWrapper(
          initialMonth: DateTime(2023, 10, 1),
          selectionMode: RefractionCalendarSelectionMode.range,
          initialSelectedRange: DateTimeRange(
            start: DateTime(2023, 10, 10),
            end: DateTime(2023, 10, 15),
          ),
          onRangeSelected: (r) => range = r,
        ),
      );

      await tester.tap(find.text('20').first); // new start
      await tester.pumpAndSettle();

      expect(range!.start.day, 20);
      expect(range!.end.day, 20);
    });

    for (int d = 2; d <= 6; d++) {
      testWidgets('selects range from 1 to $d', (WidgetTester tester) async {
        DateTimeRange? range;
        await tester.pumpWidget(
          TestCalendarWrapper(
            initialMonth: DateTime(2023, 10, 1),
            selectionMode: RefractionCalendarSelectionMode.range,
            onRangeSelected: (r) => range = r,
          ),
        );
        await tester.tap(find.text('1').first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('$d').first);
        await tester.pumpAndSettle();
        expect(range!.start.day, 1);
        expect(range!.end.day, d);
      });
    }
  });

  group('RefractionCalendar None Selection', () {
    testWidgets('does not select when selectionMode is none', (
      WidgetTester tester,
    ) async {
      DateTime? selected;
      await tester.pumpWidget(
        TestCalendarWrapper(
          initialMonth: DateTime(2023, 10, 1),
          selectionMode: RefractionCalendarSelectionMode.none,
          onDateSelected: (d) => selected = d,
        ),
      );

      await tester.tap(find.text('15').first);
      await tester.pumpAndSettle();

      expect(selected, isNull);
    });
  });

  group('RefractionCalendar Bounds and Disabled', () {
    testWidgets('cannot select date before minDate', (
      WidgetTester tester,
    ) async {
      DateTime? selected;
      await tester.pumpWidget(
        TestCalendarWrapper(
          initialMonth: DateTime(2023, 10, 1),
          minDate: DateTime(2023, 10, 10),
          onDateSelected: (d) => selected = d,
        ),
      );

      await tester.tap(find.text('5').first);
      await tester.pumpAndSettle();
      expect(selected, isNull);

      await tester.tap(find.text('15').first);
      await tester.pumpAndSettle();
      expect(selected, isNotNull);
    });

    testWidgets('cannot select date after maxDate', (
      WidgetTester tester,
    ) async {
      DateTime? selected;
      await tester.pumpWidget(
        TestCalendarWrapper(
          initialMonth: DateTime(2023, 10, 1),
          maxDate: DateTime(2023, 10, 20),
          onDateSelected: (d) => selected = d,
        ),
      );

      await tester.tap(find.text('25').first);
      await tester.pumpAndSettle();
      expect(selected, isNull);

      await tester.tap(find.text('15').first);
      await tester.pumpAndSettle();
      expect(selected, isNotNull);
    });

    for (int day = 1; day <= 9; day++) {
      testWidgets('cannot select $day if minDate is 10th', (
        WidgetTester tester,
      ) async {
        DateTime? selected;
        await tester.pumpWidget(
          TestCalendarWrapper(
            initialMonth: DateTime(2023, 10, 1),
            minDate: DateTime(2023, 10, 10),
            onDateSelected: (d) => selected = d,
          ),
        );
        await tester.tap(find.text('$day').first);
        await tester.pumpAndSettle();
        expect(selected, isNull);
      });
    }
  });

  group('RefractionCalendar Outside Days', () {
    testWidgets('shows outside days by default', (WidgetTester tester) async {
      await tester.pumpWidget(
        TestCalendarWrapper(initialMonth: DateTime(2023, 10, 1)),
      );
      expect(find.text('1'), findsNWidgets(2));
    });

    testWidgets('hides outside days when showOutsideDays is false', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        TestCalendarWrapper(
          initialMonth: DateTime(2023, 10, 1),
          showOutsideDays: false,
        ),
      );
      expect(find.text('1'), findsOneWidget);
    });
  });

  group('RefractionCalendar Custom Rendering', () {
    testWidgets('uses dayBuilder to render custom day', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        TestCalendarWrapper(
          initialMonth: DateTime(2023, 10, 1),
          dayBuilder: (context, date, state) {
            return Center(child: Text('D${date.day}'));
          },
        ),
      );

      expect(find.text('D15'), findsOneWidget);
      expect(find.text('15'), findsNothing);
    });

    testWidgets('uses eventMarkersBuilder to render markers', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        TestCalendarWrapper(
          initialMonth: DateTime(2023, 10, 1),
          eventMarkersBuilder: (context, date) {
            if (date.day == 15) {
              return [const Icon(Icons.star, size: 8)];
            }
            return [];
          },
        ),
      );

      expect(find.byIcon(Icons.star), findsOneWidget);
    });

    for (int day = 10; day <= 14; day++) {
      testWidgets('custom builder day $day', (WidgetTester tester) async {
        await tester.pumpWidget(
          TestCalendarWrapper(
            initialMonth: DateTime(2023, 10, 1),
            dayBuilder: (c, d, s) {
              if (d.day == day && d.month == 10) {
                return const Text("CUSTOM_DAY");
              }
              return Text(d.day.toString());
            },
          ),
        );
        expect(find.text('CUSTOM_DAY'), findsOneWidget);
      });
    }
  });

  group('RefractionCalendar Additional Tests', () {
    testWidgets('selects date on edge of month', (WidgetTester tester) async {
      DateTime? selected;
      await tester.pumpWidget(
        TestCalendarWrapper(
          initialMonth: DateTime(2023, 1, 1),
          onDateSelected: (d) => selected = d,
        ),
      );
      await tester.ensureVisible(find.text("31").first);
      await tester.tap(find.text("31").first);
      await tester.pumpAndSettle();
      expect(selected!.day, 31);
    });

    testWidgets('multiple selection can toggle multiple times', (
      WidgetTester tester,
    ) async {
      List<DateTime>? selected;
      await tester.pumpWidget(
        TestCalendarWrapper(
          initialMonth: DateTime(2023, 1, 1),
          selectionMode: RefractionCalendarSelectionMode.multiple,
          initialSelectedDates: const [],
          onDatesSelected: (d) => selected = d,
        ),
      );
      await tester.tap(find.text('15').first);
      await tester.pumpAndSettle();
      expect(selected!.length, 1);
      await tester.tap(find.text('15').first);
      await tester.pumpAndSettle();
      expect(selected!.isEmpty, isTrue);
      await tester.tap(find.text('15').first);
      await tester.pumpAndSettle();
      expect(selected!.length, 1);
    });

    testWidgets('range selection clears on third tap', (
      WidgetTester tester,
    ) async {
      DateTimeRange? range;
      await tester.pumpWidget(
        TestCalendarWrapper(
          initialMonth: DateTime(2023, 1, 1),
          selectionMode: RefractionCalendarSelectionMode.range,
          onRangeSelected: (r) => range = r,
        ),
      );
      await tester.tap(find.text('10').first); // start
      await tester.pumpAndSettle();
      await tester.tap(find.text('20').first); // end
      await tester.pumpAndSettle();
      expect(range!.start.day, 10);
      expect(range!.end.day, 20);

      await tester.tap(find.text('25').first); // start new
      await tester.pumpAndSettle();
      expect(range!.start.day, 25);
      expect(range!.end.day, 25);
    });
  });

  final june = DateTime(2024, 6);

  /// The box that draws the day with this number in June 2024.
  AnimatedContainer day(WidgetTester tester, int number) =>
      drawnBox(tester, find.text('$number').first);

  Color ink(WidgetTester tester, int number) =>
      tester.widget<Text>(find.text('$number').first).style!.color!;

  expectReadableInEveryTheme(
    'a calendar',
    () => Column(
      children: [
        SizedBox(
          width: 300,
          child: RefractionCalendar(
            initialMonth: june,
            selectedDate: DateTime(2024, 6, 12),
          ),
        ),
        SizedBox(
          width: 300,
          child: RefractionCalendar(
            initialMonth: june,
            selectionMode: RefractionCalendarSelectionMode.range,
            selectedRange: DateTimeRange(
              start: DateTime(2024, 6, 11),
              end: DateTime(2024, 6, 20),
            ),
          ),
        ),
      ],
    ),
    size: const Size(900, 900),
  );

  testWidgets('every day is readable in every theme', (tester) async {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, 11);
    final end = DateTime(now.year, now.month, 20);
    for (final MapEntry(key: name, value: data) in themeSweep.entries) {
      await tester.pumpWidget(
        themed(
          RefractionCalendar(
            key: ValueKey(name),
            selectionMode: RefractionCalendarSelectionMode.range,
            selectedRange: DateTimeRange(start: start, end: end),
          ),
          theme: data,
          width: 300,
        ),
      );
      final page = data.colors.card;
      for (final text in find.byType(Text).evaluate()) {
        final words = (text.widget as Text).data!;
        final number = int.tryParse(words);
        if (number == null) continue;
        final box = look(drawnBox(tester, find.byWidget(text.widget)));
        final color = (text.widget as Text).style!.color!;
        final between = number > 11 && number < 20;
        final fill = Color.alphaBlend(
          box.color!,
          between ? Color.alphaBlend(data.colors.accent, page) : page,
        );
        expect(
          ColorMath.contrast(color, fill),
          greaterThanOrEqualTo(4.5),
          reason: '$name, $number',
        );
      }
    }
  });

  testWidgets('its style goes before the theme, and that before the tokens', (
    tester,
  ) async {
    const own = Color(0xff0f766e);
    const app = Color(0xffb45309);
    final theme = RefractionThemeData.minimalLight().copyWith(
      componentStyles: [
        const RefractionCalendarStyle(
          selectedBackground: app,
          selectedForeground: app,
          daySize: 30,
        ),
      ],
    );
    await tester.pumpWidget(
      themed(
        RefractionCalendar(
          initialMonth: june,
          selectedDate: DateTime(2024, 6, 12),
          style: const RefractionCalendarStyle(selectedBackground: own),
        ),
        theme: theme,
        width: 300,
      ),
    );
    expect(look(day(tester, 12)).color, own);
    expect(ink(tester, 12), app);
    expect(ink(tester, 13), theme.colors.cardForeground);
    expect(tester.getSize(find.byWidget(day(tester, 12))), const Size(30, 30));
  });

  testWidgets('lies on a card as wide as its days, unless told otherwise', (
    tester,
  ) async {
    Future<BoxDecoration> surface(
      RefractionCalendarStyle? style, {
      double? width,
    }) async {
      await tester.pumpWidget(
        themed(
          RefractionCalendar(initialMonth: june, style: style),
          width: width,
        ),
      );
      await tester.pumpAndSettle();
      return tester
              .widget<Container>(
                find
                    .descendant(
                      of: find.byType(RefractionCalendar),
                      matching: find.byType(Container),
                    )
                    .first,
              )
              .decoration!
          as BoxDecoration;
    }

    Size size() => tester.getSize(find.byType(RefractionCalendar));

    final theme = RefractionThemeData.minimalLight();
    final bare = await surface(null);
    expect(bare.color, theme.colors.card);
    expect((bare.border! as Border).top.color, theme.colors.border);
    expect(bare.borderRadius, BorderRadius.circular(theme.radiusLg));
    // Seven days of 36 with 2 between them, 12 around them and a line of 1.
    expect(size().width, 7 * 36 + 6 * 2 + 2 * 12 + 2);
    // The month, 4, the weekdays and six weeks.
    expect(
      size().height,
      closeTo(36 + 4 + 28 + 6 * 36 + 5 * 2 + 2 * 12 + 2, 0.5),
    );

    const line = Color(0xff0f766e);
    final drawn = await surface(
      const RefractionCalendarStyle(
        background: Color(0xfff0fdfa),
        borderColor: line,
        borderWidth: 2,
        padding: EdgeInsets.all(20),
        daySize: 30,
        dayGap: 6,
      ),
    );
    expect(drawn.color, const Color(0xfff0fdfa));
    expect((drawn.border! as Border).top.color, line);
    expect(size().width, 7 * 30 + 6 * 6 + 2 * 20 + 4);

    await surface(null, width: 500);
    expect(size().width, 500);
    expect(
      (await surface(const RefractionCalendarStyle(borderWidth: 0))).border,
      isNull,
    );
  });

  testWidgets('its weights and the opacity of a day out of reach can be set', (
    tester,
  ) async {
    FontWeight weight(int number) =>
        tester.widget<Text>(find.text('$number').first).style!.fontWeight!;
    double opacity(int number) => tester
        .widget<Opacity>(
          find.ancestor(
            of: find.text('$number').first,
            matching: find.byType(Opacity),
          ),
        )
        .opacity;
    Future<void> show(RefractionCalendarStyle? style) => tester.pumpWidget(
      themed(
        RefractionCalendar(
          today: DateTime(2024, 6, 10),
          selectedDate: DateTime(2024, 6, 12),
          disabledDates: [DateTime(2024, 6, 14)],
          style: style,
        ),
      ),
    );
    await show(null);
    expect(
      [weight(10), weight(11), weight(12)],
      [FontWeight.w600, FontWeight.w400, FontWeight.w500],
    );
    expect(opacity(14), RefractionThemeData.minimalLight().disabledOpacity);
    await show(
      const RefractionCalendarStyle(
        selectedFontWeight: FontWeight.w800,
        todayFontWeight: FontWeight.w700,
        disabledOpacity: 0.3,
      ),
    );
    expect([weight(10), weight(12)], [FontWeight.w700, FontWeight.w800]);
    expect(opacity(14), 0.3);
  });

  group('keeps what is chosen itself', () {
    List<int> chosen(WidgetTester tester) => [
      for (final node in tester.widgetList<Semantics>(find.byType(Semantics)))
        if (node.properties.selected ?? false)
          int.parse(
            tester
                .widget<Text>(
                  find.descendant(
                    of: find.byWidget(node),
                    matching: find.byType(Text),
                  ),
                )
                .data!,
          ),
    ];
    Future<void> tap(WidgetTester tester, int number) async {
      await tester.tap(find.text('$number').first);
      await tester.pumpAndSettle();
    }

    testWidgets('one day, which another press clears', (tester) async {
      final calls = <DateTime?>[];
      await tester.pumpWidget(
        themed(
          RefractionCalendar(
            initialSelectedDate: DateTime(2024, 6, 12),
            onDateSelected: calls.add,
          ),
        ),
      );
      expect(chosen(tester), [12]);
      await tap(tester, 13);
      expect(chosen(tester), [13]);
      await tap(tester, 13);
      expect(chosen(tester), isEmpty);
      expect(calls, [DateTime(2024, 6, 13), null]);
    });

    testWidgets('one day that must not be missing', (tester) async {
      await tester.pumpWidget(
        themed(
          RefractionCalendar(
            initialSelectedDate: DateTime(2024, 6, 12),
            allowDeselect: false,
          ),
        ),
      );
      await tap(tester, 12);
      expect(chosen(tester), [12]);
    });

    testWidgets('several days', (tester) async {
      await tester.pumpWidget(
        themed(
          RefractionCalendar(
            selectionMode: RefractionCalendarSelectionMode.multiple,
            initialSelectedDates: [DateTime(2024, 6, 12)],
          ),
        ),
      );
      await tap(tester, 20);
      expect(chosen(tester), [12, 20]);
      await tap(tester, 12);
      expect(chosen(tester), [20]);
    });

    testWidgets('a range', (tester) async {
      await tester.pumpWidget(
        themed(
          RefractionCalendar(
            selectionMode: RefractionCalendarSelectionMode.range,
            initialSelectedRange: DateTimeRange(
              start: DateTime(2024, 6, 12),
              end: DateTime(2024, 6, 14),
            ),
          ),
        ),
      );
      expect(chosen(tester), [12, 13, 14]);
      await tap(tester, 18);
      expect(chosen(tester), [18]);
      await tap(tester, 20);
      expect(chosen(tester), [18, 19, 20]);
    });

    testWidgets('until another range comes from outside', (tester) async {
      Widget calendar(int start, int end) => themed(
        RefractionCalendar(
          initialMonth: june,
          selectionMode: RefractionCalendarSelectionMode.range,
          selectedRange: DateTimeRange(
            start: DateTime(2024, 6, start),
            end: DateTime(2024, 6, end),
          ),
        ),
      );
      await tester.pumpWidget(calendar(10, 12));
      await tap(tester, 18);
      expect(chosen(tester), [18]);
      await tester.pumpWidget(calendar(3, 4));
      expect(chosen(tester), [3, 4]);
    });
  });

  testWidgets('shows the month it is given until it is given another', (
    tester,
  ) async {
    final months = <DateTime>[];
    Widget calendar(DateTime month) =>
        themed(RefractionCalendar(month: month, onMonthChanged: months.add));
    await tester.pumpWidget(calendar(june));
    await tester.tap(findLineIcon(RefractionIcons.chevronRight));
    await tester.pumpAndSettle();
    expect(find.text('June 2024'), findsOneWidget);
    expect(months, [DateTime(2024, 7)]);
    await tester.pumpWidget(calendar(DateTime(2024, 7, 20)));
    expect(find.text('July 2024'), findsOneWidget);
  });

  testWidgets('single days cannot be chosen, and the arrow keys skip them', (
    tester,
  ) async {
    final calls = <DateTime?>[];
    await tester.pumpWidget(
      themed(
        RefractionCalendar(
          initialSelectedDate: DateTime(2024, 6, 12),
          disabledDates: [
            for (final day in [13, 14, 19]) DateTime(2024, 6, day, 9),
          ],
          onDateSelected: calls.add,
        ),
      ),
    );
    await tester.tap(find.text('13'));
    expect(calls, isEmpty);
    for (var i = 0; i < 3; i++) {
      await press(tester, LogicalKeyboardKey.tab);
    }
    for (final (key, to) in [
      (LogicalKeyboardKey.arrowRight, 15),
      (LogicalKeyboardKey.arrowLeft, 12),
      (LogicalKeyboardKey.arrowDown, 26),
    ]) {
      await press(tester, key);
      await tester.pumpAndSettle();
      // The last one, for the grid begins with the end of May.
      final box = drawnBox(tester, find.text('$to').last);
      expect(ring(box), isNotNull, reason: '$key');
    }
    // A shortcut of the platform.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await press(tester, LogicalKeyboardKey.arrowUp);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    expect(ring(drawnBox(tester, find.text('26').last)), isNotNull);
  });

  testWidgets('a day that the app draws can be chosen, callback or not', (
    tester,
  ) async {
    final calls = <DateTime?>[];
    Widget calendar({ValueChanged<DateTime?>? onDateSelected}) => themed(
      RefractionCalendar(
        key: UniqueKey(),
        initialMonth: june,
        dayBuilder: (context, date, state) => ColoredBox(
          color: const Color(0xff0f766e),
          child: Text('D${date.day}${state.isSelected ? '!' : ''}'),
        ),
        onDateSelected: onDateSelected,
      ),
      width: 400,
    );
    for (final onDateSelected in [null, calls.add]) {
      await tester.pumpWidget(calendar(onDateSelected: onDateSelected));
      await tester.tap(find.text('D12'));
      await tester.pumpAndSettle();
      expect(find.text('D12!'), findsOneWidget);
    }
    expect(calls, [DateTime(2024, 6, 12)]);
  });

  testWidgets('another first month later on leaves the month that is shown', (
    tester,
  ) async {
    await tester.pumpWidget(themed(RefractionCalendar(initialMonth: june)));
    await tester.pumpWidget(
      themed(RefractionCalendar(initialMonth: DateTime(2025, 1))),
    );
    expect(find.text('June 2024'), findsOneWidget);
  });

  testWidgets('where no day can be chosen, a day is no button', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      themed(
        RefractionCalendar(
          initialMonth: june,
          selectionMode: RefractionCalendarSelectionMode.none,
        ),
      ),
    );
    expect(tester.getSemantics(find.text('15')), isSemantics(isButton: false));
    // And a screen reader has the whole name of a weekday.
    expect(find.bySemanticsLabel('Sunday'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('a day that cannot be chosen shows the not-allowed cursor', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        RefractionCalendar(
          initialMonth: june,
          disabledDates: [DateTime(2024, 6, 14)],
        ),
      ),
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.text('14')));
    await tester.pump();
    expect(
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
      SystemMouseCursors.forbidden,
    );
  });

  testWidgets('a month arrow under the pointer takes the accent text', (
    tester,
  ) async {
    final colors =
        RefractionThemeData.light().colors.copyWith(
              cardForeground: const Color(0xff111111),
              accentForeground: const Color(0xff0f766e),
            )
            as RefractionColors;
    await tester.pumpWidget(
      themed(
        RefractionCalendar(initialMonth: june),
        theme: RefractionThemeData.light().copyWith(colors: colors),
      ),
    );
    final arrow = find.byType(RefractionIcon).first;
    Color? ink() => IconTheme.of(tester.element(arrow)).color;
    expect(ink(), colors.cardForeground);
    await hover(tester, arrow);
    expect(ink(), colors.accentForeground);
  });

  testWidgets('a hovered day of a range can have its own fill', (tester) async {
    const own = Color(0xff0f766e);
    await tester.pumpWidget(
      themed(
        RefractionCalendar(
          selectionMode: RefractionCalendarSelectionMode.range,
          initialSelectedRange: DateTimeRange(
            start: DateTime(2024, 6, 11),
            end: DateTime(2024, 6, 14),
          ),
          style: const RefractionCalendarStyle(hoverRangeBackground: own),
        ),
      ),
    );
    await hover(tester, find.text('12'));
    expect(look(day(tester, 12)).color, own);
  });

  testWidgets('a hover field left out follows the resting one it is set with', (
    tester,
  ) async {
    const own = Color(0xff0f766e);
    const app = Color(0xffb45309);
    const style = RefractionCalendarStyle(selectedBackground: own);
    final merged = style.merge(
      const RefractionCalendarStyle(hoverSelectedBackground: app),
    );
    expect(merged.hoverSelectedBackground, own);
  });

  testWidgets('shows the day under the pointer, but not one it cannot choose', (
    tester,
  ) async {
    final colors = RefractionThemeData.minimalLight().colors;
    await tester.pumpWidget(
      themed(
        RefractionCalendar(
          initialMonth: june,
          minDate: DateTime(2024, 6, 10),
          onDateSelected: (_) {},
        ),
        width: 300,
      ),
    );
    final mouse = await hover(tester, find.text('12'));
    expect(look(day(tester, 12)).color, colors.accent);
    await mouse.moveTo(tester.getCenter(find.text('6').first));
    await tester.pumpAndSettle();
    expect(look(day(tester, 12)).color!.a, 0);
    expect(look(day(tester, 6)).color!.a, 0);
  });

  testWidgets('a band joins both ends of a range, in either direction', (
    tester,
  ) async {
    final accent = RefractionThemeData.minimalLight().colors.accent;
    for (final direction in TextDirection.values) {
      await tester.pumpWidget(
        themed(
          RefractionCalendar(
            initialMonth: june,
            selectionMode: RefractionCalendarSelectionMode.range,
            selectedRange: DateTimeRange(
              start: DateTime(2024, 6, 11),
              end: DateTime(2024, 6, 13),
            ),
          ),
          width: 280,
          direction: direction,
        ),
      );
      final bands = find.byWidgetPredicate(
        (widget) =>
            widget is DecoratedBox &&
            widget.decoration is BoxDecoration &&
            (widget.decoration as BoxDecoration).color == accent &&
            (widget.decoration as BoxDecoration).borderRadius
                is BorderRadiusDirectional,
      );
      expect(bands, findsNWidgets(3));
      final all = [
        for (final band in bands.evaluate())
          tester.getRect(find.byWidget(band.widget)),
      ].reduce((a, b) => a.expandToInclude(b));
      // From the middle of the first day to the middle of the last.
      final from = tester.getCenter(find.byWidget(day(tester, 11))).dx;
      final to = tester.getCenter(find.byWidget(day(tester, 13))).dx;
      expect(all.left, closeTo(from < to ? from : to, 0.01));
      expect(all.right, closeTo(from < to ? to : from, 0.01));
    }
  });

  testWidgets('the first day of a range alone has no band', (tester) async {
    await tester.pumpWidget(
      TestCalendarWrapper(
        initialMonth: june,
        selectionMode: RefractionCalendarSelectionMode.range,
      ),
    );
    await tester.tap(find.text('11'));
    await tester.pumpAndSettle();
    expect(find.byType(FractionallySizedBox), findsNothing);
  });

  testWidgets('the days are one stop, and the arrows move between them', (
    tester,
  ) async {
    DateTime? chosen;
    await tester.pumpWidget(
      themed(
        RefractionCalendar(
          initialMonth: june,
          selectedDate: DateTime(2024, 6, 12),
          maxDate: DateTime(2024, 6, 20),
          onDateSelected: (date) => chosen = date,
        ),
        width: 300,
      ),
    );
    int? focused() {
      for (var number = 1; number <= 30; number++) {
        if (ring(day(tester, number)) != null) return number;
      }
      return null;
    }

    // Past both arrows.
    for (var i = 0; i < 3; i++) {
      await press(tester, LogicalKeyboardKey.tab);
    }
    await tester.pumpAndSettle();
    expect(focused(), 12);
    for (final (key, to) in [
      (LogicalKeyboardKey.arrowRight, 13),
      (LogicalKeyboardKey.arrowDown, 20),
      // The 21st is too late to choose.
      (LogicalKeyboardKey.arrowRight, 20),
      (LogicalKeyboardKey.home, 16),
      (LogicalKeyboardKey.arrowUp, 9),
    ]) {
      await press(tester, key);
      await tester.pumpAndSettle();
      expect(focused(), to, reason: '$key');
    }
    await press(tester, LogicalKeyboardKey.enter);
    expect(chosen, DateTime(2024, 6, 9));
  });

  group('the keys go on into other months', () {
    final months = <DateTime>[];
    setUp(months.clear);

    Future<void> show(
      WidgetTester tester,
      DateTime selected, {
      DateTime? minDate,
      DateTime? maxDate,
      bool showOutsideDays = true,
      TextDirection direction = TextDirection.ltr,
    }) async {
      await tester.pumpWidget(
        themed(
          RefractionCalendar(
            selectedDate: selected,
            minDate: minDate,
            maxDate: maxDate,
            showOutsideDays: showOutsideDays,
            onDateSelected: (_) {},
            onMonthChanged: months.add,
          ),
          direction: direction,
          width: 300,
        ),
      );
      for (var i = 0; i < 3; i++) {
        await press(tester, LogicalKeyboardKey.tab);
      }
      await tester.pumpAndSettle();
    }

    /// Presses [key] and expects the focus, with its ring, on [day].
    Future<void> go(
      WidgetTester tester,
      LogicalKeyboardKey key,
      String day, {
      LogicalKeyboardKey? held,
    }) async {
      if (held != null) await tester.sendKeyDownEvent(held);
      await press(tester, key);
      if (held != null) await tester.sendKeyUpEvent(held);
      await tester.pumpAndSettle();
      final focused = primaryFocus!.context!;
      final text = find.descendant(
        of: find.byElementPredicate((element) => element == focused),
        matching: find.byType(Text),
      );
      final name = tester.widget<Text>(text).semanticsLabel!;
      expect(name, endsWith(day), reason: '$held $key');
      expect(ring(drawnBox(tester, text)), isNotNull, reason: day);
    }

    const left = LogicalKeyboardKey.arrowLeft;
    const right = LogicalKeyboardKey.arrowRight;
    const up = LogicalKeyboardKey.arrowUp;
    const down = LogicalKeyboardKey.arrowDown;
    const home = LogicalKeyboardKey.home;
    const end = LogicalKeyboardKey.end;
    const pageUp = LogicalKeyboardKey.pageUp;
    const pageDown = LogicalKeyboardKey.pageDown;
    const shift = LogicalKeyboardKey.shiftLeft;
    const control = LogicalKeyboardKey.controlLeft;

    testWidgets('by a day, by a week and to the ends of a week', (
      tester,
    ) async {
      await show(tester, DateTime(2024, 6, 29));
      await go(tester, right, 'June 30, 2024');
      await go(tester, right, 'July 1, 2024');
      expect(find.text('July 2024'), findsOneWidget);
      await go(tester, home, 'June 30, 2024');
      await go(tester, end, 'July 6, 2024');
      await go(tester, up, 'June 29, 2024');
      await go(tester, down, 'July 6, 2024');
      await go(tester, left, 'July 5, 2024');
      expect(months, [
        for (final month in [7, 6, 7, 6, 7]) DateTime(2024, month),
      ]);
    });

    testWidgets('by a month and by a year, to its last day if it is shorter', (
      tester,
    ) async {
      await show(tester, DateTime(2024, 1, 31));
      await go(tester, pageDown, 'February 29, 2024');
      await go(tester, pageDown, 'February 28, 2025', held: shift);
      await go(tester, pageUp, 'January 28, 2025');
      await go(tester, pageUp, 'December 28, 2024');
      await go(tester, pageUp, 'December 28, 2023', held: shift);
      await go(tester, home, 'December 1, 2023', held: control);
      await go(tester, end, 'December 31, 2023', held: control);
      await go(tester, right, 'January 1, 2024');
    });

    testWidgets('to a day in the same place of the grid', (tester) async {
      // Both months start on a Wednesday.
      await show(tester, DateTime(2023, 2, 14));
      await go(tester, pageDown, 'March 14, 2023');
      await go(tester, right, 'March 15, 2023');
    });

    testWidgets('no further than the days that can be chosen', (tester) async {
      await show(
        tester,
        DateTime(2024, 6, 18),
        minDate: DateTime(2024, 5, 20),
        maxDate: DateTime(2024, 7, 10, 12),
      );
      await go(tester, pageDown, 'July 10, 2024');
      await go(tester, right, 'July 10, 2024');
      await go(tester, down, 'July 10, 2024');
      await go(tester, end, 'July 10, 2024');
      await go(tester, pageDown, 'July 10, 2024');
      await go(tester, pageDown, 'July 10, 2024', held: shift);
      await go(tester, pageUp, 'June 10, 2024');
      await go(tester, pageUp, 'May 20, 2024');
      await go(tester, home, 'May 20, 2024');
      await go(tester, up, 'May 20, 2024');
      expect(months, hasLength(3));
    });

    testWidgets('from right to left, and without the days around a month', (
      tester,
    ) async {
      await show(
        tester,
        DateTime(2024, 6, 30),
        showOutsideDays: false,
        direction: TextDirection.rtl,
      );
      await go(tester, left, 'July 1, 2024');
      await go(tester, right, 'June 30, 2024');
    });

    testWidgets('and the Tab key comes back to that day', (tester) async {
      await show(tester, DateTime(2024, 6, 30));
      await go(tester, right, 'July 1, 2024');
      await go(tester, right, 'July 2, 2024');
      await tester.sendKeyDownEvent(shift);
      await press(tester, LogicalKeyboardKey.tab);
      await tester.sendKeyUpEvent(shift);
      await go(tester, LogicalKeyboardKey.tab, 'July 2, 2024');
    });

    testWidgets('while an arrow above the days keeps the focus itself', (
      tester,
    ) async {
      await show(tester, DateTime(2024, 6, 30));
      await tester.sendKeyDownEvent(shift);
      await press(tester, LogicalKeyboardKey.tab);
      await tester.sendKeyUpEvent(shift);
      final next = primaryFocus;
      await press(tester, LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text('July 2024'), findsOneWidget);
      expect(primaryFocus, next);
    });
  });

  testWidgets('says the whole date, today and what is selected', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final now = DateTime.now();
    await tester.pumpWidget(
      themed(
        RefractionCalendar(
          selectedDate: DateTime(now.year, now.month, now.day),
          onDateSelected: (_) {},
        ),
        width: 300,
      ),
    );
    final words = const DefaultMaterialLocalizations();
    expect(
      tester.getSemantics(
        find.bySemanticsLabel(
          '${words.formatFullDate(now)}, ${words.currentDateLabel}',
        ),
      ),
      matchesSemantics(
        label: '${words.formatFullDate(now)}, ${words.currentDateLabel}',
        isButton: true,
        isFocusable: true,
        hasSelectedState: true,
        isSelected: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    expect(find.bySemanticsLabel(words.nextMonthTooltip), findsOneWidget);
    handle.dispose();
  });

  group('a week that starts on another day', () {
    Widget calendar(int weekStartsOn) => themed(
      RefractionCalendar(
        initialMonth: june,
        selectedDate: DateTime(2024, 6, 12),
        weekStartsOn: weekStartsOn,
        showOutsideDays: false,
        onDateSelected: (_) {},
      ),
      width: 300,
    );

    testWidgets('has that day first, over its own dates', (tester) async {
      double middle(String text) => tester.getCenter(find.text(text)).dx;
      for (final (start, order) in [
        (DateTime.monday, ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su']),
        (DateTime.saturday, ['Sa', 'Su', 'Mo', 'Tu', 'We', 'Th', 'Fr']),
        (DateTime.sunday, ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa']),
      ]) {
        await tester.pumpWidget(calendar(start));
        await tester.pumpAndSettle();
        for (var i = 1; i < 7; i++) {
          expect(middle(order[i]), greaterThan(middle(order[i - 1])));
        }
        // The 3rd of June 2024 is a Monday, and the 9th a Sunday.
        expect(middle('3'), moreOrLessEquals(middle('Mo'), epsilon: 0.01));
        expect(middle('9'), moreOrLessEquals(middle('Su'), epsilon: 0.01));
      }
    });

    testWidgets('has its ends for Home and End, and keeps the focus on a day', (
      tester,
    ) async {
      await tester.pumpWidget(calendar(DateTime.sunday));
      for (var i = 0; i < 3; i++) {
        await press(tester, LogicalKeyboardKey.tab);
      }
      await press(tester, LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(ring(day(tester, 19)), isNotNull);

      await tester.pumpWidget(calendar(DateTime.monday));
      await tester.pumpAndSettle();
      expect(ring(day(tester, 19)), isNotNull);
      await press(tester, LogicalKeyboardKey.home);
      await tester.pumpAndSettle();
      expect(ring(day(tester, 17)), isNotNull);
      await press(tester, LogicalKeyboardKey.end);
      await tester.pumpAndSettle();
      expect(ring(day(tester, 23)), isNotNull);
    });
  });

  testWidgets('today can be given, and moves on when it changes', (
    tester,
  ) async {
    const words = DefaultMaterialLocalizations();
    Iterable<String> marked() => tester
        .widgetList<Text>(find.byType(Text))
        .map((text) => text.semanticsLabel ?? '')
        .where((label) => label.endsWith(words.currentDateLabel));

    await tester.pumpWidget(
      themed(RefractionCalendar(today: DateTime(2031, 3, 5, 14)), width: 300),
    );
    expect(find.text('March 2031'), findsOneWidget);
    expect(marked().single, startsWith('Wednesday, March 5, 2031'));

    await tester.pumpWidget(
      themed(RefractionCalendar(today: DateTime(2031, 3, 6)), width: 300),
    );
    expect(marked().single, startsWith('Thursday, March 6, 2031'));
  });

  testWidgets('takes its names from the language of the app', (tester) async {
    Future<void> show({List<String>? weekdays, List<String>? months}) =>
        tester.pumpWidget(
          themed(
            Builder(
              builder: (context) => Localizations.override(
                context: context,
                locale: const Locale('fr'),
                delegates: const [_FrenchDelegate()],
                child: RefractionCalendar(
                  initialMonth: june,
                  weekdayLabels: weekdays,
                  monthLabels: months,
                ),
              ),
            ),
            width: 300,
          ),
        );

    await show();
    await tester.pumpAndSettle();
    expect(find.text('juin 2024'), findsOneWidget);
    for (final name in ['L', 'M', 'J', 'V', 'S', 'D']) {
      expect(find.text(name), name == 'M' ? findsNWidgets(2) : findsOneWidget);
    }

    await show(
      weekdays: ['di', 'lu', 'ma', 'me', 'je', 've', 'sa'],
      months: [for (var month = 1; month <= 12; month++) 'M$month'],
    );
    expect(find.text('M6 2024'), findsOneWidget);
    expect(find.text('lu'), findsOneWidget);
  });

  testWidgets('stands still when motion is off', (tester) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: themed(RefractionCalendar(initialMonth: june), width: 300),
      ),
    );
    expect(day(tester, 12).duration, Duration.zero);
  });
}

/// The names a calendar in French shows.
class _French extends DefaultMaterialLocalizations {
  const _French();

  @override
  List<String> get narrowWeekdays => const ['D', 'L', 'M', 'M', 'J', 'V', 'S'];

  @override
  String formatMonthYear(DateTime date) =>
      '${date.month == 6 ? 'juin' : date.month} ${date.year}';
}

class _FrenchDelegate extends LocalizationsDelegate<MaterialLocalizations> {
  const _FrenchDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      SynchronousFuture(const _French());

  @override
  bool shouldReload(_FrenchDelegate old) => false;
}
