import 'package:flutter/rendering.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/src/components/field.dart';
import 'package:refraction_ui/src/internal/choice_area.dart';
import 'package:refraction_ui/src/internal/field_frame.dart';
import 'package:refraction_ui/src/internal/press_look.dart';
import 'package:refraction_ui/src/internal/pressable.dart';

import 'widget_test_helper.dart';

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

  testWidgets('what is turned off shows that it cannot be pressed', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        Pressable(
          onPressed: null,
          builder: (context, hovered, focused) => const Text('Off'),
        ),
      ),
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: tester.getCenter(find.text('Off')));
    await tester.pump();
    expect(
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
      SystemMouseCursors.forbidden,
    );
  });

  testWidgets('a part with its own node stays apart when not merged', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    for (final merges in [true, false]) {
      await tester.pumpWidget(
        themed(
          Pressable(
            onPressed: () {},
            merges: merges,
            builder: (context, hovered, focused) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Payment'),
                Semantics(container: true, child: const Text('Card or bank')),
              ],
            ),
          ),
        ),
      );
      expect(
        tester.getSemantics(find.text('Payment')).getSemanticsData().label,
        merges ? 'Payment\nCard or bank' : 'Payment',
      );
    }
    semantics.dispose();
  });

  testWidgets('the pointer on a field label hovers its control, not a button '
      'beside its text', (tester) async {
    final hovered = <String, bool>{};
    Widget button(String name) => Pressable(
      onPressed: () {},
      builder: (context, isHovered, focused) {
        hovered[name] = isHovered;
        return const SizedBox(width: 20, height: 20);
      },
    );
    await tester.pumpWidget(
      themed(
        RefractionField(
          label: 'Name',
          child: RefractionFieldControl(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                button('control'),
                BesideFieldText(child: button('beside')),
              ],
            ),
          ),
        ),
      ),
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: tester.getCenter(find.text('Name')));
    await tester.pumpAndSettle();
    expect(hovered, {'control': true, 'beside': false});
    await mouse.removePointer();
  });

  testWidgets('a held Space presses once', (tester) async {
    var presses = 0;
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await tester.pumpWidget(
      themed(
        Pressable(
          focusNode: focus,
          onPressed: () => presses++,
          builder: (context, hovered, focused) =>
              const SizedBox(width: 20, height: 20),
        ),
      ),
    );
    focus.requestFocus();
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.space);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
    expect(presses, 1);
  });
}
