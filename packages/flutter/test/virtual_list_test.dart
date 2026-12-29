import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

void main() {
  late RefractionVirtualListController controller;
  late List<bool> ends;
  late List<RefractionVisibleRange> ranges;

  setUp(() {
    controller = RefractionVirtualListController();
    ends = [];
    ranges = [];
  });

  /// Item n is named "item n". The view is 200 by 200 and items are 40 tall.
  Widget list(
    List<int> items, {
    RefractionVirtualListAnchor anchor = RefractionVirtualListAnchor.start,
    double Function(int)? heightOf,
    bool buttons = false,
    bool announce = false,
    bool still = false,
    RefractionVirtualListController? by,
  }) => MaterialApp(
    home: RefractionTheme(
      data: RefractionThemeData.minimalLight(),
      child: MediaQuery(
        data: MediaQueryData(disableAnimations: still),
        child: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 200,
              height: 200,
              child: RefractionVirtualList<int>(
                semanticLabel: 'Messages',
                controller: by ?? controller,
                items: items,
                anchor: anchor,
                announceNewItems: announce,
                itemKey: (i) => i,
                onAtEndChange: ends.add,
                onRangeChange: ranges.add,
                itemBuilder: (context, item, index) => SizedBox(
                  height: heightOf?.call(item) ?? 40,
                  child: buttons
                      ? TextButton(onPressed: () {}, child: Text('item $item'))
                      : Text('item $item'),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  List<int> numbers(int from, int to) => [for (var i = from; i < to; i++) i];

  double top(WidgetTester tester, int item) =>
      tester.getTopLeft(find.text('item $item')).dy;

  const atEnd = RefractionVirtualListAnchor.end;

  testWidgets('builds only the items near the view', (tester) async {
    await tester.pumpWidget(list(numbers(0, 10000)));
    await tester.pumpAndSettle();
    expect(find.text('item 0'), findsOneWidget);
    expect(find.text('item 50'), findsNothing);
    expect(find.byType(Text).evaluate().length, lessThan(12));
    expect(ranges.last, (start: 0, end: 5));
    expect(ends, [false]);
  });

  testWidgets('opens a history at its end, short ones at the bottom', (
    tester,
  ) async {
    await tester.pumpWidget(list(numbers(0, 100), anchor: atEnd));
    await tester.pumpAndSettle();
    expect(top(tester, 99), 160);
    expect(ranges.last, (start: 95, end: 100));
    expect(ends, [true]);
    expect(controller.isAtEnd, isTrue);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(list(numbers(0, 2), anchor: atEnd));
    await tester.pumpAndSettle();
    expect(top(tester, 1), 160);
    expect(top(tester, 0), 120);
    await tester.drag(find.text('item 1'), const Offset(0, 100));
    await tester.pumpAndSettle();
    expect(top(tester, 1), 160);
  });

  testWidgets('follows new items while at the end', (tester) async {
    await tester.pumpWidget(list(numbers(0, 20), anchor: atEnd));
    await tester.pumpAndSettle();
    await tester.pumpWidget(list(numbers(0, 23), anchor: atEnd));
    await tester.pumpAndSettle();
    expect(top(tester, 22), 160);
  });

  testWidgets('stays put for new and older items once scrolled away', (
    tester,
  ) async {
    await tester.pumpWidget(list(numbers(10, 30), anchor: atEnd));
    await tester.pumpAndSettle();
    await tester.drag(find.text('item 29'), const Offset(0, 120));
    await tester.pumpAndSettle();
    expect(ends.last, isFalse);
    final before = top(tester, 23);
    await tester.pumpWidget(list(numbers(10, 40), anchor: atEnd));
    await tester.pumpAndSettle();
    expect(top(tester, 23), before);
    await tester.pumpWidget(list(numbers(0, 40), anchor: atEnd));
    await tester.pumpAndSettle();
    expect(top(tester, 23), before);

    controller.scrollToEnd();
    await tester.pumpAndSettle();
    expect(top(tester, 39), 160);
    expect(ends.last, isTrue);
    await tester.pumpWidget(list(numbers(0, 41), anchor: atEnd));
    await tester.pumpAndSettle();
    expect(top(tester, 40), 160);
  });

  testWidgets('follows an item at the end that grows', (tester) async {
    var tall = 40.0;
    double height(int i) => i == 20 ? tall : 40;
    await tester.pumpWidget(
      list(numbers(0, 20), anchor: atEnd, heightOf: height),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.text('item 19'), const Offset(0, 100));
    await tester.pumpAndSettle();
    await tester.pumpWidget(
      list(numbers(0, 21), anchor: atEnd, heightOf: height),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
    await tester.pumpAndSettle();
    // The stretch at the end of a drag may not be fully gone.
    expect(top(tester, 20), closeTo(160, 2));
    tall = 100;
    await tester.pumpWidget(
      list(numbers(0, 21), anchor: atEnd, heightOf: height),
    );
    await tester.pumpAndSettle();
    expect(top(tester, 20), closeTo(100, 2));
  });

  testWidgets('keeps the view when items are put before a list', (
    tester,
  ) async {
    await tester.pumpWidget(list(numbers(10, 40)));
    await tester.pumpAndSettle();
    await tester.drag(find.text('item 12'), const Offset(0, -100));
    await tester.pumpAndSettle();
    final before = top(tester, 14);
    await tester.pumpWidget(list(numbers(0, 40)));
    await tester.pumpAndSettle();
    expect(top(tester, 14), before);
  });

  testWidgets('shows a short list from the top after items are put before', (
    tester,
  ) async {
    await tester.pumpWidget(list([2, 3]));
    await tester.pumpAndSettle();
    await tester.pumpWidget(list([0, 1, 2, 3]));
    await tester.pumpAndSettle();
    expect(top(tester, 0), 0);
  });

  testWidgets('starts again from empty and survives removed items', (
    tester,
  ) async {
    for (final anchor in RefractionVirtualListAnchor.values) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(list([], anchor: anchor));
      await tester.pumpAndSettle();
      await tester.pumpWidget(list(numbers(0, 30), anchor: anchor));
      await tester.pumpAndSettle();
      expect(find.text(anchor == atEnd ? 'item 29' : 'item 0'), findsOneWidget);
      await tester.drag(
        find.byType(CustomScrollView),
        Offset(0, anchor == atEnd ? 120 : -120),
      );
      await tester.pumpAndSettle();
      // The item the view counted from goes, then every item.
      await tester.pumpWidget(list(numbers(1, 29), anchor: anchor));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(list([100], anchor: anchor));
      await tester.pumpAndSettle();
      expect(find.text('item 100'), findsOneWidget);
      await tester.pumpWidget(list([], anchor: anchor));
      await tester.pumpAndSettle();
      controller.scrollToEnd();
      controller.scrollToIndex(3);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('scrolls to any item with each alignment', (tester) async {
    for (final anchor in RefractionVirtualListAnchor.values) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(list(numbers(0, 200), anchor: anchor));
      await tester.pumpAndSettle();

      Future<double> show(int index, RefractionVirtualListAlign align) async {
        controller.scrollToIndex(index, align: align);
        await tester.pumpAndSettle();
        return top(tester, index);
      }

      expect(await show(100, RefractionVirtualListAlign.start), 0);
      expect(await show(50, RefractionVirtualListAlign.end), 160);
      expect(await show(150, RefractionVirtualListAlign.center), 80);
      // Built already.
      expect(await show(151, RefractionVirtualListAlign.start), 0);
      expect(await show(152, RefractionVirtualListAlign.center), 80);
      expect(await show(152, RefractionVirtualListAlign.end), 160);
      // Past either end.
      expect(await show(0, RefractionVirtualListAlign.end), 0);
      expect(await show(199, RefractionVirtualListAlign.start), 160);
    }
  });

  testWidgets('moves as little as it can by default', (tester) async {
    await tester.pumpWidget(list(numbers(0, 200)));
    await tester.pumpAndSettle();
    controller.scrollToIndex(2);
    await tester.pumpAndSettle();
    expect(top(tester, 0), 0);
    controller.scrollToKey(100);
    await tester.pumpAndSettle();
    expect(top(tester, 100), 160);
    controller.scrollToKey(3);
    await tester.pumpAndSettle();
    expect(top(tester, 3), 0);
    controller.scrollToIndex(8);
    await tester.pumpAndSettle();
    expect(top(tester, 8), 160);
    controller.scrollToKey(-1);
    await tester.pumpAndSettle();
    expect(top(tester, 8), 160);
    controller.scrollToIndex(999);
    await tester.pumpAndSettle();
    expect(top(tester, 199), 160);
  });

  testWidgets('animates to a built item unless motion is off', (tester) async {
    const time = Duration(milliseconds: 200);
    for (final still in [false, true]) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(list(numbers(0, 50), still: still));
      await tester.pumpAndSettle();
      controller.scrollToIndex(
        4,
        align: RefractionVirtualListAlign.start,
        duration: time,
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(top(tester, 4), still ? 0 : greaterThan(0));
      await tester.pumpAndSettle();
      expect(top(tester, 4), 0);
    }
  });

  testWidgets('animates to an end that is near, and follows it', (
    tester,
  ) async {
    await tester.pumpWidget(list(numbers(0, 40), anchor: atEnd));
    await tester.pumpAndSettle();
    await tester.drag(find.text('item 39'), const Offset(0, 120));
    await tester.pumpAndSettle();
    expect(controller.isAtEnd, isFalse);
    final before = top(tester, 36);
    controller.scrollToEnd(duration: const Duration(milliseconds: 200));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(top(tester, 36), inExclusiveRange(40, before));
    await tester.pumpAndSettle();
    expect(top(tester, 39), 160);
    await tester.pumpWidget(list(numbers(0, 41), anchor: atEnd));
    await tester.pumpAndSettle();
    expect(top(tester, 40), 160);
  });

  testWidgets('its ring takes its own style, then the theme\'s, then the '
      'theme\'s ring', (tester) async {
    const own = Color(0xFF112233);
    const themed = Color(0xFF445566);
    final theme = RefractionThemeData.minimalLight();
    final styled = theme.copyWith(
      componentStyles: const [
        RefractionVirtualListStyle(focusRingColor: themed),
      ],
    );
    for (final (data, style, expected) in [
      (theme, null, theme.colors.ring),
      (styled, null, themed),
      (styled, const RefractionVirtualListStyle(focusRingColor: own), own),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          key: UniqueKey(),
          home: RefractionTheme(
            data: data,
            child: SizedBox(
              height: 200,
              child: RefractionVirtualList<int>(
                items: numbers(0, 100),
                itemKey: (i) => i,
                style: style,
                itemBuilder: (context, item, index) =>
                    const SizedBox(height: 40),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final rings = [
        for (final box in tester.widgetList<DecoratedBox>(
          find.descendant(
            of: find.byType(RefractionVirtualList<int>),
            matching: find.byType(DecoratedBox),
          ),
        ))
          if (box.decoration case BoxDecoration(:final Border border))
            border.top.color,
      ];
      expect(rings, contains(expected));
    }
  });

  testWidgets('scrolls with the keyboard', (tester) async {
    await tester.pumpWidget(list(numbers(0, 100)));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    Future<void> press(LogicalKeyboardKey key) async {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
    }

    await press(LogicalKeyboardKey.arrowDown);
    expect(top(tester, 2), 40);
    await press(LogicalKeyboardKey.pageDown);
    expect(top(tester, 6), 25);
    await press(LogicalKeyboardKey.pageUp);
    expect(top(tester, 2), 40);
    await press(LogicalKeyboardKey.end);
    expect(top(tester, 99), 160);
    await press(LogicalKeyboardKey.home);
    expect(top(tester, 0), 0);
    await press(LogicalKeyboardKey.keyA);
    expect(top(tester, 0), 0);
  });

  testWidgets('leaves Home and End to a text field in a row', (tester) async {
    final text = TextEditingController(text: 'a message');
    addTearDown(text.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.minimalLight(),
          child: Scaffold(
            body: SizedBox(
              height: 200,
              child: RefractionVirtualList<int>(
                controller: controller,
                items: numbers(0, 50),
                itemKey: (i) => i,
                itemBuilder: (context, item, index) => item == 2
                    ? TextField(controller: text)
                    : SizedBox(height: 40, child: Text('item $item')),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    text.selection = const TextSelection.collapsed(offset: 4);
    final row = tester.getTopLeft(find.byType(TextField));

    await tester.sendKeyEvent(LogicalKeyboardKey.home);
    await tester.pumpAndSettle();
    expect(text.selection.baseOffset, 0);
    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    await tester.pumpAndSettle();
    expect(text.selection.baseOffset, text.text.length);
    expect(tester.getTopLeft(find.byType(TextField)), row);
  });

  testWidgets('keeps the focused item built', (tester) async {
    await tester.pumpWidget(list(numbers(0, 100), buttons: true));
    await tester.pumpAndSettle();
    Focus.of(tester.element(find.text('item 1'))).requestFocus();
    await tester.pumpAndSettle();
    for (var i = 0; i < 4; i++) {
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
      await tester.pumpAndSettle();
    }
    expect(find.text('item 1', skipOffstage: false), findsOneWidget);
    expect(find.text('item 2', skipOffstage: false), findsNothing);
    expect(ranges.last.start, greaterThan(20));

    // A jump that keeps it on the same side keeps it too.
    controller.scrollToIndex(0);
    await tester.pumpAndSettle();
    expect(Focus.of(tester.element(find.text('item 1'))).hasFocus, isTrue);
  });

  testWidgets('takes the focus when a jump throws the focused item out', (
    tester,
  ) async {
    await tester.pumpWidget(list(numbers(0, 100), buttons: true));
    await tester.pumpAndSettle();
    Focus.of(tester.element(find.text('item 1'))).requestFocus();
    await tester.pumpAndSettle();
    controller.scrollToIndex(80, align: RefractionVirtualListAlign.start);
    await tester.pumpAndSettle();
    expect(find.text('item 1', skipOffstage: false), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(top(tester, 81), 10);
  });

  testWidgets('follows new items after a jump', (tester) async {
    await tester.pumpWidget(list(numbers(0, 30), anchor: atEnd));
    await tester.pumpAndSettle();
    controller.scrollToIndex(0);
    await tester.pumpAndSettle();
    // The view now counts from an item that is not the last.
    controller.scrollToIndex(26, align: RefractionVirtualListAlign.start);
    await tester.pumpAndSettle();
    expect(controller.isAtEnd, isTrue);
    await tester.pumpWidget(list(numbers(0, 33), anchor: atEnd));
    await tester.pumpAndSettle();
    expect(top(tester, 32), 160);
    // So many that walking to them would build them all.
    await tester.pumpWidget(list(numbers(0, 5000), anchor: atEnd));
    await tester.pumpAndSettle();
    expect(top(tester, 4999), 160);
  });

  testWidgets('reads out new items at the end, and counts them', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final live = find.semantics.byPredicate(
      (node) => node.flagsCollection.isLiveRegion,
    );
    await tester.pumpWidget(list([0, 1], anchor: atEnd, announce: true));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Messages'), findsOneWidget);
    expect(live, findsNothing);
    await tester.pumpWidget(list([0, 1, 2], anchor: atEnd, announce: true));
    await tester.pumpAndSettle();
    expect(live, findsOne);
    expect(
      find.semantics.byPredicate((node) => node.scrollChildCount == 3),
      findsOne,
    );
    semantics.dispose();
  });

  testWidgets('moves to another controller and lets go when gone', (
    tester,
  ) async {
    final other = RefractionVirtualListController();
    await tester.pumpWidget(list(numbers(0, 50)));
    await tester.pumpWidget(list(numbers(0, 50), by: other));
    await tester.pumpAndSettle();
    controller.scrollToEnd();
    await tester.pumpAndSettle();
    expect(top(tester, 0), 0);
    other.scrollToEnd();
    await tester.pumpAndSettle();
    expect(top(tester, 49), 160);
    await tester.pumpWidget(const SizedBox());
    expect(other.isAtEnd, isFalse);
  });

  testWidgets('a smooth scroll travels to an item that is not built yet', (
    tester,
  ) async {
    await tester.pumpWidget(list(numbers(0, 200), heightOf: (i) => 30));
    await tester.pumpAndSettle();
    controller.scrollToEnd(duration: const Duration(milliseconds: 300));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    // Part of the way: neither where it was nor where it ends.
    expect(find.text('item 0'), findsNothing);
    expect(find.text('item 199'), findsNothing);
    await tester.pumpAndSettle();
    expect(top(tester, 199), 170);
    expect(ends.last, isTrue);
    controller.scrollToIndex(
      20,
      align: RefractionVirtualListAlign.start,
      duration: const Duration(milliseconds: 300),
    );
    await tester.pumpAndSettle();
    expect(top(tester, 20), 0);
  });

  testWidgets('is a list of items to a screen reader', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(list(numbers(0, 3)));
    await tester.pumpAndSettle();
    final item = tester.getSemantics(find.text('item 1'));
    expect(item.role, SemanticsRole.listItem);
    expect(item.parent!.role, SemanticsRole.list);
    expect(item.label, 'item 1');
    semantics.dispose();
  });

  testWidgets('rings outside the list', (tester) async {
    await tester.pumpWidget(list(numbers(0, 100)));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    final ring = tester
        .widgetList<DecoratedBox>(
          find.descendant(
            of: find.byType(RefractionVirtualList<int>),
            matching: find.byType(DecoratedBox),
          ),
        )
        .map((box) => box.decoration)
        .whereType<BoxDecoration>()
        .map((decoration) => decoration.border?.top)
        .whereType<BorderSide>()
        .single;
    expect(ring.strokeAlign, greaterThan(BorderSide.strokeAlignCenter));
  });
}
