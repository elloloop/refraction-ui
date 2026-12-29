import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:refraction_ui/src/internal/kanban_mover.dart';

import 'theme_sweep.dart';
import 'widget_test_helper.dart';

import 'line_icon_find.dart';

class TestCard {
  final String id;
  final String name;
  final String stage;

  const TestCard({required this.id, required this.name, required this.stage});
}

/// A board that keeps its cards, as an app does.
class MovingBoard extends StatefulWidget {
  final List<TestCard> cards;
  final List<KanbanColumnDef> columns;
  final int cardCap;
  final bool Function(KanbanMove move)? canMoveCard;

  /// Leaves the cards as they are whatever is asked.
  final bool refuses;
  final ValueChanged<KanbanMove> onMove;

  const MovingBoard({
    super.key,
    this.cards = const [
      TestCard(id: 'c1', name: 'Task A', stage: 'todo'),
      TestCard(id: 'c2', name: 'Task B', stage: 'todo'),
      TestCard(id: 'c3', name: 'Task C', stage: 'done'),
    ],
    this.columns = const [
      KanbanColumnDef(id: 'todo', title: 'To Do'),
      KanbanColumnDef(id: 'done', title: 'Done', limit: 1),
    ],
    this.cardCap = 5,
    this.canMoveCard,
    this.refuses = false,
    required this.onMove,
  });

  @override
  State<MovingBoard> createState() => _MovingBoardState();
}

class _MovingBoardState extends State<MovingBoard> {
  late List<TestCard> _cards = widget.cards;

  @override
  Widget build(BuildContext context) => RefractionKanbanBoard<TestCard>(
    columns: widget.columns,
    cards: _cards,
    cardCap: widget.cardCap,
    getCardColumnId: (card) => card.stage,
    getCardKey: (card) => card.id,
    getCardLabel: (card) => card.name,
    renderCard: (card, def) => RefractionKanbanCard(child: Text(card.name)),
    canMoveCard: widget.canMoveCard,
    onCardMove: (move) {
      widget.onMove(move);
      if (widget.refuses) return;
      setState(() {
        _cards = move.applyTo(
          _cards,
          getCardKey: (card) => card.id,
          getCardColumnId: (card) => card.stage,
          setCardColumnId: (card, stage) =>
              TestCard(id: card.id, name: card.name, stage: stage),
        );
      });
    },
  );
}

