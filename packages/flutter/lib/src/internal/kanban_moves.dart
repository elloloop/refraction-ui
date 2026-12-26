import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// A card of a `RefractionKanbanBoard` that goes somewhere else.
@immutable
class KanbanMove {
  /// The key of the card.
  final String cardId;

  /// The id of the column it comes from.
  final String from;

  /// The id of the column it goes to: the same one when only the order changes.
  final String to;

  /// Its place in that column once it is there; 0 is the top.
  final int index;

  /// Creates a move.
  const KanbanMove({
    required this.cardId,
    required this.from,
    required this.to,
    required this.index,
  });

  /// The [cards] after this move, as a new list: the moved card has its new
  /// column and stands in its new place, and all others keep their order.
  ///
  /// Give it the same [getCardKey] and [getCardColumnId] as the board.
  /// [setCardColumnId] returns the card as it is in another column.
  ///
  /// ```dart
  /// onCardMove: (move) => setState(() {
  ///   tasks = move.applyTo(
  ///     tasks,
  ///     getCardKey: (task) => task.id,
  ///     getCardColumnId: (task) => task.stage,
  ///     setCardColumnId: (task, stage) => task.copyWith(stage: stage),
  ///   );
  /// })
  /// ```
  List<T> applyTo<T>(
    List<T> cards, {
    required String Function(T card) getCardKey,
    required String Function(T card) getCardColumnId,
    required T Function(T card, String columnId) setCardColumnId,
  }) {
    final next = [...cards];
    final at = next.indexWhere((card) => getCardKey(card) == cardId);
    if (at < 0) return next;
    final card = next.removeAt(at);
    final column = [
      for (final (i, other) in next.indexed)
        if (getCardColumnId(other) == to) i,
    ];
    return next..insert(
      index < column.length ? column[index] : next.length,
      setCardColumnId(card, to),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is KanbanMove &&
      other.cardId == cardId &&
      other.from == from &&
      other.to == to &&
      other.index == index;

  @override
  int get hashCode => Object.hash(cardId, from, to, index);

  @override
  String toString() => 'KanbanMove($cardId, $from → $to, $index)';
}

/// A column and the cards it shows, from top to bottom.
class KanbanColumnCards {
  final String id;
  final String title;
  final List<String> cardIds;

  /// All its cards, with those it leaves out.
  final int count;

  /// Whether it holds more than its limit.
  final bool isOver;

  const KanbanColumnCards({
    required this.id,
    required this.title,
    required this.cardIds,
    required this.count,
    this.isOver = false,
  });
}

/// Decides where a card of a board can go.
class KanbanMoveRules {
  /// The columns, from first to last.
  final List<KanbanColumnCards> columns;

  /// Most cards a column shows. No card is moved to where nobody sees it.
  final int cardCap;

  /// Refuses a move by answering false.
  final bool Function(KanbanMove move)? canMove;

  const KanbanMoveRules({
    required this.columns,
    required this.cardCap,
    this.canMove,
  });

  /// The column with this id, unless the board does not have it.
  KanbanColumnCards? columnOf(String id) =>
      columns.where((column) => column.id == id).firstOrNull;

  /// Where a card stands, unless it is not shown.
  ({KanbanColumnCards column, int index})? placeOf(String cardId) {
    for (final column in columns) {
      final index = column.cardIds.indexOf(cardId);
      if (index >= 0) return (column: column, index: index);
    }
    return null;
  }

  /// The move that brings a card to a place in a column, by default to its
  /// top. A place past the end is the last one. There is no move for a card
  /// that is there already, and none to a column the board does not have.
  KanbanMove? plan(String cardId, String to, [int index = 0]) {
    final at = placeOf(cardId);
    final target = columnOf(to);
    if (at == null || target == null) return null;
    final same = target.id == at.column.id;
    final others = target.cardIds.length - (same ? 1 : 0);
    final place = math.max(0, [index, others, cardCap - 1].reduce(math.min));
    if (same && place == at.index) return null;
    return KanbanMove(cardId: cardId, from: at.column.id, to: to, index: place);
  }

  /// The move one place up or down, or to the top of the column beside it. In
  /// a language that is read from the right the next column is on the left.
  KanbanMove? planToward(
    String cardId,
    AxisDirection direction,
    TextDirection text,
  ) {
    final at = placeOf(cardId);
    if (at == null) return null;
    final forward = text == TextDirection.ltr
        ? AxisDirection.right
        : AxisDirection.left;
    switch (direction) {
      case AxisDirection.up:
        return plan(cardId, at.column.id, at.index - 1);
      case AxisDirection.down:
        return plan(cardId, at.column.id, at.index + 1);
      case AxisDirection.left || AxisDirection.right:
        final beside =
            columns.indexOf(at.column) + (direction == forward ? 1 : -1);
        return beside < 0 || beside >= columns.length
            ? null
            : plan(cardId, columns[beside].id);
    }
  }

  /// Whether a move is not refused.
  bool allows(KanbanMove move) => canMove?.call(move) ?? true;

  /// Whether a card can go anywhere at all. One that cannot has no button to
  /// move it.
  bool isMovable(String cardId) {
    // Without a rule every place will do, and there is no need to try them all.
    if (canMove == null) {
      return columns.length > 1 ||
          (columns.firstOrNull?.cardIds.length ?? 0) > 1;
    }
    return [
      for (final column in columns) plan(cardId, column.id),
      planToward(cardId, AxisDirection.up, TextDirection.ltr),
      planToward(cardId, AxisDirection.down, TextDirection.ltr),
    ].any((move) => move != null && allows(move));
  }
}

/// How near an edge a dragged card makes the board scroll.
const _scrollEdge = 48.0;

/// How far it scrolls in a sixtieth of a second at the very edge.
const _scrollMost = 14.0;

/// How far to scroll in a sixtieth of a second while a card is dragged at
/// [at], between the two ends of what is seen: less than 0 towards the start, 0
/// away from both ends, and more the nearer it gets.
double kanbanEdgeScroll(double at, double start, double end) {
  final edge = math.min(_scrollEdge, (end - start) / 4);
  if (edge <= 0) return 0;
  final past = math.max(start + edge - at, at - (end - edge));
  if (past <= 0) return 0;
  final step = _scrollMost * math.min(1, past / edge);
  return at < start + edge ? -step : step;
}
