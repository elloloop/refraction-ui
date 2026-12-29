import 'dart:ui' show Tristate;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/event_calendar_math.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

typedef _Event = RefractionEventCalendarEvent;
typedef _Range = RefractionEventCalendarRange;
const _day = RefractionEventCalendarView.day;
const _week = RefractionEventCalendarView.week;
const _month = RefractionEventCalendarView.month;

DateTime _utc(int y, [int m = 1, int d = 1]) => DateTime.utc(y, m, d);

CalendarEntry<String> _entry(
  String id,
  int start,
  int end, {
  bool all = false,
}) =>
    CalendarEntry(value: id, id: id, start: start, end: end, markedAllDay: all);

_Event _event(
  String id,
  DateTime start,
  DateTime end, {
  bool allDay = false,
  String? category,
  RefractionEventCalendarColor color = RefractionEventCalendarColor.primary,
}) => _Event(
  id: id,
  title: id,
  start: start,
  end: end,
  allDay: allDay,
  category: category,
  color: color,
);

/// Wednesday 14 October 2026, a quarter past ten.
final _now = DateTime(2026, 10, 14, 10, 15);

/// Some dates as they are written in German.
class _German extends DefaultMaterialLocalizations {
  const _German();

  @override
  List<String> get narrowWeekdays => const ['S', 'M', 'D', 'M', 'D', 'F', 'S'];

  @override
  TimeOfDayFormat timeOfDayFormat({bool alwaysUse24HourFormat = false}) =>
      TimeOfDayFormat.HH_colon_mm;

  @override
  String formatFullDate(DateTime date) =>
      'der ${date.day}.${date.month}.${date.year}';

  @override
  String formatMonthYear(DateTime date) => 'Monat ${date.month} ${date.year}';

  @override
  String formatShortMonthDay(DateTime date) => '${date.day}.${date.month}.';

  @override
  String formatShortDate(DateTime date) =>
      '${date.day}.${date.month}.${date.year}';
}

class _GermanDelegate extends LocalizationsDelegate<MaterialLocalizations> {
  const _GermanDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      SynchronousFuture(const _German());

  @override
  bool shouldReload(_GermanDelegate old) => false;
}

/// The button of the header that goes on or back, by its name.
Finder navButton(String name) => find.byWidgetPredicate(
  (widget) => widget is RefractionIconButton && widget.label == name,
);

