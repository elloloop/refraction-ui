import 'dart:async';
import 'dart:ui' show SemanticsInputType, SemanticsRole;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'opened.dart';
import 'theme_sweep.dart';

const _ada = RefractionCommandDialogItem(
  id: 'ada',
  label: 'Ada Lovelace',
  description: 'Mathematician',
  icon: Icon(Icons.person),
);
const _alan = RefractionCommandDialogItem(id: 'alan', label: 'Alan Turing');
const _grace = RefractionCommandDialogItem(
  id: 'grace',
  label: 'Grace Hopper',
  disabled: true,
);
const _notes = RefractionCommandDialogItem(
  id: 'notes',
  label: 'Notes',
  scope: 'pages',
);

List<RefractionCommandDialogGroup> _find(String query) {
  bool has(RefractionCommandDialogItem item) =>
      item.label.toLowerCase().contains(query.toLowerCase());
  return [
    RefractionCommandDialogGroup(
      heading: 'People',
      scope: 'people',
      items: [_ada, _grace, _alan].where(has).toList(),
    ),
    RefractionCommandDialogGroup(
      heading: 'Pages',
      items: [_notes].where(has).toList(),
    ),
  ];
}

/// The style of the part of [span] that is exactly [text].
TextStyle? _styleOf(InlineSpan span, String text) {
  TextStyle? style;
  span.visitChildren((child) {
    if (child is TextSpan && child.text == text) style = child.style;
    return style == null;
  });
  return style;
}

