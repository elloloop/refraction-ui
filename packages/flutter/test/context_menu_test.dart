import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/menu_look.dart';

import 'opened.dart';
import 'theme_sweep.dart';

void main() {
  final done = <String>[];
  final openings = <bool>[];

  setUp(() {
    done.clear();
    openings.clear();
  });

  List<RefractionDropdownEntry> items({
    bool hidden = false,
    String sort = 'Name',
  }) => [
    RefractionDropdownItem(
      label: 'Rename',
      onSelected: () => done.add('rename'),
    ),
    RefractionContextMenuItem(
      label: 'Delete',
      destructive: true,
      shortcut: 'Del',
      icon: const Icon(Icons.delete_outline),
      onSelected: () => done.add('delete'),
    ),
    const RefractionContextMenuItem(label: 'Move', disabled: true, inset: true),
    RefractionContextMenuCheckboxItem(
      label: 'Show hidden',
      checked: hidden,
      onChanged: (value) => done.add('hidden $value'),
    ),
    for (final name in ['Name', 'Date'])
      RefractionContextMenuRadioItem<String>(
        label: 'By $name',
        value: name,
        groupValue: sort,
        onChanged: (value) => done.add('sort $value'),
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

  Widget menu({
    bool enabled = true,
    bool focusable = true,
    List<RefractionDropdownEntry>? entries,
    Duration longPressDelay = kLongPressTimeout,
    Widget? child,
  }) => RefractionContextMenu(
    enabled: enabled,
    focusable: focusable,
    items: entries ?? items(),
    longPressDelay: longPressDelay,
    onOpenChanged: openings.add,
    child:
        child ??
        const SizedBox(width: 200, height: 100, child: Text('notes.txt')),
  );

  final target = find.text('notes.txt');

  Future<void> rightClick(WidgetTester tester, Offset at) async {
    await tester.tapAt(
      at,
      buttons: kSecondaryButton,
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
  }

  Future<void> key(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }

  bool focused(WidgetTester tester, String label) =>
      Focus.of(tester.element(find.text(label))).hasPrimaryFocus;

  testWidgets('by the window\'s edge it ends at the pointer, clear of it', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        Align(
          alignment: Alignment.bottomRight,
          child: menu(child: const SizedBox(width: 60, height: 40)),
        ),
      ),
    );
    final window = tester.view.physicalSize / tester.view.devicePixelRatio;
    final point = Offset(window.width - 20, window.height - 4);
    await tester.tapAt(point, buttons: kSecondaryMouseButton);
    await tester.pumpAndSettle();
    final first = tester.getRect(find.text('Rename'));
    final last = tester.getRect(find.text('By Date'));
    expect(first.right, lessThan(point.dx));
    expect(last.bottom, lessThanOrEqualTo(window.height - 8));
  });

  testWidgets('a secondary click opens at the pointer and chooses', (
    tester,
  ) async {
    await tester.pumpWidget(app(menu()));
    final at = tester.getCenter(target);
    await rightClick(tester, at);
    final row = tester.getRect(find.widgetWithText(MenuItemButton, 'Rename'));
    expect(row.left, moreOrLessEquals(at.dx, epsilon: 2));
    expect(row.top, moreOrLessEquals(at.dy, epsilon: 6));

    await tester.tap(find.text('Rename'));
    await tester.pumpAndSettle();
    expect(done, ['rename']);
    expect(find.text('Rename'), findsNothing);
    expect(openings, [true, false]);
  });

  testWidgets('a second click moves the menu; an outside press closes it', (
    tester,
  ) async {
    await tester.pumpWidget(app(menu()));
    final start = tester.getTopLeft(find.byType(RefractionContextMenu));
    await rightClick(tester, start + const Offset(10, 10));
    final first = tester.getTopLeft(find.text('Rename'));
    await rightClick(tester, start + const Offset(190, 4));
    expect(find.text('Rename'), findsOneWidget);
    expect(tester.getTopLeft(find.text('Rename')).dx, greaterThan(first.dx));

    await tester.tapAt(const Offset(2, 2));
    await tester.pumpAndSettle();
    expect(find.text('Rename'), findsNothing);
  });

  testWidgets('a long press opens for a finger, not for a mouse', (
    tester,
  ) async {
    await tester.pumpWidget(app(menu()));
    await tester.longPress(target, kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(find.text('Rename'), findsNothing);
    await tester.longPress(target);
    await tester.pumpAndSettle();
    expect(find.text('Rename'), findsOneWidget);
    expect(done, isEmpty);
  });

  testWidgets('a screen reader hears a menu by its name, and its rows', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      app(
        RefractionContextMenu(
          semanticLabel: 'File actions',
          items: items(),
          child: const Text('notes.txt'),
        ),
      ),
    );
    await rightClick(tester, tester.getCenter(target));
    expect(find.bySemanticsLabel('File actions'), findsOneWidget);
    expect(tester.takeException(), isNull);
    handle.dispose();
  });

  testWidgets('a finger that moves as a scroll does is not held', (
    tester,
  ) async {
    await tester.pumpWidget(app(menu()));
    final finger = await tester.startGesture(tester.getCenter(target));
    await finger.moveBy(const Offset(0, 12));
    await tester.pump(kLongPressTimeout * 2);
    await finger.up();
    await tester.pumpAndSettle();
    expect(openings, isEmpty);
  });

  testWidgets('the ring of its focused child stands outside of it', (
    tester,
  ) async {
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    await tester.pumpWidget(app(menu()));
    await key(tester, LogicalKeyboardKey.tab);
    final ring = tester
        .widgetList<DecoratedBox>(find.byType(DecoratedBox))
        .where((box) => box.position == DecorationPosition.foreground)
        .map((box) => (box.decoration as BoxDecoration).border)
        .nonNulls
        .single;
    expect((ring as Border).top.strokeAlign, greaterThan(1));
  });

  testWidgets('longPressDelay is how long the finger rests', (tester) async {
    await tester.pumpWidget(
      app(menu(longPressDelay: const Duration(milliseconds: 900))),
    );
    final finger = await tester.startGesture(tester.getCenter(target));
    await tester.pump(const Duration(milliseconds: 800));
    expect(openings, isEmpty);
    await tester.pump(const Duration(milliseconds: 150));
    await finger.up();
    await tester.pumpAndSettle();
    expect(openings, [true]);
  });

  testWidgets('at a corner it stays inside the window, above the pointer', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(Align(alignment: Alignment.bottomRight, child: menu())),
    );
    await rightClick(tester, const Offset(790, 590));
    final panel = tester.getRect(find.widgetWithText(MenuItemButton, 'Rename'));
    final last = tester.getRect(find.widgetWithText(MenuItemButton, 'By Date'));
    expect(panel.right, lessThanOrEqualTo(800));
    expect(last.bottom, moreOrLessEquals(590, epsilon: 6));
  });

  testWidgets('right to left it opens towards the left', (tester) async {
    await tester.pumpWidget(app(menu(), direction: TextDirection.rtl));
    final at = tester.getCenter(target);
    await rightClick(tester, at);
    final row = tester.getRect(find.widgetWithText(MenuItemButton, 'Rename'));
    expect(row.right, moreOrLessEquals(at.dx, epsilon: 2));
  });

  for (final direction in TextDirection.values) {
    testWidgets('Shift+F10 and the Menu key open under it, $direction', (
      tester,
    ) async {
      // A short menu, so that there is room for it below the child.
      await tester.pumpWidget(
        app(menu(entries: items().sublist(0, 2)), direction: direction),
      );
      await key(tester, LogicalKeyboardKey.tab);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await key(tester, LogicalKeyboardKey.f10);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      expect(focused(tester, 'Rename'), isTrue);
      // The destructive row is tinted while it has the focus.
      await key(tester, LogicalKeyboardKey.arrowDown);
      expect(focused(tester, 'Delete'), isTrue);
      final box = tester.getRect(find.byType(RefractionContextMenu));
      final row = tester.getRect(find.widgetWithText(MenuItemButton, 'Rename'));
      expect(row.top, moreOrLessEquals(box.bottom, epsilon: 6));
      expect(
        direction == TextDirection.ltr ? row.left : row.right,
        moreOrLessEquals(
          direction == TextDirection.ltr ? box.left : box.right,
          epsilon: 2,
        ),
      );

      await key(tester, LogicalKeyboardKey.escape);
      expect(find.text('Rename'), findsNothing);
      expect(Focus.of(tester.element(target)).hasPrimaryFocus, isTrue);
      await key(tester, LogicalKeyboardKey.contextMenu);
      expect(find.text('Rename'), findsOneWidget);
    });
  }

  testWidgets('the focus goes back to the field it was opened from', (
    tester,
  ) async {
    final field = FocusNode();
    addTearDown(field.dispose);
    await tester.pumpWidget(
      app(
        menu(
          focusable: false,
          child: SizedBox(width: 200, child: TextField(focusNode: field)),
        ),
      ),
    );
    await tester.tap(find.byType(TextField));
    await tester.pump();
    await key(tester, LogicalKeyboardKey.contextMenu);
    expect(field.hasPrimaryFocus, isFalse);
    await key(tester, LogicalKeyboardKey.escape);
    expect(field.hasPrimaryFocus, isTrue);
  });

  testWidgets('checkable rows report and change their state', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      app(menu(entries: items(hidden: true, sort: 'Date'))),
    );
    await rightClick(tester, tester.getCenter(target));
    expect(
      tester.getSemantics(find.bySemanticsLabel('Show hidden')),
      isSemantics(hasCheckedState: true, isChecked: true),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('By Name')),
      isSemantics(
        hasCheckedState: true,
        isChecked: false,
        isInMutuallyExclusiveGroup: true,
      ),
    );
    // Down past Delete and the disabled row.
    for (var i = 0; i < 3; i++) {
      await key(tester, LogicalKeyboardKey.arrowDown);
    }
    expect(focused(tester, 'Show hidden'), isTrue);
    await tester.tap(find.text('Show hidden'));
    await tester.pumpAndSettle();
    await rightClick(tester, tester.getCenter(target));
    await tester.tap(find.text('By Name'));
    await tester.pumpAndSettle();
    expect(done, ['hidden false', 'sort Name']);
    handle.dispose();
  });

  testWidgets('rows without a callback and disabled rows do nothing', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        menu(
          entries: const [
            RefractionContextMenuItem(label: 'Move', disabled: true),
            RefractionContextMenuCheckboxItem(
              label: 'On',
              checked: false,
              onChanged: null,
            ),
            RefractionContextMenuRadioItem<int>(
              label: 'One',
              value: 1,
              groupValue: null,
              onChanged: null,
            ),
          ],
        ),
      ),
    );
    await rightClick(tester, tester.getCenter(target));
    for (final label in ['Move', 'On', 'One']) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(find.text(label), findsOneWidget);
    }
  });

  testWidgets('a screen reader can open it', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(app(menu()));
    final node = tester.getSemantics(find.bySemanticsLabel('notes.txt'));
    expect(
      node,
      isSemantics(hasLongPressAction: true, onLongPressHint: 'Open menu'),
    );
    node.owner!.performAction(node.id, SemanticsAction.longPress);
    await tester.pumpAndSettle();
    expect(find.text('Rename'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('disabled or empty, nothing opens', (tester) async {
    await tester.pumpWidget(app(menu()));
    await rightClick(tester, tester.getCenter(target));
    await tester.pumpWidget(app(menu(enabled: false)));
    await tester.pumpAndSettle();
    expect(find.text('Rename'), findsNothing);
    await rightClick(tester, tester.getCenter(target));
    await tester.longPress(target);
    await tester.pumpAndSettle();
    await key(tester, LogicalKeyboardKey.contextMenu);
    expect(find.text('Rename'), findsNothing);

    await tester.pumpWidget(app(menu(entries: const [])));
    await rightClick(tester, tester.getCenter(target));
    expect(openings, [true, false]);
  });

  testWidgets('large text in a narrow window does not overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(240, 400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      app(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(240, 400),
            textScaler: TextScaler.linear(2.5),
          ),
          child: menu(),
        ),
      ),
    );
    await rightClick(tester, tester.getCenter(target));
    expect(tester.takeException(), isNull);
  });

  expectReadableInEveryTheme(
    'an open menu',
    () => menu(
      entries: [
        for (final entry in items(hidden: true))
          if (entry is! RefractionContextMenuItem || !entry.disabled) entry,
      ],
      // What a screen reader would do.
      child: Opened(
        (context) => context
            .findAncestorWidgetOfExactType<Semantics>()!
            .properties
            .onLongPress!(),
      ),
    ),
  );

  testWidgets('it is as wide as its rows, and 160 at least', (tester) async {
    Future<double> widthOf(String label) async {
      await tester.pumpWidget(
        app(menu(entries: [RefractionDropdownItem(label: label)])),
      );
      await rightClick(tester, tester.getCenter(target));
      final width = tester.getSize(find.byType(MenuRow)).width;
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      return width;
    }

    // A row is as wide as the menu: it brings the room at its sides, which is
    // part of the 160.
    expect(await widthOf('Cut'), 160);
    expect(await widthOf('Paste without the formatting'), greaterThan(160));
  });

  testWidgets('a radio row shows its shortcut', (tester) async {
    await tester.pumpWidget(
      app(
        menu(
          entries: const [
            RefractionContextMenuRadioItem<int>(
              label: 'Whole page',
              value: 1,
              groupValue: 1,
              onChanged: null,
              shortcut: 'Ctrl 0',
            ),
          ],
        ),
      ),
    );
    await rightClick(tester, tester.getCenter(target));
    expect(find.text('Ctrl 0'), findsOneWidget);
  });

  testWidgets('its own style beats the one of the theme', (tester) async {
    const own = Color(0xFF112233);
    const fromTheme = Color(0xFF445566);
    Future<TextStyle> ink(RefractionMenuStyle? style) async {
      await tester.pumpWidget(
        MaterialApp(
          key: UniqueKey(),
          home: RefractionTheme(
            data: RefractionThemeData.minimalLight().copyWith(
              componentStyles: const [
                RefractionMenuStyle(foreground: fromTheme),
              ],
            ),
            child: Scaffold(
              body: RefractionContextMenu(
                style: style,
                items: items(),
                child: const SizedBox(width: 200, child: Text('notes.txt')),
              ),
            ),
          ),
        ),
      );
      await rightClick(tester, tester.getCenter(target));
      return DefaultTextStyle.of(tester.element(find.text('Rename'))).style;
    }

    expect((await ink(null)).color, fromTheme);
    expect((await ink(const RefractionMenuStyle(foreground: own))).color, own);
  });
}
