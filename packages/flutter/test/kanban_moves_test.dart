import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/src/internal/kanban_moves.dart';

KanbanColumnCards column(String id, List<String> cards) =>
    KanbanColumnCards(id: id, title: id, cardIds: cards, count: cards.length);

KanbanMoveRules rulesOf({
  int cardCap = 9,
  bool Function(KanbanMove move)? canMove,
}) => KanbanMoveRules(
  columns: [
    column('todo', ['a', 'b', 'c']),
    column('doing', ['d']),
    column('done', []),
  ],
  cardCap: cardCap,
  canMove: canMove,
);

void main() {
  final rules = rulesOf();

  group('a place in a column', () {
    test('is the top of another one when none is given', () {
      expect(
        rules.plan('b', 'doing'),
        const KanbanMove(cardId: 'b', from: 'todo', to: 'doing', index: 0),
      );
    });

    test('is counted without the card itself', () {
      expect(
        rules.plan('a', 'todo', 2),
        const KanbanMove(cardId: 'a', from: 'todo', to: 'todo', index: 2),
      );
    });

    test('is never outside of it', () {
      expect(rules.plan('a', 'doing', 9)?.index, 1);
      expect(rules.plan('a', 'todo', 9)?.index, 2);
      expect(rules.plan('c', 'todo', -4)?.index, 0);
    });

    test('is never below what it shows', () {
      expect(rulesOf(cardCap: 3).plan('d', 'todo', 3)?.index, 2);
    });

    test('is no move when the card is there, or the board has no such '
        'thing', () {
      expect(rules.plan('b', 'todo', 1), isNull);
      expect(rules.plan('c', 'todo', 7), isNull);
      expect(rules.plan('x', 'todo'), isNull);
      expect(rules.plan('a', 'x'), isNull);
    });
  });

  group('an arrow', () {
    KanbanMove? toward(
      String card,
      AxisDirection direction, [
      TextDirection text = TextDirection.ltr,
    ]) => rules.planToward(card, direction, text);

    test('goes one place up or down, and stops at the ends', () {
      expect(toward('b', AxisDirection.up)?.index, 0);
      expect(toward('b', AxisDirection.down)?.index, 2);
      expect(toward('a', AxisDirection.up), isNull);
      expect(toward('c', AxisDirection.down), isNull);
    });

    test('goes to the column beside, and stops at the last', () {
      expect(toward('d', AxisDirection.right)?.to, 'done');
      expect(toward('d', AxisDirection.left)?.to, 'todo');
      expect(toward('a', AxisDirection.left), isNull);
    });

    test('follows a language that is read from the right', () {
      const text = TextDirection.rtl;
      expect(toward('d', AxisDirection.left, text)?.to, 'done');
      expect(toward('d', AxisDirection.right, text)?.to, 'todo');
      expect(toward('b', AxisDirection.up, text)?.index, 0);
    });
  });

  test('a card is movable once there is another place it may go to', () {
    expect(rules.isMovable('d'), isTrue);
    KanbanMoveRules only(List<String> cards) =>
        KanbanMoveRules(columns: [column('todo', cards)], cardCap: 9);
    expect(only(['a', 'b']).isMovable('a'), isTrue);
    expect(only(['a']).isMovable('a'), isFalse);
    final held = rulesOf(canMove: (move) => move.cardId != 'a');
    expect(held.isMovable('a'), isFalse);
    expect(held.isMovable('b'), isTrue);
  });

  group('the edge of what is seen', () {
    test('scrolls faster the nearer the card is', () {
      expect(kanbanEdgeScroll(200, 0, 400), 0);
      expect(kanbanEdgeScroll(40, 0, 400), isNegative);
      expect(
        kanbanEdgeScroll(5, 0, 400),
        lessThan(kanbanEdgeScroll(40, 0, 400)),
      );
      expect(
        kanbanEdgeScroll(395, 0, 400),
        greaterThan(kanbanEdgeScroll(360, 0, 400)),
      );
    });

    test('scrolls no faster past it, and not at all when nothing is seen', () {
      expect(kanbanEdgeScroll(900, 0, 400), kanbanEdgeScroll(400, 0, 400));
      expect(kanbanEdgeScroll(10, 0, 0), 0);
    });

    test('leaves a middle to rest in, however little is seen', () {
      expect(kanbanEdgeScroll(20, 0, 40), 0);
    });
  });

  group('a list of cards after a move', () {
    const cards = [
      (id: 'a', column: 'todo'),
      (id: 'd', column: 'doing'),
      (id: 'b', column: 'todo'),
      (id: 'c', column: 'todo'),
    ];

    List<({String id, String column})> after(KanbanMove move) => move.applyTo(
      cards,
      getCardKey: (card) => card.id,
      getCardColumnId: (card) => card.column,
      setCardColumnId: (card, column) => (id: card.id, column: column),
    );

    List<String> idsIn(
      String column,
      List<({String id, String column})> list,
    ) => [
      for (final card in list)
        if (card.column == column) card.id,
    ];

    test('has the card in its new place, and the others in their order', () {
      final next = after(rules.plan('a', 'doing')!);
      expect(idsIn('doing', next), ['a', 'd']);
      expect(idsIn('todo', next), ['b', 'c']);
      expect(idsIn('todo', after(rules.plan('a', 'todo', 1)!)), [
        'b',
        'a',
        'c',
      ]);
      expect(idsIn('todo', after(rules.plan('a', 'todo', 2)!)), [
        'b',
        'c',
        'a',
      ]);
      expect(idsIn('done', after(rules.plan('a', 'done')!)), ['a']);
    });

    test('is the same for a card it does not have', () {
      expect(
        after(
          const KanbanMove(cardId: 'x', from: 'todo', to: 'done', index: 0),
        ),
        cards,
      );
    });
  });
}
