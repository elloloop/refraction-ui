import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/src/internal/choice_area.dart';
import 'package:refraction_ui/src/internal/press_look.dart';
import 'package:refraction_ui/src/internal/pressable.dart';

void main() {
  late List<String> log;
  setUp(() => log = []);

  Widget app(Widget child) => MaterialApp(
    home: Scaffold(
      body: ListView(
        children: [
          SizedBox(height: 60, child: child),
          const SizedBox(height: 2000),
        ],
      ),
    ),
  );

  final areas = <String, Widget Function(bool enabled)>{
    'Pressable': (enabled) => Pressable(
      onPressed: enabled ? () => log.add('press') : null,
      onPressedChanged: (pressed) => log.add(pressed ? 'down' : 'up'),
      builder: (context, hovered, focused) => const Text('Area'),
    ),
    'ChoiceArea': (enabled) => ChoiceArea(
      onPressed: () => log.add('press'),
      disabled: !enabled,
      onPressedChanged: (pressed) => log.add(pressed ? 'down' : 'up'),
      builder: (context, hovered, focused) => const Text('Area'),
    ),
  };

  for (final MapEntry(key: name, value: area) in areas.entries) {
    group('$name tells its owner', () {
      testWidgets('when a press begins, and that it ends before it acts', (
        tester,
      ) async {
        await tester.pumpWidget(app(area(true)));
        final finger = await tester.press(find.text('Area'));
        await tester.pump(kPressTimeout);
        expect(log, ['down']);
        await finger.up();
        expect(log, ['down', 'up', 'press']);
      });

      testWidgets('that a press is over when it becomes a scroll', (
        tester,
      ) async {
        await tester.pumpWidget(app(area(true)));
        final finger = await tester.press(find.text('Area'));
        await tester.pump(kPressTimeout);
        await finger.moveBy(const Offset(0, -80));
        expect(log, ['down', 'up']);
        await finger.up();
        expect(log, ['down', 'up'], reason: 'a scroll does not press');
      });

      testWidgets('that a press is over when the system takes the pointer', (
        tester,
      ) async {
        await tester.pumpWidget(app(area(true)));
        final finger = await tester.press(find.text('Area'));
        await tester.pump(kPressTimeout);
        await finger.cancel();
        expect(log, ['down', 'up']);
      });

      testWidgets('that a press is over when it is disabled in it', (
        tester,
      ) async {
        await tester.pumpWidget(app(area(true)));
        final finger = await tester.press(find.text('Area'));
        await tester.pump(kPressTimeout);
        await tester.pumpWidget(app(area(false)));
        expect(log, ['down', 'up']);
        await finger.up();
        expect(log, ['down', 'up']);
      });

      testWidgets('nothing once it is gone', (tester) async {
        await tester.pumpWidget(app(area(true)));
        final finger = await tester.press(find.text('Area'));
        await tester.pump(kPressTimeout);
        await tester.pumpWidget(app(const SizedBox()));
        await finger.up();
        expect(log, ['down']);
      });

      testWidgets('nothing while it is disabled', (tester) async {
        await tester.pumpWidget(app(area(false)));
        final finger = await tester.press(find.text('Area'));
        await tester.pump(kPressTimeout);
        await finger.up();
        expect(log, isEmpty);
      });

      testWidgets('nothing of a key, which has no length', (tester) async {
        await tester.pumpWidget(app(area(true)));
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        expect(log, ['press']);
      });
    });
  }

  Widget draw(BuildContext context, bool hovered, bool focused, bool pressed) =>
      Text(pressed ? 'Held' : 'Free');
  final looks = <String, Widget Function(bool enabled)>{
    'PressLook': (enabled) =>
        PressLook(onPressed: enabled ? () {} : null, builder: draw),
    'ChoiceLook': (enabled) =>
        ChoiceLook(onPressed: () {}, disabled: !enabled, builder: draw),
  };

  for (final MapEntry(key: name, value: look) in looks.entries) {
    group(name, () {
      testWidgets('draws the press while it lasts', (tester) async {
        await tester.pumpWidget(app(look(true)));
        final finger = await tester.press(find.text('Free'));
        await tester.pump(kPressTimeout);
        expect(find.text('Held'), findsOneWidget);
        await finger.up();
        await tester.pump();
        expect(find.text('Free'), findsOneWidget);
      });

      // The press ends in the middle of the build that disables it, when a
      // widget may not ask for another one.
      testWidgets('forgets a press that it was disabled in', (tester) async {
        await tester.pumpWidget(app(look(true)));
        final finger = await tester.press(find.text('Free'));
        await tester.pump(kPressTimeout);
        await tester.pumpWidget(app(look(false)));
        expect(tester.takeException(), isNull);
        expect(find.text('Free'), findsOneWidget);
        await finger.up();
        await tester.pumpWidget(app(look(true)));
        expect(find.text('Free'), findsOneWidget);
      });

      testWidgets('can go away during a press', (tester) async {
        await tester.pumpWidget(app(look(true)));
        final finger = await tester.press(find.text('Free'));
        await tester.pump(kPressTimeout);
        await tester.pumpWidget(app(const SizedBox()));
        await finger.up();
        expect(tester.takeException(), isNull);
      });
    });
  }
}
