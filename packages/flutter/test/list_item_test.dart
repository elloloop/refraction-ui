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

  testWidgets('a choice refuses to be a link', (tester) async {
    await tester.pumpWidget(
      app(
        SingleChildScrollView(
          child: RefractionListItemGroup(
            kind: RefractionListKind.choice,
            children: [
              RefractionListItem(
                title: const Text('a'),
                isLink: true,
                onTap: () {},
              ),
            ],
          ),
        ),
      ),
    );
    expect(tester.takeException(), isAssertionError);
  });

  testWidgets('a row that opens another place is a link', (tester) async {
    await tester.pumpWidget(
      app(
        RefractionListItem(
          title: const Text('Ada'),
          isLink: true,
          onTap: () {},
        ),
      ),
    );
    expect(
      tester.getSemantics(find.text('Ada')),
      isSemantics(label: 'Ada', isLink: true, isButton: false),
    );
  });

  testWidgets('a group is for navigation unless it says so, and has a name', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        RefractionListItemGroup(
          semanticLabel: 'Conversations',
          children: [RefractionListItem(title: const Text('a'), onTap: () {})],
        ),
      ),
    );
    expect(
      tester
          .widget<RefractionListItemGroup>(find.byType(RefractionListItemGroup))
          .kind,
      RefractionListKind.navigation,
    );
    expect(find.bySemanticsLabel('Conversations'), findsOneWidget);
  });

  testWidgets('rows that may be chosen together are boxes to tick', (
    tester,
  ) async {
    final tapped = <String>[];
    await tester.pumpWidget(
      app(
        RefractionListItemGroup(
          kind: RefractionListKind.choice,
          multiselectable: true,
          children: [
            for (final name in ['a', 'b'])
              RefractionListItem(
                title: Text(name),
                selected: name == 'b',
                onTap: () => tapped.add(name),
              ),
          ],
        ),
      ),
    );
    await tester.pump();
    for (final (name, checked) in [('a', false), ('b', true)]) {
      expect(
        tester.getSemantics(find.text(name)),
        isSemantics(
          label: name,
          hasCheckedState: true,
          isChecked: checked,
          hasSelectedState: false,
          isButton: false,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
    }
    await tester.tap(find.text('a'));
    expect(tapped, ['a']);

    // The keys work as in any other group of choices.
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(focusedRow(tester), 'b');
    await press(tester, LogicalKeyboardKey.enter);
    expect(tapped, ['a', 'b']);
  });

  testWidgets('its action is 44 pixels and quiet until the mouse is on it', (
    tester,
  ) async {
    var read = 0;
    Widget row({RefractionListItemStyle? style}) => app(
      RefractionListItem(
        title: const Text('Ada'),
        style: style,
        onTap: () {},
        action: RefractionListItemAction(
          icon: const Icon(Icons.done_all),
          label: 'Mark as read',
          onPressed: () => read++,
        ),
      ),
    );
    Color? icon() =>
        IconTheme.of(tester.element(find.byIcon(Icons.done_all))).color;

    await tester.pumpWidget(row());
    expect(
      tester.getSize(find.byType(RefractionListItemAction)),
      const Size(44, 44),
    );
    expect(tester.getSize(find.byIcon(Icons.done_all)), const Size(20, 20));
    expect(icon(), colors.mutedForeground);
    await tester.tap(find.byIcon(Icons.done_all));
    expect(read, 1);
    final mouse = await hover(tester, find.byIcon(Icons.done_all));
    expect(icon(), colors.foreground);
    await mouse.moveTo(Offset.zero);
    await tester.pumpAndSettle();

    const own = Color(0xFF112233);
    await tester.pumpWidget(
      row(
        style: const RefractionListItemStyle(
          actionStyle: RefractionIconButtonStyle(
            button: RefractionButtonStyle(foreground: own),
            iconSize: 24,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(icon(), own);
    expect(tester.getSize(find.byIcon(Icons.done_all)), const Size(24, 24));
  });

  testWidgets('its colours can be set for each state', (tester) async {
    const text = Color(0xFF010101);
    const held = Color(0xFF020202);
    const chosen = Color(0xFF030303);
    const unread = Color(0xFF040404);
    const style = RefractionListItemStyle(
      foreground: text,
      pressedBackground: held,
      selectedSubtitleTextStyle: TextStyle(color: chosen),
      selectedMetaTextStyle: TextStyle(color: chosen),
      emphasizedMetaTextStyle: TextStyle(color: unread),
    );
    Widget row({bool selected = false, bool emphasized = false}) => app(
      RefractionListItem(
        title: const Text('Ada'),
        subtitle: const Text('Ready'),
        meta: const Text('09:41'),
        trailing: const Text('3'),
        selected: selected,
        emphasized: emphasized,
        style: style,
        onTap: () {},
      ),
    );
    Color? of(String text) =>
        DefaultTextStyle.of(tester.element(find.text(text))).style.color;

    await tester.pumpWidget(row());
    expect(of('Ada'), text);
    expect(of('Ready'), colors.mutedForeground);
    final finger = await tester.startGesture(
      tester.getCenter(find.text('Ada')),
    );
    await tester.pump();
    final box = find.descendant(
      of: find.byType(RefractionListItem),
      matching: find.byType(DecoratedBox),
    );
    expect(
      (tester.widget<DecoratedBox>(box.first).decoration as BoxDecoration)
          .color,
      held,
    );
    await finger.up();

    await tester.pumpWidget(row(emphasized: true));
    expect(of('Ready'), text);
    expect(of('09:41'), unread);

    await tester.pumpWidget(row(selected: true));
    expect((of('Ready'), of('09:41'), of('3')), (chosen, chosen, chosen));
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
            action: RefractionListItemAction(
              icon: const Icon(Icons.done_all),
              label: 'Mark as read',
              onPressed: () {},
            ),
            onTap: () {},
          ),
      ],
    ),
  );

  testWidgets('sets lines, the leading icon and cut words as the web does', (
    tester,
  ) async {
    late Color? iconColor;
    await tester.pumpWidget(
      app(
        Directionality(
          textDirection: TextDirection.rtl,
          child: RefractionListItem(
            title: const Text('Design review'),
            subtitle: const Text('Shared'),
            selected: true,
            leading: Builder(
              builder: (context) {
                iconColor = IconTheme.of(context).color;
                return const SizedBox.square(dimension: 20);
              },
            ),
            onTap: () {},
          ),
        ),
      ),
    );
    expect(tester.getSize(find.text('Shared')).height, 20);
    expect(tester.getSize(find.byType(RefractionListItem)).height, 56);
    expect(iconColor, colors.accentForeground);
    final english = Directionality.of(tester.element(find.text('Shared')));
    expect(english, TextDirection.ltr);
    // It fits, so it stands on the side the row starts from, by the title's end.
    expect(
      tester.getTopRight(find.text('Shared')).dx,
      tester.getTopRight(find.text('Design review')).dx,
    );
  });

  testWidgets('a cut line starts where its own words start, in a right-to-left '
      'row too', (tester) async {
    const long =
        'A preview of a message that is far longer than the room there is for '
        'it on one line of this row';
    await tester.pumpWidget(
      app(
        const SizedBox(
          width: 300,
          child: RefractionListItem(title: Text('Ada'), subtitle: Text(long)),
        ),
        direction: TextDirection.rtl,
      ),
    );
    final words = tester.element(find.text(long));
    expect(Directionality.of(words), TextDirection.ltr);
    expect(DefaultTextStyle.of(words).textAlign, TextAlign.start);
    // The line takes the whole room, and the short title keeps to the right.
    expect(
      tester.getTopRight(find.text(long)).dx,
      tester.getTopRight(find.text('Ada')).dx,
    );
    expect(
      tester.getTopLeft(find.text(long)).dx,
      lessThan(tester.getTopLeft(find.text('Ada')).dx),
    );
  });

  testWidgets('the action has no tooltip and rings inside itself', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        RefractionListItem(
          title: const Text('Ada'),
          action: RefractionListItemAction(
            icon: const SizedBox.square(dimension: 20),
            label: 'Archive',
            onPressed: () {},
          ),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    final action = find.byType(RefractionListItemAction);
    final rings = find.descendant(
      of: action,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is DecoratedBox &&
            widget.position == DecorationPosition.foreground &&
            (widget.decoration as BoxDecoration).border != null &&
            (widget.decoration as BoxDecoration).border!.top.color.a > 0,
      ),
    );
    expect(tester.getRect(rings), tester.getRect(action));
    expect(tester.getSize(action), const Size(44, 44));
    await hover(tester, action);
    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(find.text('Archive'), findsNothing);
  });

  testWidgets('one of a choice is said as chosen or not', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(rows(RefractionListKind.choice, selected: 'b'));
    for (final (name, chosen) in [('a', false), ('b', true)]) {
      expect(
        tester.getSemantics(find.text(name)),
        isSemantics(isChecked: chosen, isInMutuallyExclusiveGroup: true),
      );
    }
    semantics.dispose();
  });

  testWidgets('arrows reach a choice without onTap, as every option', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        const RefractionListItemGroup(
          kind: RefractionListKind.choice,
          children: [
            RefractionListItem(title: Text('a'), selected: true),
            RefractionListItem(title: Text('b')),
          ],
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    final focused = FocusManager.instance.primaryFocus!.context!
        .findAncestorWidgetOfExactType<RefractionListItem>();
    expect((focused!.title as Text).data, 'b');
  });

  testWidgets('a row with an address is a link', (tester) async {
    final semantics = tester.ensureSemantics();
    var taps = 0;
    await tester.pumpWidget(
      app(
        RefractionListItem(
          title: const Text('Billing'),
          href: 'https://example.com/billing',
          onTap: () => taps++,
        ),
      ),
    );
    expect(
      tester.getSemantics(find.text('Billing')),
      isSemantics(isLink: true, hasTapAction: true),
    );
    await tester.tap(find.text('Billing'));
    expect(taps, 1);
    semantics.dispose();
  });
}
