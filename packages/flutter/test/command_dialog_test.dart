import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'opened.dart';
import 'theme_sweep.dart';

const _ada = RefractionCommandDialogItem(
  id: 'ada',
  label: 'Ada Lovelace',
  description: 'Mathematician',
  leading: Icon(Icons.person),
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
    List<RefractionCommandDialogItem> recentItems = const [],
    bool openShortcut = true,
    ShortcutActivator? shortcut,
    RefractionKeyPlatform platform = RefractionKeyPlatform.other,
  }) => RefractionCommandDialog(
    onSearch: onSearch,
    onSelected: (item) => chosen.add(item.id),
    onRecentItemsChanged: (items) => recent = items,
    recentItems: recentItems,
    filters: filters,
    openShortcut: openShortcut,
    shortcut: shortcut,
    platform: platform,
    maxRecentItems: 2,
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
    expect(find.byType(CircularProgressIndicator), findsNothing);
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
    expect(result('Item 199'), findsNothing);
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
}
