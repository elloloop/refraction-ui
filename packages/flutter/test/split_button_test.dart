import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

import 'line_icon_find.dart';

void main() {
  final saved = <String>[];
  final openings = <bool>[];

  setUp(() {
    saved.clear();
    openings.clear();
  });

  final items = <RefractionDropdownEntry>[
    RefractionDropdownItem(
      label: 'Save a copy',
      onSelected: () => saved.add('copy'),
    ),
    const RefractionDropdownItem(label: 'Locked', disabled: true),
    const RefractionDropdownDivider(),
    RefractionDropdownGroup(
      label: 'Send',
      children: [
        RefractionDropdownItem(
          label: 'Publish',
          onSelected: () => saved.add('publish'),
        ),
        RefractionDropdownSubmenu(
          label: 'Export',
          children: [
            RefractionDropdownItem(
              label: 'PDF',
              onSelected: () => saved.add('pdf'),
            ),
            RefractionDropdownItem(
              label: 'Plain text',
              onSelected: () => saved.add('text'),
            ),
          ],
        ),
      ],
    ),
  ];

  Widget app(
    Widget child, {
    TextDirection direction = TextDirection.ltr,
    RefractionThemeData? data,
    Key? key,
  }) => MaterialApp(
    key: key,
    builder: (context, app) => Directionality(
      textDirection: direction,
      child: RefractionTheme(
        data: data ?? RefractionThemeData.minimalLight(),
        child: app!,
      ),
    ),
    home: Scaffold(body: Center(child: child)),
  );

  Widget button({
    bool enabled = true,
    bool menuEnabled = true,
    VoidCallback? onPressed,
    bool noAction = false,
    String menuLabel = 'More options',
    RefractionSplitButtonMenuAlign align = RefractionSplitButtonMenuAlign.end,
    RefractionButtonVariant variant = RefractionButtonVariant.primary,
    RefractionButtonSize size = RefractionButtonSize.defaultSize,
    List<RefractionDropdownEntry>? entries,
  }) => RefractionSplitButton(
    onPressed: noAction ? null : onPressed ?? () => saved.add('save'),
    enabled: enabled,
    menuEnabled: menuEnabled,
    menuLabel: menuLabel,
    menuAlign: align,
    variant: variant,
    size: size,
    items: entries ?? items,
    onOpenChanged: openings.add,
    child: const Text('Save'),
  );

  final caret = findLineIcon(RefractionIcons.chevronDown);

  /// The painted boxes of the action and the caret.
  final painted = find.descendant(
    of: find.descendant(
      of: find.byType(RefractionSplitButton),
      matching: find.byType(MergeSemantics),
    ),
    matching: find.byType(Container),
  );
  BoxDecoration box(WidgetTester tester, Finder part) =>
      tester.widget<Container>(part).decoration! as BoxDecoration;

  Future<void> key(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }

  bool focused(WidgetTester tester, String label) =>
      Focus.of(tester.element(find.text(label))).hasPrimaryFocus;

  /// Puts the keyboard's focus on the caret.
  Future<void> tabToCaret(WidgetTester tester) async {
    await key(tester, LogicalKeyboardKey.tab);
    await key(tester, LogicalKeyboardKey.tab);
  }

  expectReadableInEveryTheme(
    'every split button',
    () => Wrap(
      children: [
        for (final variant in RefractionButtonVariant.values)
          for (final size in RefractionButtonSize.values)
            if (!const {
              RefractionButtonSize.icon,
              RefractionButtonSize.iconSm,
              RefractionButtonSize.iconXs,
            }.contains(size))
              RefractionSplitButton(
                variant: variant,
                size: size,
                onPressed: () {},
                items: items,
                child: Text(variant.name),
              ),
      ],
    ),
  );

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const themed = Color(0xFF445566);
    const every = Color(0xFF778899);
    final tokens = RefractionThemeData.minimalLight();
    const everyButton = RefractionButtonStyle(
      background: every,
      height: 50,
      borderRadius: BorderRadius.all(Radius.circular(25)),
    );
    const splitButtons = RefractionSplitButtonStyle(
      button: RefractionButtonStyle(background: themed),
      caretWidth: 60,
      caretSize: 24,
    );
    for (final (
          List<RefractionComponentStyle<dynamic>> styles,
          style,
          fill,
          caretSize,
          glyph,
        )
        in [
          (
            const <RefractionComponentStyle<dynamic>>[],
            null,
            tokens.colors.primary,
            const Size(40, 40),
            16.0,
          ),
          (const [everyButton], null, every, const Size(50, 50), 16.0),
          (
            const [everyButton, splitButtons],
            null,
            themed,
            const Size(60, 50),
            24.0,
          ),
          (
            const [everyButton, splitButtons],
            const RefractionSplitButtonStyle(
              button: RefractionButtonStyle(background: own),
              caretSize: 20,
            ),
            own,
            const Size(60, 50),
            20.0,
          ),
        ]) {
      await tester.pumpWidget(
        app(
          data: tokens.copyWith(componentStyles: styles),
          RefractionSplitButton(
            onPressed: () {},
            items: items,
            style: style,
            child: const Text('Save'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(box(tester, painted.first).color, fill);
      expect(box(tester, painted.last).color, fill);
      expect(tester.getSize(painted.last), caretSize);
      expect(tester.getSize(caret), Size.square(glyph));
    }
    // Round on the outside, square where the parts meet.
    const round = Radius.circular(25);
    expect(
      box(tester, painted.first).borderRadius,
      const BorderRadius.only(topLeft: round, bottomLeft: round),
    );
    expect(
      box(tester, painted.last).borderRadius,
      const BorderRadius.only(topRight: round, bottomRight: round),
    );
  });

  testWidgets('right to left, the round corners change sides', (tester) async {
    await tester.pumpWidget(app(button(), direction: TextDirection.rtl));
    final action = box(tester, painted.first).borderRadius! as BorderRadius;
    expect(action.topLeft, Radius.zero);
    expect(action.topRight, isNot(Radius.zero));
  });

  testWidgets('the parts are equally high when the label takes two lines', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        SizedBox(
          width: 180,
          child: RefractionSplitButton(
            onPressed: () {},
            items: items,
            child: const Text('Save all of the changes now'),
          ),
        ),
      ),
    );
    final action = tester.getRect(painted.first);
    final arrow = tester.getRect(painted.last);
    expect(action.height, greaterThan(44));
    expect((arrow.top, arrow.bottom), (action.top, action.bottom));
    expect(arrow.left, action.right);
  });

  testWidgets('an outline is shared where the parts meet', (tester) async {
    await tester.pumpWidget(
      app(button(variant: RefractionButtonVariant.outline)),
    );
    final action = box(tester, painted.first).border! as BorderDirectional;
    final arrow = box(tester, painted.last).border! as BorderDirectional;
    expect(action.end, BorderSide.none);
    expect(arrow.start.color, RefractionThemeData.minimalLight().colors.input);
  });

  testWidgets('the caret is tinted while its menu is open', (tester) async {
    await tester.pumpWidget(app(button()));
    final closed = box(tester, painted.last).color;
    await tester.tap(caret);
    await tester.pumpAndSettle();
    expect(box(tester, painted.last).color, isNot(closed));
    expect(box(tester, painted.first).color, closed);
    await tester.tap(caret);
    await tester.pumpAndSettle();
    expect(box(tester, painted.last).color, closed);
  });

  testWidgets('the focus does not move anything', (tester) async {
    await tester.pumpWidget(app(button()));
    final label = tester.getRect(find.text('Save'));
    final arrow = tester.getRect(caret);
    await key(tester, LogicalKeyboardKey.tab);
    expect(tester.getRect(find.text('Save')), label);
    await key(tester, LogicalKeyboardKey.tab);
    expect(tester.getRect(caret), arrow);
  });

  testWidgets('a shadow of the caret does not lie on the action', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        RefractionSplitButton(
          onPressed: () {},
          items: items,
          style: const RefractionSplitButtonStyle(
            button: RefractionButtonStyle(shadow: [BoxShadow(blurRadius: 12)]),
          ),
          child: const Text('Save'),
        ),
      ),
    );
    final clip = tester.widget<ClipRect>(
      find.descendant(
        of: find.byType(RefractionSplitButton),
        matching: find.byType(ClipRect),
      ),
    );
    final shown = clip.clipper!.getClip(const Size(44, 44));
    expect(shown.left, 0);
    expect(shown.right, greaterThan(44));
    // The clip does not get in the way of a press.
    await tester.tap(caret);
    await tester.pumpAndSettle();
    expect(find.text('Publish'), findsOneWidget);
  });

  testWidgets('the action and the caret do different things', (tester) async {
    await tester.pumpWidget(app(button()));
    await tester.tap(find.text('Save'));
    expect(saved, ['save']);
    expect(find.text('Save a copy'), findsNothing);

    await tester.tap(caret);
    await tester.pumpAndSettle();
    expect(find.text('Save a copy'), findsOneWidget);
    expect(openings, [true]);

    await tester.tap(find.text('Save a copy'));
    await tester.pumpAndSettle();
    expect(saved, ['save', 'copy']);
    expect(find.text('Save a copy'), findsNothing);
    expect(openings, [true, false]);
  });

  testWidgets('a second press on the caret and a press outside close', (
    tester,
  ) async {
    await tester.pumpWidget(app(button()));
    await tester.tap(caret);
    await tester.pumpAndSettle();
    await tester.tap(caret);
    await tester.pumpAndSettle();
    expect(find.text('Publish'), findsNothing);

    await tester.tap(caret);
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.text('Publish'), findsNothing);
  });

  testWidgets('the keyboard opens, moves, and Escape gives the focus back', (
    tester,
  ) async {
    await tester.pumpWidget(app(button()));
    await tabToCaret(tester);
    await key(tester, LogicalKeyboardKey.arrowDown);
    expect(focused(tester, 'Save a copy'), isTrue);

    // The disabled row is passed over.
    await key(tester, LogicalKeyboardKey.arrowDown);
    expect(focused(tester, 'Publish'), isTrue);
    await key(tester, LogicalKeyboardKey.end);
    expect(focused(tester, 'Export'), isTrue);
    await key(tester, LogicalKeyboardKey.home);
    expect(focused(tester, 'Save a copy'), isTrue);

    await key(tester, LogicalKeyboardKey.escape);
    expect(find.text('Publish'), findsNothing);
    expect(Focus.of(tester.element(caret)).hasPrimaryFocus, isTrue);
  });

  testWidgets('Enter on the caret opens on the first row and chooses it', (
    tester,
  ) async {
    await tester.pumpWidget(app(button()));
    await tabToCaret(tester);
    await key(tester, LogicalKeyboardKey.enter);
    expect(focused(tester, 'Save a copy'), isTrue);
    await key(tester, LogicalKeyboardKey.enter);
    expect(saved, ['copy']);
    expect(find.text('Publish'), findsNothing);
  });

  testWidgets('typing a label moves to it, and a pause starts again', (
    tester,
  ) async {
    await tester.pumpWidget(app(button()));
    await tabToCaret(tester);
    await key(tester, LogicalKeyboardKey.arrowDown);

    await key(tester, LogicalKeyboardKey.keyP);
    expect(focused(tester, 'Publish'), isTrue);
    await tester.pump(const Duration(seconds: 1));
    await key(tester, LogicalKeyboardKey.keyE);
    expect(focused(tester, 'Export'), isTrue);
    await tester.pump(const Duration(seconds: 1));
    await key(tester, LogicalKeyboardKey.keyS);
    expect(focused(tester, 'Save a copy'), isTrue);
    // Nothing starts with this, so the focus stays.
    await key(tester, LogicalKeyboardKey.keyZ);
    expect(focused(tester, 'Save a copy'), isTrue);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('a submenu opens to the side and chooses', (tester) async {
    await tester.pumpWidget(app(button()));
    await tabToCaret(tester);
    await key(tester, LogicalKeyboardKey.arrowDown);
    await key(tester, LogicalKeyboardKey.end);
    await key(tester, LogicalKeyboardKey.arrowRight);
    expect(focused(tester, 'PDF'), isTrue);
    await key(tester, LogicalKeyboardKey.keyP);
    expect(focused(tester, 'Plain text'), isTrue);
    await key(tester, LogicalKeyboardKey.arrowLeft);
    expect(focused(tester, 'Export'), isTrue);
    expect(find.text('PDF'), findsNothing);
    await key(tester, LogicalKeyboardKey.arrowRight);
    await key(tester, LogicalKeyboardKey.enter);
    expect(saved, ['pdf']);
    expect(find.text('Publish'), findsNothing);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('Tab closes the menu and moves on from the caret', (
    tester,
  ) async {
    final after = FocusNode();
    addTearDown(after.dispose);
    await tester.pumpWidget(
      app(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            button(),
            TextButton(
              focusNode: after,
              onPressed: () {},
              child: const Text('after'),
            ),
          ],
        ),
      ),
    );
    await tabToCaret(tester);
    await key(tester, LogicalKeyboardKey.arrowDown);
    await key(tester, LogicalKeyboardKey.tab);
    expect(find.text('Publish'), findsNothing);
    expect(after.hasPrimaryFocus, isTrue);
  });

  testWidgets('a pointer opens without taking a row; arrows then enter', (
    tester,
  ) async {
    await tester.pumpWidget(app(button()));
    await tester.tap(caret);
    await tester.pumpAndSettle();
    expect(focused(tester, 'Save a copy'), isFalse);
    await key(tester, LogicalKeyboardKey.arrowUp);
    expect(focused(tester, 'Export'), isTrue);

    await tester.tap(caret);
    await tester.pumpAndSettle();
    await tester.tap(caret);
    await tester.pumpAndSettle();
    await key(tester, LogicalKeyboardKey.arrowDown);
    expect(focused(tester, 'Save a copy'), isTrue);

    await tester.tap(caret);
    await tester.pumpAndSettle();
    await tester.tap(caret);
    await tester.pumpAndSettle();
    await key(tester, LogicalKeyboardKey.end);
    expect(focused(tester, 'Export'), isTrue);
  });

  testWidgets('each part can be disabled, or both', (tester) async {
    await tester.pumpWidget(app(button(noAction: true)));
    await tester.tap(find.text('Save'));
    await tester.tap(caret);
    await tester.pumpAndSettle();
    expect(saved, isEmpty);
    expect(find.text('Publish'), findsOneWidget);

    // Turning the menu off shuts it.
    await tester.pumpWidget(app(button(menuEnabled: false)));
    await tester.pumpAndSettle();
    expect(find.text('Publish'), findsNothing);
    await tester.tap(caret, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('Publish'), findsNothing);

    await tester.pumpWidget(app(button(enabled: false)));
    await tester.tap(find.text('Save'));
    await tester.tap(caret, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(saved, isEmpty);
    expect(find.text('Publish'), findsNothing);

    await tester.pumpWidget(app(button(entries: const [])));
    await tester.tap(caret, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(openings, [true, false]);
  });

  group('an app that keeps the menu open or shut itself', () {
    Widget kept(bool? isOpen, {bool enabled = true, bool defaultOpen = false}) {
      return app(
        RefractionSplitButton(
          onPressed: () {},
          enabled: enabled,
          items: items,
          isOpen: isOpen,
          defaultOpen: defaultOpen,
          onOpenChanged: openings.add,
          child: const Text('Save'),
        ),
      );
    }

    testWidgets('is asked, and decides', (tester) async {
      await tester.pumpWidget(kept(false));
      await tester.tap(caret);
      await tester.pumpAndSettle();
      expect(openings, [true]);
      expect(find.text('Publish'), findsNothing);

      await tester.pumpWidget(kept(true));
      await tester.pumpAndSettle();
      expect(find.text('Publish'), findsOneWidget);
      // It knows this already.
      expect(openings, [true]);

      await key(tester, LogicalKeyboardKey.escape);
      expect(openings, [true, false]);
      // It did not agree.
      expect(find.text('Publish'), findsOneWidget);

      await tester.pumpWidget(kept(false));
      await tester.pumpAndSettle();
      expect(find.text('Publish'), findsNothing);
      expect(openings, [true, false]);
    });

    testWidgets('hears that a disabled button shut it', (tester) async {
      await tester.pumpWidget(kept(true));
      await tester.pumpAndSettle();
      expect(find.text('Publish'), findsOneWidget);
      await tester.pumpWidget(kept(true, enabled: false));
      await tester.pumpAndSettle();
      expect(find.text('Publish'), findsNothing);
      expect(openings, [false]);
    });

    testWidgets('can also only say how it begins', (tester) async {
      await tester.pumpWidget(kept(null, defaultOpen: true));
      await tester.pumpAndSettle();
      expect(find.text('Publish'), findsOneWidget);
      expect(openings, isEmpty);
      await key(tester, LogicalKeyboardKey.escape);
      expect(find.text('Publish'), findsNothing);
      expect(openings, [false]);
    });

    testWidgets('gives the first row the focus after a key', (tester) async {
      bool? open = false;
      late StateSetter rebuild;
      await tester.pumpWidget(
        app(
          StatefulBuilder(
            builder: (context, setState) {
              rebuild = setState;
              return RefractionSplitButton(
                onPressed: () {},
                items: items,
                isOpen: open,
                onOpenChanged: (next) => rebuild(() => open = next),
                child: const Text('Save'),
              );
            },
          ),
        ),
      );
      await tabToCaret(tester);
      await key(tester, LogicalKeyboardKey.arrowDown);
      expect(focused(tester, 'Save a copy'), isTrue);
      await key(tester, LogicalKeyboardKey.escape);
      expect(open, isFalse);
      expect(find.text('Publish'), findsNothing);
    });
  });

  testWidgets('while the action loads it keeps its width and the focus', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    Widget save({bool isLoading = false, String? loadingLabel}) => app(
      RefractionSplitButton(
        onPressed: () => saved.add('save'),
        isLoading: isLoading,
        loadingLabel: loadingLabel,
        items: items,
        child: const Text('Save the document'),
      ),
    );
    await tester.pumpWidget(save());
    final width = tester.getSize(painted.first).width;
    await key(tester, LogicalKeyboardKey.tab);
    final focus = FocusManager.instance.primaryFocus;

    await tester.pumpWidget(save(isLoading: true));
    await tester.pump(const Duration(milliseconds: 300));
    // The action and the caret, which is as wide as the button is high.
    expect(
      tester.getSize(find.byType(RefractionSplitButton)).width,
      width + 40,
    );
    expect(FocusManager.instance.primaryFocus, focus);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Save the document')),
      isSemantics(isButton: true, isEnabled: false),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.tapAt(
      tester.getTopLeft(find.byType(RefractionSplitButton)) +
          const Offset(20, 22),
    );
    await tester.pump();
    expect(saved, isEmpty);

    await tester.pumpWidget(save(isLoading: true, loadingLabel: 'Saving…'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Saving…'), findsOneWidget);
    expect(find.bySemanticsLabel('Saving…'), findsOneWidget);
    expect(find.bySemanticsLabel('Save the document'), findsNothing);

    // The menu is still there.
    await tester.tap(caret);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Publish'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('keys press the action, not while it loads', (tester) async {
    final handle = tester.ensureSemantics();
    Widget save({bool isLoading = false}) => app(
      RefractionSplitButton(
        onPressed: () => saved.add('save'),
        isLoading: isLoading,
        shortcut: 'Alt+S',
        items: items,
        child: const Text('Save'),
      ),
    );
    Future<void> press() async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await tester.pump();
    }

    await tester.pumpWidget(save());
    expect(
      tester.getSemantics(find.bySemanticsLabel('Save')),
      isSemantics(hint: 'Alt S'),
    );
    await press();
    expect(saved, ['save']);
    await tester.pumpWidget(save(isLoading: true));
    await press();
    expect(saved, ['save']);
    handle.dispose();
  });

  testWidgets('another drawing can stand in the place of the arrow', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      app(
        RefractionSplitButton(
          onPressed: () {},
          items: items,
          caret: const Icon(Icons.more_horiz, semanticLabel: 'dots'),
          child: const Text('Save'),
        ),
      ),
    );
    expect(caret, findsNothing);
    expect(find.bySemanticsLabel('More options'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.more_horiz));
    await tester.pumpAndSettle();
    expect(find.text('Publish'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('the focus ring is whole, with a gap in the page’s colour', (
    tester,
  ) async {
    const gap = Color(0xFF123456);
    for (final (styles, expected) in [
      (
        const <RefractionComponentStyle<dynamic>>[],
        RefractionThemeData.minimalLight().colors.background,
      ),
      (const [RefractionSplitButtonStyle(ringGapColor: gap)], gap),
    ]) {
      await tester.pumpWidget(
        app(
          button(),
          data: RefractionThemeData.minimalLight().copyWith(
            componentStyles: styles,
          ),
          key: UniqueKey(),
        ),
      );
      final parts = find.descendant(
        of: find.byType(RefractionSplitButton),
        matching: find.byType(MergeSemantics),
      );
      final row = find.descendant(
        of: find.byType(RefractionSplitButton),
        matching: find.byType(Stack),
      );
      for (final label in ['action', 'caret']) {
        await key(tester, LogicalKeyboardKey.tab);
        // In front of the other one, which would cover a side of the ring.
        expect(
          tester.widget<Stack>(row.first).children.last.key,
          ValueKey(label),
        );
        final colors = tester
            .widgetList<DecoratedBox>(
              find.descendant(
                of: parts.last,
                matching: find.byType(DecoratedBox),
              ),
            )
            .map((box) => box.decoration)
            .whereType<BoxDecoration>()
            .map((box) => box.border?.top.color);
        expect(colors, contains(expected), reason: label);
      }
    }
  });

  testWidgets('a screen reader hears two buttons and whether it is open', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(app(button(menuLabel: '  ')));
    expect(
      tester.getSemantics(find.bySemanticsLabel('Save')),
      isSemantics(label: 'Save', isButton: true, isEnabled: true),
    );
    final named = find.bySemanticsLabel('More options');
    expect(
      tester.getSemantics(named),
      isSemantics(isButton: true, hasExpandedState: true, isExpanded: false),
    );
    await tester.tap(caret);
    await tester.pumpAndSettle();
    // The open menu has the same name, and comes after the caret.
    expect(tester.getSemantics(named.first), isSemantics(isExpanded: true));
    handle.dispose();
  });

  testWidgets('takes presses around it and no more room than it is drawn', (
    tester,
  ) async {
    await tester.pumpWidget(app(button(size: RefractionButtonSize.sm)));
    final whole = tester.getRect(find.byType(RefractionSplitButton));
    expect(whole.height, 32);
    expect(tester.getSize(painted.last), const Size(32, 32));
    expect(
      tester.getRect(painted.first).right,
      tester.getRect(painted.last).left,
    );

    await tester.tapAt(whole.topLeft + const Offset(8, -5));
    expect(saved, ['save']);
    await tester.tapAt(whole.topRight + const Offset(5, 8));
    await tester.pumpAndSettle();
    expect(find.text('Publish'), findsOneWidget);
  });

  testWidgets('a narrow part takes presses further out, not toward the seam', (
    tester,
  ) async {
    for (final direction in TextDirection.values) {
      // 40 high, so each square part lacks 4 of the 44 a press gets.
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        app(button(size: RefractionButtonSize.icon), direction: direction),
      );
      saved.clear();
      final whole = tester.getRect(find.byType(RefractionSplitButton));
      final out = direction == TextDirection.ltr ? 1.0 : -1.0;
      final start = direction == TextDirection.ltr
          ? whole.centerLeft
          : whole.centerRight;
      final end = direction == TextDirection.ltr
          ? whole.centerRight
          : whole.centerLeft;

      await tester.tapAt(start - Offset(3 * out, 0));
      expect(saved, ['save'], reason: direction.name);
      await tester.tapAt(end + Offset(3 * out, 0));
      await tester.pumpAndSettle();
      expect(find.text('Publish'), findsOneWidget, reason: direction.name);
    }
  });

  testWidgets('a part that is turned off fades as one piece', (tester) async {
    Iterable<double> faded() => tester
        .widgetList<Opacity>(
          find.ancestor(of: painted, matching: find.byType(Opacity)),
        )
        .map((opacity) => opacity.opacity)
        .where((opacity) => opacity < 1);
    final fill = RefractionThemeData.minimalLight().colors.primary;

    await tester.pumpWidget(app(button()));
    expect(faded(), isEmpty);
    await tester.pumpWidget(app(button(enabled: false)));
    await tester.pumpAndSettle();
    expect(faded(), isNotEmpty);
    // Its colours are those of a part that is turned on.
    expect(box(tester, painted.first).color, fill);
    expect(box(tester, painted.last).color, fill);
  });

  testWidgets('a screen reader calls the menu what the caret is called', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(app(button(menuLabel: 'Other ways to save')));
    await tester.tap(caret);
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Other ways to save'), findsNWidgets(2));
    handle.dispose();
  });

  testWidgets('the menu lines up with the button in both directions', (
    tester,
  ) async {
    Future<(Rect, Rect)> open(
      TextDirection direction,
      RefractionSplitButtonMenuAlign align,
    ) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(app(button(align: align), direction: direction));
      await tester.tap(caret);
      await tester.pumpAndSettle();
      return (
        tester.getRect(find.byType(RefractionSplitButton)),
        tester.getRect(
          find
              .ancestor(
                of: find.text('Publish'),
                matching: find.byType(Material),
              )
              .first,
        ),
      );
    }

    var (control, row) = await open(
      TextDirection.ltr,
      RefractionSplitButtonMenuAlign.end,
    );
    expect(row.right, control.right);
    (control, row) = await open(
      TextDirection.ltr,
      RefractionSplitButtonMenuAlign.start,
    );
    expect(row.left, control.left);
    (control, row) = await open(
      TextDirection.ltr,
      RefractionSplitButtonMenuAlign.center,
    );
    expect(row.center.dx, moreOrLessEquals(control.center.dx, epsilon: 1));
    (control, row) = await open(
      TextDirection.rtl,
      RefractionSplitButtonMenuAlign.end,
    );
    expect(row.left, control.left);
    // Right to left, the caret is on the left.
    expect(
      tester.getCenter(caret).dx,
      lessThan(tester.getCenter(find.text('Save').first).dx),
    );
  });

  testWidgets('its menu is the one every menu draws, 4 from the button', (
    tester,
  ) async {
    const brand = Color(0xFF112233);
    final data = RefractionThemeData.minimalLight().copyWith(
      componentStyles: const [RefractionMenuStyle(background: brand)],
    );
    final surface = find.ancestor(
      of: find.text('Locked'),
      matching: find.byWidgetPredicate(
        (widget) => widget is Material && widget.color == brand,
      ),
    );
    for (final size in [
      RefractionButtonSize.sm,
      RefractionButtonSize.defaultSize,
      RefractionButtonSize.lg,
    ]) {
      for (final alignment in [Alignment.center, Alignment.bottomCenter]) {
        await tester.pumpWidget(
          app(
            Align(
              alignment: alignment,
              child: button(size: size),
            ),
            data: data,
            key: UniqueKey(),
          ),
        );
        final seen = tester.getRect(painted.first);
        await tester.tap(caret);
        await tester.pumpAndSettle();
        final menu = tester.getRect(surface);
        expect(
          alignment == Alignment.center
              ? menu.top - seen.bottom
              : seen.top - menu.bottom,
          moreOrLessEquals(4, epsilon: 0.1),
          reason: '$size $alignment',
        );
      }
    }
  });

  testWidgets('its menu is as wide as its rows need, and at least 160', (
    tester,
  ) async {
    Future<(Rect, Rect)> open({
      String label = 'PDF',
      double? menuWidth,
      List<RefractionMenuStyle> styles = const [],
      RefractionSplitButtonMenuAlign align = RefractionSplitButtonMenuAlign.end,
    }) async {
      await tester.pumpWidget(
        app(
          RefractionSplitButton(
            onPressed: () {},
            menuWidth: menuWidth,
            menuAlign: align,
            items: [RefractionDropdownItem(label: label, onSelected: () {})],
            child: const Text('Save'),
          ),
          data: RefractionThemeData.minimalLight().copyWith(
            componentStyles: styles,
          ),
          key: UniqueKey(),
        ),
      );
      await tester.tap(caret);
      await tester.pumpAndSettle();
      return (
        tester.getRect(find.byType(RefractionSplitButton)),
        tester.getRect(
          find
              .ancestor(of: find.text(label), matching: find.byType(Material))
              .at(1),
        ),
      );
    }

    expect((await open()).$2.width, 160);
    expect((await open(menuWidth: 240)).$2.width, 240);
    const themed = [RefractionMenuStyle(width: 200)];
    expect((await open(styles: themed)).$2.width, 200);
    expect((await open(menuWidth: 240, styles: themed)).$2.width, 240);

    // As wide as it turned out to be, it is still in line with the button.
    const long = 'Export it as plain text';
    for (final align in RefractionSplitButtonMenuAlign.values) {
      final (control, menu) = await open(label: long, align: align);
      expect(menu.width, greaterThan(300), reason: '$align');
      final (on, at) = switch (align) {
        RefractionSplitButtonMenuAlign.start => (control.left, menu.left),
        RefractionSplitButtonMenuAlign.center => (
          control.center.dx,
          menu.center.dx,
        ),
        RefractionSplitButtonMenuAlign.end => (control.right, menu.right),
      };
      expect(at, moreOrLessEquals(on, epsilon: 1), reason: '$align');
    }
  });

  testWidgets('every variant and size draws, hovered and focused', (
    tester,
  ) async {
    for (final variant in RefractionButtonVariant.values) {
      for (final size in RefractionButtonSize.values) {
        await tester.pumpWidget(app(button(variant: variant, size: size)));
        expect(tester.takeException(), isNull);
      }
    }
    await tester.pumpWidget(
      app(button(variant: RefractionButtonVariant.outline)),
    );
    await tabToCaret(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a long action wraps, its lines centred', (tester) async {
    const words = 'Save and publish to every reader of the newsletter';
    await tester.pumpWidget(
      app(
        SizedBox(
          width: 240,
          child: RefractionSplitButton(
            onPressed: () {},
            items: items,
            child: const Text(words),
          ),
        ),
      ),
    );
    final label = tester.widget<RichText>(
      find.descendant(of: find.text(words), matching: find.byType(RichText)),
    );
    expect(label.textAlign, TextAlign.center);
    expect(tester.getSize(find.text(words)).height, greaterThan(30));
  });

  testWidgets('large text in a narrow window does not overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(280, 500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      app(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2.5)),
          child: RefractionSplitButton(
            onPressed: () {},
            items: items,
            child: const Text('Save all of the changes now'),
          ),
        ),
      ),
    );
    await tester.tap(caret);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final menu = tester.getRect(find.text('Save a copy'));
    expect(menu.left, greaterThanOrEqualTo(0));
    expect(menu.right, lessThanOrEqualTo(280));
  });
}
