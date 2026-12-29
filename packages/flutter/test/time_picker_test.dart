import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/menu_look.dart';
import 'package:refraction_ui/src/internal/time_text.dart';

import 'choice_helper.dart' as drawn;
import 'open_sweep.dart';
import 'theme_sweep.dart';
import 'widget_test_helper.dart';

import 'line_icon_find.dart';

TimeOfDay at(int hour, [int minute = 0]) =>
    TimeOfDay(hour: hour, minute: minute);

void main() {
  group('reading a time', () {
    test('takes the usual ways of writing one', () {
      for (final entry in {
        '930': 9 * 60 + 30,
        '0930': 9 * 60 + 30,
        '9': 9 * 60,
        '21': 21 * 60,
        '9:30': 9 * 60 + 30,
        '9.30': 9 * 60 + 30,
        '9 30': 9 * 60 + 30,
        '9h30': 9 * 60 + 30,
        '21:30': 21 * 60 + 30,
        '9:30pm': 21 * 60 + 30,
        ' 9.30 PM ': 21 * 60 + 30,
        '12am': 0,
        '12pm': 12 * 60,
        '9p': 21 * 60,
        '9 a.m.': 9 * 60,
      }.entries) {
        expect(parseTime(entry.key), entry.value, reason: entry.key);
      }
    });

    test('never guesses', () {
      for (final text in [
        '',
        '  ',
        '25:00',
        '24',
        '9:75',
        '13pm',
        '0am',
        'abc',
        '12345',
      ]) {
        expect(parseTime(text), isNull, reason: text);
      }
    });

    test('knows the caller\'s words for the halves of the day', () {
      expect(parseTime('9:30 p. m.', am: 'a. m.', pm: 'p. m.'), 1290);
      expect(parseTime('9:30 vorm.', am: 'vorm.', pm: ''), 570);
    });
  });

  test('writes on either clock and wraps the day', () {
    expect(formatTime(570, use24Hour: true), '09:30');
    expect(formatTime(0, use24Hour: false), '12:00 AM');
    expect(formatTime(1290, use24Hour: false, pm: 'pm'), '9:30 pm');
    expect(formatTime(1500, use24Hour: true), '01:00');
    expect(formatDuration(const Duration(minutes: 45)), '45 min');
    expect(formatDuration(const Duration(hours: 1)), '1 h');
    expect(formatDuration(const Duration(minutes: 90)), '1 h 30 min');
  });

  test('steps along the grid within the range', () {
    int step(int? value, int direction, {int origin = 0}) => stepTime(
      value,
      direction,
      step: 15,
      origin: origin,
      min: 540,
      max: 1020,
    );
    expect(step(607, 1), 615);
    expect(step(607, -1), 600);
    expect(step(600, 1), 615);
    expect(step(1020, 1), 1020);
    expect(step(540, -1), 540);
    expect(step(null, 1), 540);
    expect(step(null, -1), 1020);
    expect(step(null, 1, origin: 7), 547);
  });

  test('suggests from the range, or after a start', () {
    expect(suggestTimes(step: 30, min: 540, max: 600), [540, 570, 600]);
    expect(suggestTimes(step: 30, min: 0, max: 700, start: 615), [645, 675]);
    expect(suggestTimes(step: 30, min: 700, max: 760, start: 600), [720, 750]);
    expect(suggestTimes(step: 30, min: 600, max: 500), isEmpty);
    expect(nearestTime([540, 570], 555), 0);
    expect(nearestTime([540, 570], 560), 1);
    expect(nearestTime([], 560), -1);
    expect(nearestTime([540], null), -1);
  });

  final changes = <TimeOfDay?>[];
  setUp(changes.clear);

  Widget app(
    Widget child, {
    TextDirection direction = TextDirection.ltr,
    double scale = 1,
    bool platform24 = false,
    Alignment alignment = Alignment.topCenter,
  }) => MaterialApp(
    builder: (context, app) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(scale),
        alwaysUse24HourFormat: platform24,
      ),
      child: Directionality(
        textDirection: direction,
        child: RefractionTheme(
          data: RefractionThemeData.minimalLight(),
          child: app!,
        ),
      ),
    ),
    home: Scaffold(
      body: Align(
        alignment: alignment,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(width: 260, child: child),
            TextButton(onPressed: () {}, child: const Text('next')),
          ],
        ),
      ),
    ),
  );

  /// A picker whose caller keeps the value.
  Widget picker({
    TimeOfDay? value,
    bool readOnly = false,
    bool enabled = true,
    TimeOfDay min = const TimeOfDay(hour: 0, minute: 0),
    TimeOfDay max = const TimeOfDay(hour: 23, minute: 59),
    TimeOfDay? start,
    bool? use24,
    int step = 15,
    FocusNode? focusNode,
    String Function(RefractionTimeInvalidReason)? invalidMessage,
  }) {
    var current = value;
    return StatefulBuilder(
      builder: (context, setState) => RefractionTimePicker(
        value: current,
        onChanged: (time) {
          changes.add(time);
          setState(() => current = time);
        },
        readOnly: readOnly,
        enabled: enabled,
        min: min,
        max: max,
        start: start,
        step: step,
        use24HourClock: use24,
        focusNode: focusNode,
        invalidMessage: invalidMessage,
        placeholder: 'hh:mm',
      ),
    );
  }

  String text(WidgetTester tester) =>
      tester.widget<TextField>(find.byType(TextField)).controller!.text;

  Future<void> key(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }

  Future<void> altKey(WidgetTester tester, LogicalKeyboardKey with_) async {
    await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    await key(tester, with_);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
  }

  Future<void> type(WidgetTester tester, String value) async {
    await tester.enterText(find.byType(TextField), value);
    await tester.pumpAndSettle();
  }

  Finder row(String label) => find.descendant(
    of: find.byType(ListView),
    matching: find.textContaining(label),
  );

  final list = find.byType(ListView);

  testWidgets('shows the value on the locale\'s or platform\'s clock', (
    tester,
  ) async {
    await tester.pumpWidget(app(picker(value: at(21, 30))));
    expect(text(tester), '9:30 PM');
    await tester.pumpWidget(app(picker(value: at(21, 30)), platform24: true));
    await tester.pumpAndSettle();
    expect(text(tester), '21:30');
  });

  testWidgets('the caller can force the clock and change the value', (
    tester,
  ) async {
    Widget fixed(TimeOfDay? value) => app(
      RefractionTimePicker(
        value: value,
        onChanged: (_) {},
        use24HourClock: true,
      ),
    );
    await tester.pumpWidget(fixed(at(8)));
    expect(text(tester), '08:00');
    await tester.pumpWidget(fixed(at(9, 5)));
    expect(text(tester), '09:05');
    await tester.pumpWidget(fixed(null));
    expect(text(tester), '');
  });

  testWidgets('a press opens at the value; a row picks', (tester) async {
    await tester.pumpWidget(app(picker(value: at(14), use24: true)));
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(row('14:00'), findsOneWidget);
    expect(findLineIcon(RefractionIcons.check), findsOneWidget);
    await tester.tap(row('13:45'));
    await tester.pumpAndSettle();
    expect(changes, [at(13, 45)]);
    expect(text(tester), '13:45');
    expect(list, findsNothing);
  });

  testWidgets('Enter takes the typed time and rewrites it', (tester) async {
    await tester.pumpWidget(app(picker()));
    await tester.tap(find.byType(TextField));
    await type(tester, '1007p');
    await key(tester, LogicalKeyboardKey.enter);
    expect(changes, [at(22, 7)]);
    expect(text(tester), '10:07 PM');
    expect(list, findsNothing);
    await type(tester, '');
    await key(tester, LogicalKeyboardKey.numpadEnter);
    expect(changes.last, isNull);
  });

  testWidgets('leaving the field takes the text', (tester) async {
    await tester.pumpWidget(app(picker(use24: true)));
    await tester.tap(find.byType(TextField));
    await type(tester, '930');
    await key(tester, LogicalKeyboardKey.tab);
    expect(changes, [at(9, 30)]);
    expect(list, findsNothing);
  });

  testWidgets('a press outside takes the text and closes', (tester) async {
    await tester.pumpWidget(app(picker(use24: true)));
    await tester.tap(find.byType(TextField));
    await type(tester, '815');
    await tester.tapAt(const Offset(5, 590));
    await tester.pumpAndSettle();
    expect(changes, [at(8, 15)]);
    expect(list, findsNothing);
    await tester.tapAt(const Offset(5, 590));
    expect(changes, hasLength(1));
  });

  testWidgets('a refused entry says why until it is mended', (tester) async {
    await tester.pumpWidget(app(picker(min: at(9), max: at(17), use24: true)));
    await tester.tap(find.byType(TextField));
    await type(tester, 'noon');
    await key(tester, LogicalKeyboardKey.enter);
    expect(find.text('Enter a time like 09:30.'), findsOneWidget);
    await type(tester, '2000');
    expect(find.text('Enter a time like 09:30.'), findsNothing);
    await key(tester, LogicalKeyboardKey.enter);
    expect(find.text('Choose a time between 09:00 and 17:00.'), findsOneWidget);
    expect(changes, isEmpty);
    // Escape puts the value back.
    await key(tester, LogicalKeyboardKey.escape);
    expect(find.textContaining('Choose'), findsNothing);
    expect(text(tester), '');
  });

  testWidgets('the caller can word the refusal', (tester) async {
    await tester.pumpWidget(
      app(picker(invalidMessage: (reason) => 'No: ${reason.name}')),
    );
    await tester.tap(find.byType(TextField));
    await type(tester, '99');
    await key(tester, LogicalKeyboardKey.enter);
    expect(find.text('No: unparseable'), findsOneWidget);
  });

  testWidgets('closed, Up and Down step the time', (tester) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await tester.pumpWidget(
      app(picker(value: at(10, 7), use24: true, focusNode: focus)),
    );
    focus.requestFocus();
    await tester.pumpAndSettle();
    await key(tester, LogicalKeyboardKey.arrowUp);
    expect(changes.last, at(10, 15));
    await key(tester, LogicalKeyboardKey.arrowDown);
    expect(changes.last, at(10));
    expect(list, findsNothing);
    // It steps from what is typed, when that is a time.
    await type(tester, '12:00');
    await key(tester, LogicalKeyboardKey.escape);
    expect(text(tester), '10:00');
    // Typing opens the list; once it is shut, text that is no time is stepped
    // over from the value.
    await type(tester, 'zz');
    await altKey(tester, LogicalKeyboardKey.arrowUp);
    await key(tester, LogicalKeyboardKey.arrowUp);
    expect(changes.last, at(10, 15));
    expect(text(tester), '10:15');
  });

  testWidgets('open, the arrows move, stop at the ends, and Enter picks', (
    tester,
  ) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await tester.pumpWidget(
      app(picker(use24: true, step: 60, focusNode: focus)),
    );
    focus.requestFocus();
    await altKey(tester, LogicalKeyboardKey.arrowDown);
    expect(list, findsOneWidget);
    await key(tester, LogicalKeyboardKey.arrowUp);
    expect(row('23:00'), findsOneWidget);
    await key(tester, LogicalKeyboardKey.arrowDown);
    await key(tester, LogicalKeyboardKey.enter);
    expect(changes, [at(23)]);
    await altKey(tester, LogicalKeyboardKey.arrowDown);
    await key(tester, LogicalKeyboardKey.arrowUp);
    await key(tester, LogicalKeyboardKey.enter);
    expect(changes.last, at(22));
    await altKey(tester, LogicalKeyboardKey.arrowDown);
    await altKey(tester, LogicalKeyboardKey.arrowUp);
    expect(list, findsNothing);
    // With nothing to take, Enter and Escape are for what is around.
    await key(tester, LogicalKeyboardKey.enter);
    await key(tester, LogicalKeyboardKey.escape);
    expect(changes, hasLength(2));
  });

  testWidgets('the last row keeps its distance from the edge', (tester) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await tester.pumpWidget(
      app(picker(use24: true, step: 60, focusNode: focus)),
    );
    focus.requestFocus();
    await altKey(tester, LogicalKeyboardKey.arrowDown);
    await key(tester, LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    final edge = tester.getRect(find.byType(ListView)).bottom;
    expect(edge - tester.getRect(row('23:00')).bottom, greaterThanOrEqualTo(4));
  });

  testWidgets('the time is set as tight as the text around it', (tester) async {
    await tester.pumpWidget(app(picker(use24: true)));
    expect(
      tester
          .widget<EditableText>(find.byType(EditableText))
          .style
          .letterSpacing,
      0,
    );
  });

  testWidgets('from no value, Down starts at the first suggestion', (
    tester,
  ) async {
    await tester.pumpWidget(app(picker(use24: true)));
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    await key(tester, LogicalKeyboardKey.arrowDown);
    await key(tester, LogicalKeyboardKey.enter);
    expect(changes, [at(0)]);
  });

  testWidgets('only an exact match is marked while typing', (tester) async {
    await tester.pumpWidget(app(picker(use24: true)));
    await tester.tap(find.byType(TextField));
    await type(tester, '10:07');
    await key(tester, LogicalKeyboardKey.enter);
    expect(changes, [at(10, 7)]);
    await type(tester, '10:30');
    await key(tester, LogicalKeyboardKey.enter);
    expect(changes.last, at(10, 30));
  });

  testWidgets('after a start, each suggestion says how long', (tester) async {
    await tester.pumpWidget(app(picker(start: at(10), step: 30, use24: true)));
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(find.text('(30 min)'), findsOneWidget);
    expect(find.text('10:30'), findsWidgets);
    expect(find.text('(1 h 30 min)'), findsOneWidget);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(row('11:00')));
    await tester.pumpAndSettle();
    await key(tester, LogicalKeyboardKey.enter);
    expect(changes, [at(11)]);
  });

  testWidgets('the on-screen action key takes the text', (tester) async {
    await tester.pumpWidget(app(picker(use24: true)));
    await tester.tap(find.byType(TextField));
    await tester.enterText(find.byType(TextField), '645');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(changes, [at(6, 45)]);
  });

  testWidgets('an empty range has no list', (tester) async {
    await tester.pumpWidget(app(picker(min: at(17), max: at(9))));
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(list, findsNothing);
  });

  testWidgets('read only or disabled it does not open or change', (
    tester,
  ) async {
    await tester.pumpWidget(app(picker(value: at(9), use24: true)));
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(list, findsOneWidget);
    await tester.pumpWidget(
      app(picker(value: at(9), use24: true, enabled: false)),
    );
    await tester.pumpAndSettle();
    expect(list, findsNothing);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      app(picker(value: at(9), use24: true, readOnly: true)),
    );
    await tester.tap(find.byType(TextField));
    await key(tester, LogicalKeyboardKey.arrowUp);
    expect(list, findsNothing);
    expect(text(tester), '09:00');
    expect(changes, isEmpty);
  });

  testWidgets('without onChanged it still keeps what is chosen', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(const RefractionTimePicker(use24HourClock: true)),
    );
    await type(tester, '9:30');
    await key(tester, LogicalKeyboardKey.enter);
    expect(text(tester), '09:30');
  });

  testWidgets('takes the focus at once when asked, with the list shut', (
    tester,
  ) async {
    await tester.pumpWidget(app(const RefractionTimePicker(autofocus: true)));
    await tester.pumpAndSettle();
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus,
      isTrue,
    );
    expect(list, findsNothing);
  });

  testWidgets('says the suggestion that the arrows mark', (tester) async {
    final said = <String>[];
    tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<Object?>(
      SystemChannels.accessibility,
      (message) async {
        final event = message! as Map<Object?, Object?>;
        if (event['type'] == 'announce') {
          said.add((event['data']! as Map)['message'] as String);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger
          .setMockDecodedMessageHandler<Object?>(
            SystemChannels.accessibility,
            null,
          ),
    );
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(supportsAnnounce: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(
      app(picker(value: at(9), start: at(8, 45), use24: true)),
    );
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    await key(tester, LogicalKeyboardKey.arrowDown);
    expect(said.last, '09:15 (30 min)');
  });

  for (final direction in TextDirection.values) {
    testWidgets('the list lines up with the field, $direction', (tester) async {
      await tester.pumpWidget(app(picker(), direction: direction));
      await tester.tap(find.byType(TextField));
      await tester.pumpAndSettle();
      final field = tester.getRect(find.byType(RefractionTimePicker));
      final rect = tester.getRect(list);
      expect(rect.left, moreOrLessEquals(field.left, epsilon: 2));
      expect(rect.width, moreOrLessEquals(field.width, epsilon: 2));
      expect(rect.height, 238);
    });
  }

  testWidgets('near the bottom the list opens above', (tester) async {
    await tester.pumpWidget(app(picker(), alignment: Alignment.bottomCenter));
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(list).bottom,
      lessThan(tester.getRect(find.byType(TextField)).top),
    );
  });

  testWidgets('large text in a narrow window does not overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(200, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app(picker(value: at(10), start: at(9)), scale: 3));
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(tester.getRect(list).right, lessThanOrEqualTo(200));
  });

  testWidgets('a screen reader hears the field, the list and the refusal', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(app(picker(value: at(9), use24: true)));
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.bySemanticsLabel(RegExp('^Time'))),
      isSemantics(isTextField: true, isExpanded: true),
    );
    expect(find.bySemanticsLabel('Suggested times'), findsOneWidget);
    expect(
      tester.getSemantics(row('09:00')),
      isSemantics(isButton: true, isSelected: true),
    );
    await type(tester, 'x');
    await key(tester, LogicalKeyboardKey.enter);
    expect(
      tester.getSemantics(find.textContaining('Enter a time')),
      isSemantics(isLiveRegion: true),
    );
    handle.dispose();
  });

  testWidgets('the field keeps its cursor keys and what is composing', (
    tester,
  ) async {
    TextEditingValue value() =>
        tester.widget<EditableText>(find.byType(EditableText)).controller.value;
    Future<void> shifted(LogicalKeyboardKey pressed) async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await key(tester, pressed);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    }

    Future<void> compose(String text) async {
      tester.testTextInput.updateEditingValue(
        TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
          composing: TextRange(start: 0, end: text.length),
        ),
      );
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(app(picker(value: at(9, 0), use24: true)));
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    await type(tester, '10:30');
    await shifted(LogicalKeyboardKey.arrowUp);
    expect(value().selection.extentOffset, 0);
    await compose('11');
    await key(tester, LogicalKeyboardKey.enter);
    await key(tester, LogicalKeyboardKey.arrowDown);
    expect(changes, isEmpty);
    expect(text(tester), '11');
  });

  testWidgets('is as tall as its content, not as its room', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.minimalLight(),
          child: Scaffold(
            body: Center(
              child: RefractionTimePicker(value: null, onChanged: (_) {}),
            ),
          ),
        ),
      ),
    );
    expect(
      tester.getSize(find.byType(RefractionTimePicker)).height,
      lessThan(60),
    );
  });

  Widget field({
    bool enabled = true,
    bool readOnly = false,
    RefractionTimePickerStyle? style,
  }) => RefractionTimePicker(
    value: at(9, 30),
    onChanged: (_) {},
    readOnly: readOnly,
    enabled: enabled,
    style: style,
  );

  expectReadableInEveryTheme(
    'a time picker',
    () => Column(
      spacing: 8,
      children: [
        RefractionTimePicker(
          value: null,
          placeholder: '9:30',
          onChanged: (_) {},
        ),
        field(),
        field(readOnly: true),
      ],
    ),
  );

  expectReadableWhenOpen(
    'an open time picker',
    () => SizedBox(
      width: 260,
      child: picker(value: at(10), start: at(9)),
    ),
    (tester) async {
      await tester.tap(find.byType(TextField));
      await tester.pump();
    },
  );

  expectReadableWhenOpen(
    'a refused time',
    () => SizedBox(width: 260, child: picker(value: at(10))),
    (tester) async {
      await tester.enterText(find.byType(TextField), 'soon');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(find.textContaining('Enter a time'), findsOneWidget);
    },
  );

  testWidgets('looks like the other fields', (tester) async {
    final theme = RefractionThemeData.minimalLight();
    Future<AnimatedContainer> box(Widget child) async {
      await tester.pumpWidget(themed(Center(child: child), theme: theme));
      return drawn.drawnBox(tester);
    }

    var frame = await box(field());
    expect(tester.getSize(find.byType(AnimatedContainer)).height, 40);
    expect(drawn.outline(frame).color, theme.colors.input);
    expect(drawn.look(frame).color, theme.colors.background);
    expect(drawn.ring(frame), isNull);
    expect(findLineIcon(RefractionIcons.clock), findsOneWidget);

    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    frame = drawn.drawnBox(tester);
    expect(drawn.ring(frame)!.color, theme.colors.ring);

    frame = await box(field(readOnly: true));
    expect(drawn.look(frame).color, theme.colors.muted);
    await box(field(enabled: false));
    expect(
      tester
          .widget<Opacity>(
            find
                .ancestor(
                  of: find.byType(AnimatedContainer),
                  matching: find.byType(Opacity),
                )
                .first,
          )
          .opacity,
      theme.disabledOpacity,
    );
  });

  testWidgets('a press on the clock opens the list as well', (tester) async {
    await tester.pumpWidget(app(picker(value: at(9))));
    await tester.tap(findLineIcon(RefractionIcons.clock));
    await tester.pumpAndSettle();
    expect(list, findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).focusNode!.hasFocus,
      isTrue,
    );
  });

  testWidgets('a refusal colors the outline, the ring and the words alike', (
    tester,
  ) async {
    const red = Color(0xffaa1100);
    await tester.pumpWidget(
      themed(
        Center(
          child: field(
            style: const RefractionTimePickerStyle(
              invalidColor: red,
              messageStyle: TextStyle(fontSize: 15),
            ),
          ),
        ),
      ),
    );
    await type(tester, 'soon');
    await key(tester, LogicalKeyboardKey.enter);
    final frame = drawn.drawnBox(tester);
    expect(drawn.outline(frame).color, red);
    expect(drawn.ring(frame)!.color, red);
    final words = tester.widget<Text>(find.textContaining('Enter a time'));
    expect(words.style!.color, red);
    expect(words.style!.fontSize, 15);
  });

  testWidgets('its own style wins over the theme\'s, which wins over tokens', (
    tester,
  ) async {
    const own = Color(0xff112233);
    const themes = Color(0xff445566);
    await tester.pumpWidget(
      themed(
        Center(
          child: field(
            style: const RefractionTimePickerStyle(
              borderColor: own,
              menu: RefractionMenuStyle(itemHeight: 50),
            ),
          ),
        ),
        theme: RefractionThemeData.minimalLight().copyWith(
          componentStyles: const [
            RefractionTimePickerStyle(
              background: themes,
              borderColor: themes,
              height: 48,
              listHeight: 200,
              menu: RefractionMenuStyle(
                activeBackground: themes,
                itemHeight: 60,
              ),
            ),
          ],
        ),
      ),
    );
    final frame = drawn.drawnBox(tester);
    expect(drawn.outline(frame).color, own);
    expect(drawn.look(frame).color, themes);
    expect(tester.getSize(find.byType(AnimatedContainer)).height, 48);

    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(tester.getSize(list).height, 198);
    final active = find.byWidgetPredicate((w) => w is MenuRow && w.active);
    expect(tester.getSize(active).height, 50);
    final row = tester.widget<Container>(
      find.descendant(of: active, matching: find.byType(Container)),
    );
    expect((row.decoration! as BoxDecoration).color, themes);
  });

  test('a border of its own also holds under the pointer', () {
    const own = Color(0xff112233);
    const other = RefractionTimePickerStyle(
      hoverBorderColor: Color(0xff445566),
    );
    expect(
      const RefractionTimePickerStyle(
        borderColor: own,
      ).merge(other).hoverBorderColor,
      own,
    );
    expect(
      const RefractionTimePickerStyle().merge(other).hoverBorderColor,
      other.hoverBorderColor,
    );
  });

  testWidgets('keeps the time itself when none is given', (tester) async {
    await tester.pumpWidget(
      app(
        RefractionTimePicker(
          initialValue: at(9, 30),
          use24HourClock: true,
          onChanged: changes.add,
        ),
      ),
    );
    expect(text(tester), '09:30');
    await tester.tap(find.byType(TextField));
    await type(tester, '1015');
    await key(tester, LogicalKeyboardKey.enter);
    expect(changes, [at(10, 15)]);
    expect(text(tester), '10:15');
    await key(tester, LogicalKeyboardKey.arrowUp);
    expect(changes.last, at(10, 30));
  });

  testWidgets('one that is read only shows its time and never changes', (
    tester,
  ) async {
    const hint = Color(0xff334455);
    const fill = Color(0xffddeeff);
    Widget readOnly({TimeOfDay? value}) => app(
      RefractionTimePicker(
        value: value,
        readOnly: true,
        placeholder: 'none',
        onChanged: changes.add,
        style: const RefractionTimePickerStyle(
          readOnlyPlaceholderColor: hint,
          readOnlyBackground: fill,
        ),
      ),
    );
    await tester.pumpWidget(readOnly());
    expect(tester.widget<Text>(find.text('none')).style!.color, hint);
    expect(drawn.look(drawn.drawnBox(tester)).color, fill);
    await tester.pumpWidget(readOnly(value: at(9)));
    await tester.tap(find.byType(TextField));
    await key(tester, LogicalKeyboardKey.arrowUp);
    expect(text(tester), '9:00 AM');
    expect(list, findsNothing);
    expect(changes, isEmpty);
  });

  testWidgets('a check of your own marks it as wrong', (tester) async {
    final theme = RefractionThemeData.minimalLight();
    await tester.pumpWidget(
      themed(
        RefractionTimePicker(value: at(9), invalid: true, onChanged: (_) {}),
        theme: theme,
      ),
    );
    expect(
      drawn.outline(drawn.drawnBox(tester)).color,
      theme.colors.destructiveText,
    );
    expect(find.textContaining('Enter a time'), findsNothing);
  });

  testWidgets('the list opens around the time, and is never too narrow', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        Align(
          alignment: Alignment.centerLeft,
          child: SizedBox(
            width: 90,
            child: picker(value: at(12, 7), use24: true),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(tester.getSize(list).width, moreOrLessEquals(158, epsilon: 2));
    // 12:00 is the nearest one.
    expect(
      tester.getCenter(row('12:00')).dy,
      moreOrLessEquals(tester.getCenter(list).dy, epsilon: 1),
    );
  });

  testWidgets('how long a suggestion is has words and a color of its own', (
    tester,
  ) async {
    const color = Color(0xff335577);
    Widget after(RefractionTimePicker picker) =>
        app(SizedBox(width: 260, child: picker));
    await tester.pumpWidget(
      after(
        RefractionTimePicker(
          start: at(10),
          onChanged: changes.add,
          formatDuration: (duration) => 'plus ${duration.inMinutes}',
          style: const RefractionTimePickerStyle(durationColor: color),
        ),
      ),
    );
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    final words = tester.widget<Text>(find.textContaining('plus 15').first);
    expect(words.style!.color, color);

    final old = RefractionTimePicker(
      // The old name still works.
      // ignore: deprecated_member_use_from_same_package
      durationFormatter: (duration) => '+${duration.inMinutes}',
    );
    expect(old.formatDuration(const Duration(minutes: 5)), '+5');
    // ignore: deprecated_member_use_from_same_package
    expect(old.durationFormatter, old.formatDuration);
  });

  testWidgets('the words for a refusal can have a color of their own', (
    tester,
  ) async {
    const words = Color(0xff223344);
    await tester.pumpWidget(
      themed(
        field(
          style: const RefractionTimePickerStyle(
            messageStyle: TextStyle(color: words),
          ),
        ),
      ),
    );
    await type(tester, 'soon');
    await key(tester, LogicalKeyboardKey.enter);
    expect(
      tester.widget<Text>(find.textContaining('Enter a time')).style!.color,
      words,
    );
  });

  testWidgets('the app is told of an entry that nobody can read', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final reasons = <RefractionTimeInvalidReason?>[];
    await tester.pumpWidget(
      app(
        RefractionTimePicker(
          value: at(9),
          use24HourClock: true,
          max: at(17),
          onChanged: changes.add,
          onInvalidChanged: reasons.add,
        ),
      ),
    );
    await tester.tap(find.byType(TextField));
    await type(tester, 'noon');
    expect(reasons, isEmpty);
    await key(tester, LogicalKeyboardKey.tab);
    expect(reasons, [RefractionTimeInvalidReason.unparseable]);
    // The entry stays, and the time from before is not told again.
    expect(text(tester), 'noon');
    expect(changes, isEmpty);
    expect(
      tester
          .getSemantics(find.bySemanticsLabel(RegExp('^Time')))
          .getSemanticsData()
          .validationResult,
      SemanticsValidationResult.invalid,
    );

    await tester.tap(find.byType(TextField));
    await type(tester, '1800');
    expect(reasons.last, isNull);
    // Also with the list closed, by a press such as one on "Save".
    await altKey(tester, LogicalKeyboardKey.arrowUp);
    expect(list, findsNothing);
    await tester.tapAt(const Offset(5, 590));
    await tester.pumpAndSettle();
    expect(reasons.last, RefractionTimeInvalidReason.outOfRange);
    expect(reasons, hasLength(3));
    expect(changes, isEmpty);
    handle.dispose();
  });

  testWidgets('a new value from the app ends the refusal', (tester) async {
    final reasons = <RefractionTimeInvalidReason?>[];
    Widget fixed(TimeOfDay? value) => app(
      RefractionTimePicker(
        value: value,
        use24HourClock: true,
        onChanged: (_) {},
        onInvalidChanged: reasons.add,
      ),
    );
    await tester.pumpWidget(fixed(at(9)));
    await tester.tap(find.byType(TextField));
    await type(tester, 'noon');
    await key(tester, LogicalKeyboardKey.enter);
    await tester.pumpWidget(fixed(at(12)));
    await tester.pumpAndSettle();
    expect(text(tester), '12:00');
    expect(reasons, [RefractionTimeInvalidReason.unparseable, null]);
    expect(find.textContaining('Enter a time'), findsNothing);
  });
}
