import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'widget_test_helper.dart';

/// Presses [key] while [modifiers] are held down.
Future<void> _press(
  WidgetTester tester,
  LogicalKeyboardKey key, {
  List<LogicalKeyboardKey> modifiers = const [],
  String? character,
}) async {
  for (final modifier in modifiers) {
    await tester.sendKeyDownEvent(modifier);
  }
  await tester.sendKeyDownEvent(key, character: character);
  await tester.sendKeyUpEvent(key);
  for (final modifier in modifiers.reversed) {
    await tester.sendKeyUpEvent(modifier);
  }
  await tester.pump();
}

const _apple = TargetPlatformVariant({TargetPlatform.macOS});
const _other = TargetPlatformVariant({TargetPlatform.windows});

void main() {
  const control = LogicalKeyboardKey.controlLeft;
  const shift = LogicalKeyboardKey.shiftLeft;
  const alt = LogicalKeyboardKey.altLeft;
  const meta = LogicalKeyboardKey.metaLeft;

  var triggered = 0;
  setUp(() => triggered = 0);

  Widget listener(
    List<String> keys, {
    bool enabled = true,
    String? description,
    String? group,
    Widget child = const SizedBox(),
  }) => RefractionShortcutListener(
    keys: keys,
    enabled: enabled,
    description: description,
    group: group,
    onTrigger: () => triggered++,
    child: child,
  );

  group('a listener', () {
    testWidgets('hears Mod as Ctrl', (tester) async {
      await tester.pumpWidget(themed(listener(['Mod', 's'])));
      await _press(tester, LogicalKeyboardKey.keyS);
      await _press(tester, LogicalKeyboardKey.keyS, modifiers: [meta]);
      expect(triggered, 0);
      await _press(tester, LogicalKeyboardKey.keyS, modifiers: [control]);
      expect(triggered, 1);
    }, variant: _other);

    testWidgets('hears Mod as Command on an Apple keyboard', (tester) async {
      await tester.pumpWidget(themed(listener(['Mod', 's'])));
      await _press(tester, LogicalKeyboardKey.keyS, modifiers: [control]);
      expect(triggered, 0);
      await _press(tester, LogicalKeyboardKey.keyS, modifiers: [meta]);
      expect(triggered, 1);
    }, variant: _apple);

    testWidgets('wants exactly its modifiers', (tester) async {
      await tester.pumpWidget(themed(listener(['Ctrl', 'Shift', 'Z'])));
      await _press(tester, LogicalKeyboardKey.keyZ, modifiers: [control]);
      await _press(
        tester,
        LogicalKeyboardKey.keyZ,
        modifiers: [control, shift, alt],
      );
      expect(triggered, 0);
      await _press(
        tester,
        LogicalKeyboardKey.keyZ,
        modifiers: [control, shift],
      );
      expect(triggered, 1);
    }, variant: _other);

    testWidgets('hears a sign with the Shift that types it', (tester) async {
      await tester.pumpWidget(themed(listener(['?'])));
      await _press(tester, LogicalKeyboardKey.slash, character: '/');
      expect(triggered, 0);
      await _press(
        tester,
        LogicalKeyboardKey.slash,
        modifiers: [shift],
        character: '?',
      );
      expect(triggered, 1);
    });

    testWidgets('hears a letter that Option writes as another', (tester) async {
      await tester.pumpWidget(themed(listener(['Alt', 'N'])));
      await _press(
        tester,
        LogicalKeyboardKey.keyN,
        modifiers: [alt],
        character: '˜',
      );
      expect(triggered, 1);
    }, variant: _apple);

    testWidgets('hears a digit that Option writes as another', (tester) async {
      await tester.pumpWidget(themed(listener(['Alt', '0'])));
      await _press(
        tester,
        LogicalKeyboardKey.digit9,
        modifiers: [alt],
        character: 'ª',
      );
      expect(triggered, 0);
      await _press(
        tester,
        LogicalKeyboardKey.digit0,
        modifiers: [alt],
        character: 'º',
      );
      expect(triggered, 1);
    }, variant: _apple);

    testWidgets('hears a named key, and both Enter keys', (tester) async {
      await tester.pumpWidget(themed(listener(['Alt', 'ArrowUp'])));
      await _press(tester, LogicalKeyboardKey.arrowUp, modifiers: [alt]);
      expect(triggered, 1);
      await tester.pumpWidget(themed(listener(['Ctrl', 'Enter'])));
      await _press(tester, LogicalKeyboardKey.enter, modifiers: [control]);
      await _press(
        tester,
        LogicalKeyboardKey.numpadEnter,
        modifiers: [control],
      );
      expect(triggered, 3);
    });

    testWidgets('leaves a letter to the field it is typed into', (
      tester,
    ) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await tester.pumpWidget(
        themed(
          Column(
            children: [
              listener(['S']),
              listener(['Ctrl', 'E']),
              TextField(focusNode: focus),
            ],
          ),
        ),
      );
      await _press(tester, LogicalKeyboardKey.keyS);
      expect(triggered, 1);
      focus.requestFocus();
      await tester.pump();
      await _press(tester, LogicalKeyboardKey.keyS);
      expect(triggered, 1);
      await _press(tester, LogicalKeyboardKey.keyE, modifiers: [control]);
      expect(triggered, 2);
    }, variant: _other);

    testWidgets('leaves a key alone that something has acted on', (
      tester,
    ) async {
      await tester.pumpWidget(
        themed(
          listener(
            ['Escape'],
            child: Focus(
              autofocus: true,
              onKeyEvent: (_, _) => KeyEventResult.handled,
              child: const SizedBox(),
            ),
          ),
        ),
      );
      await tester.pump();
      await _press(tester, LogicalKeyboardKey.escape);
      expect(triggered, 0);
    });

    testWidgets('is the only one that acts, and the older one', (tester) async {
      var newer = 0;
      await tester.pumpWidget(
        themed(
          Column(
            children: [
              listener(['S']),
              RefractionShortcutListener(
                keys: const ['S'],
                onTrigger: () => newer++,
                child: const SizedBox(),
              ),
            ],
          ),
        ),
      );
      await _press(tester, LogicalKeyboardKey.keyS);
      expect((triggered, newer), (1, 0));
    });

    testWidgets('leaves what moves in a text to the field', (tester) async {
      await tester.pumpWidget(
        themed(listener(['Enter'], child: const Material(child: TextField()))),
      );
      await _press(tester, LogicalKeyboardKey.enter);
      expect(triggered, 1);
      await tester.tap(find.byType(TextField));
      await tester.pump();
      await _press(tester, LogicalKeyboardKey.enter);
      expect(triggered, 1);
    });

    testWidgets('hears an arrow while no control has the focus', (
      tester,
    ) async {
      final control = FocusNode();
      addTearDown(control.dispose);
      await tester.pumpWidget(
        themed(
          listener([
            'ArrowRight',
          ], child: Focus(focusNode: control, child: const SizedBox())),
        ),
      );
      await _press(tester, LogicalKeyboardKey.arrowRight);
      expect(triggered, 1);
      control.requestFocus();
      await tester.pump();
      await _press(tester, LogicalKeyboardKey.arrowRight);
      expect(triggered, 1);
    });

    testWidgets('is silent while a dialog is on top', (tester) async {
      await tester.pumpWidget(themed(listener(['S'])));
      final context = tester.element(find.byType(RefractionShortcutListener));
      showDialog<void>(context: context, builder: (_) => const SizedBox());
      await tester.pumpAndSettle();
      await _press(tester, LogicalKeyboardKey.keyS);
      expect(triggered, 0);
      Navigator.of(context).pop();
      await tester.pumpAndSettle();
      await _press(tester, LogicalKeyboardKey.keyS);
      expect(triggered, 1);
    });

    testWidgets('can be turned off, and ends with its widget', (tester) async {
      await tester.pumpWidget(themed(listener(['S'], enabled: false)));
      await _press(tester, LogicalKeyboardKey.keyS);
      expect(triggered, 0);
      await tester.pumpWidget(themed(listener(['S'])));
      await _press(tester, LogicalKeyboardKey.keyS);
      expect(triggered, 1);
      await tester.pumpWidget(themed(const SizedBox()));
      await _press(tester, LogicalKeyboardKey.keyS);
      expect(triggered, 1);
    });
  });

  group('the registry', () {
    final registry = RefractionShortcutRegistry.instance;
    List<(String, String, String?)> listed() => [
      for (final entry in registry.shortcuts)
        (entry.keys.join('+'), entry.description, entry.group),
    ];

    testWidgets('lists a shortcut that says what it does, while it is there', (
      tester,
    ) async {
      var told = 0;
      void tell() => told++;
      registry.addListener(tell);
      addTearDown(() => registry.removeListener(tell));

      await tester.pumpWidget(themed(listener(['S'])));
      expect(listed(), isEmpty);
      await tester.pumpWidget(
        themed(listener(['S'], description: 'Save', group: 'File')),
      );
      expect(listed(), [('S', 'Save', 'File')]);
      expect(told, 1);

      // A new list of the same keys is no other shortcut.
      await tester.pumpWidget(
        themed(listener(['S'], description: 'Save', group: 'File')),
      );
      expect(told, 1);

      await tester.pumpWidget(themed(listener(['E'], description: 'Export')));
      expect(listed(), [('E', 'Export', null)]);
      await tester.pumpWidget(
        themed(listener(['E'], description: 'Export', enabled: false)),
      );
      expect(listed(), isEmpty);
    });

    test('takes away only the shortcut that is given back', () {
      const one = RefractionShortcutEntry(keys: ['A'], description: 'One');
      const two = RefractionShortcutEntry(keys: ['A'], description: 'Two');
      registry
        ..add(one)
        ..add(two)
        ..remove(one)
        ..remove(one);
      expect(registry.shortcuts, [two]);
      registry.remove(two);
      expect(registry.shortcuts, isEmpty);
    });
  });

  test('a common action has its usual keys', () {
    expect(RefractionShortcutAction.redo.keys, ['Mod', 'Shift', 'Z']);
    expect(RefractionShortcutAction.redo.description, 'Redo');
    expect(RefractionShortcutAction.redo.group, 'Editing');
    expect(RefractionShortcutAction.help.keys, ['?']);
  });

  group('a hint', () {
    Widget hint({TextDirection direction = TextDirection.ltr}) => themed(
      const RefractionShortcutProvider(
        child: RefractionShortcutHint(
          shortcut: 'Alt+N',
          platform: RefractionKeyPlatform.apple,
          child: SizedBox(width: 200, height: 36),
        ),
      ),
      direction: direction,
    );
    final badge = find.byType(RefractionShortcutBadge);

    for (final direction in TextDirection.values) {
      testWidgets('shows at the end while Alt is held, ${direction.name}', (
        tester,
      ) async {
        await tester.pumpWidget(hint(direction: direction));
        expect(badge, findsNothing);
        await tester.sendKeyDownEvent(alt);
        await tester.pump();
        expect(find.text('⌥N'), findsOneWidget);
        final box = tester.getRect(find.byType(RefractionShortcutHint));
        expect(box.size, const Size(200, 36));
        expect(tester.getCenter(badge).dy, box.center.dy);
        expect(
          direction == TextDirection.ltr
              ? box.right - tester.getRect(badge).right
              : tester.getRect(badge).left - box.left,
          8,
        );
        await tester.sendKeyUpEvent(alt);
        await tester.pump();
        expect(badge, findsNothing);
      });
    }

    testWidgets('goes when the app is left', (tester) async {
      await tester.pumpWidget(hint());
      await tester.sendKeyDownEvent(alt);
      await tester.pump();
      expect(badge, findsOneWidget);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      expect(badge, findsNothing);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.sendKeyUpEvent(alt);
    });

    testWidgets('can say its keys, and an empty shortcut names none', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        themed(
          const RefractionShortcutProvider(
            child: Column(
              children: [
                RefractionShortcutHint(
                  shortcut: 'Alt+N',
                  semanticLabel: 'Option N',
                  child: SizedBox(width: 200, height: 36),
                ),
                RefractionShortcutHint(
                  shortcut: '',
                  child: SizedBox(width: 200, height: 36),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.sendKeyDownEvent(alt);
      await tester.pump();
      expect(badge, findsOneWidget);
      expect(find.bySemanticsLabel('Option N'), findsOneWidget);
      await tester.sendKeyUpEvent(alt);
      semantics.dispose();
    });

    testWidgets('shows the usual keys of an action, and only in a provider', (
      tester,
    ) async {
      const save = RefractionShortcutHint(
        action: RefractionShortcutAction.save,
        platform: RefractionKeyPlatform.apple,
        child: SizedBox(width: 200, height: 36),
      );
      await tester.pumpWidget(themed(save));
      await tester.sendKeyDownEvent(alt);
      await tester.pump();
      expect(badge, findsNothing);
      await tester.sendKeyUpEvent(alt);

      await tester.pumpWidget(
        themed(const RefractionShortcutProvider(child: save)),
      );
      await tester.sendKeyDownEvent(alt);
      await tester.pump();
      expect(find.text('⌘S'), findsOneWidget);
      await tester.sendKeyUpEvent(alt);
    });
  });
}