void main() {
  Widget buildTestApp(Widget child) {
    return MaterialApp(
      home: RefractionTheme(
        data: RefractionThemeData.minimalLight(),
        child: Scaffold(body: child),
      ),
    );
  }

  testWidgets('RefractionKanbanBoard renders columns and cards correctly', (
    WidgetTester tester,
  ) async {
    final columns = [
      const KanbanColumnDef(id: 'todo', title: 'To Do', note: 'Note 1'),
      const KanbanColumnDef(id: 'done', title: 'Done'),
    ];

    final cards = [
      const TestCard(id: 'c1', name: 'Task A', stage: 'todo'),
      const TestCard(id: 'c2', name: 'Task B', stage: 'todo'),
      const TestCard(id: 'c3', name: 'Task C', stage: 'done'),
    ];

    await tester.pumpWidget(
      buildTestApp(
        RefractionKanbanBoard<TestCard>(
          columns: columns,
          cards: cards,
          getCardColumnId: (c) => c.stage,
          getCardKey: (c) => c.id,
          renderCard: (c, def) => Text(c.name),
        ),
      ),
    );

    // Columns exist
    expect(find.text('To Do'), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);

    // Notes exist
    expect(find.text('Note 1'), findsOneWidget);

    // Cards exist
    expect(find.text('Task A'), findsOneWidget);
    expect(find.text('Task B'), findsOneWidget);
    expect(find.text('Task C'), findsOneWidget);
  });

  testWidgets('RefractionKanbanBoard enforces card cap and displays overflow', (
    WidgetTester tester,
  ) async {
    final columns = [const KanbanColumnDef(id: 'todo', title: 'To Do')];

    final cards = [
      const TestCard(id: 'c1', name: 'Task A', stage: 'todo'),
      const TestCard(id: 'c2', name: 'Task B', stage: 'todo'),
      const TestCard(id: 'c3', name: 'Task C', stage: 'todo'),
    ];

    String? tappedCol;

    await tester.pumpWidget(
      buildTestApp(
        RefractionKanbanBoard<TestCard>(
          columns: columns,
          cards: cards,
          cardCap: 2,
          getCardColumnId: (c) => c.stage,
          getCardKey: (c) => c.id,
          onShowMore: (colId) {
            tappedCol = colId;
          },
          renderCard: (c, def) => Text(c.name),
        ),
      ),
    );

    // First two cards are rendered
    expect(find.text('Task A'), findsOneWidget);
    expect(find.text('Task B'), findsOneWidget);

    // Third card is hidden due to cap
    expect(find.text('Task C'), findsNothing);

    // "+1 more" button is rendered
    expect(find.text('+1 more'), findsOneWidget);

    // Tap overflow button
    await tester.tap(find.text('+1 more'));
    await tester.pumpAndSettle();

    expect(tappedCol, equals('todo'));
  });

  Widget board({RefractionKanbanBoardStyle? style, VoidCallback? onTap}) =>
      RefractionKanbanBoard<TestCard>(
        columns: const [
          KanbanColumnDef(
            id: 'todo',
            title: 'To Do',
            accent: '#3366FF',
            note: 'Thirty minutes',
          ),
          KanbanColumnDef(id: 'done', title: 'Done'),
        ],
        cards: const [
          TestCard(id: 'c1', name: 'Task A', stage: 'todo'),
          TestCard(id: 'c2', name: 'Task B', stage: 'todo'),
          TestCard(id: 'c3', name: 'Task C', stage: 'todo'),
          TestCard(id: 'c4', name: 'Task D', stage: 'done'),
        ],
        cardCap: 2,
        getCardColumnId: (c) => c.stage,
        getCardKey: (c) => c.id,
        renderCard: (c, def) => RefractionKanbanCard(
          clickable: onTap != null,
          onTap: onTap,
          accent: c.id == 'c2' ? '#3366FF' : null,
          child: Text(c.name),
        ),
        style: style,
      );

  BoxDecoration card(WidgetTester tester, String text) =>
      tester
              .widget<AnimatedContainer>(
                find.ancestor(
                  of: find.text(text),
                  matching: find.byType(AnimatedContainer),
                ),
              )
              .decoration!
          as BoxDecoration;

  testWidgets('a clickable card is a button for the keyboard too', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(buildTestApp(board(onTap: () => taps++)));
    await tester.tap(find.text('Task A'));
    expect(taps, 1);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(taps, 2);
    expect(
      tester.getSemantics(find.text('Task A')),
      isSemantics(isButton: true, label: 'Task A'),
    );
  });

  testWidgets('the cards of all columns start on one line', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        RefractionKanbanBoard<TestCard>(
          columns: const [
            KanbanColumnDef(id: 'todo', title: 'To Do', accent: '#3366FF'),
            KanbanColumnDef(id: 'done', title: 'Done'),
          ],
          cards: const [
            TestCard(id: 'c1', name: 'Task A', stage: 'todo'),
            TestCard(id: 'c2', name: 'Task B', stage: 'done'),
          ],
          getCardColumnId: (c) => c.stage,
          getCardKey: (c) => c.id,
          renderCard: (c, def) => RefractionKanbanCard(child: Text(c.name)),
        ),
      ),
    );
    expect(
      tester.getTopLeft(find.text('Task A')).dy,
      tester.getTopLeft(find.text('Task B')).dy,
    );
  });

  testWidgets('its own style wins over the theme\'s, and that over the '
      'tokens', (tester) async {
    const own = Color(0xFF112233);
    const themed = Color(0xFF445566);
    final theme = RefractionThemeData.minimalLight();
    Future<void> pump(
      RefractionThemeData data, [
      RefractionKanbanBoardStyle? style,
    ]) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RefractionTheme(
            data: data,
            child: Scaffold(body: board(style: style)),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Color? border() => (card(tester, 'Task A').border! as Border).top.color;

    await pump(theme);
    expect(card(tester, 'Task A').color, theme.colors.card);
    final data = theme.copyWith(
      componentStyles: const [
        RefractionKanbanBoardStyle(
          cardBackground: themed,
          cardBorderColor: themed,
        ),
      ],
    );
    await pump(data);
    expect(card(tester, 'Task A').color, themed);
    await pump(data, const RefractionKanbanBoardStyle(cardBorderColor: own));
    expect(border(), own);
    expect(card(tester, 'Task A').color, themed);
  });

  group('cards that move', () {
    final grips = findLineIcon(RefractionIcons.cardGrip);
    final line = find.byWidgetPredicate(
      (widget) =>
          widget is ColoredBox &&
          widget.color == RefractionThemeData.minimalLight().colors.primary,
    );

    late List<KanbanMove> moves;
    setUp(() => moves = []);

    Future<void> pump(
      WidgetTester tester, {
      TextDirection direction = TextDirection.ltr,
      bool announces = true,
      List<TestCard>? cards,
      int cardCap = 5,
      bool Function(KanbanMove move)? canMoveCard,
      bool refuses = false,
    }) => tester.pumpWidget(
      themed(
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(supportsAnnounce: announces),
            child: cards == null
                ? MovingBoard(
                    canMoveCard: canMoveCard,
                    refuses: refuses,
                    onMove: moves.add,
                  )
                : MovingBoard(
                    cards: cards,
                    cardCap: cardCap,
                    onMove: moves.add,
                  ),
          ),
        ),
        direction: direction,
      ),
    );

    /// Takes a card with the mouse, and goes to [to] with it.
    Future<TestGesture> drag(
      WidgetTester tester,
      String card,
      Offset to,
    ) async {
      final mouse = await tester.startGesture(
        tester.getCenter(find.text(card)),
        kind: PointerDeviceKind.mouse,
      );
      addTearDown(mouse.removePointer);
      await mouse.moveBy(const Offset(12, 0));
      await tester.pump();
      await mouse.moveTo(to);
      await tester.pump();
      return mouse;
    }

    Future<void> press(WidgetTester tester, LogicalKeyboardKey arrow) async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(arrow);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();
    }

    List<String> said(WidgetTester tester) => [
      for (final said in tester.takeAnnouncements()) said.message,
    ];

    /// The card the focus is in.
    String? focused() => FocusManager.instance.primaryFocus?.context
        ?.findAncestorWidgetOfExactType<KanbanMoverCard>()
        ?.id;

    testWidgets('stay where they are unless the app asks', (tester) async {
      await tester.pumpWidget(buildTestApp(board()));
      expect(grips, findsNothing);
      expect(find.byType(KanbanMover), findsNothing);
      final mouse = await drag(
        tester,
        'Task A',
        tester.getCenter(find.text('Task D')),
      );
      expect(find.text('Task A'), findsOneWidget);
      await mouse.up();
    });

    testWidgets('follow a mouse to the line where they land', (tester) async {
      await pump(tester);
      final under = tester.getRect(find.text('Task C')).bottomCenter;
      final mouse = await drag(tester, 'Task A', under + const Offset(0, 6));
      expect(find.text('Task A'), findsNWidgets(2));
      expect(line, findsOneWidget);
      expect(tester.getRect(line).top, greaterThan(under.dy));
      expect(moves, isEmpty);

      await mouse.up();
      await tester.pumpAndSettle();
      expect(moves, const [
        KanbanMove(cardId: 'c1', from: 'todo', to: 'done', index: 1),
      ]);
      expect(find.text('Task A'), findsOneWidget);
      expect(line, findsNothing);
      expect(said(tester), ['Moved Task A to Done, 2 of 2, over the limit']);
    });

    testWidgets('change places in their own column', (tester) async {
      await pump(tester);
      final mouse = await drag(
        tester,
        'Task A',
        tester.getRect(find.text('Task B')).bottomCenter + const Offset(0, 6),
      );
      await mouse.up();
      await tester.pumpAndSettle();
      expect(moves, const [
        KanbanMove(cardId: 'c1', from: 'todo', to: 'todo', index: 1),
      ]);
      expect(
        tester.getTopLeft(find.text('Task A')).dy,
        greaterThan(tester.getTopLeft(find.text('Task B')).dy),
      );
    });

    testWidgets('are not lifted by a click', (tester) async {
      await pump(tester);
      final mouse = await tester.startGesture(
        tester.getCenter(find.text('Task A')),
        kind: PointerDeviceKind.mouse,
      );
      addTearDown(mouse.removePointer);
      await mouse.moveBy(const Offset(3, 0));
      await tester.pump();
      expect(find.text('Task A'), findsOneWidget);
      await mouse.up();
      expect(moves, isEmpty);
    });

    testWidgets('stay when they are dropped beside the board, or Escape is '
        'pressed', (tester) async {
      await pump(tester);
      final over = tester.getCenter(find.text('Task C'));
      final mouse = await drag(tester, 'Task A', over);
      expect(line, findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Task A'), findsOneWidget);
      expect(line, findsNothing);
      await mouse.up();

      final other = await drag(
        tester,
        'Task A',
        tester.getRect(find.byType(MovingBoard)).topCenter -
            const Offset(0, 40),
      );
      expect(line, findsNothing);
      await other.up();
      await tester.pumpAndSettle();
      expect(moves, isEmpty);
    });

    testWidgets('are lifted by a finger that rests, not by one that '
        'scrolls', (tester) async {
      await pump(tester);
      final start = tester.getCenter(find.text('Task A'));
      final over = tester.getRect(find.text('Task C')).topCenter;
      final scroll = await tester.startGesture(start);
      await scroll.moveBy(const Offset(0, 30));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Task A'), findsOneWidget);
      await scroll.up();
      await tester.pumpAndSettle();

      final finger = await tester.startGesture(start);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Task A'), findsNWidgets(2));
      await finger.moveTo(over);
      await tester.pump();
      await finger.up();
      await tester.pumpAndSettle();
      expect(moves, const [
        KanbanMove(cardId: 'c1', from: 'todo', to: 'done', index: 0),
      ]);
    });

    testWidgets('are lifted by their button without a wait', (tester) async {
      await pump(tester);
      final finger = await tester.startGesture(tester.getCenter(grips.first));
      await finger.moveBy(const Offset(0, 12));
      await tester.pump();
      expect(find.text('Task A'), findsNWidgets(2));
      await finger.moveTo(tester.getRect(find.text('Task C')).topCenter);
      await tester.pump();
      await finger.up();
      await tester.pumpAndSettle();
      expect(moves.single.to, 'done');
    });

    testWidgets('scroll their column while they are held near its end', (
      tester,
    ) async {
      await pump(
        tester,
        cardCap: 40,
        cards: [
          for (var i = 0; i < 40; i++)
            TestCard(id: '$i', name: 'Task $i', stage: 'todo'),
        ],
      );
      final column = tester.getRect(find.byType(RefractionKanbanColumn).first);
      final mouse = await drag(
        tester,
        'Task 0',
        column.bottomCenter - const Offset(0, 8),
      );
      for (var i = 0; i < 240; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      // The card it came from is long out of sight.
      expect(find.text('Task 39'), findsOneWidget);
      await mouse.up();
      await tester.pumpAndSettle();
      expect(moves.single.index, 39);
    });

    testWidgets('go with Shift and the arrow keys, and take the focus along', (
      tester,
    ) async {
      await pump(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(focused(), 'c1');

      await press(tester, LogicalKeyboardKey.arrowDown);
      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(moves, const [
        KanbanMove(cardId: 'c1', from: 'todo', to: 'todo', index: 1),
        KanbanMove(cardId: 'c1', from: 'todo', to: 'done', index: 0),
      ]);
      expect(focused(), 'c1');
      expect(said(tester), [
        'Moved Task A to To Do, 2 of 2',
        'Moved Task A to Done, 1 of 2, over the limit',
      ]);

      // There is no column further on.
      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(moves, hasLength(2));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      expect(moves, hasLength(2));
    });

    testWidgets('go left to the next column in a language that is read from '
        'the right', (tester) async {
      await pump(tester, direction: TextDirection.rtl);
      Focus.of(tester.element(grips.first)).requestFocus();
      await tester.pumpAndSettle();
      expect(focused(), 'c1');
      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(moves, isEmpty);
      await press(tester, LogicalKeyboardKey.arrowLeft);
      expect(moves.single.to, 'done');
    });

    testWidgets('go where the menu of their button says', (tester) async {
      await pump(tester);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Move Task A').first),
        isSemantics(isButton: true, hasExpandedState: true, isExpanded: false),
      );
      await tester.tap(grips.first);
      await tester.pumpAndSettle();
      expect(find.text('Move to'), findsOneWidget);
      // It is at the top, so there is no way up.
      await tester.tap(find.text('Move up'));
      await tester.pumpAndSettle();
      expect(moves, isEmpty);

      await tester.tap(find.widgetWithText(MenuItemButton, 'Done'));
      await tester.pumpAndSettle();
      expect(moves, const [
        KanbanMove(cardId: 'c1', from: 'todo', to: 'done', index: 0),
      ]);
      expect(find.text('Move to'), findsNothing);
      expect(focused(), 'c1');
    });

    testWidgets('are not moved where the app refuses', (tester) async {
      await pump(
        tester,
        canMoveCard: (move) => move.cardId != 'c2' && move.to != 'done',
      );
      // The second card can go nowhere, and the third to the first column.
      expect(grips, findsNWidgets(2));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(said(tester), ['Cannot move Task A there']);

      final mouse = await drag(
        tester,
        'Task A',
        tester.getCenter(find.text('Task C')),
      );
      expect(line, findsNothing);
      await mouse.up();
      await tester.pumpAndSettle();
      expect(moves, isEmpty);
    });

    testWidgets('are not said to have moved when the app keeps them', (
      tester,
    ) async {
      await pump(tester, refuses: true);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(moves, hasLength(1));
      expect(said(tester), isEmpty);
    });

    testWidgets('are said to have moved in a live region where a platform '
        'cannot be told', (tester) async {
      await pump(tester, announces: false);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(said(tester), isEmpty);
      expect(
        tester.getSemantics(
          find.bySemanticsLabel('Moved Task A to To Do, 2 of 2'),
        ),
        isSemantics(isLiveRegion: true),
      );
    });

    testWidgets('have words that stay clear of the button', (tester) async {
      for (final direction in TextDirection.values) {
        await pump(
          tester,
          direction: direction,
          cards: const [
            TestCard(
              id: 'c1',
              name: 'A task with a name that is longer than one line of it',
              stage: 'todo',
            ),
          ],
        );
        final words = tester.getRect(find.textContaining('A task'));
        final grip = tester.getRect(grips);
        expect(words.overlaps(grip), isFalse, reason: direction.name);
      }
    });
  });

  testWidgets('a column shows its cards against its limit, and more than '
      'that clearly', (tester) async {
    Future<void> pump(int limit) => tester.pumpWidget(
      buildTestApp(
        RefractionKanbanColumn(
          def: KanbanColumnDef(id: 'todo', title: 'To Do', limit: limit),
          count: 3,
          children: const [],
        ),
      ),
    );

    await pump(3);
    expect(find.text('3/3'), findsOneWidget);
    expect(find.bySemanticsLabel('3 of 3'), findsOneWidget);
    expect(findLineIcon(RefractionIcons.overLimit), findsNothing);

    await pump(2);
    expect(find.text('3/2'), findsOneWidget);
    expect(find.bySemanticsLabel('3 of 2, over the limit'), findsOneWidget);
    expect(findLineIcon(RefractionIcons.overLimit), findsOneWidget);
  });

  testWidgets('a column has a place to add a card, below its cards', (
    tester,
  ) async {
    final added = <String>[];
    Future<void> pump([
      Widget? Function(KanbanColumnDef def, int count)? footer,
    ]) => tester.pumpWidget(
      buildTestApp(
        RefractionKanbanBoard<TestCard>(
          columns: const [
            KanbanColumnDef(id: 'todo', title: 'To Do'),
            KanbanColumnDef(id: 'done', title: 'Done'),
          ],
          cards: const [TestCard(id: 'c1', name: 'Task A', stage: 'todo')],
          getCardColumnId: (c) => c.stage,
          getCardKey: (c) => c.id,
          renderCard: (c, def) => RefractionKanbanCard(child: Text(c.name)),
          onAddCard: added.add,
          columnFooter: footer,
        ),
      ),
    );

    await pump();
    expect(find.text('Add card'), findsNWidgets(2));
    expect(
      tester.getSemantics(find.bySemanticsLabel('Add card to Done')),
      isSemantics(isButton: true),
    );
    await tester.tap(find.text('Add card').last);
    expect(added, ['done']);

    await pump((def, count) => def.id == 'todo' ? Text('Form $count') : null);
    expect(find.text('Form 1'), findsOneWidget);
    expect(find.text('Add card'), findsOneWidget);
  });

  group('cards that open', () {
    late List<String> opened;
    setUp(() => opened = []);

    Widget opening({
      String Function(TestCard card)? label,
      Widget Function(TestCard card)? content,
      ValueChanged<KanbanMove>? onCardMove,
      RefractionKanbanBoardStyle? style,
    }) => buildTestApp(
      RefractionKanbanBoard<TestCard>(
        columns: const [KanbanColumnDef(id: 'todo', title: 'To Do')],
        cards: const [
          TestCard(id: 'c1', name: 'Task A', stage: 'todo'),
          TestCard(id: 'c2', name: 'Task B', stage: 'todo'),
        ],
        getCardColumnId: (c) => c.stage,
        getCardKey: (c) => c.id,
        getCardLabel: label,
        renderCard: (c, def) =>
            RefractionKanbanCard(child: content?.call(c) ?? Text(c.name)),
        onCardTap: (c) => opened.add(c.id),
        onCardMove: onCardMove,
        style: style,
      ),
    );

    testWidgets('are buttons for a pointer, the keyboard and a screen '
        'reader', (tester) async {
      await tester.pumpWidget(opening());
      await tester.tap(find.text('Task A'));
      expect(opened, ['c1']);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(opened, ['c1', 'c2']);

      await tester.pump();
      final node = tester.getSemantics(find.text('Task B'));
      expect(
        node,
        isSemantics(
          label: 'Task B',
          isButton: true,
          isFocusable: true,
          isFocused: true,
          hasTapAction: true,
        ),
      );
    });

    testWidgets('have the name the app gives them', (tester) async {
      await tester.pumpWidget(opening(label: (card) => 'Open ${card.name}'));
      expect(
        tester.getSemantics(find.bySemanticsLabel('Open Task A')),
        isSemantics(isButton: true, hasTapAction: true),
      );
    });

    testWidgets('leave a press to a button that stands on them', (
      tester,
    ) async {
      var deleted = 0;
      await tester.pumpWidget(
        opening(
          content: (card) => RefractionButton(
            onPressed: () => deleted++,
            child: Text('Delete ${card.name}'),
          ),
        ),
      );
      await tester.tap(find.text('Delete Task A'));
      expect(deleted, 1);
      expect(opened, isEmpty);
    });

    testWidgets('answer to the pointer without being told', (tester) async {
      const hover = Color(0xFF112233);
      const line = Color(0xFF445566);
      await tester.pumpWidget(
        opening(
          style: const RefractionKanbanBoardStyle(
            cardHoverBackground: hover,
            cardHoverBorderColor: line,
            duration: Duration(milliseconds: 40),
          ),
        ),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.text('Task A')));
      await tester.pump();
      expect(card(tester, 'Task A').color, hover);
      expect((card(tester, 'Task A').border! as Border).top.color, line);
      expect(card(tester, 'Task B').color, isNot(hover));
      expect(
        tester
            .widget<AnimatedContainer>(
              find.ancestor(
                of: find.text('Task A'),
                matching: find.byType(AnimatedContainer),
              ),
            )
            .duration,
        const Duration(milliseconds: 40),
      );
    });

    testWidgets('can be moved too', (tester) async {
      await tester.pumpWidget(opening(onCardMove: (_) {}));
      await tester.tap(find.text('Task A'));
      expect(opened, ['c1']);
      expect(findLineIcon(RefractionIcons.cardGrip), findsNWidgets(2));
    });
  });

  testWidgets('a board has a name, and its words can be in another language', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        RefractionKanbanBoard<TestCard>(
          columns: const [KanbanColumnDef(id: 'todo', title: 'To Do')],
          cards: const [
            TestCard(id: 'c1', name: 'Task A', stage: 'todo'),
            TestCard(id: 'c2', name: 'Task B', stage: 'todo'),
          ],
          cardCap: 1,
          getCardColumnId: (c) => c.stage,
          getCardKey: (c) => c.id,
          renderCard: (c, def) => RefractionKanbanCard(child: Text(c.name)),
          semanticLabel: 'Tafel',
          labels: RefractionKanbanBoardLabels(more: (count) => 'noch $count'),
        ),
      ),
    );
    expect(find.bySemanticsLabel('Tafel'), findsOneWidget);
    expect(find.text('noch 1'), findsOneWidget);
  });

  testWidgets('a column can have a header of its own', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        RefractionKanbanBoard<TestCard>(
          columns: const [
            KanbanColumnDef(id: 'todo', title: 'To Do'),
            KanbanColumnDef(id: 'done', title: 'Done'),
          ],
          cards: const [TestCard(id: 'c1', name: 'Task A', stage: 'todo')],
          getCardColumnId: (c) => c.stage,
          getCardKey: (c) => c.id,
          renderCard: (c, def) => RefractionKanbanCard(child: Text(c.name)),
          columnHeader: (def, count) =>
              def.id == 'todo' ? Text('Mine, $count') : null,
        ),
      ),
    );
    expect(find.text('Mine, 1'), findsOneWidget);
    expect(find.text('To Do'), findsNothing);
    expect(find.text('Done'), findsOneWidget);
  });

  testWidgets('a column without a board keeps room between its cards, and its '
      'button right below them', (tester) async {
    var added = 0;
    await tester.pumpWidget(
      buildTestApp(
        RefractionKanbanColumn(
          def: const KanbanColumnDef(
            id: 'todo',
            title: 'To Do',
            accentColor: Color(0xFF112233),
          ),
          onAddCard: () => added++,
          style: const RefractionKanbanBoardStyle(cardGap: 10, moreHeight: 40),
          children: const [
            RefractionKanbanCard(child: Text('Task A')),
            RefractionKanbanCard(
              accentColor: Color(0xFF445566),
              child: Text('Task B'),
            ),
          ],
        ),
      ),
    );
    Rect cardAt(int index) =>
        tester.getRect(find.byType(RefractionKanbanCard).at(index));
    expect(cardAt(1).top - cardAt(0).bottom, 10);
    expect(
      tester.getRect(find.byType(RefractionButton)).top - cardAt(1).bottom,
      lessThan(20),
    );
    expect(
      tester.getSize(find.byType(RefractionButton)).height,
      greaterThanOrEqualTo(40),
    );
    await tester.tap(find.text('Add card'));
    expect(added, 1);

    for (final color in const [Color(0xFF112233), Color(0xFF445566)]) {
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Container &&
              (widget.color == color ||
                  switch (widget.decoration) {
                    BoxDecoration(color: final fill) => fill == color,
                    _ => false,
                  }),
        ),
        findsOneWidget,
      );
    }
  });

  testWidgets('the arrow keys scroll cards that hold nothing to press', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        RefractionKanbanBoard<TestCard>(
          columns: const [KanbanColumnDef(id: 'todo', title: 'To Do')],
          cards: [
            for (var i = 0; i < 30; i++)
              TestCard(id: '$i', name: 'Task $i', stage: 'todo'),
          ],
          cardCap: 30,
          getCardColumnId: (c) => c.stage,
          getCardKey: (c) => c.id,
          renderCard: (c, def) => RefractionKanbanCard(child: Text(c.name)),
        ),
      ),
    );
    await tester.pump();
    final before = tester.getTopLeft(find.text('Task 1')).dy;
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(tester.getTopLeft(find.text('Task 1')).dy, lessThan(before));
  });

  testWidgets('a column can have an outline and its own room above and below', (
    tester,
  ) async {
    const line = Color(0xFF112233);
    await tester.pumpWidget(
      buildTestApp(
        board(
          style: const RefractionKanbanBoardStyle(
            columnBorderColor: line,
            columnBorderWidth: 3,
            columnVerticalPadding: 40,
          ),
        ),
      ),
    );
    final column = find.byType(RefractionKanbanColumn).first;
    final box = tester.widget<Container>(
      find.descendant(of: column, matching: find.byType(Container)).first,
    );
    final border = (box.decoration! as BoxDecoration).border! as Border;
    expect(border.top.color, line);
    expect(border.top.width, 3);
    expect(
      tester.getTopLeft(find.text('To Do')).dy - tester.getTopLeft(column).dy,
      greaterThanOrEqualTo(43),
    );
  });

  testWidgets('the title of a column is a heading', (tester) async {
    await tester.pumpWidget(buildTestApp(board()));
    final title = tester.getSemantics(find.text('To Do'));
    expect(title, isSemantics(label: 'To Do', isHeader: true));
    expect(title.headingLevel, 3);
  });

  expectReadableInEveryTheme('a kanban board', board);

  expectReadableInEveryTheme(
    'a kanban board with limits, buttons and cards that move',
    () => RefractionKanbanBoard<TestCard>(
      columns: const [
        KanbanColumnDef(id: 'todo', title: 'To Do', limit: 1),
        KanbanColumnDef(id: 'done', title: 'Done', limit: 4),
      ],
      cards: const [
        TestCard(id: 'c1', name: 'Task A', stage: 'todo'),
        TestCard(id: 'c2', name: 'Task B', stage: 'todo'),
        TestCard(id: 'c3', name: 'Task C', stage: 'done'),
      ],
      getCardColumnId: (c) => c.stage,
      getCardKey: (c) => c.id,
      getCardLabel: (c) => c.name,
      renderCard: (c, def) => RefractionKanbanCard(child: Text(c.name)),
      onCardTap: (_) {},
      onCardMove: (_) {},
      onAddCard: (_) {},
    ),
  );

  testWidgets('a board is as high as its highest column', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        SingleChildScrollView(
          child: RefractionKanbanBoard<String>(
            columns: const [
              KanbanColumnDef(id: 'a', title: 'A'),
              KanbanColumnDef(id: 'b', title: 'B'),
            ],
            cards: const ['one'],
            getCardColumnId: (_) => 'a',
            getCardKey: (card) => card,
            renderCard: (card, _) => RefractionKanbanCard(child: Text(card)),
          ),
        ),
      ),
    );
    final columns = find.byType(RefractionKanbanColumn);
    final first = tester.getSize(columns.first).height;
    expect(first, lessThan(200));
    expect(tester.getSize(columns.last).height, first);
  });

  testWidgets('a card with only onTap answers, and accents are CSS colors', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      buildTestApp(
        Column(
          children: [
            RefractionKanbanCard(
              onTap: () => taps++,
              accent: '#11223380',
              child: const Text('tap'),
            ),
            const RefractionKanbanCard(
              accent: 'rgb(255, 0, 0)',
              child: Text('red'),
            ),
          ],
        ),
      ),
    );
    await tester.tap(find.text('tap'));
    expect(taps, 1);
    final colors = tester
        .widgetList<Container>(find.byType(Container))
        .map((box) => box.color);
    expect(colors, contains(const Color(0x80112233)));
    expect(colors, contains(const Color(0xFFFF0000)));
  });

  testWidgets('the menu of a card is as wide as other menus, without a bubble, '
      'and its first row has the focus', (tester) async {
    final moves = <KanbanMove>[];
    await tester.pumpWidget(buildTestApp(MovingBoard(onMove: moves.add)));
    await tester.tap(find.bySemanticsLabel('Move Task A').first);
    await tester.pumpAndSettle();
    expect(find.text('Move Task A'), findsNothing);
    final surface = find.ancestor(
      of: find.text('Move down'),
      matching: find.byType(Material),
    );
    expect(tester.getSize(surface.first).width, lessThan(200));
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(moves.single.to, 'done');
  });

  testWidgets('an accent may be a CSS name or hsl', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        const Column(
          children: [
            RefractionKanbanCard(accent: 'rebeccapurple', child: Text('a')),
            RefractionKanbanCard(
              accent: 'hsl(120, 100%, 50%)',
              child: Text('b'),
            ),
          ],
        ),
      ),
    );
    final colors = tester
        .widgetList<Container>(find.byType(Container))
        .map((box) => box.color);
    expect(colors, contains(const Color(0xFF663399)));
    expect(colors, contains(const Color(0xFF00FF00)));
  });

  testWidgets('an accent may have spaces inside its brackets', (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        const RefractionKanbanCard(
          accent: 'rgb( 255, 0, 0 )',
          child: Text('a'),
        ),
      ),
    );
    final colors = tester
        .widgetList<Container>(find.byType(Container))
        .map((box) => box.color);
    expect(colors, contains(const Color(0xFFFF0000)));
  });

  testWidgets('a column keeps what it holds when columns change places', (
    tester,
  ) async {
    Widget board(List<String> ids) => buildTestApp(
      RefractionKanbanBoard<String>(
        columns: [for (final id in ids) KanbanColumnDef(id: id, title: id)],
        cards: const [],
        getCardColumnId: (card) => card,
        getCardKey: (card) => card,
        renderCard: (card, _) => RefractionKanbanCard(child: Text(card)),
      ),
    );
    Element column(String id) =>
        tester.element(find.widgetWithText(RefractionKanbanColumn, id));

    await tester.pumpWidget(board(['first', 'second']));
    final second = column('second');
    await tester.pumpWidget(board(['second', 'first']));
    expect(column('second'), same(second));
  });

  testWidgets('without card names, the button also says what its card shows', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      buildTestApp(
        RefractionKanbanBoard<String>(
          columns: const [
            KanbanColumnDef(id: 'a', title: 'A'),
            KanbanColumnDef(id: 'b', title: 'B'),
          ],
          cards: const ['Write it'],
          getCardColumnId: (_) => 'a',
          getCardKey: (card) => card,
          renderCard: (card, _) => RefractionKanbanCard(child: Text(card)),
          onCardMove: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.bySemanticsLabel('Move card')).hint,
      'Write it',
    );
    semantics.dispose();
  });

  testWidgets('from the right, the menu starts at the button\'s left', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        Directionality(
          textDirection: TextDirection.rtl,
          child: MovingBoard(onMove: (_) {}),
        ),
      ),
    );
    final button = find.bySemanticsLabel('Move Task A').first;
    await tester.tap(button);
    await tester.pumpAndSettle();
    final surface = find.ancestor(
      of: find.text('Move down'),
      matching: find.byType(Material),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getRect(surface.first).left, greaterThanOrEqualTo(0));
  });

  testWidgets('with reduced motion, nothing takes time to change', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RefractionTheme(
          data: RefractionThemeData.minimalLight(),
          child: const MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: Scaffold(body: RefractionKanbanCard(child: Text('a'))),
          ),
        ),
      ),
    );
    final durations = tester
        .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
        .map((animated) => animated.duration);
    expect(durations, isNotEmpty);
    expect(durations, everyElement(Duration.zero));
  });
}
