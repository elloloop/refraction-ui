import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'theme_sweep.dart';

void main() {
  /// What a screen reader gets for the whole control.
  final button = find.descendant(
    of: find.byType(RefractionIconButton),
    matching: find.byType(MergeSemantics),
  );

  final colors = RefractionThemeData.minimalLight().colors;

  Widget app(Widget child, {TextDirection direction = TextDirection.ltr}) =>
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.minimalLight(),
          child: Directionality(
            textDirection: direction,
            child: Scaffold(body: Center(child: child)),
          ),
        ),
      );

  Future<TestGesture> hover(WidgetTester tester, Finder finder) async {
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(finder));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    return mouse;
  }

  final focused = <String>[];

  /// Three rows named a, b and c.
  Widget rows(
    RefractionListKind kind, {
    String? selected,
    List<String> names = const ['a', 'b', 'c'],
    void Function(String name)? onTap,
  }) => app(
    Column(
      children: [
        RefractionIconButton(
          icon: const Icon(Icons.add),
          label: 'before',
          onPressed: () {},
        ),
        RefractionListItemGroup(
          kind: kind,
          children: [
            for (final name in names)
              RefractionListItem(
                key: ValueKey(name),
                title: Text(name),
                selected: name == selected,
                onTap: () => (onTap ?? focused.add)(name),
              ),
          ],
        ),
      ],
    ),
  );

  /// The name of the row that has the focus.
  String? focusedRow(WidgetTester tester) {
    final row = FocusManager.instance.primaryFocus?.context
        ?.findAncestorWidgetOfExactType<RefractionListItem>();
    return (row?.title as Text?)?.data;
  }

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }

  testWidgets('says its text, and its action apart from it', (tester) async {
    var opened = 0;
    var more = 0;
    await tester.pumpWidget(
      app(
        RefractionListItem(
          leading: const Icon(Icons.person),
          title: const Text('Ada'),
          subtitle: const Text('Ready'),
          meta: const Text('09:41'),
          trailing: const Text('3'),
          selected: true,
          emphasized: true,
          action: RefractionIconButton(
            icon: const Icon(Icons.more_horiz),
            label: 'More',
            onPressed: () => more++,
          ),
          onTap: () => opened++,
        ),
      ),
    );
    expect(
      tester.getSemantics(find.text('Ada')),
      isSemantics(
        label: 'Ada\n09:41\nReady\n3',
        isButton: true,
        isSelected: true,
      ),
    );
    expect(
      tester.getSemantics(button),
      isSemantics(label: 'More', isButton: true),
    );
    await tester.tap(find.byType(RefractionIconButton));
    expect((opened, more), (0, 1));
    await tester.tap(find.text('Ada'));
    expect((opened, more), (1, 1));
  });

  testWidgets('another name replaces its text', (tester) async {
    await tester.pumpWidget(
      app(
        RefractionListItem(
          title: const Text('Ada'),
          semanticLabel: 'Ada, 3 unread',
          onTap: () {},
        ),
      ),
    );
    expect(
      tester.getSemantics(find.text('Ada')),
      isSemantics(label: 'Ada, 3 unread', isButton: true),
    );
  });

  testWidgets('without onTap it is text and does not light up', (tester) async {
    await tester.pumpWidget(app(const RefractionListItem(title: Text('Ada'))));
    expect(
      tester.getSemantics(find.text('Ada')),
      isSemantics(label: 'Ada', isButton: false, hasTapAction: false),
    );
    await hover(tester, find.byType(RefractionListItem));
    final box = find.descendant(
      of: find.byType(RefractionListItem),
      matching: find.byType(DecoratedBox),
    );
    expect(
      (tester.widget<DecoratedBox>(box.first).decoration as BoxDecoration)
          .color,
      isNull,
    );
  });

  testWidgets('lights up under a mouse', (tester) async {
    await tester.pumpWidget(
      app(RefractionListItem(title: const Text('Ada'), onTap: () {})),
    );
    final mouse = await hover(tester, find.byType(RefractionListItem));
    final box = find.descendant(
      of: find.byType(RefractionListItem),
      matching: find.byType(DecoratedBox),
    );
    expect(
      (tester.widget<DecoratedBox>(box.first).decoration as BoxDecoration)
          .color,
      colors.muted,
    );
    await mouse.moveTo(Offset.zero);
    await tester.pump();
    expect(
      (tester.widget<DecoratedBox>(box.first).decoration as BoxDecoration)
          .color,
      isNull,
    );
  });

  testWidgets('long text is cut and the time is not', (tester) async {
    await tester.pumpWidget(
      app(
        SizedBox(
          width: 240,
          child: RefractionListItem(
            title: Text('A very long name ' * 10),
            subtitle: Text('A very long message ' * 10),
            meta: const Text('Yesterday'),
            density: RefractionListItemDensity.compact,
            onTap: () {},
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getTopRight(find.text('Yesterday')).dx,
      tester.getTopRight(find.byType(RefractionListItem)).dx - 12,
    );
  });

  testWidgets('Tab stops at every destination', (tester) async {
    await tester.pumpWidget(rows(RefractionListKind.navigation));
    await tester.pump();
    await press(tester, LogicalKeyboardKey.tab);
    final stops = <String?>[];
    for (var i = 0; i < 3; i++) {
      await press(tester, LogicalKeyboardKey.tab);
      stops.add(focusedRow(tester));
    }
    expect(stops, ['a', 'b', 'c']);
  });

  testWidgets('Tab enters choices at the chosen one, and arrows move', (
    tester,
  ) async {
    final chosen = <String>[];
    await tester.pumpWidget(
      rows(RefractionListKind.choice, selected: 'b', onTap: chosen.add),
    );
    await tester.pump();
    await press(tester, LogicalKeyboardKey.tab);
    await press(tester, LogicalKeyboardKey.tab);
    expect(focusedRow(tester), 'b');
    for (final (key, expected) in [
      (LogicalKeyboardKey.arrowDown, 'c'),
      (LogicalKeyboardKey.arrowDown, 'c'),
      (LogicalKeyboardKey.home, 'a'),
      (LogicalKeyboardKey.arrowUp, 'a'),
      (LogicalKeyboardKey.end, 'c'),
      (LogicalKeyboardKey.arrowUp, 'b'),
      (LogicalKeyboardKey.arrowUp, 'a'),
    ]) {
      await press(tester, key);
      expect(focusedRow(tester), expected);
    }
    expect(chosen, isEmpty);
    await press(tester, LogicalKeyboardKey.space);
    expect(chosen, ['a']);

    // The list is one stop: Tab leaves it, and comes back to the same row.
    await press(tester, LogicalKeyboardKey.tab);
    expect(focusedRow(tester), isNull);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await press(tester, LogicalKeyboardKey.tab);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    expect(focusedRow(tester), 'a');
  });

  testWidgets('the stop follows a focus that did not come by Tab', (
    tester,
  ) async {
    await tester.pumpWidget(rows(RefractionListKind.choice));
    await tester.pump();
    FocusNode node(String name) => Focus.of(tester.element(find.text(name)));
    node('c').requestFocus();
    await tester.pump();
    expect(focusedRow(tester), 'c');
    expect(
      [
        for (final name in ['a', 'b', 'c']) node(name).skipTraversal,
      ],
      [true, true, false],
    );
  });

  testWidgets('an arrow with Control is left to the application', (
    tester,
  ) async {
    await tester.pumpWidget(rows(RefractionListKind.choice));
    await tester.pump();
    await press(tester, LogicalKeyboardKey.tab);
    await press(tester, LogicalKeyboardKey.tab);
    expect(focusedRow(tester), 'a');
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await press(tester, LogicalKeyboardKey.end);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    expect(focusedRow(tester), 'a');
  });

  testWidgets('a list whose stop is removed can still be entered', (
    tester,
  ) async {
    await tester.pumpWidget(rows(RefractionListKind.choice, selected: 'c'));
    await tester.pump();
    await tester.pumpWidget(
      rows(RefractionListKind.choice, names: ['new', 'a', 'b']),
    );
    await tester.pump();
    await press(tester, LogicalKeyboardKey.tab);
    await press(tester, LogicalKeyboardKey.tab);
    expect(focusedRow(tester), 'new');
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(focusedRow(tester), 'a');
  });

  testWidgets('a row that cannot be chosen is passed over', (tester) async {
    Widget group({required bool open}) => app(
      RefractionListItemGroup(
        kind: RefractionListKind.choice,
        children: [
          RefractionListItem(
            title: const Text('a'),
            onTap: open ? () {} : null,
          ),
          RefractionListItem(title: const Text('b'), onTap: () {}),
        ],
      ),
    );
    await tester.pumpWidget(group(open: false));
    await tester.pump();
    await press(tester, LogicalKeyboardKey.tab);
    expect(focusedRow(tester), 'b');
    await press(tester, LogicalKeyboardKey.arrowUp);
    expect(focusedRow(tester), 'b');
    await tester.pumpWidget(group(open: true));
    await tester.pump();
    await press(tester, LogicalKeyboardKey.arrowUp);
    expect(focusedRow(tester), 'a');
  });

  testWidgets('a choice refuses an action of its own', (tester) async {
    await tester.pumpWidget(
      app(
        SingleChildScrollView(
          child: RefractionListItemGroup(
            kind: RefractionListKind.choice,
            children: [
              RefractionListItem(
                title: const Text('a'),
                action: const SizedBox(),
                onTap: () {},
              ),
            ],
          ),
        ),
      ),
    );
    expect(tester.takeException(), isAssertionError);
  });

  testWidgets('darkens while it is pressed', (tester) async {
    await tester.pumpWidget(
      app(RefractionListItem(title: const Text('Ada'), onTap: () {})),
    );
    Color? fill() =>
        (tester
                    .widget<DecoratedBox>(
                      find
                          .descendant(
                            of: find.byType(RefractionListItem),
                            matching: find.byType(DecoratedBox),
                          )
                          .first,
                    )
                    .decoration
                as BoxDecoration)
            .color;
    final finger = await tester.startGesture(
      tester.getCenter(find.text('Ada')),
    );
    await tester.pump();
    expect(fill(), Color.lerp(colors.muted, colors.foreground, 0.06));
    await finger.up();
    await tester.pumpAndSettle();
    expect(fill(), isNull);
  });

  testWidgets('a row takes its own style, then the group\'s, then the '
      'theme\'s, then the tokens', (tester) async {
    const own = Color(0xFF112233);
    const grouped = Color(0xFF335577);
    const themed = Color(0xFF445566);
    final theme = RefractionThemeData.minimalLight();
    Color? title(String text) =>
        DefaultTextStyle.of(tester.element(find.text(text))).style.color;
    Future<void> pump(
      RefractionThemeData data, [
      RefractionListItemStyle? group,
      RefractionListItemStyle? row,
    ]) => tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: data,
          child: Scaffold(
            body: RefractionListItemGroup(
              kind: RefractionListKind.navigation,
              style: group,
              children: [
                RefractionListItem(
                  title: const Text('One'),
                  style: row,
                  onTap: () {},
                ),
                RefractionListItem(
                  title: const Text('Two'),
                  density: RefractionListItemDensity.compact,
                  onTap: () {},
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await pump(theme);
    expect(title('One'), theme.colors.foreground);
    expect(tester.getSize(find.byType(RefractionListItem).first).height, 56);
    expect(tester.getSize(find.byType(RefractionListItem).last).height, 44);

    final data = theme.copyWith(
      componentStyles: const [
        RefractionListItemStyle(
          titleTextStyle: TextStyle(color: themed),
          minHeight: 80,
          densities: {
            RefractionListItemDensity.compact: RefractionListItemStyle(
              minHeight: 50,
            ),
          },
        ),
      ],
    );
    await pump(data);
    expect(title('One'), themed);
    expect(tester.getSize(find.byType(RefractionListItem).first).height, 80);
    expect(tester.getSize(find.byType(RefractionListItem).last).height, 50);

    await pump(
      data,
      const RefractionListItemStyle(titleTextStyle: TextStyle(color: grouped)),
      const RefractionListItemStyle(titleTextStyle: TextStyle(color: own)),
    );
    expect(title('One'), own);
    expect(title('Two'), grouped);
  });

  expectReadableInEveryTheme(
    'list rows',
    () => RefractionListItemGroup(
      kind: RefractionListKind.navigation,
      style: const RefractionListItemStyle(spacing: 24),
      children: [
        for (final (selected, emphasized) in [
          (false, false),
          (false, true),
          (true, false),
          (true, true),
        ])
          RefractionListItem(
            title: const Text('General'),
            subtitle: const Text('The notes are ready'),
            meta: const Text('09:41'),
            trailing: const Text('3'),
            selected: selected,
            emphasized: emphasized,
            onTap: () {},
          ),
      ],
    ),
  );
}
