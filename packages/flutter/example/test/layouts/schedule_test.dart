import 'package:example/layouts/schedule.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _desktop = Size(1280, 900);
const _tablet = Size(768, 1024);
const _phone = Size(390, 844);

Future<void> _show(
  WidgetTester tester, {
  Size size = _desktop,
  RefractionThemeData? data,
  ScheduleLayoutState state = ScheduleLayoutState.ready,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    RefractionTheme(
      data: data ?? RefractionThemeData.light(),
      child: MaterialApp(
        // Or the signs of the loading state never come to rest.
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: ScheduleLayout(state: state),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Finder _within(Type type, String text) =>
    find.descendant(of: find.byType(type), matching: find.text(text));

Finder _button(String text) => _within(RefractionButton, text);

Finder _iconButton(String label) => find.byWidgetPredicate(
  (widget) => widget is RefractionIconButton && widget.label == label,
);

/// The control that a visible label names.
Finder _field(String label, Type control) => find.descendant(
  of: find.byWidgetPredicate(
    (widget) => widget is RefractionField && widget.label == label,
  ),
  matching: find.byType(control),
);

/// The form of a new event, by its first field.
final _form = _field('Title', RefractionInput);

/// An event or an empty time of the grid, by what a screen reader says.
Finder _said(String label) => find.bySemanticsLabel(RegExp('^$label'));

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void main() {
  for (final (name, size) in [
    ('phone', _phone),
    ('tablet', _tablet),
    ('desktop', _desktop),
  ]) {
    for (final (mode, data) in [
      ('light', RefractionThemeData.light()),
      ('dark', RefractionThemeData.dark()),
    ]) {
      for (final state in ScheduleLayoutState.values) {
        testWidgets('${state.name} fits a $name in $mode', (tester) async {
          await _show(tester, size: size, data: data, state: state);
          expect(tester.takeException(), isNull);
          expect(_within(RefractionPageHeader, 'Calendar'), findsOneWidget);
        });
      }
    }
  }

  group('With the grid', () {
    testWidgets('opens on the week of today and counts its events', (
      tester,
    ) async {
      await _show(tester);
      expect(find.text('Oct 11 – 17, 2026'), findsOneWidget);
      expect(
        find.text('18 events in this week, New York time'),
        findsOneWidget,
      );
      expect(
        _said(
          'Pricing page review, 10:00 AM – 11:30 AM, '
          'Wednesday, October 14, 2026, Product team',
        ),
        findsOneWidget,
      );
    });

    testWidgets('moves between periods and views, and back to today', (
      tester,
    ) async {
      await _show(tester);
      await _tap(tester, _iconButton('Next week'));
      expect(find.text('Oct 18 – 24, 2026'), findsOneWidget);
      await _tap(tester, find.text('Day'));
      await _tap(tester, _button('Today'));
      expect(find.text('Wednesday, October 14, 2026'), findsOneWidget);
      await _tap(tester, find.text('Month'));
      expect(find.textContaining('events in this month'), findsOneWidget);
    });

    testWidgets('goes to a day chosen in the small month', (tester) async {
      await _show(tester);
      await _tap(tester, _within(RefractionCalendar, '22'));
      expect(find.text('Oct 18 – 24, 2026'), findsOneWidget);
    });

    testWidgets('creates an event with the main action', (tester) async {
      await _show(tester);
      await _tap(tester, _button('New event'));
      expect(_form, findsOneWidget);
      // The next half hour, and what is there already.
      expect(
        find.text(
          'Overlaps Pricing page review, 10:00 AM – 11:30 AM, and 2 more.',
        ),
        findsOneWidget,
      );
      await tester.enterText(
        _field('Title', RefractionInput),
        'Check the help pages',
      );
      await _tap(tester, _button('Create event'));
      expect(_form, findsNothing);
      expect(
        _said('Check the help pages, 11:00 AM – 11:30 AM, Wednesday'),
        findsOneWidget,
      );
      expect(
        find.text('19 events in this week, New York time'),
        findsOneWidget,
      );
    });

    testWidgets('creates an event from an empty time', (tester) async {
      await _show(tester, state: ScheduleLayoutState.empty);
      expect(
        find.text('No events in this week. Press an empty time to add one.'),
        findsOneWidget,
      );
      await _tap(tester, _said('Thursday, October 15, 2026, 9:00 AM'));
      expect(find.text('Times are in New York time.'), findsOneWidget);
      await _tap(tester, _button('Create event'));
      expect(
        _said('Untitled event, 9:00 AM – 9:30 AM, Thursday, October 15'),
        findsOneWidget,
      );
    });

    testWidgets('shows the details beside the event, then on a page', (
      tester,
    ) async {
      await _show(tester);
      await _tap(tester, _said('Call with Juniper Bakery'));
      expect(
        find.text('Wednesday, October 14, 2026, 11:00 AM – 12:00 PM'),
        findsOneWidget,
      );
      final card = tester.getRect(_button('Open event'));
      expect((Offset.zero & _desktop).contains(card.bottomRight), isTrue);

      await _tap(tester, _button('Open event'));
      expect(
        _within(RefractionPageHeader, 'Call with Juniper Bakery'),
        findsOneWidget,
      );
      expect(find.text('Guests (2)'), findsOneWidget);
      expect(find.byType(RefractionEventCalendar), findsNothing);

      await _tap(tester, _button('Back to calendar'));
      expect(find.byType(RefractionEventCalendar), findsOneWidget);
    });

    testWidgets('closes the details with Escape and with a press outside', (
      tester,
    ) async {
      await _show(tester);
      await _tap(tester, _said('Call with Juniper Bakery'));
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(_button('Open event'), findsNothing);

      await _tap(tester, _said('Call with Juniper Bakery'));
      await tester.tapAt(const Offset(1270, 890));
      await tester.pumpAndSettle();
      expect(_button('Open event'), findsNothing);
      expect(_form, findsNothing);
    });

    testWidgets('says only that somebody is busy where they share no more', (
      tester,
    ) async {
      await _show(tester);
      await _tap(tester, _said('Busy, 3:00 PM'));
      expect(
        find.text('Leah Osei shares only the times when they are busy.'),
        findsOneWidget,
      );
      expect(_button('Edit'), findsNothing);
    });

    testWidgets('edits an event and keeps its guests', (tester) async {
      await _show(tester);
      await _tap(tester, _said('Pricing page review'));
      await _tap(tester, _button('Edit'));
      await tester.enterText(
        _field('Title', RefractionInput),
        'Plan table review',
      );
      await _tap(tester, _button('Save changes'));
      expect(_said('Pricing page review'), findsNothing);
      await _tap(tester, _said('Plan table review'));
      expect(
        find.text('Mina Park, Omar Haddad, Elena Rossi, Tom Becker'),
        findsOneWidget,
      );
    });

    testWidgets('deletes at once and offers to undo it', (tester) async {
      await _show(tester);
      await _tap(tester, _said('Pricing page review'));
      await _tap(tester, _button('Open event'));
      await tester.tap(_button('Delete'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Pricing page review deleted'), findsOneWidget);
      expect(_said('Pricing page review, 10:00 AM'), findsNothing);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(_said('Pricing page review, 10:00 AM'), findsOneWidget);
    });

    testWidgets('hides calendars, and shows all of them again', (tester) async {
      await _show(tester);
      await _tap(tester, _field('Product team', RefractionCheckbox));
      expect(_said('Pricing page review'), findsNothing);
      for (final name in [
        'My calendar',
        'Customer calls',
        'Time away',
        'Leah Osei',
      ]) {
        await _tap(tester, _field(name, RefractionCheckbox));
      }
      expect(find.text('All calendars are hidden.'), findsOneWidget);
      await _tap(tester, _button('Show all'));
      expect(_said('Pricing page review'), findsOneWidget);
    });

    testWidgets('shows the same moment on the clock of another zone', (
      tester,
    ) async {
      await _show(tester);
      await _tap(tester, find.text('New York (GMT-4)'));
      await _tap(tester, find.text('London (GMT+1)').last);
      expect(find.text('18 events in this week, London time'), findsOneWidget);
      expect(
        _said('Pricing page review, 3:00 PM – 4:30 PM, Wednesday, October 14'),
        findsOneWidget,
      );
      // Whole days have the same date everywhere.
      expect(_said('Launch week, All day, Oct 12 – Oct 16'), findsOneWidget);
    });
  });

  testWidgets('has the calendars and the time zone in a sheet on a tablet', (
    tester,
  ) async {
    await _show(tester, size: _tablet);
    expect(find.byType(RefractionCheckbox), findsNothing);
    await _tap(tester, _button('Calendars'));
    await _tap(tester, _field('Product team', RefractionCheckbox));
    // The box inside the sheet follows, not only the calendar under it.
    expect(
      tester
          .widget<RefractionCheckbox>(
            _field('Product team', RefractionCheckbox),
          )
          .value,
      isFalse,
    );
    await _tap(tester, _button('Done'));
    expect(_said('Pricing page review'), findsNothing);
  });

  group('On a phone', () {
    testWidgets('lists the week by day in place of the grid', (tester) async {
      await _show(tester, size: _phone);
      expect(find.byType(RefractionEventCalendar), findsNothing);
      // An event of several days stands under each of them.
      expect(_within(RefractionListItem, 'Launch week'), findsNWidgets(5));
      expect(find.text('Nothing planned'), findsNWidgets(2));
      expect(find.text('Now'), findsOneWidget);
      // It opens at today, not at the first day of the week.
      expect(find.text('Wed, Oct 14  Today').hitTestable(), findsOneWidget);
      expect(find.text('Sun, Oct 11').hitTestable(), findsNothing);
    });

    testWidgets('moves by week and back to today', (tester) async {
      await _show(tester, size: _phone);
      await _tap(tester, _iconButton('Next week'));
      expect(find.text('Oct 18 – 24, 2026'), findsOneWidget);
      expect(find.text('Sun, Oct 18').hitTestable(), findsOneWidget);
      await _tap(tester, _button('Today'));
      expect(find.text('Oct 11 – 17, 2026'), findsOneWidget);
    });

    testWidgets('opens an event as a page and comes back', (tester) async {
      await _show(tester, size: _phone);
      await _tap(tester, _within(RefractionListItem, 'Pricing page review'));
      expect(tester.takeException(), isNull);
      expect(find.text('Guests (4)'), findsOneWidget);
      // The way back of the device leads to the calendar, not out of it.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Oct 11 – 17, 2026'), findsOneWidget);
    });

    testWidgets('creates an event on a day', (tester) async {
      await _show(tester, size: _phone);
      await _tap(
        tester,
        _iconButton('New event on Saturday, October 17, 2026'),
      );
      expect(tester.takeException(), isNull);
      await _tap(tester, _button('Create event'));
      expect(_within(RefractionListItem, 'Untitled event'), findsOneWidget);
      expect(find.text('9:00 AM – 9:30 AM · My calendar'), findsOneWidget);
    });
  });

  testWidgets('loads again after an error', (tester) async {
    await _show(tester, state: ScheduleLayoutState.error);
    expect(find.text('Events could not be loaded'), findsOneWidget);
    expect(find.byType(RefractionEventCalendar), findsNothing);
    await _tap(tester, _button('Try again'));
    expect(_said('Pricing page review'), findsOneWidget);
  });

  testWidgets('says that it is loading', (tester) async {
    for (final size in [_desktop, _phone]) {
      await _show(tester, size: size, state: ScheduleLayoutState.loading);
      expect(find.bySemanticsLabel('Loading events'), findsOneWidget);
      // Nothing can be created before it is known what is there.
      await _tap(tester, _button('New event'));
      expect(_form, findsNothing);
    }
  });
}
