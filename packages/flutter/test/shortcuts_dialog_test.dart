import 'dart:ui' show SemanticsRole;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/field_frame.dart';
import 'package:refraction_ui/src/internal/shortcut_rows.dart';

import 'opened.dart';
import 'theme_sweep.dart';

import 'line_icon_find.dart';

const _shortcuts = [
  RefractionShortcutEntry(keys: ['Mod', 'K'], description: 'Search'),
  RefractionShortcutEntry(
    keys: ['Shift', 'Mod', 'z'],
    description: 'Redo',
    group: 'Editing',
  ),
  RefractionShortcutEntry(
    keys: ['Mod', 'y'],
    description: 'Redo',
    group: 'Editing',
  ),
  RefractionShortcutEntry(
    keys: ['Mod', 'b'],
    description: 'Bold',
    group: 'Editing',
  ),
  RefractionShortcutEntry(
    keys: ['g', 'h'],
    description: 'Go home',
    group: 'Around',
  ),
];

void main() {
  expectReadableInEveryTheme(
    'the list of shortcuts',
    () => Opened(
      (context) => RefractionShortcutsDialog.show(
        context,
        shortcuts: _shortcuts,
        platform: RefractionKeyPlatform.other,
      ),
    ),
  );

  expectReadableInEveryTheme(
    'a list with no shortcuts',
    () => Opened(
      (context) => RefractionShortcutsDialog.show(context, shortcuts: const []),
    ),
  );

  testWidgets('its style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    const own = Color(0xFF112233);
    const themed = Color(0xFF445566);
    Future<(Color?, Color?, double)> drawn(
      List<RefractionComponentStyle<dynamic>> styles, [
      RefractionShortcutsDialogStyle? style,
    ]) async {
      await tester.pumpWidget(
        MaterialApp(
          key: UniqueKey(),
          home: RefractionTheme(
            data: RefractionThemeData.light().copyWith(componentStyles: styles),
            child: Scaffold(
              body: Opened(
                (context) => RefractionShortcutsDialog.show(
                  context,
                  shortcuts: _shortcuts,
                  style: style,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final box = tester
          .widgetList<Material>(
            find.descendant(
              of: find.byType(Dialog),
              matching: find.byType(Material),
            ),
          )
          .firstWhere((material) => material.color != Colors.transparent);
      return (
        box.color,
        tester.widget<Text>(find.text('Search')).style!.color,
        tester
            .getSize(
              find
                  .ancestor(
                    of: find.byType(TextField),
                    matching: find.byType(LayoutBuilder),
                  )
                  .first,
            )
            .height,
      );
    }

    final colors = RefractionThemeData.light().colors;
    final (fill, ink, _) = await drawn(const []);
    expect((fill, ink), (colors.popover, colors.popoverForeground));

    const brand = <RefractionComponentStyle<dynamic>>[
      RefractionDialogStyle(background: themed),
      RefractionShortcutsDialogStyle(
        rowStyle: TextStyle(color: themed),
        height: 222,
      ),
    ];
    expect(await drawn(brand), (themed, themed, 222));
    expect(
      await drawn(
        brand,
        const RefractionShortcutsDialogStyle(
          dialog: RefractionDialogStyle(background: own),
          rowStyle: TextStyle(color: own),
        ),
      ),
      (own, own, 222),
    );
  });

  Widget app(
    Widget child, {
    TextDirection direction = TextDirection.ltr,
    double scale = 1,
  }) => MaterialApp(
    builder: (context, app) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(scale)),
      child: Directionality(
        textDirection: direction,
        child: RefractionTheme(
          data: RefractionThemeData.minimalLight(),
          child: app!,
        ),
      ),
    ),
    home: Scaffold(body: Center(child: child)),
  );

  Widget screen({
    bool openShortcut = true,
    RefractionKeyPlatform platform = RefractionKeyPlatform.other,
  }) => RefractionShortcutsDialog(
    shortcuts: _shortcuts,
    openShortcut: openShortcut,
    platform: platform,
    child: const Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Focus(autofocus: true, child: Text('canvas')),
        SizedBox(width: 200, child: TextField()),
      ],
    ),
  );

  final dialog = find.text('Keyboard shortcuts');

  Future<void> press(
    WidgetTester tester,
    LogicalKeyboardKey key, {
    List<LogicalKeyboardKey> holding = const [],
    String? character,
  }) async {
    for (final held in holding) {
      await tester.sendKeyDownEvent(held);
    }
    await tester.sendKeyDownEvent(key, character: character);
    await tester.sendKeyUpEvent(key);
    for (final held in holding.reversed) {
      await tester.sendKeyUpEvent(held);
    }
    await tester.pumpAndSettle();
  }

  Future<void> question(WidgetTester tester) => press(
    tester,
    LogicalKeyboardKey.slash,
    holding: [LogicalKeyboardKey.shiftLeft],
    character: '?',
  );

  final panel = find
      .ancestor(
        of: find.byType(TextField),
        matching: find.byType(LayoutBuilder),
      )
      .first;

  group('the list', () {
    List<(String, List<ShortcutRow>)> sections(String query) =>
        shortcutSections(
          [
            for (final entry in _shortcuts)
              (
                keys: entry.keys,
                description: entry.description,
                group: entry.group,
              ),
            // Listed already, no keys, and nothing to say.
            (keys: ['ctrl', 'k'], description: 'Other', group: null),
            (keys: [''], description: 'Nothing', group: null),
            (keys: ['q'], description: ' ', group: null),
          ],
          apple: false,
          defaultGroup: 'General',
          groupOrder: const ['General'],
          query: query,
        );

    test('groups, orders, merges and drops repeats', () {
      final all = sections('');
      expect(all.map((section) => section.$1), [
        'General',
        'Around',
        'Editing',
      ]);
      expect(all.last.$2.map((row) => row.description), ['Bold', 'Redo']);
      expect(all.last.$2.last.combos, [
        ['Ctrl', 'Shift', 'Z'],
        ['Ctrl', 'Y'],
      ]);
      expect(all.first.$2.single.description, 'Search');
    });

    test('puts modifiers first and none twice', () {
      expect(orderKeys(['k', 'cmd', 'Shift', 'Meta', ' '], apple: true), [
        'Shift',
        'Meta',
        'K',
        ' ',
      ]);
    });

    test('is searched by action, group and any name of a key', () {
      List<String> found(String query) => [
        for (final (_, rows) in sections(query))
          for (final row in rows) row.description,
      ];
      expect(found('redo'), ['Redo']);
      expect(found('editing'), ['Bold', 'Redo']);
      expect(found('control+k'), ['Search']);
      expect(found('zzz'), isEmpty);
    });
  });

  testWidgets('? opens it, lists every key, and Escape gives the focus back', (
    tester,
  ) async {
    await tester.pumpWidget(app(screen()));
    await tester.pump();
    final from = FocusManager.instance.primaryFocus;
    await question(tester);
    expect(dialog, findsOneWidget);
    expect(find.text('Show keyboard shortcuts'), findsOneWidget);
    expect(find.text('or'), findsNWidgets(2));
    // It does not open twice.
    await question(tester);
    expect(dialog, findsOneWidget);
    await press(tester, LogicalKeyboardKey.escape);
    expect(dialog, findsNothing);
    expect(FocusManager.instance.primaryFocus, from);
  });

  testWidgets('Ctrl+/ opens it, or Command+/ on an Apple keyboard', (
    tester,
  ) async {
    for (final (platform, main, other) in [
      (
        RefractionKeyPlatform.other,
        LogicalKeyboardKey.controlLeft,
        LogicalKeyboardKey.metaLeft,
      ),
      (
        RefractionKeyPlatform.apple,
        LogicalKeyboardKey.metaLeft,
        LogicalKeyboardKey.controlLeft,
      ),
    ]) {
      await tester.pumpWidget(app(screen(platform: platform)));
      await tester.pump();
      for (final holding in [
        <LogicalKeyboardKey>[],
        [other],
        [main, LogicalKeyboardKey.altLeft],
        [main, LogicalKeyboardKey.shiftLeft],
      ]) {
        await press(tester, LogicalKeyboardKey.slash, holding: holding);
        expect(dialog, findsNothing);
      }
      await press(tester, LogicalKeyboardKey.slash, holding: [main]);
      expect(dialog, findsOneWidget);
      await tester.tap(findLineIcon(RefractionIcons.close));
      await tester.pumpAndSettle();
      expect(dialog, findsNothing);
    }
  });

  testWidgets('typing in a field, or turned off, it stays shut', (
    tester,
  ) async {
    await tester.pumpWidget(app(screen()));
    await tester.tap(find.byType(TextField));
    await tester.pump();
    await question(tester);
    expect(dialog, findsNothing);
    await tester.pumpWidget(app(screen(openShortcut: false)));
    FocusManager.instance.primaryFocus!.unfocus();
    await tester.pump();
    await question(tester);
    expect(dialog, findsNothing);
  });

  testWidgets('a button opens it; search narrows; a press outside closes', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => RefractionShortcutsDialog.show(
              context,
              shortcuts: _shortcuts,
              platform: RefractionKeyPlatform.apple,
            ),
            child: const Text('help'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('help'));
    await tester.pumpAndSettle();
    expect(find.text('Show keyboard shortcuts'), findsNothing);
    expect(
      tester.getSemantics(find.text('Search')),
      isSemantics(label: 'Search, Command + K'),
    );
    expect(
      tester.getSemantics(find.text('Editing')),
      isSemantics(label: 'Editing', isHeader: true),
    );
    expect(
      tester.getSemantics(find.text('Editing')).getSemanticsData().headingLevel,
      3,
    );
    // The field has the focus at once.
    tester.testTextInput.enterText('bold');
    await tester.pump();
    expect(find.text('Bold'), findsOneWidget);
    expect(find.text('Search'), findsNothing);
    expect(tester.takeAnnouncements().last.message, '1 shortcut');
    tester.testTextInput.enterText('zzz');
    await tester.pump();
    expect(find.text('No shortcuts match your search.'), findsOneWidget);
    expect(tester.takeAnnouncements().last.message, '0 shortcuts');
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(dialog, findsNothing);
  });

  testWidgets('it is as high as its list, and says when it opens and closes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final opened = <bool>[];
    await tester.pumpWidget(
      app(
        RefractionShortcutsDialog(
          shortcuts: const [
            RefractionShortcutEntry(keys: ['Mod', 'K'], description: 'Search'),
          ],
          onOpenChanged: opened.add,
          child: const Focus(autofocus: true, child: Text('canvas')),
        ),
      ),
    );
    await tester.pump();
    await question(tester);
    expect(opened, [true]);
    final box = tester.getRect(panel);
    expect(box.width, closeTo(672, 2));
    // Its top is where it is however much it lists.
    expect(box.top, closeTo(60, 2));
    expect(box.height, lessThan(400));
    expect(
      tester
          .getSize(
            find
                .ancestor(
                  of: find.byType(TextField),
                  matching: find.byType(FieldFrame),
                )
                .first,
          )
          .height,
      44,
    );
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(tester.getRect(panel).top, box.top);
    // The title's button comes before the one that empties the search.
    await tester.tap(findLineIcon(RefractionIcons.close).first);
    await tester.pumpAndSettle();
    expect(opened, [true, false]);
  });

  testWidgets('it lists the shortcuts that are listened for', (tester) async {
    await tester.pumpWidget(
      app(
        RefractionShortcutListener(
          keys: const ['Mod', 'J'],
          description: 'Jump',
          onTrigger: () {},
          child: Opened(
            (context) => RefractionShortcutsDialog.show(
              context,
              shortcuts: _shortcuts,
              includeRegistered: true,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Jump'), findsOneWidget);
    expect(find.text('Bold'), findsOneWidget);
  });

  testWidgets('headings can be put in an order', (tester) async {
    await tester.pumpWidget(
      app(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => RefractionShortcutsDialog.show(
              context,
              shortcuts: _shortcuts,
              groupOrder: const ['Editing'],
            ),
            child: const Text('help'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('help'));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('Editing')).dy,
      lessThan(tester.getTopLeft(find.text('Around')).dy),
    );
  });

  testWidgets('a narrow window with large text, right to left', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      app(screen(), direction: TextDirection.rtl, scale: 2),
    );
    await tester.pump();
    await question(tester);
    expect(tester.takeException(), isNull);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    // The search stays in view over the rows.
    expect(find.byType(TextField).hitTestable(), findsWidgets);
  });

  testWidgets('rows are sorted as a person looks for them', (tester) async {
    final rows = shortcutSections(
      [
        for (final (index, name) in [
          'Zebra',
          'Item 10',
          'Éclair',
          'Item 2',
          'apple',
        ].indexed)
          (keys: ['$index'], description: name, group: null),
      ],
      apple: false,
      defaultGroup: 'General',
      groupOrder: const ['General'],
    ).single.$2;
    expect(rows.map((row) => row.description), [
      'apple',
      'Éclair',
      'Item 2',
      'Item 10',
      'Zebra',
    ]);
  });

  Widget controlled(
    bool open,
    List<bool> asked, {
    bool includeRegistered = true,
  }) => app(
    RefractionShortcutsDialog(
      open: open,
      onOpenChanged: asked.add,
      includeRegistered: includeRegistered,
      shortcuts: _shortcuts,
      child: const Focus(autofocus: true, child: Text('canvas')),
    ),
  );

  testWidgets('with open, the app says when it shows', (tester) async {
    final asked = <bool>[];
    await tester.pumpWidget(controlled(false, asked));
    await tester.pumpAndSettle();
    await question(tester);
    expect(asked, [true]);
    expect(dialog, findsNothing);

    await tester.pumpWidget(controlled(true, asked));
    await tester.pumpAndSettle();
    expect(dialog, findsOneWidget);
    await tester.tap(findLineIcon(RefractionIcons.close));
    await tester.pumpAndSettle();
    await press(tester, LogicalKeyboardKey.escape);
    expect(asked, [true, false, false]);
    expect(dialog, findsOneWidget);

    await tester.pumpWidget(controlled(false, asked));
    await tester.pumpAndSettle();
    expect(dialog, findsNothing);
    expect(asked, [true, false, false]);
  });

  testWidgets('with open, the app hears when something else closed it', (
    tester,
  ) async {
    final asked = <bool>[];
    await tester.pumpWidget(controlled(true, asked));
    await tester.pumpAndSettle();
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .popUntil((route) => route.isFirst);
    await tester.pumpAndSettle();
    expect(dialog, findsNothing);
    expect(asked, [false]);
  });

  testWidgets('lists what is listened for, unless told not to', (tester) async {
    final entry = const RefractionShortcutEntry(
      keys: ['Mod', 'J'],
      description: 'Jump',
    );
    addTearDown(() => RefractionShortcutRegistry.instance.remove(entry));
    await tester.pumpWidget(controlled(true, []));
    await tester.pumpAndSettle();
    expect(find.text('Jump'), findsNothing);
    // While it is open, too.
    RefractionShortcutRegistry.instance.add(entry);
    await tester.pumpAndSettle();
    expect(find.text('Jump'), findsOneWidget);
  });

  testWidgets('its name, its search field and a button that empties it', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(app(screen()));
    await tester.pump();
    await question(tester);
    expect(
      find.semantics.byPredicate(
        (node) =>
            node.role == SemanticsRole.dialog &&
            node.label == 'Keyboard shortcuts',
      ),
      findsOne,
    );
    expect(
      tester.getSemantics(find.byType(TextField).last).label,
      contains('Search shortcuts'),
    );
    expect(find.bySemanticsLabel('Clear search'), findsNothing);
    await tester.enterText(find.byType(TextField).last, 'bold');
    await tester.pumpAndSettle();
    expect(find.text('Search'), findsNothing);
    await tester.tap(find.bySemanticsLabel('Clear search'));
    await tester.pumpAndSettle();
    expect(find.text('Search'), findsOneWidget);
    expect(find.bySemanticsLabel('Clear search'), findsNothing);
    semantics.dispose();
  });

  testWidgets('Tab reaches the close button, and rows that need scrolling', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    bool onClose() =>
        FocusManager.instance.primaryFocus?.context
            ?.findAncestorWidgetOfExactType<RefractionIconButton>() !=
        null;
    await tester.pumpWidget(app(screen()));
    await tester.pump();
    await question(tester);
    await press(tester, LogicalKeyboardKey.tab);
    expect(onClose(), isTrue);
    await press(tester, LogicalKeyboardKey.escape);

    await tester.pumpWidget(
      app(
        RefractionShortcutsDialog(
          shortcuts: [
            for (var i = 0; i < 40; i++)
              RefractionShortcutEntry(keys: ['$i'], description: 'Row $i'),
          ],
          child: const Focus(autofocus: true, child: Text('canvas')),
        ),
      ),
    );
    await tester.pump();
    await question(tester);
    await press(tester, LogicalKeyboardKey.tab);
    expect(onClose(), isFalse);
    final rows = tester.state<ScrollableState>(
      find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      ),
    );
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(rows.position.pixels, 40);
    await press(tester, LogicalKeyboardKey.end);
    expect(rows.position.pixels, rows.position.maxScrollExtent);
    await press(tester, LogicalKeyboardKey.tab);
    expect(onClose(), isTrue);
  });

  testWidgets('a row is 37 high with its line', (tester) async {
    await tester.pumpWidget(
      app(
        Opened(
          (context) =>
              RefractionShortcutsDialog.show(context, shortcuts: _shortcuts),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final top = tester.getTopLeft(find.text('Bold')).dy;
    expect(tester.getTopLeft(find.text('Redo')).dy - top, 37);
  });

  testWidgets('list focus ring honors theme focusRingWidth', (tester) async {
    tester.view.physicalSize = const Size(1000, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final customTheme = RefractionThemeData.light().copyWith(focusRingWidth: 4);
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: customTheme,
          child: Scaffold(
            body: RefractionShortcutsDialog(
              shortcuts: [
                for (var i = 0; i < 40; i++)
                  RefractionShortcutEntry(keys: ['$i'], description: 'Row $i'),
              ],
              child: const Focus(autofocus: true, child: Text('canvas')),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await question(tester);
    await press(tester, LogicalKeyboardKey.tab);
    final ring = tester.widget<DecoratedBox>(
      find.ancestor(
        of: find.byType(ListView),
        matching: find.byWidgetPredicate(
          (w) =>
              w is DecoratedBox &&
              w.position == DecorationPosition.foreground &&
              w.decoration is BoxDecoration &&
              (w.decoration as BoxDecoration).border != null,
        ),
      ),
    );
    expect(
      ((ring.decoration as BoxDecoration).border! as Border).top.width,
      4,
    );
  });
}
