import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/event_calendar_math.dart';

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
    late List<DateTime> dates;
    late List<RefractionEventCalendarView> views;

    setUp(() {
      created = [];
      selected = [];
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
      expect(node.flagsCollection.isButton, isFalse);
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
        tester.getCenter(find.byTooltip('Next week')).dy,
        tester.getCenter(find.text('Today')).dy,
      );
      await tester.tap(find.byTooltip('Next week'));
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
      await tester.tap(find.byTooltip('Previous day'));
      await tester.pumpAndSettle();
      expect(find.text('Tuesday, October 13, 2026'), findsOneWidget);

      await tester.tap(find.text('Month'));
      await tester.pumpAndSettle();
      expect(find.text('October 2026'), findsOneWidget);
      await tester.tap(find.byTooltip('Next month'));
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
      await tester.tap(find.byTooltip('Next week'));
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
      final view = tester.getRect(find.byType(SingleChildScrollView).at(2));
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
      expect(created.single.start, DateTime.utc(2026, 10, 14, 9));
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
      await tester.pumpWidget(calendar(view: _month, events: busy));
      expect(
        tester.getSemantics(cell(monthName('Tuesday, October 20, 2026', 4))),
        isSemantics(isButton: true, hasTapAction: true),
      );
      expect(find.text('Oct 1'), findsOneWidget);
      expect(find.text('9:00 AM '), findsNWidgets(2));
      expect(find.text('‹ '), findsWidgets);
      expect(find.text(' ›'), findsWidgets);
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
}
