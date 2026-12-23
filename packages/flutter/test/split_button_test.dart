import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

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

  Widget app(Widget child, {TextDirection direction = TextDirection.ltr}) =>
      MaterialApp(
        builder: (context, app) => Directionality(
          textDirection: direction,
          child: RefractionTheme(
            data: RefractionThemeData.minimalLight(),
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

  final caret = find.byIcon(Icons.keyboard_arrow_down);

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
    expect(tester.getSemantics(named), isSemantics(isExpanded: true));
    handle.dispose();
  });

  testWidgets('each part is at least 44 high and wide, with no gap', (
    tester,
  ) async {
    await tester.pumpWidget(app(button(size: RefractionButtonSize.sm)));
    final parts = find.descendant(
      of: find.byType(RefractionSplitButton),
      matching: find.byType(MergeSemantics),
    );
    for (final part in [parts.first, parts.last]) {
      expect(tester.getSize(part).height, greaterThanOrEqualTo(44));
      expect(tester.getSize(part).width, greaterThanOrEqualTo(44));
    }
    Finder painted(Finder part) =>
        find.descendant(of: part, matching: find.byType(Container));
    expect(
      tester.getRect(painted(parts.first)).right,
      tester.getRect(painted(parts.last)).left,
    );
    expect(tester.getSize(painted(parts.last)), const Size(32, 32));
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
