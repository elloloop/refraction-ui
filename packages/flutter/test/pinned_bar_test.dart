import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'widget_test_helper.dart';
import 'theme_sweep.dart';

import 'line_icon_find.dart';

const _items = [
  RefractionPinnedItem(id: 'a', author: 'Ada', snippet: 'First'),
  RefractionPinnedItem(id: 'b', author: 'Ben', snippet: 'Second'),
  RefractionPinnedItem(id: 'c', author: 'Cy', snippet: 'Third'),
];

void main() {
  testWidgets('Tab comes to the toggle last', (tester) async {
    await tester.pumpWidget(
      themed(
        RefractionPinnedBar(items: _items, onOpen: (_) {}, onUnpin: (_) {}),
        width: 320,
      ),
    );
    String at() {
      final context = primaryFocus!.context!;
      return context
              .findAncestorWidgetOfExactType<RefractionIconButton>()
              ?.label ??
          'message';
    }

    final order = <String>[];
    for (var i = 0; i < 5; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      order.add(at());
    }
    expect(order, [
      'message',
      'Previous pinned message',
      'Next pinned message',
      'Unpin message',
      'Collapse pinned messages',
    ]);
  });

  testWidgets('the toggle keeps one name after it is pressed', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(themed(const RefractionPinnedBar(items: _items)));
    // Previous, next, the toggle.
    for (var i = 0; i < 3; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.semantics.byLabel('Expand pinned messages'), findsOne);
    handle.dispose();
  });

  final previous = find.byTooltip('Previous pinned message');
  final next = find.byTooltip('Next pinned message');

  List<String> said(WidgetTester tester) => [
    for (final a in tester.takeAnnouncements()) a.message,
  ];

  testWidgets('it draws nothing without messages', (tester) async {
    await tester.pumpWidget(themed(const RefractionPinnedBar(items: [])));
    expect(tester.getSize(find.byType(RefractionPinnedBar)), Size.zero);
    await tester.pumpWidget(themed(const RefractionPinnedBar(items: _items)));
    expect(find.text('First'), findsOneWidget);
    expect(said(tester), ['Pinned message 1 of 3. Ada: First']);
    await tester.pumpWidget(themed(const RefractionPinnedBar(items: [])));
    expect(find.text('First'), findsNothing);
    expect(said(tester), isEmpty);
  });

  testWidgets('the buttons go through the messages and around', (tester) async {
    final went = <int>[];
    await tester.pumpWidget(
      themed(RefractionPinnedBar(items: _items, onIndexChanged: went.add)),
    );
    expect(said(tester), isEmpty);
    await tester.tap(previous);
    await tester.pump();
    expect(find.text('Third'), findsOneWidget);
    expect(find.text('3 of 3'), findsOneWidget);
    await tester.tap(next);
    await tester.pump();
    expect(find.text('First'), findsOneWidget);
    expect(went, [2, 0]);
    expect(said(tester), [
      'Pinned message 3 of 3. Cy: Third',
      'Pinned message 1 of 3. Ada: First',
    ]);
  });

  testWidgets('one message has no buttons to go through', (tester) async {
    await tester.pumpWidget(
      themed(RefractionPinnedBar(items: _items.sublist(0, 1))),
    );
    expect(previous, findsNothing);
    expect(next, findsNothing);
  });

  testWidgets('it stays at its message when others change', (tester) async {
    await tester.pumpWidget(
      themed(const RefractionPinnedBar(items: _items, initialIndex: 1)),
    );
    await tester.pumpWidget(
      themed(RefractionPinnedBar(items: _items.sublist(1))),
    );
    expect(find.text('Second'), findsOneWidget);
    expect(find.text('1 of 2'), findsOneWidget);
    expect(said(tester), isEmpty);

    // When it is unpinned itself, the one in its place is shown.
    await tester.pumpWidget(
      themed(RefractionPinnedBar(items: _items.sublist(2))),
    );
    expect(find.text('Third'), findsOneWidget);
    expect(said(tester), ['Pinned message 1 of 1. Cy: Third']);
  });

  testWidgets('its owner can choose the message', (tester) async {
    final went = <int>[];
    Widget bar(int index) => themed(
      RefractionPinnedBar(
        items: _items,
        index: index,
        onIndexChanged: went.add,
      ),
    );
    await tester.pumpWidget(bar(0));
    await tester.tap(next);
    await tester.pump();
    expect(went, [1]);
    expect(find.text('First'), findsOneWidget);
    await tester.pumpWidget(bar(9));
    expect(find.text('Third'), findsOneWidget);
  });

  testWidgets('it opens, lists and unpins', (tester) async {
    final done = <String>[];
    await tester.pumpWidget(
      themed(
        RefractionPinnedBar(
          items: _items,
          initialIndex: 1,
          onOpen: (item) => done.add('open ${item.id}'),
          onOpenList: () => done.add('list'),
          onUnpin: (item) => done.add('unpin ${item.id}'),
        ),
      ),
    );
    await tester.tap(find.text('Second'));
    await tester.tap(find.byTooltip('Show all pinned messages'));
    await tester.tap(find.byTooltip('Unpin message'));
    expect(done, ['open b', 'list', 'unpin b']);
    expect(
      tester.getSemantics(find.text('Second')),
      isSemantics(isButton: true, label: 'Ben\nSecond', hint: '2 of 3'),
    );
    Border? ring() =>
        (tester
                        .widget<Container>(
                          find
                              .ancestor(
                                of: find.text('Second'),
                                matching: find.byType(Container),
                              )
                              .first,
                        )
                        .foregroundDecoration!
                    as BoxDecoration)
                .border
            as Border?;
    expect(ring(), isNull);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(ring(), isNotNull);
    await hover(tester, find.text('Second'));
    final colors = RefractionThemeData.minimalLight().colors;
    expect(
      tester.widget<Text>(find.text('Second')).style!.color,
      colors.accentForeground,
    );
  });

  testWidgets('it can be made small', (tester) async {
    final changes = <bool>[];
    await tester.pumpWidget(
      themed(
        RefractionPinnedBar(items: _items, onCollapsedChanged: changes.add),
      ),
    );
    await tester.tap(find.byTooltip('Collapse pinned messages'));
    await tester.pumpAndSettle();
    expect(find.text('3 pinned messages'), findsOneWidget);
    expect(find.text('First'), findsNothing);
    expect(next, findsNothing);
    expect(
      tester.getSemantics(find.byTooltip('Expand pinned messages')),
      isSemantics(isButton: true, hasExpandedState: true, isExpanded: false),
    );
    await tester.tap(find.byTooltip('Expand pinned messages'));
    await tester.pumpAndSettle();
    expect(find.text('First'), findsOneWidget);
    expect(changes, [true, false]);
  });

  testWidgets('its owner can keep it small', (tester) async {
    final changes = <bool>[];
    await tester.pumpWidget(
      themed(
        RefractionPinnedBar(
          items: _items.sublist(0, 1),
          collapsed: true,
          onCollapsedChanged: changes.add,
        ),
      ),
    );
    await tester.tap(find.byTooltip('Expand pinned messages'));
    await tester.pump();
    expect(changes, [false]);
    expect(find.text('1 pinned message'), findsOneWidget);
  });

  testWidgets('in a narrow place the buttons go under the message', (
    tester,
  ) async {
    Widget bar(double width) => themed(
      width: width,
      RefractionPinnedBar(items: _items, onOpenList: () {}, onUnpin: (_) {}),
    );
    await tester.pumpWidget(bar(600));
    expect(
      tester.getCenter(next).dy,
      closeTo(tester.getCenter(findLineIcon(RefractionIcons.pin)).dy, 1),
    );
    await tester.pumpWidget(bar(300));
    expect(
      tester.getTopLeft(next).dy,
      greaterThan(tester.getBottomLeft(find.text('First')).dy),
    );
    // The pin and the toggle stay beside the message.
    final toggle = find.byTooltip('Collapse pinned messages');
    for (final beside in [findLineIcon(RefractionIcons.pin), toggle]) {
      expect(
        tester.getCenter(beside).dy,
        lessThan(tester.getBottomLeft(find.text('First')).dy),
      );
    }

    // With two buttons there is still room for the message.
    await tester.pumpWidget(
      themed(width: 420, const RefractionPinnedBar(items: _items)),
    );
    expect(
      tester.getCenter(next).dy,
      closeTo(tester.getCenter(findLineIcon(RefractionIcons.pin)).dy, 1),
    );
  });

  testWidgets(
    'its icons stand as far from the edge as a page\'s text',
    (tester) async {
      await tester.pumpWidget(
        themed(width: 600, const RefractionPinnedBar(items: _items)),
      );
      final bar = tester.getRect(find.byType(RefractionPinnedBar));
      final pin = tester.getRect(findLineIcon(RefractionIcons.pin));
      final toggle = tester.getRect(findLineIcon(RefractionIcons.chevronUp));
      expect(pin.left - bar.left, 16);
      expect(bar.right - toggle.right, 16);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.macOS,
    }),
  );

  test('a long message is said in short', () {
    const labels = RefractionPinnedBarLabels();
    final words = labels.announcement(
      RefractionPinnedItem(
        id: 'a',
        author: 'Ada',
        snippet: 'a\n b${'c' * 200}',
      ),
      '1 of 1',
    );
    expect(words, 'Pinned message 1 of 1. Ada: a b${'c' * 116}…');
  });

  expectReadableInEveryTheme(
    'a pinned bar, wide, narrow and small',
    () => Column(
      spacing: 16,
      children: [
        RefractionPinnedBar(
          items: _items,
          initialIndex: 1,
          onOpen: (_) {},
          onOpenList: () {},
          onUnpin: (_) {},
        ),
        SizedBox(
          width: 300,
          child: RefractionPinnedBar(items: _items, onUnpin: (_) {}),
        ),
        const RefractionPinnedBar(items: _items, initiallyCollapsed: true),
        RefractionPinnedBar(items: _items.sublist(0, 1)),
      ],
    ),
  );

  testWidgets('its own style wins over the one of the theme, field by field', (
    tester,
  ) async {
    const brand = Color(0xFF112233);
    const own = Color(0xFF445566);
    Future<void> show([RefractionPinnedBarStyle? style]) => tester.pumpWidget(
      themed(
        RefractionPinnedBar(items: _items, style: style),
        theme: RefractionThemeData.light().copyWith(
          componentStyles: const [
            RefractionPinnedBarStyle(
              iconColor: brand,
              textStyle: TextStyle(color: brand, fontSize: 17),
              duration: Duration(milliseconds: 40),
            ),
          ],
        ),
      ),
    );
    Color? pin() =>
        tester.widget<RefractionIcon>(findLineIcon(RefractionIcons.pin)).color;
    TextStyle snippet() => tester.widget<Text>(find.text('First')).style!;

    await show();
    expect(pin(), brand);
    expect(snippet().color, brand);
    expect(snippet().fontSize, 17);
    // Which message it is follows the message, at its own size.
    final position = tester.widget<Text>(find.text('1 of 3')).style!;
    expect(position.color, brand);
    expect(position.fontSize, 12);
    expect(
      tester
          .widget<AnimatedContainer>(
            find.ancestor(
              of: find.text('First'),
              matching: find.byType(AnimatedContainer),
            ),
          )
          .duration,
      const Duration(milliseconds: 40),
    );

    await show(
      const RefractionPinnedBarStyle(textStyle: TextStyle(color: own)),
    );
    expect(pin(), brand);
    expect(snippet().color, own);
    expect(snippet().fontSize, 17);
  });

  testWidgets('the place of the only message is not written', (tester) async {
    await tester.pumpWidget(
      themed(
        RefractionPinnedBar(items: _items.sublist(0, 1), onOpen: (_) {}),
        width: 600,
      ),
    );
    expect(find.text('1 of 1'), findsNothing);
  });
}
