import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/field_frame.dart';
import 'package:refraction_ui/src/internal/shortcut_rows.dart';

import 'opened.dart';
import 'theme_sweep.dart';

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
        tester.getSize(find.byType(CustomScrollView)).height,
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
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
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
      await tester.tap(find.byIcon(Icons.close));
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
    final box = tester.getRect(find.byType(CustomScrollView));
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
    expect(tester.getRect(find.byType(CustomScrollView)).top, box.top);
    await tester.tap(find.byIcon(Icons.close));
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
}