void main() {
  group('dates', () {
    test('are counted by the calendar, not by hours', () {
      // Clocks change on these days in Europe and in North America.
      for (final (from, to) in [
        (_utc(2026, 3, 7), _utc(2026, 3, 9)),
        (_utc(2026, 3, 28), _utc(2026, 3, 30)),
        (_utc(2026, 10, 24), _utc(2026, 10, 26)),
        (_utc(2026, 10, 31), _utc(2026, 11, 2)),
      ]) {
        expect(addDays(from, 2), to);
        expect(dayNumber(to) - dayNumber(from), 2);
      }
      expect(calendarDay(DateTime(2026, 3, 29, 23, 59)), _utc(2026, 3, 29));
      expect(addDays(_utc(2026, 12, 31), 1), _utc(2027));
      expect(addDays(_utc(2028, 3), -1), _utc(2028, 2, 29));
      expect(wallMinutes(DateTime(1970, 1, 2, 1, 30)), minutesPerDay + 90);
    });

    test('keep a month step within the month', () {
      expect(addMonths(_utc(2026, 1, 31), 1), _utc(2026, 2, 28));
      expect(addMonths(_utc(2028, 1, 31), 1), _utc(2028, 2, 29));
      expect(addMonths(_utc(2026, 1, 15), -1), _utc(2025, 12, 15));
      expect(addMonths(_utc(2026, 12, 15), 1), _utc(2027, 1, 15));
    });

    test('start weeks on any day', () {
      final wednesday = _utc(2026, 10, 14);
      expect(startOfWeek(wednesday, DateTime.monday), _utc(2026, 10, 12));
      expect(startOfWeek(wednesday, DateTime.sunday), _utc(2026, 10, 11));
      expect(startOfWeek(wednesday, DateTime.wednesday), wednesday);
      expect(startOfWeek(wednesday, DateTime.thursday), _utc(2026, 10, 8));
      expect(startOfWeek(_utc(2027), DateTime.monday), _utc(2026, 12, 28));
    });

    test('cover a month with as many weeks as it needs', () {
      expect(monthWeeks(_utc(2026, 2, 10), DateTime.sunday).length, 4);
      expect(monthWeeks(_utc(2026, 10, 10), DateTime.monday).length, 5);
      final long = monthWeeks(_utc(2026, 8, 10), DateTime.sunday);
      expect(long.length, 6);
      expect(long.first.first, _utc(2026, 7, 26));
      expect(long.last.last, _utc(2026, 9, 5));
    });
  });

  group('layout', () {
    test('ends an event at midnight on the day before', () {
      final late = _entry('a', 23 * 60, minutesPerDay);
      expect((late.firstDay, late.lastDay, late.allDay), (0, 0, false));
      expect(_entry('b', 0, minutesPerDay).allDay, isTrue);
      expect(_entry('c', 60, 0).end, 60);
    });

    test('orders by start, whole days first, longer first, then id', () {
      final all = [
        _entry('later', 600, 660),
        _entry('short', 540, 570),
        _entry('long', 540, 660),
        _entry('b', 540, 570),
        _entry('allDay', 300, 360, all: true),
        _entry('early', 0, 30),
      ]..sort(compareEntries);
      expect(all.map((e) => e.id), [
        'allDay',
        'early',
        'long',
        'b',
        'short',
        'later',
      ]);
    });

    test('sets overlapping events side by side and widens into gaps', () {
      final pieces = timedPieces(
        [
          _entry('a', 0, 180),
          _entry('b', 0, 60),
          _entry('c', 0, 60),
          _entry('d', 90, 120),
          _entry('e', 300, 305),
        ],
        0,
        dayStart: 0,
        dayEnd: minutesPerDay,
      );
      expect(
        {for (final p in pieces) p.entry.id: (p.row, p.span, p.columns)},
        {
          'a': (0, 1, 3),
          'b': (1, 1, 3),
          'c': (2, 1, 3),
          'd': (1, 2, 3),
          'e': (0, 1, 1),
        },
      );
      expect(pieces.last.to, 330);
    });

    test('cuts events to the day and the hours shown', () {
      final over = _entry('a', 23 * 60, minutesPerDay + 60);
      List<CalendarPiece<String>> of(int day) =>
          timedPieces([over], day, dayStart: 0, dayEnd: minutesPerDay);
      expect((of(0).single.from, of(0).single.to), (1380, 1440));
      expect(of(0).single.continuesAfter, isTrue);
      expect((of(1).single.from, of(1).single.to), (0, 60));
      expect(of(1).single.continuesBefore, isTrue);
      expect(of(2), isEmpty);
      expect(timedPieces([over], 0, dayStart: 0, dayEnd: 600), isEmpty);
      expect(dayPieces([over], 1).single.continuesBefore, isTrue);
    });

    test('widens the hours for an event that has no place in them', () {
      (int, int) widen(List<CalendarEntry<String>> entries) =>
          widenHours(entries, 0, 7, dayStart: 9 * 60, dayEnd: 17 * 60);
      expect(widen([]), (9 * 60, 17 * 60));
      expect(widen([_entry('noon', 12 * 60, 13 * 60)]), (9 * 60, 17 * 60));
      expect(widen([_entry('dawn', 6 * 60 + 20, 7 * 60)]), (6 * 60, 17 * 60));
      expect(widen([_entry('dusk', 19 * 60, 20 * 60 + 10)]), (9 * 60, 21 * 60));
      // Cut off, but seen.
      expect(widen([_entry('early', 7 * 60, 10 * 60)]), (9 * 60, 17 * 60));
      // Over midnight, and from the night before the first day.
      expect(widen([_entry('night', 22 * 60, minutesPerDay + 120)]), (
        9 * 60,
        minutesPerDay,
      ));
      expect(widen([_entry('before', -120, 120)]), (0, 17 * 60));
      // On another day, and over whole days.
      final late = 7 * minutesPerDay + 60;
      expect(widen([_entry('later', late, late + 60)]), (9 * 60, 17 * 60));
      expect(widen([_entry('away', 0, 60, all: true)]), (9 * 60, 17 * 60));
    });

    test('gives every day blocks within its hours while it loads', () {
      for (final (from, to) in [(9 * 60, 14 * 60), (0, minutesPerDay)]) {
        for (var i = 0; i < 42; i++) {
          final blocks = placeholderBlocks(i, dayStart: from, dayEnd: to);
          expect(blocks, isNotEmpty);
          for (final (start, end) in blocks) {
            expect(start, greaterThanOrEqualTo(from == 0 ? 8 * 60 : from));
            expect(end, greaterThan(start));
            expect(end, lessThanOrEqualTo(to));
          }
        }
      }
    });

    test('stacks bars over several days', () {
      final bars = allDayPieces(
        [
          _entry('one', minutesPerDay, 2 * minutesPerDay, all: true),
          _entry('long', -minutesPerDay, 3 * minutesPerDay),
          _entry('next', 3 * minutesPerDay, 9 * minutesPerDay),
          _entry('gone', 9 * minutesPerDay, 10 * minutesPerDay),
        ],
        0,
        7,
      );
      expect(
        {for (final b in bars) b.entry.id: (b.firstIndex, b.lastIndex, b.row)},
        {'long': (0, 2, 0), 'one': (1, 1, 1), 'next': (3, 6, 0)},
      );
      expect(bars.first.continuesBefore, isTrue);
      expect(bars.last.continuesAfter, isTrue);
    });

    test('puts the longer of two bars from the same day first', () {
      final bars = allDayPieces(
        [
          _entry('short', 0, minutesPerDay, all: true),
          _entry('long', 0, 3 * minutesPerDay, all: true),
        ],
        0,
        7,
      );
      expect(
        {for (final b in bars) b.entry.id: b.row},
        {'long': 0, 'short': 1},
      );
    });

    test('gives a row to "more" when a cell is full', () {
      expect(visibleInCell(3, 3), 3);
      expect(visibleInCell(4, 3), 2);
      expect(visibleInCell(2, 1), 0);
    });
  });

  expectReadableInEveryTheme('every view and colour', () {
    final events = [
      for (final (i, color) in RefractionEventCalendarColor.values.indexed)
        _event(
          'Event $i',
          DateTime(2026, 10, 11 + i % 7, 8 + i ~/ 7),
          DateTime(2026, 10, 11 + i % 7, 9 + i ~/ 7),
          category: 'Team',
          color: color,
        ),
      for (var i = 0; i < 5; i++)
        _event(
          'Busy $i',
          DateTime(2026, 10, 20, 9 + i),
          DateTime(2026, 10, 20, 9 + i, 30),
        ),
      _event(
        'Trip',
        DateTime(2026, 10, 12),
        DateTime(2026, 10, 19),
        allDay: true,
        color: RefractionEventCalendarColor.secondary,
      ),
    ];
    return Column(
      spacing: 16,
      children: [
        for (final view in RefractionEventCalendarView.values)
          RefractionEventCalendar(
            now: _now,
            events: events,
            initialView: view,
            dayStartHour: 8,
            dayEndHour: 12,
            onCreate: (_) {},
            onSelectEvent: (_) {},
          ),
      ],
    );
  }, size: const Size(1000, 1700));

  group('style', () {
    const red = Color(0xffb91c1c);
    const green = Color(0xff15803d);
    const blue = Color(0xff1d4ed8);

    BoxDecoration surface(WidgetTester tester) =>
        tester
                .widget<Container>(
                  find
                      .descendant(
                        of: find.byType(RefractionEventCalendar),
                        matching: find.byType(Container),
                      )
                      .first,
                )
                .decoration!
            as BoxDecoration;

    BoxDecoration block(WidgetTester tester, String title) =>
        tester
                .widget<Container>(
                  find
                      .ancestor(
                        of: find.text(title),
                        matching: find.byType(Container),
                      )
                      .first,
                )
                .decoration!
            as BoxDecoration;

    Widget calendar([RefractionEventCalendarStyle? style]) =>
        RefractionEventCalendar(
          now: _now,
          events: [
            _event(
              'Review',
              DateTime(2026, 10, 14, 9),
              DateTime(2026, 10, 14, 10),
            ),
            _event(
              'Lunch',
              DateTime(2026, 10, 14, 11),
              DateTime(2026, 10, 14, 12),
              color: RefractionEventCalendarColor.muted,
            ),
          ],
          dayStartHour: 8,
          dayEndHour: 13,
          style: style,
        );

    /// The dashed lines between the hours.
    Finder dashes() => find.byWidgetPredicate(
      (widget) =>
          widget is CustomPaint &&
          '${widget.painter.runtimeType}' == '_DashedLinePainter',
    );

    void tall(WidgetTester tester) {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(800, 1200);
      addTearDown(tester.view.reset);
    }

    testWidgets('takes its own first, then the theme\'s, then the tokens', (
      tester,
    ) async {
      final plain = RefractionThemeData.minimalLight();
      final theme = plain.copyWith(
        componentStyles: const [
          RefractionEventCalendarStyle(
            background: red,
            borderRadius: BorderRadius.zero,
            events: {
              RefractionEventCalendarColor.primary:
                  RefractionEventCalendarEventStyle(background: green),
              RefractionEventCalendarColor.muted:
                  RefractionEventCalendarEventStyle(background: green),
            },
          ),
        ],
      );
      await tester.pumpWidget(themed(calendar(), theme: plain));
      expect(surface(tester).color, plain.colors.background);
      expect(
        surface(tester).borderRadius,
        BorderRadius.circular(plain.radiusLg),
      );
      expect(block(tester, 'Review').color, plain.colors.primary);
      expect(
        tester.widget<Text>(find.text('Review')).style!.color,
        plain.colors.primaryForeground,
      );

      await tester.pumpWidget(themed(calendar(), theme: theme));
      expect(surface(tester).color, red);
      expect(surface(tester).borderRadius, BorderRadius.zero);
      expect(block(tester, 'Review').color, green);

      await tester.pumpWidget(
        themed(
          calendar(
            const RefractionEventCalendarStyle(
              background: blue,
              events: {
                RefractionEventCalendarColor.primary:
                    RefractionEventCalendarEventStyle(background: blue),
              },
            ),
          ),
          theme: theme,
        ),
      );
      expect(surface(tester).color, blue);
      expect(surface(tester).borderRadius, BorderRadius.zero);
      expect(block(tester, 'Review').color, blue);
      expect(block(tester, 'Lunch').color, green);
    });

    testWidgets('follows the theme where it says nothing', (tester) async {
      final theme = RefractionThemeData.minimalLight();
      await tester.pumpWidget(themed(calendar(), theme: theme));
      final title = tester.widget<Text>(find.text('Oct 11 – 17, 2026')).style!;
      expect(title.fontSize, theme.resolvedTypography.title.fontSize! * 0.8);
      expect(title.color, theme.colors.foreground);
      expect(
        tester.widget<Text>(find.text('Review')).style!.fontWeight,
        FontWeight.w500,
      );
      expect(
        tester.widget<ColoredBox>(find.byKey(const ValueKey('now'))).color,
        theme.colors.destructiveText,
      );
      // A dashed line at each half hour, a whole one at each hour.
      expect(
        tester.renderObject(dashes().first),
        paints..rect(color: theme.colors.border.withValues(alpha: 0.5)),
      );
      expect(dashes(), findsNWidgets(7 * 5));
    });

    testWidgets('colors its lines, its texts and what stands for events', (
      tester,
    ) async {
      await tester.pumpWidget(
        themed(
          RefractionEventCalendar(
            now: _now,
            events: const [],
            loading: true,
            dayStartHour: 8,
            dayEndHour: 12,
            style: const RefractionEventCalendarStyle(
              foreground: red,
              halfHourLineColor: green,
              loadingColor: blue,
            ),
          ),
        ),
      );
      expect(
        tester.widget<Text>(find.text('Oct 11 – 17, 2026')).style!.color,
        red,
      );
      // A day that is not today stays muted, as in a web page.
      expect(
        tester.widget<Text>(find.text('16')).style!.color,
        RefractionThemeData.minimalLight().colors.mutedForeground,
      );
      expect(tester.renderObject(dashes().first), paints..rect(color: green));
      expect(
        tester
            .widget<RefractionSkeleton>(find.byType(RefractionSkeleton).first)
            .style!
            .color,
        blue,
      );
    });

    testWidgets('colors the bar of an event, and what the mouse does to it', (
      tester,
    ) async {
      await tester.pumpWidget(
        themed(
          RefractionEventCalendar(
            now: _now,
            events: [
              _event(
                'Review',
                DateTime(2026, 10, 14, 9),
                DateTime(2026, 10, 14, 10),
              ),
            ],
            dayStartHour: 8,
            dayEndHour: 12,
            onSelectEvent: (_) {},
            style: const RefractionEventCalendarStyle(
              eventBarColor: green,
              eventHoverTint: blue,
            ),
          ),
        ),
      );
      final bar = tester.widget<DecoratedBox>(
        find.descendant(
          of: find.byWidgetPredicate(
            (widget) =>
                widget is Semantics &&
                (widget.properties.label ?? '').startsWith('Review'),
          ),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is DecoratedBox && widget.decoration is ShapeDecoration,
          ),
        ),
      );
      expect((bar.decoration as ShapeDecoration).color, green);
      final mouse = await hover(tester, find.text('Review'));
      expect(block(tester, 'Review').color, blue);
      await mouse.removePointer();
    });

    testWidgets('draws a new event with a dashed outline', (tester) async {
      final theme = RefractionThemeData.minimalLight();
      Future<void> drawn(
        RefractionEventCalendarStyle? style, {
        required Color outline,
        required Color fill,
      }) async {
        await tester.pumpWidget(
          themed(
            theme: theme,
            RefractionEventCalendar(
              now: _now,
              events: const [],
              dayStartHour: 8,
              dayEndHour: 12,
              onCreate: (_) {},
              style: style,
            ),
          ),
        );
        final mouse = await tester.startGesture(
          tester.getCenter(find.text('9:00 AM')) + const Offset(80, 10),
          kind: PointerDeviceKind.mouse,
        );
        await mouse.moveBy(const Offset(0, 60));
        await tester.pump();
        expect(
          tester.renderObject(find.byKey(const ValueKey('preview'))),
          paints
            ..rrect(color: fill)
            ..path(color: outline, style: PaintingStyle.stroke),
        );
        await mouse.cancel();
        await tester.pumpAndSettle();
      }

      await drawn(
        null,
        outline: theme.colors.primary,
        fill: theme.colors.primary.withValues(alpha: 0.1),
      );
      await drawn(
        const RefractionEventCalendarStyle(
          previewColor: red,
          previewBackground: green,
        ),
        outline: red,
        fill: green,
      );
    });

    testWidgets('sets how high the hours are that scroll', (tester) async {
      tall(tester);
      Future<double> high({double? height, double? max}) async {
        await tester.pumpWidget(
          themed(
            RefractionEventCalendar(
              now: _now,
              events: const [],
              height: height,
              style: RefractionEventCalendarStyle(gridMaxHeight: max),
            ),
          ),
        );
        return tester.getSize(find.byType(RefractionEventCalendar)).height;
      }

      final plain = await high();
      expect(await high(height: 300), plain - 260);
      expect(await high(max: 300), plain - 260);
      expect(await high(height: 400, max: 300), plain - 160);
    });

    testWidgets('sets the least width of a day in a week', (tester) async {
      Future<double> day(RefractionEventCalendarStyle? style) async {
        await tester.pumpWidget(themed(calendar(style), width: 320));
        return tester.getCenter(find.text('13')).dx -
            tester.getCenter(find.text('12')).dx;
      }

      expect(await day(null), 72);
      expect(await day(const RefractionEventCalendarStyle(dayWidth: 100)), 100);
    });

    testWidgets('makes a week of a month as high as its fullest day', (
      tester,
    ) async {
      tall(tester);
      Future<List<double>> weeks(RefractionEventCalendarStyle? style) async {
        await tester.pumpWidget(
          themed(
            RefractionEventCalendar(
              now: _now,
              initialView: _month,
              style: style,
              onCreate: (_) {},
              events: [
                for (var i = 0; i < 2; i++)
                  _event(
                    'Review $i',
                    DateTime(2026, 10, 14, 9),
                    DateTime(2026, 10, 14, 10),
                  ),
              ],
            ),
          ),
        );
        double top(String day) => tester.getTopLeft(find.text(day)).dy;
        return [
          top('14') - top('7'),
          top('21') - top('14'),
          top('25') - top('21'),
        ];
      }

      // A line, 4 above the number, 28 of it, 2 and 24 for each row, 4 below.
      expect(await weeks(null), [115, 115, 115]);
      expect(await weeks(const RefractionEventCalendarStyle(dayHeight: 60)), [
        60,
        89,
        60,
      ]);
    });

    testWidgets('sets how high an hour is', (tester) async {
      Future<double> hour(RefractionEventCalendarStyle? style) async {
        await tester.pumpWidget(themed(calendar(style)));
        return tester.getTopLeft(find.text('10:00 AM')).dy -
            tester.getTopLeft(find.text('9:00 AM')).dy;
      }

      expect(await hour(null), 64);
      expect(
        await hour(const RefractionEventCalendarStyle(hourHeight: 80)),
        80,
      );
    });
  });

  testWidgets('sets the name of an hour level with its line', (tester) async {
    await tester.pumpWidget(
      themed(
        RefractionEventCalendar(
          now: _now,
          events: [
            _event(
              'Review',
              DateTime(2026, 10, 14, 9),
              DateTime(2026, 10, 14, 10),
            ),
          ],
          dayStartHour: 8,
          dayEndHour: 12,
        ),
      ),
    );
    final event = tester.getRect(
      find
          .ancestor(of: find.text('Review'), matching: find.byType(Container))
          .first,
    );
    expect(tester.getCenter(find.text('9:00 AM')).dy, closeTo(event.top, 1.5));
    // The first one is not cut off.
    expect(
      tester.getRect(find.text('8:00 AM')).top,
      greaterThan(tester.getRect(find.text('All day')).bottom),
    );
  });

  testWidgets('gives a short event one line and a long one two', (
    tester,
  ) async {
    await tester.pumpWidget(
      themed(
        RefractionEventCalendar(
          now: _now,
          initialView: _day,
          events: [
            _event(
              'Sync',
              DateTime(2026, 10, 14, 8),
              DateTime(2026, 10, 14, 8, 30),
            ),
            _event(
              'Review',
              DateTime(2026, 10, 14, 9),
              DateTime(2026, 10, 14, 10),
            ),
          ],
          dayStartHour: 8,
          dayEndHour: 12,
        ),
      ),
    );
    expect(
      tester.getCenter(find.text('8:00 AM – 8:30 AM')).dy,
      tester.getCenter(find.text('Sync')).dy,
    );
    expect(
      tester.getRect(find.text('9:00 AM – 10:00 AM')).top,
      greaterThanOrEqualTo(tester.getRect(find.text('Review')).bottom),
    );
  });

  testWidgets('lights up empty time under the mouse, where it can be pressed', (
    tester,
  ) async {
    final theme = RefractionThemeData.minimalLight();
    Future<Color?> lit({required bool create}) async {
      await tester.pumpWidget(
        themed(
          theme: theme,
          RefractionEventCalendar(
            key: ValueKey(create),
            now: _now,
            events: const [],
            dayStartHour: 8,
            dayEndHour: 12,
            onCreate: create ? (_) {} : null,
          ),
        ),
      );
      final slot = find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.label == 'Thursday, October 15, 2026, 9:00 AM',
      );
      final mouse = await hover(tester, slot);
      final color = tester
          .widget<Container>(
            find.descendant(of: slot, matching: find.byType(Container)).last,
          )
          .color;
      await mouse.removePointer();
      return color;
    }

    expect(await lit(create: true), theme.colors.muted.withValues(alpha: 0.5));
    expect(await lit(create: false), isNull);
  });

  test('ranges compare by value', () {
    final a = _Range(start: _now, end: _now);
    expect(a, _Range(start: _now, end: _now));
    expect(a.hashCode, _Range(start: _now, end: _now).hashCode);
    expect(a, isNot(_Range(start: _now, end: _now, allDay: true)));
    expect('$a', contains('2026'));
  });

  group('widget', () {
    late List<_Range> created;
    late List<String> selected;
    late List<(String, Rect)> areas;
    late List<DateTime> dates;
    late List<RefractionEventCalendarView> views;

    setUp(() {
      created = [];
      selected = [];
      areas = [];
      dates = [];
      views = [];
      // Tall enough for six weeks of a month.
      TestWidgetsFlutterBinding.instance.platformDispatcher.views.first
        ..devicePixelRatio = 1
        ..physicalSize = const Size(800, 1200);
    });

    tearDown(() {
      TestWidgetsFlutterBinding.instance.platformDispatcher.views.first
        ..resetDevicePixelRatio()
        ..resetPhysicalSize();
    });

    Widget calendar({
      RefractionEventCalendarView view = _week,
      RefractionEventCalendarView? controlledView,
      DateTime? date,
      DateTime? initialDate,
      DateTime? now,
      List<_Event> events = const [],
      bool create = true,
      bool select = true,
      bool loading = false,
      TextDirection direction = TextDirection.ltr,
      double width = 760,
      double scale = 1,
      int from = 8,
      int to = 14,
      int slot = 30,
    }) => MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.minimalLight(),
        child: Directionality(
          textDirection: direction,
          child: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(scale)),
              child: Scaffold(
                body: SingleChildScrollView(
                  child: Center(
                    child: SizedBox(
                      width: width,
                      child: RefractionEventCalendar(
                        now: now ?? _now,
                        events: events,
                        initialView: view,
                        view: controlledView,
                        date: date,
                        initialDate: initialDate,
                        dayStartHour: from,
                        dayEndHour: to,
                        slotMinutes: slot,
                        height: 500,
                        onViewChanged: views.add,
                        onDateChanged: dates.add,
                        onCreate: create ? created.add : null,
                        onSelectEvent: select
                            ? (e) => selected.add(e.id)
                            : null,
                        onSelectEventAt: select
                            ? (e, area) => areas.add((e.id, area))
                            : null,
                        loading: loading,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    /// The title of the event that has the focus, or null.
    String? focused(WidgetTester tester) {
      final context = FocusManager.instance.primaryFocus!.context! as Element;
      final texts = find.descendant(
        of: find.byElementPredicate((element) => element == context),
        matching: find.byType(Text),
      );
      return context.widget is Focus && texts.evaluate().isNotEmpty
          ? tester.widget<Text>(texts.first).data
          : null;
    }

    Finder cell(String label) => find.byWidgetPredicate(
      (w) => w is Semantics && w.properties.label == label,
    );

    Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
    }

    String slotName(int day, String time) =>
        '${const ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'][day - 11]}, '
        'October $day, 2026${day == 14 ? ', Today' : ''}, $time';

    String monthName(String day, [int events = 0]) =>
        '$day, ${events == 0
            ? 'No events'
            : events == 1
            ? '1 event'
            : '$events events'}';

    final events = [
      _event(
        'Review',
        DateTime(2026, 10, 14, 9),
        DateTime(2026, 10, 14, 10),
        category: 'Work',
      ),
      _event(
        'Trip',
        DateTime(2026, 10, 12),
        DateTime(2026, 10, 14),
        allDay: true,
      ),
      _event('Night', DateTime(2026, 10, 13, 13), DateTime(2026, 10, 14, 9)),
      _event('Holiday', _now, _now, allDay: true),
    ];

    testWidgets('without a handler are read and cannot be pressed', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        calendar(
          select: false,
          view: _month,
          events: [
            _event(
              'Review',
              DateTime(2026, 10, 14, 9),
              DateTime(2026, 10, 14, 10),
            ),
          ],
        ),
      );
      final node = tester.getSemantics(
        cell('Review, 9:00 AM – 10:00 AM, Wednesday, October 14, 2026'),
      );
      // A button that is turned off, so that it can still be reached.
      expect(node.flagsCollection.isButton, isTrue);
      expect(node.flagsCollection.isEnabled, Tristate.isFalse);
      await tester.tap(find.text('Review'));
      await tester.pumpAndSettle();
      expect(created, isEmpty);
      semantics.dispose();
    });

    testWidgets('names the period in each view and pages through', (
      tester,
    ) async {
      await tester.pumpWidget(calendar());
      expect(find.text('Oct 11 – 17, 2026'), findsOneWidget);
      // Today and the arrows share a line.
      expect(
        tester.getCenter(navButton('Next week')).dy,
        tester.getCenter(find.text('Today')).dy,
      );
      await tester.tap(navButton('Next week'));
      await tester.pumpAndSettle();
      expect(find.text('Oct 18 – 24, 2026'), findsOneWidget);
      expect(dates.last, DateTime(2026, 10, 21));
      await tester.tap(find.text('Today'));
      await tester.pumpAndSettle();
      expect(dates.last, DateTime(2026, 10, 14));

      await tester.tap(find.text('Day'));
      await tester.pumpAndSettle();
      expect(views, [_day]);
      expect(find.text('Wednesday, October 14, 2026'), findsOneWidget);
      await tester.tap(navButton('Previous day'));
      await tester.pumpAndSettle();
      expect(find.text('Tuesday, October 13, 2026'), findsOneWidget);

      await tester.tap(find.text('Month'));
      await tester.pumpAndSettle();
      expect(find.text('October 2026'), findsOneWidget);
      await tester.tap(navButton('Next month'));
      await tester.pumpAndSettle();
      expect(find.text('November 2026'), findsOneWidget);
    });

    testWidgets('writes weeks across months and years', (tester) async {
      await tester.pumpWidget(calendar(date: DateTime(2026, 9, 30)));
      expect(find.text('Sep 27 – Oct 3, 2026'), findsOneWidget);
      await tester.pumpWidget(calendar(date: DateTime(2026, 12, 30)));
      expect(find.text('Dec 27, 2026 – Jan 2, 2027'), findsOneWidget);
    });

    testWidgets('leaves a given view and date to their owner', (tester) async {
      await tester.pumpWidget(
        calendar(controlledView: _week, date: DateTime(2026, 10, 14)),
      );
      await tester.tap(navButton('Next week'));
      await tester.tap(find.text('Month'));
      await tester.pumpAndSettle();
      expect(views, [_month]);
      expect(dates, [DateTime(2026, 10, 21)]);
      expect(find.text('Oct 11 – 17, 2026'), findsOneWidget);
    });

    testWidgets('shows events with their time and presses them', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(calendar(events: events));
      await tester.pumpAndSettle();
      for (final label in [
        'Review, 9:00 AM – 10:00 AM, Wednesday, October 14, 2026, Work',
        'Trip, All day, Oct 12 – Oct 13',
        'Holiday, All day, Wednesday, October 14, 2026',
      ]) {
        expect(find.bySemanticsLabel(label), findsOneWidget, reason: label);
      }
      // A timed event over midnight is drawn on each day.
      expect(
        find.bySemanticsLabel('Night, Oct 13, 1:00 PM – Oct 14, 9:00 AM'),
        findsNWidgets(2),
      );
      expect(find.text('9:00 AM – 10:00 AM · Work'), findsOneWidget);
      expect(
        tester.getSemantics(find.text('Review')),
        isSemantics(isButton: true, hasTapAction: true),
      );
      await tester.tap(find.text('Review'));
      expect(selected, ['Review']);
      expect(created, isEmpty);
      semantics.dispose();
    });

    testWidgets('says where the event is that was pressed', (tester) async {
      for (final view in [_week, _month]) {
        await tester.pumpWidget(calendar(events: events, controlledView: view));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Review'));
        final (id, area) = areas.removeLast();
        expect(id, 'Review');
        expect(
          area,
          rectMoreOrLessEquals(
            tester.getRect(
              cell(
                'Review, 9:00 AM – 10:00 AM, Wednesday, October 14, 2026, Work',
              ),
            ),
            epsilon: 0.01,
          ),
          reason: '$view',
        );
      }
    });

    testWidgets('shows the hours of an event outside those asked for', (
      tester,
    ) async {
      final late = _event(
        'Release',
        DateTime(2026, 10, 14, 20),
        DateTime(2026, 10, 14, 21, 30),
      );
      await tester.pumpWidget(calendar(events: [...events, late]));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Release'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Release'));
      expect(selected, ['Release']);
      expect(cell(slotName(14, '9:30 PM')), findsOneWidget);
      expect(cell(slotName(14, '10:00 PM')), findsNothing);

      // The keyboard's place comes back into the hours of a week without it.
      await tester.tap(cell(slotName(15, '9:00 PM')));
      await tester.pumpAndSettle();
      await press(tester, LogicalKeyboardKey.pageDown);
      expect(cell('Thursday, October 22, 2026, 9:00 PM'), findsNothing);
      await press(tester, LogicalKeyboardKey.enter);
      expect(created.last.start, DateTime(2026, 10, 22, 13, 30));
    });

    testWidgets('has blocks in place of events while they load', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      for (final view in RefractionEventCalendarView.values) {
        await tester.pumpWidget(calendar(controlledView: view));
        final size = tester.getSize(find.byType(RefractionEventCalendar));
        expect(find.byType(RefractionSkeleton), findsNothing);
        await tester.pumpWidget(calendar(controlledView: view, loading: true));
        await tester.pump();
        expect(find.byType(RefractionSkeleton), findsWidgets);
        expect(tester.getSize(find.byType(RefractionEventCalendar)), size);
        expect(find.bySemanticsLabel('Loading…'), findsOneWidget);
        // Those of another week do not count, those of this one do.
        await tester.pumpWidget(
          calendar(
            controlledView: view,
            loading: true,
            events: [
              _event('Far', DateTime(2027, 1, 4), DateTime(2027, 1, 4, 1)),
            ],
          ),
        );
        expect(find.byType(RefractionSkeleton), findsWidgets);
        await tester.pumpWidget(
          calendar(controlledView: view, loading: true, events: events),
        );
        expect(find.byType(RefractionSkeleton), findsNothing);
        expect(find.text('Review'), findsOneWidget);
      }
      semantics.dispose();
    });

    testWidgets('does not say that a day has no events before it knows', (
      tester,
    ) async {
      await tester.pumpWidget(calendar(view: _month, loading: true));
      expect(cell('Friday, October 30, 2026'), findsOneWidget);
      expect(cell(monthName('Friday, October 30, 2026')), findsNothing);
      // An empty day can still be pressed.
      await tester.tap(cell('Friday, October 30, 2026'));
      expect(created.single.start, DateTime(2026, 10, 30));
    });

    testWidgets('marks the current time and today', (tester) async {
      await tester.pumpWidget(calendar());
      expect(find.byKey(const ValueKey('now')), findsOneWidget);
      await tester.pumpWidget(calendar(date: DateTime(2026, 11, 4)));
      expect(find.byKey(const ValueKey('now')), findsNothing);
      await tester.pumpWidget(calendar(now: DateTime(2026, 10, 14, 20)));
      expect(find.byKey(const ValueKey('now')), findsNothing);
    });

    testWidgets('opens the hours at the current time', (tester) async {
      await tester.pumpWidget(calendar(from: 0, to: 24));
      await tester.pumpAndSettle();
      final line = tester.getTopLeft(find.byKey(const ValueKey('now'))).dy;
      final view = tester.getRect(
        find
            .ancestor(
              of: find.byKey(const ValueKey('now')),
              matching: find.byWidgetPredicate(
                (widget) =>
                    widget is SingleChildScrollView &&
                    widget.scrollDirection == Axis.vertical,
              ),
            )
            .first,
      );
      expect(line, closeTo(view.top + view.height / 3, 2));
    });

    testWidgets('asks for a new event where time is pressed', (tester) async {
      await tester.pumpWidget(calendar());
      await tester.tap(cell(slotName(15, '11:00 AM')));
      await tester.pumpAndSettle();
      expect(created.single.start, DateTime(2026, 10, 15, 11));
      expect(created.single.end, DateTime(2026, 10, 15, 11, 30));
      expect(created.single.allDay, isFalse);
      await tester.tap(cell('All day, Friday, October 16, 2026'));
      expect(created.last.start, DateTime(2026, 10, 16));
      expect(created.last.end, DateTime(2026, 10, 17));
      expect(created.last.allDay, isTrue);
    });

    testWidgets('keeps UTC times in UTC', (tester) async {
      await tester.pumpWidget(calendar(now: DateTime.utc(2026, 10, 14, 10)));
      await tester.tap(cell(slotName(14, '9:00 AM')));
      expect(created.single.start, DateTime(2026, 10, 14, 9));
    });

    testWidgets('covers more time with a mouse drag', (tester) async {
      await tester.pumpWidget(calendar());
      Future<TestGesture> drag(Finder from, Finder to) async {
        final gesture = await tester.startGesture(
          tester.getCenter(from),
          kind: PointerDeviceKind.mouse,
        );
        await gesture.moveTo(tester.getCenter(to));
        await tester.pump();
        return gesture;
      }

      var gesture = await drag(
        cell(slotName(15, '11:00 AM')),
        cell(slotName(15, '9:00 AM')),
      );
      await gesture.up();
      await tester.pumpAndSettle();
      expect(created.single.start, DateTime(2026, 10, 15, 9));
      expect(created.single.end, DateTime(2026, 10, 15, 11, 30));

      gesture = await drag(
        cell('All day, Monday, October 12, 2026'),
        cell('All day, Friday, October 16, 2026'),
      );
      await gesture.up();
      await tester.pumpAndSettle();
      expect(created.last.start, DateTime(2026, 10, 12));
      expect(created.last.end, DateTime(2026, 10, 17));

      // Escape gives it up.
      gesture = await drag(
        cell(slotName(15, '11:00 AM')),
        cell(slotName(15, '12:00 PM')),
      );
      await press(tester, LogicalKeyboardKey.escape);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(created.length, 2);
    });

    testWidgets('drags after a long press, and drops a cancelled drag', (
      tester,
    ) async {
      await tester.pumpWidget(calendar());
      var gesture = await tester.startGesture(
        tester.getCenter(cell(slotName(12, '9:00 AM'))),
      );
      await tester.pump(kLongPressTimeout);
      await gesture.moveTo(tester.getCenter(cell(slotName(12, '10:00 AM'))));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();
      expect(created.single.start, DateTime(2026, 10, 12, 9));
      expect(created.single.end, DateTime(2026, 10, 12, 10, 30));

      gesture = await tester.startGesture(
        tester.getCenter(cell(slotName(12, '9:00 AM'))),
        kind: PointerDeviceKind.mouse,
      );
      await gesture.moveBy(const Offset(0, 80));
      await tester.pump();
      await gesture.cancel();
      await tester.pumpAndSettle();
      expect(created.length, 1);
    });

    testWidgets('starts the keyboard at the time it is now', (tester) async {
      await tester.pumpWidget(calendar());
      bool onGrid() =>
          FocusManager.instance.primaryFocus?.debugLabel ==
          'RefractionEventCalendar';
      for (var i = 0; i < 40 && !onGrid(); i++) {
        await press(tester, LogicalKeyboardKey.tab);
      }
      expect(onGrid(), isTrue);
      await press(tester, LogicalKeyboardKey.enter);
      expect(created.single.start, DateTime(2026, 10, 14, 10));
    });

    testWidgets('drops a drag over days that is taken away', (tester) async {
      Future<void> cancel(String from, String to) async {
        final gesture = await tester.startGesture(
          tester.getCenter(cell(from)),
          kind: PointerDeviceKind.mouse,
        );
        await gesture.moveTo(tester.getCenter(cell(to)));
        await tester.pump();
        await gesture.cancel();
        await tester.pumpAndSettle();
      }

      await tester.pumpWidget(calendar());
      await cancel(
        'All day, Monday, October 12, 2026',
        'All day, Friday, October 16, 2026',
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(calendar(view: _month));
      await cancel(
        monthName('Monday, October 12, 2026'),
        monthName('Friday, October 16, 2026'),
      );
      expect(created, isEmpty);
    });

    testWidgets('keeps wall times on the days clocks change', (tester) async {
      // Europe moves its clocks on 25 October 2026, America on 1 November.
      for (final day in [DateTime(2026, 10, 25), DateTime(2026, 11, 1)]) {
        created = [];
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(calendar(view: _day, initialDate: day));
        await tester.pumpAndSettle();
        final month = day.month == 10 ? 'October' : 'November';
        await tester.tap(cell('Sunday, $month ${day.day}, 2026, 9:00 AM'));
        expect(created.single.start, DateTime(day.year, day.month, day.day, 9));
        expect(
          created.single.end,
          DateTime(day.year, day.month, day.day, 9, 30),
        );
      }
    });

    testWidgets('moves over days and times with the keyboard', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(calendar());
      await tester.tap(cell(slotName(14, '10:00 AM')));
      await tester.pumpAndSettle();
      created.clear();

      Future<DateTime> at() async {
        await press(tester, LogicalKeyboardKey.enter);
        return created.last.start;
      }

      await press(tester, LogicalKeyboardKey.arrowRight);
      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(await at(), DateTime(2026, 10, 15, 10, 30));
      expect(
        tester.getSemantics(cell(slotName(15, '10:30 AM'))),
        isSemantics(isSelected: true, isButton: true),
      );
      await press(tester, LogicalKeyboardKey.arrowUp);
      await press(tester, LogicalKeyboardKey.arrowLeft);
      expect(await at(), DateTime(2026, 10, 14, 10));
      await press(tester, LogicalKeyboardKey.home);
      expect(await at(), DateTime(2026, 10, 11, 10));
      await press(tester, LogicalKeyboardKey.end);
      await press(tester, LogicalKeyboardKey.space);
      expect(created.last.start, DateTime(2026, 10, 17, 10));
      // Over the edge of the week, to the next.
      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(dates.last, DateTime(2026, 10, 18));
      await press(tester, LogicalKeyboardKey.pageUp);
      expect(dates.last, DateTime(2026, 10, 11));
      await press(tester, LogicalKeyboardKey.pageDown);
      expect(dates.last, DateTime(2026, 10, 18));
      for (var i = 0; i < 20; i++) {
        await press(tester, LogicalKeyboardKey.arrowDown);
      }
      expect(await at(), DateTime(2026, 10, 18, 13, 30));
      for (var i = 0; i < 20; i++) {
        await press(tester, LogicalKeyboardKey.arrowUp);
      }
      expect(await at(), DateTime(2026, 10, 18, 8));
      await press(tester, LogicalKeyboardKey.keyA);
      semantics.dispose();
    });

    testWidgets('mirrors the arrows in right-to-left', (tester) async {
      await tester.pumpWidget(calendar(direction: TextDirection.rtl));
      expect(
        tester.getCenter(cell(slotName(11, '9:00 AM'))).dx,
        greaterThan(tester.getCenter(cell(slotName(17, '9:00 AM'))).dx),
      );
      await tester.tap(cell(slotName(14, '9:00 AM')));
      await tester.pumpAndSettle();
      expect(created.last.start, DateTime(2026, 10, 14, 9));
      await press(tester, LogicalKeyboardKey.arrowLeft);
      await press(tester, LogicalKeyboardKey.enter);
      expect(created.last.start, DateTime(2026, 10, 15, 9));
    });

    testWidgets('goes to the ends of a day in the day view', (tester) async {
      await tester.pumpWidget(calendar(view: _day));
      await tester.tap(cell(slotName(14, '9:00 AM')));
      await tester.pumpAndSettle();
      await press(tester, LogicalKeyboardKey.end);
      await press(tester, LogicalKeyboardKey.enter);
      expect(created.last.start, DateTime(2026, 10, 14, 13, 30));
      expect(created.last.end, DateTime(2026, 10, 14, 14));
      await press(tester, LogicalKeyboardKey.home);
      await press(tester, LogicalKeyboardKey.enter);
      expect(created.last.start, DateTime(2026, 10, 14, 8));
    });

    testWidgets('leaves an arrow with Control to the app', (tester) async {
      await tester.pumpWidget(calendar());
      await tester.tap(cell(slotName(14, '9:00 AM')));
      await tester.pumpAndSettle();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await press(tester, LogicalKeyboardKey.arrowRight);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await press(tester, LogicalKeyboardKey.enter);
      expect(created.last.start, DateTime(2026, 10, 14, 9));
    });

    testWidgets('goes from event to event in the order of time', (
      tester,
    ) async {
      final three = [
        _event('Late', DateTime(2026, 10, 15, 9), DateTime(2026, 10, 15, 10)),
        _event('Early', DateTime(2026, 10, 12, 9), DateTime(2026, 10, 12, 10)),
        _event(
          'Trip',
          DateTime(2026, 10, 16),
          DateTime(2026, 10, 17),
          allDay: true,
        ),
      ];
      for (final direction in TextDirection.values) {
        final rtl = direction == TextDirection.rtl;
        final on = rtl
            ? LogicalKeyboardKey.arrowLeft
            : LogicalKeyboardKey.arrowRight;
        final back = rtl
            ? LogicalKeyboardKey.arrowRight
            : LogicalKeyboardKey.arrowLeft;
        for (final (view, order) in [
          // Whole days come first in a week, as they stand above the hours.
          (_week, ['Trip', 'Early', 'Late']),
          (_month, ['Early', 'Late', 'Trip']),
        ]) {
          await tester.pumpWidget(
            calendar(events: three, controlledView: view, direction: direction),
          );
          await tester.pumpAndSettle();
          Focus.of(tester.element(find.text(order.first))).requestFocus();
          await tester.pump();
          await press(tester, on);
          expect(focused(tester), order[1], reason: '$view $direction');
          await press(tester, LogicalKeyboardKey.arrowDown);
          expect(focused(tester), order[2]);
          // Past the last there is none.
          await press(tester, on);
          expect(focused(tester), order[2]);
          await press(tester, back);
          expect(focused(tester), order[1]);
          await press(tester, LogicalKeyboardKey.arrowUp);
          expect(focused(tester), order[0]);
          await press(tester, LogicalKeyboardKey.end);
          expect(focused(tester), order[2]);
          await press(tester, LogicalKeyboardKey.home);
          expect(focused(tester), order[0]);
        }
      }
      expect(dates, isEmpty);
    });

    testWidgets('comes back from an event with Escape', (tester) async {
      await tester.pumpWidget(calendar(events: events));
      await tester.pumpAndSettle();
      final button = Focus.of(tester.element(find.text('Review')));
      button.requestFocus();
      await tester.pump();
      await press(tester, LogicalKeyboardKey.enter);
      expect(selected, ['Review']);
      expect(created, isEmpty);
      await press(tester, LogicalKeyboardKey.keyA);
      await press(tester, LogicalKeyboardKey.escape);
      await press(tester, LogicalKeyboardKey.enter);
      expect(created.single.start, DateTime(2026, 10, 14, 10));
    });

    testWidgets('keeps the cursor in view', (tester) async {
      await tester.pumpWidget(calendar(width: 320, from: 0, to: 24));
      await tester.pumpAndSettle();
      await tester.tap(cell(slotName(12, '10:00 AM')));
      await tester.pumpAndSettle();
      await press(tester, LogicalKeyboardKey.end);
      for (var i = 0; i < 27; i++) {
        await press(tester, LogicalKeyboardKey.arrowDown);
      }
      final right = tester.getRect(cell(slotName(17, '11:30 PM')));
      final view = tester.getRect(find.byType(RefractionEventCalendar));
      expect(right.right, lessThanOrEqualTo(view.right + 1));
      expect(right.bottom, lessThanOrEqualTo(view.bottom + 1));
      await press(tester, LogicalKeyboardKey.home);
      for (var i = 0; i < 48; i++) {
        await press(tester, LogicalKeyboardKey.arrowUp);
      }
      final left = tester.getRect(cell(slotName(11, '12:00 AM')));
      expect(left.left, greaterThanOrEqualTo(view.left - 1));
      expect(left.top, greaterThan(view.top));
    });

    testWidgets('lists a month, with what does not fit behind "more"', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final busy = [
        for (var i = 0; i < 4; i++)
          _event(
            'Busy $i',
            DateTime(2026, 10, 20, 9 + i),
            DateTime(2026, 10, 20, 10 + i),
          ),
        ...events,
      ];
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(1000, 900);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(calendar(view: _month, events: busy, width: 960));
      expect(
        tester.getSemantics(cell(monthName('Tuesday, October 20, 2026', 4))),
        isSemantics(isButton: true, hasTapAction: true),
      );
      expect(find.text('Oct 1'), findsOneWidget);
      expect(find.text('9:00 AM'), findsNWidgets(2));
      expect(find.text('‹'), findsWidgets);
      expect(find.text('›'), findsWidgets);
      expect(find.text('+2 more'), findsOneWidget);
      await tester.tap(find.text('+2 more'));
      await tester.pumpAndSettle();
      expect(views, [_day]);
      expect(find.text('Tuesday, October 20, 2026'), findsOneWidget);
      expect(find.text('Busy 3'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('asks for whole days in a month, by press or drag', (
      tester,
    ) async {
      await tester.pumpWidget(calendar(view: _month));
      // Below the number, on empty space.
      Offset spot(String day) =>
          tester.getRect(cell(monthName(day))).bottomCenter -
          const Offset(0, 8);
      await tester.tapAt(spot('Thursday, October 15, 2026'));
      await tester.pumpAndSettle();
      expect(created.single.start, DateTime(2026, 10, 15));
      expect(created.single.end, DateTime(2026, 10, 16));

      final gesture = await tester.startGesture(
        spot('Tuesday, October 27, 2026'),
        kind: PointerDeviceKind.mouse,
      );
      await gesture.moveTo(spot('Monday, October 19, 2026'));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();
      expect(created.last.start, DateTime(2026, 10, 19));
      expect(created.last.end, DateTime(2026, 10, 28));
      expect(created.last.allDay, isTrue);
    });

    testWidgets('moves over a month with the keyboard', (tester) async {
      await tester.pumpWidget(calendar(view: _month));
      await tester.tapAt(
        tester.getRect(cell(monthName('Friday, October 30, 2026'))).center,
      );
      await tester.pumpAndSettle();
      Future<DateTime> at() async {
        await press(tester, LogicalKeyboardKey.enter);
        return created.last.start;
      }

      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(dates.last, DateTime(2026, 11, 6));
      expect(find.text('November 2026'), findsOneWidget);
      expect(await at(), DateTime(2026, 11, 6));
      await press(tester, LogicalKeyboardKey.arrowUp);
      expect(await at(), DateTime(2026, 10, 30));
      await press(tester, LogicalKeyboardKey.home);
      expect(await at(), DateTime(2026, 10, 25));
      await press(tester, LogicalKeyboardKey.end);
      expect(await at(), DateTime(2026, 10, 31));
      await press(tester, LogicalKeyboardKey.pageDown);
      expect(await at(), DateTime(2026, 11, 30));
    });

    testWidgets('mirrors a month in right-to-left', (tester) async {
      await tester.pumpWidget(
        calendar(view: _month, direction: TextDirection.rtl),
      );
      await tester.tapAt(
        tester.getRect(cell(monthName('Friday, October 30, 2026'))).center,
      );
      expect(created.single.start, DateTime(2026, 10, 30));
    });

    testWidgets('starts the keyboard where was pressed, without onCreate too', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(calendar(create: false));
      await tester.tap(cell(slotName(15, '9:00 AM')));
      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(
        tester.getSemantics(cell(slotName(15, '9:30 AM'))),
        isSemantics(isSelected: true),
      );
      semantics.dispose();
    });

    testWidgets('has the category where there is room for it', (tester) async {
      final trip = _event(
        'Trip',
        DateTime(2026, 10, 12),
        DateTime(2026, 10, 15),
        allDay: true,
        category: 'Away',
      );
      await tester.pumpWidget(calendar(events: [trip]));
      expect(find.text('Away'), findsOneWidget);
      // A day of a month is too narrow, unless the calendar is wide.
      await tester.pumpWidget(calendar(events: [trip], controlledView: _month));
      expect(find.text('Away'), findsNothing);
      tester.view.physicalSize = const Size(1800, 1200);
      await tester.pumpWidget(
        calendar(events: [trip], controlledView: _month, width: 1700),
      );
      expect(find.text('Away'), findsNWidgets(3));
    });

    testWidgets('names the switch between the views', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(calendar());
      expect(find.bySemanticsLabel('Calendar view'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('writes dates and times as the app\'s language does', (
      tester,
    ) async {
      Future<void> pump(
        RefractionEventCalendarView view, [
        RefractionEventCalendarLabels labels =
            const RefractionEventCalendarLabels(),
      ]) => tester.pumpWidget(
        themed(
          Builder(
            builder: (context) => Localizations.override(
              context: context,
              locale: const Locale('de'),
              delegates: const [_GermanDelegate()],
              child: RefractionEventCalendar(
                now: _now,
                view: view,
                dayStartHour: 8,
                dayEndHour: 14,
                events: const [],
                labels: labels,
              ),
            ),
          ),
        ),
      );

      await pump(_week);
      expect(find.text('11.10. – 17.10.2026'), findsOneWidget);
      expect(find.text('F'), findsOneWidget);
      expect(find.text('13:00'), findsOneWidget);
      await pump(_day);
      expect(find.text('der 14.10.2026'), findsOneWidget);
      await pump(_month);
      expect(find.text('Monat 10 2026'), findsOneWidget);
      expect(find.text('1.10.'), findsOneWidget);
      // Ways that are given are kept.
      await pump(
        _month,
        RefractionEventCalendarLabels(monthTitle: (day) => 'M${day.month}'),
      );
      expect(find.text('M10'), findsOneWidget);
      await pump(
        _week,
        RefractionEventCalendarLabels(time: (minutes) => '${minutes ~/ 60} h'),
      );
      expect(find.text('13 h'), findsOneWidget);
    });

    testWidgets('writes times on the clock that the person uses', (
      tester,
    ) async {
      await tester.pumpWidget(
        themed(
          Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(alwaysUse24HourFormat: true),
              child: RefractionEventCalendar(
                now: _now,
                events: const [],
                dayStartHour: 8,
                dayEndHour: 14,
              ),
            ),
          ),
        ),
      );
      expect(find.text('13:00'), findsOneWidget);
      expect(find.text('1:00 PM'), findsNothing);
      // The dates stay as they are in English.
      expect(find.text('Oct 11 – 17, 2026'), findsOneWidget);
    });

    testWidgets('asks for nothing without onCreate', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(calendar(create: false));
      expect(
        tester.getSemantics(cell(slotName(14, '9:00 AM'))),
        isSemantics(isButton: false, hasTapAction: false),
      );
      await tester.tap(cell(slotName(14, '9:00 AM')));
      await tester.pumpWidget(calendar(create: false, controlledView: _month));
      await tester.tap(cell(monthName('Friday, October 30, 2026')));
      expect(created, isEmpty);
      semantics.dispose();
    });

    testWidgets('lets a screen reader ask for an event', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(calendar());
      void tap(String label) =>
          tester.semantics.tap(find.semantics.byLabel(label));
      tap(slotName(12, '8:00 AM'));
      tap('All day, Monday, October 12, 2026');
      await tester.pumpWidget(calendar(controlledView: _month));
      tap(monthName('Friday, October 30, 2026'));
      expect(created.map((r) => r.start), [
        DateTime(2026, 10, 12, 8),
        DateTime(2026, 10, 12),
        DateTime(2026, 10, 30),
      ]);
      semantics.dispose();
    });

    testWidgets('fits narrow screens and large text in every view', (
      tester,
    ) async {
      final all = [
        for (final (i, color) in RefractionEventCalendarColor.values.indexed)
          _event(
            color.name,
            DateTime(2026, 10, 14, 8, i * 30),
            DateTime(2026, 10, 14, 9, i * 30),
            color: color,
          ),
        // Bars that run on from before and after, in narrow cells.
        _event('From and on', DateTime(2026, 10, 1), DateTime(2026, 10, 30)),
        _event('On', DateTime(2026, 10, 14, 13), DateTime(2026, 10, 16)),
      ];
      for (final view in RefractionEventCalendarView.values) {
        for (final scale in [1.0, 3.0]) {
          await tester.pumpWidget(const SizedBox());
          await tester.pumpWidget(
            calendar(
              view: view,
              width: 320,
              scale: scale,
              events: all,
              slot: 45,
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '$view $scale');
        }
      }
    });

    testWidgets('lights up events and "more" under the mouse', (tester) async {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      await tester.pumpWidget(
        calendar(
          view: _month,
          events: [
            for (var i = 0; i < 4; i++)
              _event('e$i', DateTime(2026, 10, 20), DateTime(2026, 10, 20, 1)),
          ],
        ),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.text('+2 more')));
      await tester.pump();
      await mouse.moveTo(tester.getCenter(find.text('e0')));
      await tester.pump();
      Border? ring() =>
          (tester
                          .widget<Container>(
                            find
                                .ancestor(
                                  of: find.text('+2 more'),
                                  matching: find.byType(Container),
                                )
                                .first,
                          )
                          .decoration!
                      as BoxDecoration)
                  .border
              as Border?;
      for (var i = 0; i < 80 && ring() == null; i++) {
        await press(tester, LogicalKeyboardKey.tab);
      }
      expect(ring(), isNotNull);
      await press(tester, LogicalKeyboardKey.enter);
      expect(views, [_day]);
      await mouse.removePointer();
    });
  });

  testWidgets('a quiet cascade counts what starts together and opens the day', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      themed(
        RefractionEventCalendar(
          now: _now,
          weekStartsOn: DateTime.monday,
          dayStartHour: 8,
          dayEndHour: 14,
          eventOverlap: RefractionEventCalendarOverlap.cascade,
          eventAppearance: RefractionEventCalendarAppearance.tint,
          onSelectEvent: (_) {},
          events: [
            _event(
              'planning',
              DateTime(2026, 10, 14, 9),
              DateTime(2026, 10, 14, 11),
            ),
            _event(
              'call',
              DateTime(2026, 10, 14, 10),
              DateTime(2026, 10, 14, 11),
            ),
            _event(
              'busy',
              DateTime(2026, 10, 14, 10),
              DateTime(2026, 10, 14, 10, 45),
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('busy'), findsNothing);
    final step =
        tester.getTopLeft(find.text('call')).dx -
        tester.getTopLeft(find.text('planning')).dx;
    expect(step, moreOrLessEquals(12));
    await tester.tap(find.text('+1 more'));
    await tester.pumpAndSettle();
    expect(find.text('busy'), findsOneWidget);
    expect(find.text('+1 more'), findsNothing);
  });

  testWidgets('a covered event of a cascade keeps its words above the cover', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      themed(
        RefractionEventCalendar(
          now: _now,
          weekStartsOn: DateTime.monday,
          dayStartHour: 8,
          dayEndHour: 14,
          eventOverlap: RefractionEventCalendarOverlap.cascade,
          events: [
            _event(
              'planning',
              DateTime(2026, 10, 14, 9),
              DateTime(2026, 10, 14, 11),
            ),
            _event(
              'call',
              DateTime(2026, 10, 14, 9, 30),
              DateTime(2026, 10, 14, 11),
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    // The top of the covering block, above its own padding.
    final cover = tester.getTopLeft(find.text('call')).dy - 3;
    for (final words in [
      find.text('planning'),
      find.textContaining(RegExp('^9:00')),
    ]) {
      for (final element in words.evaluate()) {
        final box = element.renderObject! as RenderBox;
        final bottom = box.localToGlobal(Offset(0, box.size.height)).dy;
        expect(bottom, lessThanOrEqualTo(cover));
      }
    }
    expect(find.text('planning'), findsOneWidget);
  });

  Widget week(
    List<_Event> events, {
    RefractionEventCalendarView view = _week,
    ValueChanged<RefractionEventCalendarEvent>? onSelectEvent,
    ValueChanged<_Range>? onCreate,
    DateTime? now,
    int from = 8,
    int to = 14,
    int slot = 30,
    RefractionEventCalendarOverlap overlap =
        RefractionEventCalendarOverlap.columns,
  }) => themed(
    RefractionEventCalendar(
      now: now ?? _now,
      initialView: view,
      dayStartHour: from,
      dayEndHour: to,
      slotMinutes: slot,
      eventOverlap: overlap,
      onSelectEvent: onSelectEvent,
      onCreate: onCreate,
      events: events,
    ),
  );

  void wide(WidgetTester tester) {
    tester.view.physicalSize = const Size(1000, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('shows a moment given in UTC at the time where it is read', (
    tester,
  ) async {
    wide(tester);
    final semantics = tester.ensureSemantics();
    final start = DateTime.utc(2026, 10, 14, 9);
    await tester.pumpWidget(
      week(
        [_event('Review', start, DateTime.utc(2026, 10, 14, 10))],
        now: _now.toUtc(),
        from: 0,
        to: 24,
      ),
    );
    await tester.pumpAndSettle();
    final local = start.toLocal();
    final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
    expect(
      find.bySemanticsLabel(RegExp('Review.* $hour:00|$hour:00.*Review')),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('holds the hours and the step within a day', (tester) async {
    wide(tester);
    await tester.pumpWidget(week(const [], from: -3, to: 30, slot: 0));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(week(const [], from: 20, to: 2, slot: 90));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('no later event of a cascade covers a count of more', (
    tester,
  ) async {
    wide(tester);
    await tester.pumpWidget(
      week(
        [
          _event(
            'call',
            DateTime(2026, 10, 14, 10),
            DateTime(2026, 10, 14, 11),
          ),
          _event(
            'busy',
            DateTime(2026, 10, 14, 10),
            DateTime(2026, 10, 14, 10, 45),
          ),
          _event(
            'late',
            DateTime(2026, 10, 14, 10, 30),
            DateTime(2026, 10, 14, 12),
          ),
        ],
        overlap: RefractionEventCalendarOverlap.cascade,
        onSelectEvent: (_) {},
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('+1 more'));
    await tester.pumpAndSettle();
    expect(find.text('busy'), findsOneWidget);
    expect(find.text('+1 more'), findsNothing);
  });

  testWidgets('an event that opens nothing can still be reached and read', (
    tester,
  ) async {
    wide(tester);
    final semantics = tester.ensureSemantics();
    final created = <_Range>[];
    await tester.pumpWidget(
      week([
        _event('Review', DateTime(2026, 10, 14, 9), DateTime(2026, 10, 14, 10)),
      ], onCreate: created.add),
    );
    await tester.pumpAndSettle();
    final node = tester.getSemantics(find.text('Review'));
    expect(node.flagsCollection.isButton, isTrue);
    expect(node.flagsCollection.isFocused, isNot(Tristate.none));
    await tester.tap(find.text('Review'));
    await tester.pumpAndSettle();
    expect(created, isEmpty);
    semantics.dispose();
  });

  testWidgets('a month is a table of rows and cells to a screen reader', (
    tester,
  ) async {
    wide(tester);
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(week(const [], view: _month));
    await tester.pumpAndSettle();
    Finder role(SemanticsRole role) => find.byWidgetPredicate(
      (w) => w is Semantics && w.properties.role == role,
    );
    expect(role(SemanticsRole.table), findsOneWidget);
    expect(role(SemanticsRole.columnHeader), findsNWidgets(7));
    expect(role(SemanticsRole.cell), findsNWidgets(35));
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('the head of a week mutes the days that are not today', (
    tester,
  ) async {
    wide(tester);
    await tester.pumpWidget(week(const []));
    await tester.pumpAndSettle();
    final muted = RefractionThemeData.minimalLight().colors.mutedForeground;
    Color? colorOf(String day) => tester
        .widget<RichText>(
          find.descendant(of: find.text(day), matching: find.byType(RichText)),
        )
        .text
        .style
        ?.color;
    expect(colorOf('12'), muted);
    expect(colorOf('14'), isNot(muted));
  });

  testWidgets('the arrows of the header have no bubble', (tester) async {
    wide(tester);
    await tester.pumpWidget(week(const []));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(navButton('Next week')));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(find.text('Next week'), findsNothing);
  });

  testWidgets('a narrow day of a month leaves out the name of the month', (
    tester,
  ) async {
    for (final (width, shown, hidden) in [
      (390.0, '1', 'Oct 1'),
      (1000.0, 'Oct 1', '1'),
    ]) {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(week(const [], view: _month));
      await tester.pumpAndSettle();
      // November starts in the last week; October first in the first.
      expect(find.text(shown), findsWidgets);
      expect(find.text(hidden), findsNothing);
    }
  });

  testWidgets('its border takes room, and the title has even figures', (
    tester,
  ) async {
    wide(tester);
    await tester.pumpWidget(week(const []));
    final panel = tester.getTopLeft(find.byType(RefractionEventCalendar));
    final theme = RefractionThemeData.minimalLight();
    expect(
      tester.getTopLeft(find.byType(RefractionButton).first).dx - panel.dx,
      theme.borderWidth + theme.spacingMd,
    );
    final title = tester.widget<Text>(find.text('Oct 11 – 17, 2026')).style!;
    expect(title.letterSpacing, 0);
    expect(title.fontFeatures, const [FontFeature.tabularFigures()]);
  });

  testWidgets('a long title wraps beside the buttons on a narrow screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(week(const []));
    final title = tester.getRect(find.text('Oct 11 – 17, 2026'));
    final today = tester.getRect(find.byType(RefractionButton).first);
    final views = tester.getRect(
      find.byType(RefractionSegmentedControl<RefractionEventCalendarView>),
    );
    expect(title.top, lessThan(today.bottom));
    expect(title.left, greaterThan(today.right));
    // The view switch goes below, at the start.
    expect(views.top, greaterThanOrEqualTo(today.bottom));
    expect(views.left, today.left);
  });

  testWidgets('the view switch stands at the end of a wide header', (
    tester,
  ) async {
    wide(tester);
    await tester.pumpWidget(week(const []));
    final panel = tester.getRect(find.byType(RefractionEventCalendar));
    final views = tester.getRect(
      find.byType(RefractionSegmentedControl<RefractionEventCalendarView>),
    );
    final theme = RefractionThemeData.minimalLight();
    expect(panel.right - views.right, theme.borderWidth + theme.spacingMd);
  });
}