void main() {
  final chosen = <String>[];
  var recent = <RefractionCommandDialogItem>[];
  setUp(() {
    chosen.clear();
    recent = [];
  });

  Widget app(
    Widget child, {
    TextDirection direction = TextDirection.ltr,
    double scale = 1,
    bool still = false,
  }) => MaterialApp(
    builder: (context, app) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(scale),
        disableAnimations: still,
      ),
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
    RefractionCommandSearch onSearch = _find,
    List<RefractionCommandDialogFilter> filters = const [
      RefractionCommandDialogFilter(id: 'people', label: 'People only'),
      RefractionCommandDialogFilter(id: 'pages', label: 'Pages only'),
    ],
    String initialActiveFilter = RefractionCommandDialog.allFilter,
    ValueChanged<String>? onActiveFilterChanged,
    List<RefractionCommandDialogItem>? recentItems = const [],
    List<RefractionCommandDialogItem> initialRecentItems = const [],
    int maxRecentItems = 2,
    RefractionCommandStyle? style,
    bool openShortcut = true,
    ShortcutActivator? shortcut,
    RefractionKeyPlatform platform = RefractionKeyPlatform.other,
  }) => RefractionCommandDialog(
    onSearch: onSearch,
    onSelected: (item) => chosen.add(item.id),
    onRecentItemsChanged: (items) => recent = items,
    recentItems: recentItems,
    initialRecentItems: initialRecentItems,
    initialActiveFilter: initialActiveFilter,
    onActiveFilterChanged: onActiveFilterChanged,
    style: style,
    filters: filters,
    openShortcut: openShortcut,
    shortcut: shortcut,
    platform: platform,
    maxRecentItems: maxRecentItems,
    child: const Focus(autofocus: true, child: Text('canvas')),
  );

  Future<void> key(
    WidgetTester tester,
    LogicalKeyboardKey key, [
    LogicalKeyboardKey? holding,
  ]) async {
    if (holding != null) await tester.sendKeyDownEvent(holding);
    await tester.sendKeyEvent(key);
    if (holding != null) await tester.sendKeyUpEvent(holding);
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester, [Widget? child]) async {
    await tester.pumpWidget(app(child ?? screen()));
    await tester.pump();
    await key(tester, LogicalKeyboardKey.keyK, LogicalKeyboardKey.controlLeft);
  }

  Future<void> type(WidgetTester tester, String text) async {
    tester.testTextInput.enterText(text);
    await tester.pumpAndSettle();
  }

  Finder result(String id) => find.byWidgetPredicate(
    (widget) => widget is RefractionHighlightText && widget.text == id,
  );

  void expectActive(WidgetTester tester, String label) => expect(
    tester.getSemantics(result(label)),
    isSemantics(isSelected: true, isButton: true),
  );

  testWidgets('a screen reader hears a dialog with its name', (tester) async {
    final handle = tester.ensureSemantics();
    await open(tester);
    await tester.pumpAndSettle();
    final title = const RefractionCommandDialogMessages().title;
    expect(
      find.semantics.byPredicate(
        (node) => node.role == SemanticsRole.dialog && node.label == title,
      ),
      findsOne,
    );
    handle.dispose();
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

  testWidgets('Ctrl+K opens and closes it; Escape gives the focus back', (
    tester,
  ) async {
    await tester.pumpWidget(app(screen()));
    await tester.pump();
    final from = FocusManager.instance.primaryFocus;
    await key(tester, LogicalKeyboardKey.keyK, LogicalKeyboardKey.controlLeft);
    expect(find.byType(Dialog), findsOneWidget);
    await key(tester, LogicalKeyboardKey.keyK, LogicalKeyboardKey.controlLeft);
    expect(find.byType(Dialog), findsNothing);
    await key(tester, LogicalKeyboardKey.keyK, LogicalKeyboardKey.controlLeft);
    await key(tester, LogicalKeyboardKey.escape);
    expect(find.byType(Dialog), findsNothing);
    expect(FocusManager.instance.primaryFocus, from);
    expect(chosen, isEmpty);
  });

  testWidgets('the key may be another, another keyboard or none', (
    tester,
  ) async {
    await tester.pumpWidget(app(screen(platform: RefractionKeyPlatform.apple)));
    await key(tester, LogicalKeyboardKey.keyK, LogicalKeyboardKey.controlLeft);
    expect(find.byType(Dialog), findsNothing);
    await key(tester, LogicalKeyboardKey.keyK, LogicalKeyboardKey.metaLeft);
    expect(find.byType(Dialog), findsOneWidget);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);

    await tester.pumpWidget(
      app(screen(shortcut: const SingleActivator(LogicalKeyboardKey.f2))),
    );
    await key(tester, LogicalKeyboardKey.f2);
    expect(find.byType(Dialog), findsOneWidget);
    await key(tester, LogicalKeyboardKey.f2);

    await tester.pumpWidget(app(screen(openShortcut: false)));
    await key(tester, LogicalKeyboardKey.keyK, LogicalKeyboardKey.controlLeft);
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('arrows skip what is disabled and wrap; Enter chooses', (
    tester,
  ) async {
    await open(tester);
    expectActive(tester, 'Ada Lovelace');
    await key(tester, LogicalKeyboardKey.arrowDown);
    expectActive(tester, 'Alan Turing');
    await key(tester, LogicalKeyboardKey.arrowUp);
    await key(tester, LogicalKeyboardKey.arrowUp);
    expectActive(tester, 'Notes');
    await key(tester, LogicalKeyboardKey.arrowDown);
    expectActive(tester, 'Ada Lovelace');
    await key(tester, LogicalKeyboardKey.arrowDown);
    await key(tester, LogicalKeyboardKey.enter);
    expect(chosen, ['alan']);
    expect(recent.map((item) => item.id), ['alan']);
  });

  testWidgets('the field keeps its cursor keys and what is composing', (
    tester,
  ) async {
    await open(tester);
    await type(tester, 'a');
    TextEditingValue value() =>
        tester.widget<EditableText>(find.byType(EditableText)).controller.value;
    await key(tester, LogicalKeyboardKey.arrowUp, LogicalKeyboardKey.shiftLeft);
    expect(value().selection.extentOffset, 0);
    expectActive(tester, 'Ada Lovelace');
    tester.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: 'al',
        selection: TextSelection.collapsed(offset: 2),
        composing: TextRange(start: 0, end: 2),
      ),
    );
    await tester.pumpAndSettle();
    await key(tester, LogicalKeyboardKey.enter);
    await key(tester, LogicalKeyboardKey.arrowDown);
    expect(find.byType(Dialog), findsOneWidget);
    expect(chosen, isEmpty);
  });

  testWidgets('a search narrows, marks and says how many', (tester) async {
    await open(tester);
    await type(tester, 'al');
    expect(result('Ada Lovelace'), findsNothing);
    expect(result('Alan Turing'), findsOneWidget);
    expect(tester.takeAnnouncements().last.message, '1 result');
    await type(tester, 'a');
    expect(tester.takeAnnouncements().last.message, '3 results');
    await type(tester, 'zz');
    expect(find.text('No results found.'), findsOneWidget);
    // Nothing to move to or choose.
    await key(tester, LogicalKeyboardKey.arrowDown);
    await key(tester, LogicalKeyboardKey.numpadEnter);
    expect(find.byType(Dialog), findsOneWidget);
    await type(tester, 'notes');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(chosen, ['notes']);
  });

  Widget opened(
    RefractionCommandSearch onSearch, {
    RefractionCommandStyle? style,
  }) => Opened(
    (context) => RefractionCommandDialog.show(
      context,
      onSearch: onSearch,
      onSelected: (_) {},
      style: style,
      filters: const [
        RefractionCommandDialogFilter(id: 'people', label: 'People'),
      ],
    ),
  );

  testWidgets('the letters that match are heavier, in the colour of the row', (
    tester,
  ) async {
    Future<List<TextStyle>> marks([RefractionMenuStyle? style]) async {
      await tester.pumpWidget(
        MaterialApp(
          key: UniqueKey(),
          home: RefractionTheme(
            data: RefractionThemeData.minimalLight().copyWith(
              componentStyles: [
                // Of marks in running text, which a menu does not take over.
                const RefractionHighlightTextStyle(
                  markStyle: TextStyle(backgroundColor: Color(0xFFFFEE00)),
                ),
                ?style,
              ],
            ),
            child: Scaffold(body: opened((_) => _find(''))),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await type(tester, 'ma');
      await type(tester, 'a');
      return [
        for (final label in ['Ada Lovelace', 'Mathematician', 'Alan Turing'])
          for (final text in tester.widgetList<RichText>(
            find.descendant(of: result(label), matching: find.byType(RichText)),
          ))
            _styleOf(text.text, 'a') ?? _styleOf(text.text, 'A')!,
      ];
    }

    final colors = RefractionThemeData.minimalLight().colors;
    final [active, second, other] = await marks();
    expect(active.color, colors.accentForeground);
    expect(second.color, colors.accentForeground);
    expect(other.color, colors.popoverForeground);
    for (final mark in [active, second, other]) {
      expect(mark.backgroundColor, Colors.transparent);
      expect(mark.fontWeight, FontWeight.w600);
    }

    const brand = Color(0xFF112233);
    final branded = await marks(
      const RefractionMenuStyle(matchStyle: TextStyle(color: brand)),
    );
    expect({for (final mark in branded) mark.color}, {brand});
    expect(branded.first.fontWeight, FontWeight.w600);
  });

  testWidgets('a tap chooses, a disabled one does not; hover marks', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(result('Grace Hopper'));
    await tester.pumpAndSettle();
    expect(chosen, isEmpty);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(result('Alan Turing')));
    await tester.pump();
    expectActive(tester, 'Alan Turing');
    await mouse.moveTo(tester.getCenter(result('Grace Hopper')));
    await tester.pump();
    expectActive(tester, 'Alan Turing');
    await mouse.down(tester.getCenter(result('Alan Turing')));
    await mouse.up();
    await tester.pumpAndSettle();
    expect(chosen, ['alan']);
  });

  testWidgets('recent items lead until something is typed', (tester) async {
    await open(tester, screen(recentItems: const [_notes, _alan, _ada]));
    expect(find.text('Recent'), findsOneWidget);
    // Two are kept, and each id is listed once.
    expect(result('Notes'), findsOneWidget);
    expect(result('Alan Turing'), findsOneWidget);
    expect(find.text('Pages'), findsNothing);
    await type(tester, 'a');
    expect(find.text('Recent'), findsNothing);
    await type(tester, '');
    await tester.tap(result('Ada Lovelace'));
    await tester.pumpAndSettle();
    expect(recent.map((item) => item.id), ['ada', 'notes']);
  });

  testWidgets('a chip narrows to one scope', (tester) async {
    await open(tester);
    expect(
      tester.getSemantics(find.text('All')),
      isSemantics(isChecked: true, isInMutuallyExclusiveGroup: true),
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.text('Pages only')));
    await tester.pump();
    await mouse.down(tester.getCenter(find.text('Pages only')));
    await mouse.up();
    await tester.pumpAndSettle();
    expect(result('Ada Lovelace'), findsNothing);
    expect(result('Notes'), findsOneWidget);
    expect(tester.takeAnnouncements().last.message, '1 result');
    await mouse.moveTo(tester.getCenter(find.text('People only')));
    await mouse.down(tester.getCenter(find.text('People only')));
    await mouse.up();
    await tester.pumpAndSettle();
    expect(result('Notes'), findsNothing);
    await mouse.moveTo(tester.getCenter(find.text('All')));
    await mouse.down(tester.getCenter(find.text('All')));
    await mouse.up();
    await tester.pumpAndSettle();
    expect(result('Notes'), findsOneWidget);
  });

  testWidgets('the chips are one stop of Tab, with arrows, Home and End', (
    tester,
  ) async {
    for (final direction in TextDirection.values) {
      final filters = <String>[];
      await tester.pumpWidget(
        app(
          KeyedSubtree(
            key: UniqueKey(),
            child: screen(onActiveFilterChanged: filters.add),
          ),
          direction: direction,
        ),
      );
      await tester.pump();
      await key(
        tester,
        LogicalKeyboardKey.keyK,
        LogicalKeyboardKey.controlLeft,
      );
      final next = direction == TextDirection.ltr
          ? LogicalKeyboardKey.arrowRight
          : LogicalKeyboardKey.arrowLeft;
      await key(tester, LogicalKeyboardKey.tab);
      await key(tester, next);
      expect(result('Notes'), findsNothing);
      await key(tester, LogicalKeyboardKey.end);
      expect(result('Notes'), findsOneWidget);
      expect(result('Ada Lovelace'), findsNothing);
      // Around the end.
      await key(tester, next);
      expect(result('Ada Lovelace'), findsOneWidget);
      await key(tester, next);
      await key(tester, LogicalKeyboardKey.home);
      expect(filters, ['people', 'pages', 'all', 'people', 'all']);
      // The next stop is past the chips.
      await key(tester, LogicalKeyboardKey.tab);
      await key(tester, next);
      expect(filters, hasLength(5));
      expect(find.byType(Dialog), findsOneWidget);
      await key(tester, LogicalKeyboardKey.escape);
    }
  });

  testWidgets('a chip stays chosen until the next time; one may be first', (
    tester,
  ) async {
    await open(tester, screen(initialActiveFilter: 'pages'));
    expect(result('Ada Lovelace'), findsNothing);
    await tester.tap(find.text('People only'));
    await tester.pumpAndSettle();
    await key(tester, LogicalKeyboardKey.escape);
    await key(tester, LogicalKeyboardKey.keyK, LogicalKeyboardKey.controlLeft);
    expect(result('Ada Lovelace'), findsOneWidget);
    expect(result('Notes'), findsNothing);
  });

  testWidgets('a filter for everything takes the place of "All"', (
    tester,
  ) async {
    await open(
      tester,
      screen(
        initialActiveFilter: 'unknown',
        filters: const [
          RefractionCommandDialogFilter(id: 'people', label: 'People only'),
          RefractionCommandDialogFilter(
            id: RefractionCommandDialog.allFilter,
            label: 'Everything',
          ),
          RefractionCommandDialogFilter(id: 'people', label: 'People again'),
        ],
      ),
    );
    expect(find.text('All'), findsNothing);
    expect(find.text('People again'), findsNothing);
    expect(
      tester.getSemantics(find.text('Everything')),
      isSemantics(isChecked: true),
    );
    expect(
      tester.getTopLeft(find.text('Everything')).dx,
      lessThan(tester.getTopLeft(find.text('People only')).dx),
    );
    expect(result('Notes'), findsOneWidget);
  });

  testWidgets('chips go on in a second row where there is no room', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await open(
      tester,
      screen(
        filters: [
          for (final id in ['people', 'pages', 'files', 'messages'])
            RefractionCommandDialogFilter(id: id, label: 'In all the $id'),
        ],
      ),
    );
    expect(tester.takeException(), isNull);
    final last = tester.getRect(find.text('In all the messages'));
    expect(last.top, greaterThan(tester.getRect(find.text('All')).bottom));
    expect(last.right, lessThan(320));
  });

  testWidgets('it remembers what was chosen, with the scope of its group', (
    tester,
  ) async {
    await open(
      tester,
      screen(recentItems: null, initialRecentItems: const [_notes, _notes]),
    );
    expect(find.text('Recent'), findsOneWidget);
    expect(result('Notes'), findsOneWidget);
    await tester.tap(result('Ada Lovelace'));
    await tester.pumpAndSettle();
    expect(recent.map((item) => (item.id, item.scope)), [
      ('ada', 'people'),
      ('notes', 'pages'),
    ]);
    await key(tester, LogicalKeyboardKey.keyK, LogicalKeyboardKey.controlLeft);
    // Without a scope, the chip of its group would hide it.
    await tester.tap(find.text('People only'));
    await tester.pumpAndSettle();
    expect(find.text('Recent'), findsOneWidget);
    expectActive(tester, 'Ada Lovelace');

    await tester.pumpWidget(const SizedBox());
    await open(tester, screen(recentItems: null, maxRecentItems: 0));
    await tester.tap(result('Ada Lovelace'));
    await tester.pumpAndSettle();
    await key(tester, LogicalKeyboardKey.keyK, LogicalKeyboardKey.controlLeft);
    expect(find.text('Recent'), findsNothing);
  });

  testWidgets('the marked result is said, as the focus stays in the field', (
    tester,
  ) async {
    await open(tester);
    await key(tester, LogicalKeyboardKey.arrowDown);
    expect(tester.takeAnnouncements().single.message, 'Alan Turing');
    await key(tester, LogicalKeyboardKey.arrowUp);
    expect(
      tester.takeAnnouncements().single.message,
      'Ada Lovelace, Mathematician',
    );
  });

  testWidgets('the list is at most 300 high, or as its style says', (
    tester,
  ) async {
    Future<double> list([RefractionCommandStyle? style]) async {
      await tester.pumpWidget(const SizedBox());
      await open(
        tester,
        screen(
          style: style,
          onSearch: (_) => [
            RefractionCommandDialogGroup(
              heading: 'Many',
              items: [
                for (var i = 0; i < 50; i++)
                  RefractionCommandDialogItem(id: '$i', label: 'Item $i'),
              ],
            ),
          ],
        ),
      );
      return tester.getSize(find.byType(SingleChildScrollView)).height;
    }

    // Half of a window of 600.
    expect(await list(), 300);
    expect(await list(const RefractionCommandStyle(listHeight: 120)), 120);
    final whole = await list(const RefractionCommandStyle(dialogHeight: 260));
    expect(whole, inExclusiveRange(120, 260));
  });

  testWidgets('its own colours of the empty text and of the chosen chip', (
    tester,
  ) async {
    const ink = Color(0xFF884400);
    const edge = Color(0xFF004488);
    await open(
      tester,
      screen(
        onSearch: (_) => const [],
        style: const RefractionCommandStyle(
          emptyForeground: ink,
          chipSelectedBorderColor: edge,
        ),
      ),
    );
    final empty = tester.widget<RichText>(
      find.descendant(
        of: find.text('No results found.'),
        matching: find.byType(RichText),
      ),
    );
    expect(empty.text.style?.color, ink);
    final chip = tester.widget<AnimatedContainer>(
      find
          .ancestor(
            of: find.text('All'),
            matching: find.byType(AnimatedContainer),
          )
          .first,
    );
    final box = chip.decoration! as BoxDecoration;
    expect((box.border! as Border).top.color, edge);
  });

  test('leading is the older word for icon', () {
    const picture = Icon(Icons.person);
    const item = RefractionCommandDialogItem(
      id: 'ada',
      label: 'Ada Lovelace',
      // ignore: deprecated_member_use_from_same_package
      leading: picture,
    );
    expect(item.icon, picture);
    // ignore: deprecated_member_use_from_same_package
    expect(item.leading, picture);
  });

  testWidgets('late answers: loading, then the latest search only', (
    tester,
  ) async {
    final waiting = <String, Completer<List<RefractionCommandDialogGroup>>>{};
    await tester.pumpWidget(
      app(
        screen(
          filters: const [],
          onSearch: (query) => (waiting[query] = Completer()).future,
        ),
        still: true,
      ),
    );
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    expect(find.text('Searching…'), findsOneWidget);
    // The ring stands still for a person who asked for less motion.
    final ring = find.byType(CircularProgressIndicator);
    expect(tester.widget<CircularProgressIndicator>(ring).value, 0.75);
    expect(tester.hasRunningAnimations, isFalse);
    tester.testTextInput.enterText('al');
    await tester.pump();
    waiting['al']!.complete(_find('al'));
    await tester.pumpAndSettle();
    waiting['']!.complete(_find(''));
    await tester.pumpAndSettle();
    expect(result('Alan Turing'), findsOneWidget);
    expect(result('Ada Lovelace'), findsNothing);

    tester.testTextInput.enterText('ada');
    await tester.pump();
    tester.testTextInput.enterText('adam');
    await tester.pump();
    waiting['ada']!.completeError(StateError('old'));
    await tester.pump();
    expect(tester.takeException(), isStateError);
    expect(find.text('Searching…'), findsOneWidget);
    waiting['adam']!.completeError(StateError('down'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isStateError);
    expect(
      find.text('The search failed. Change the text to try again.'),
      findsOneWidget,
    );
  });

  testWidgets('the spinner turns while it waits', (tester) async {
    final answer = Completer<List<RefractionCommandDialogGroup>>();
    await tester.pumpWidget(app(screen(onSearch: (_) => answer.future)));
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    answer.complete(_find(''));
    await tester.pumpAndSettle();
  });

  testWidgets('a long list scrolls to the marked result, narrow and large', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      app(
        screen(
          onSearch: (_) => [
            RefractionCommandDialogGroup(
              heading: 'Many',
              items: [
                for (var i = 0; i < 200; i++)
                  RefractionCommandDialogItem(id: '$i', label: 'Item $i'),
              ],
            ),
          ],
        ),
        direction: TextDirection.rtl,
        scale: 2,
      ),
    );
    await tester.pump();
    await key(tester, LogicalKeyboardKey.keyK, LogicalKeyboardKey.controlLeft);
    expect(tester.takeException(), isNull);
    expect(result('Item 199').hitTestable(), findsNothing);
    await key(tester, LogicalKeyboardKey.arrowUp);
    expectActive(tester, 'Item 199');
    for (var i = 0; i < 12; i++) {
      await key(tester, LogicalKeyboardKey.arrowUp);
    }
    expectActive(tester, 'Item 187');
    for (var i = 0; i < 12; i++) {
      await key(tester, LogicalKeyboardKey.arrowDown);
    }
    expectActive(tester, 'Item 199');
    await key(tester, LogicalKeyboardKey.arrowDown);
    expectActive(tester, 'Item 0');
    expect(find.text('Many'), findsOneWidget);
  });

  expectReadableInEveryTheme(
    'a palette with results',
    () => opened(
      (query) => const [
        RefractionCommandDialogGroup(heading: 'People', items: [_ada, _alan]),
        RefractionCommandDialogGroup(heading: 'Pages', items: [_notes]),
      ],
    ),
  );
  expectReadableInEveryTheme(
    'a palette without results',
    () => opened((query) => const []),
  );
  expectReadableInEveryTheme(
    'a palette that waits',
    () => opened(
      (query) => Completer<List<RefractionCommandDialogGroup>>().future,
    ),
  );

  testWidgets('a style beats the theme style, which beats the tokens', (
    tester,
  ) async {
    Future<Rect> panel(
      RefractionCommandStyle? theme,
      RefractionCommandStyle? own,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          key: UniqueKey(),
          home: RefractionTheme(
            data: RefractionThemeData.minimalLight().copyWith(
              componentStyles: [?theme],
            ),
            child: Scaffold(body: opened(_find, style: own)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return tester.getRect(
        find
            .ancestor(
              of: find.byType(TextField),
              matching: find.byType(ClipRRect),
            )
            .last,
      );
    }

    const themed = RefractionCommandStyle(dialogWidth: 500, dialogTop: 40);
    final plain = await panel(null, null);
    expect(plain.width, moreOrLessEquals(576, epsilon: 2));
    final branded = await panel(themed, null);
    expect(branded.width, moreOrLessEquals(500, epsilon: 2));
    expect(branded.top, moreOrLessEquals(40, epsilon: 1));
    final own = await panel(
      themed,
      const RefractionCommandStyle(dialogWidth: 450),
    );
    expect(own.width, moreOrLessEquals(450, epsilon: 2));
    expect(own.top, branded.top);
  });

  testWidgets('the search field stays where it is as results come and go', (
    tester,
  ) async {
    await tester.pumpWidget(app(opened(_find)));
    await tester.pumpAndSettle();
    final field = find.byType(TextField);
    final top = tester.getTopLeft(field).dy;
    await tester.enterText(field, 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('No results found.'), findsOneWidget);
    expect(tester.getTopLeft(field).dy, top);
  });

  testWidgets('old results stay while new ones load, but cannot be chosen', (
    tester,
  ) async {
    final next = Completer<List<RefractionCommandDialogGroup>>();
    await tester.pumpWidget(
      app(
        screen(onSearch: (query) => query.isEmpty ? _find(query) : next.future),
        still: true,
      ),
    );
    await tester.pump();
    await key(tester, LogicalKeyboardKey.keyK, LogicalKeyboardKey.controlLeft);
    await tester.enterText(find.byType(TextField), 'ada');
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Searching…'), findsOneWidget);
    expect(find.text('Alan Turing'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(chosen, isEmpty);
    next.complete(_find('ada'));
    await tester.pumpAndSettle();
    expect(find.text('Alan Turing'), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(chosen, ['ada']);
  });

  testWidgets('a row is 32 with one line, picture or not', (tester) async {
    await open(
      tester,
      screen(
        onSearch: (_) => const [
          RefractionCommandDialogGroup(
            heading: 'People',
            items: [
              RefractionCommandDialogItem(
                id: 'a',
                label: 'With picture',
                icon: Icon(Icons.person),
              ),
              _alan,
              RefractionCommandDialogItem(
                id: 'b',
                label: 'Two lines',
                description: 'Second',
              ),
            ],
          ),
          RefractionCommandDialogGroup(heading: 'Pages', items: [_notes]),
        ],
      ),
    );
    Rect row(String label) => tester.getRect(
      find.ancestor(of: result(label), matching: find.byType(GestureDetector)),
    );
    expect(row('With picture').height, 32);
    expect(row('Alan Turing').height, 32);
    expect(tester.getSize(result('Second')).height, 16);
    // The two lines and the 4 above and below them.
    expect(
      row('Two lines').height,
      tester.getSize(result('Two lines')).height + 16 + 8,
    );
    // The room of both groups around the next heading.
    expect(
      tester.getRect(find.text('Pages')).top - row('Two lines').bottom,
      8 + 6,
    );
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('a long label and heading go on in more lines', (tester) async {
    const long =
        'A label that goes on much further than one line of this palette can '
        'hold, and then further still, to the end';
    await open(
      tester,
      screen(
        onSearch: (_) => const [
          RefractionCommandDialogGroup(
            heading: 'The heading: $long',
            items: [
              RefractionCommandDialogItem(
                id: 'a',
                label: long,
                description: long,
              ),
            ],
          ),
        ],
      ),
    );
    expect(tester.getSize(result(long).first).height, greaterThan(20));
    expect(tester.getSize(result(long).last).height, lessThanOrEqualTo(16));
    expect(
      tester.getSize(find.text('The heading: $long')).height,
      greaterThan(16),
    );
  });

  testWidgets('the roles: a search field, lists of options, radio chips', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await open(tester);
    SemanticsNode named(String label) =>
        tester.getSemantics(find.bySemanticsLabel(label));
    expect(
      tester.getSemantics(find.byType(TextField)),
      isSemantics(isTextField: true, inputType: SemanticsInputType.search),
    );
    expect(named('Command suggestions').role, SemanticsRole.list);
    expect(named('People').role, SemanticsRole.list);
    expect(named('Filter results').role, SemanticsRole.radioGroup);
    expect(
      tester.getSemantics(result('Grace Hopper')),
      isSemantics(isEnabled: false, hasEnabledState: true),
    );
    handle.dispose();
  });

  testWidgets('while it searches, the first stays marked and can be tapped', (
    tester,
  ) async {
    final next = Completer<List<RefractionCommandDialogGroup>>();
    await open(
      tester,
      screen(onSearch: (query) => query.isEmpty ? _find(query) : next.future),
    );
    await tester.enterText(find.byType(TextField), 'ada');
    await tester.pump();
    expectActive(tester, 'Ada Lovelace');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expectActive(tester, 'Alan Turing');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(chosen, isEmpty);
    await tester.tap(result('Alan Turing'));
    await tester.pump(const Duration(seconds: 1));
    expect(chosen, ['alan']);
    next.complete(const []);
  });

  testWidgets('show() under it remembers, and closes on the key', (
    tester,
  ) async {
    late BuildContext inside;
    await tester.pumpWidget(
      app(
        RefractionCommandDialog(
          onSearch: _find,
          onSelected: (item) => chosen.add(item.id),
          onRecentItemsChanged: (items) => recent = items,
          platform: RefractionKeyPlatform.other,
          filters: const [
            RefractionCommandDialogFilter(id: 'people', label: 'People only'),
          ],
          child: Builder(
            builder: (context) {
              inside = context;
              return const Focus(autofocus: true, child: Text('canvas'));
            },
          ),
        ),
      ),
    );
    Future<void> show() async {
      unawaited(
        RefractionCommandDialog.show(
          inside,
          onSearch: _find,
          onSelected: (item) => chosen.add(item.id),
          filters: const [
            RefractionCommandDialogFilter(id: 'people', label: 'People only'),
          ],
        ),
      );
      await tester.pumpAndSettle();
    }

    await show();
    await tester.tap(result('Alan Turing'));
    await tester.pumpAndSettle();
    expect(recent.map((item) => item.id), ['alan']);
    await show();
    expect(find.text('Recent'), findsOneWidget);
    await tester.tap(find.text('People only'));
    await tester.pumpAndSettle();
    await key(tester, LogicalKeyboardKey.keyK, LogicalKeyboardKey.controlLeft);
    expect(find.byType(Dialog), findsNothing);
    // What one opening chose, the key finds too.
    await key(tester, LogicalKeyboardKey.keyK, LogicalKeyboardKey.controlLeft);
    expect(find.text('Recent'), findsOneWidget);
    expect(
      tester.getSemantics(find.text('People only')),
      isSemantics(isChecked: true),
    );
  });

  testWidgets('the app may hold whether it is open, and the chip', (
    tester,
  ) async {
    final asked = <bool>[];
    final filters = <String>[];
    Widget held({required bool open, required String filter}) => app(
      RefractionCommandDialog(
        open: open,
        onOpenChanged: asked.add,
        activeFilter: filter,
        onActiveFilterChanged: filters.add,
        onSearch: _find,
        onSelected: (item) => chosen.add(item.id),
        platform: RefractionKeyPlatform.other,
        filters: const [
          RefractionCommandDialogFilter(id: 'people', label: 'People only'),
          RefractionCommandDialogFilter(id: 'pages', label: 'Pages only'),
        ],
        child: const Focus(autofocus: true, child: Text('canvas')),
      ),
    );
    await tester.pumpWidget(held(open: false, filter: 'pages'));
    await tester.pump();
    await key(tester, LogicalKeyboardKey.keyK, LogicalKeyboardKey.controlLeft);
    expect(asked, [true]);
    expect(find.byType(Dialog), findsNothing);

    await tester.pumpWidget(held(open: true, filter: 'pages'));
    await tester.pumpAndSettle();
    expect(result('Ada Lovelace'), findsNothing);
    await tester.tap(find.text('People only'));
    await tester.pumpAndSettle();
    expect(filters, ['people']);
    expect(result('Ada Lovelace'), findsNothing);
    await tester.pumpWidget(held(open: true, filter: 'people'));
    await tester.pumpAndSettle();
    expect(result('Ada Lovelace'), findsOneWidget);

    await key(tester, LogicalKeyboardKey.escape);
    await key(tester, LogicalKeyboardKey.keyK, LogicalKeyboardKey.controlLeft);
    await tester.tap(result('Ada Lovelace'));
    await tester.pumpAndSettle();
    expect(chosen, ['ada']);
    expect(asked, [true, false, false, false]);
    expect(find.byType(Dialog), findsOneWidget);
    await tester.pumpWidget(held(open: false, filter: 'people'));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('with open, the app hears when something else closed it', (
    tester,
  ) async {
    final asked = <bool>[];
    await tester.pumpWidget(
      app(
        RefractionCommandDialog(
          open: true,
          onOpenChanged: asked.add,
          onSearch: _find,
          onSelected: (item) {},
          child: const Text('canvas'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .popUntil((route) => route.isFirst);
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
    expect(asked, [false]);
  });

  testWidgets('it says when its key opens it and when it closes', (
    tester,
  ) async {
    final asked = <bool>[];
    await open(
      tester,
      RefractionCommandDialog(
        onOpenChanged: asked.add,
        onSearch: _find,
        onSelected: (item) {},
        platform: RefractionKeyPlatform.other,
        child: const Focus(autofocus: true, child: Text('canvas')),
      ),
    );
    await key(tester, LogicalKeyboardKey.escape);
    expect(asked, [true, false]);
  });
}
