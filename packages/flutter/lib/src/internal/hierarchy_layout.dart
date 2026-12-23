import 'dart:math' as math;
import 'package:flutter/widgets.dart';

/// Where the cards of a forest go, in left-to-right coordinates.
typedef HierarchyPlaces = ({Map<String, Offset> cards, Size size});

/// Places a forest given as (id, parent) pairs: a parent is centred over its
/// first and last child, and every leaf has a place of its own.
///
/// [orientation] is the way the levels follow each other. Throws an
/// [ArgumentError] on an empty or repeated id, a missing parent or a cycle.
HierarchyPlaces layoutHierarchy(
  List<({String id, String? parentId})> items, {
  required Axis orientation,
  required Size card,
  required double siblingGap,
  required double levelGap,
  required double padding,
}) {
  final ids = <String>{};
  for (final item in items) {
    if (item.id.isEmpty) throw ArgumentError('Hierarchy ids must not be empty');
    if (!ids.add(item.id)) throw ArgumentError('Hierarchy ids must be unique');
  }
  final children = <String?, List<String>>{};
  for (final item in items) {
    if (item.parentId != null && !ids.contains(item.parentId)) {
      throw ArgumentError('Hierarchy parent is missing');
    }
    children.putIfAbsent(item.parentId, () => []).add(item.id);
  }

  final down = orientation == Axis.vertical;
  final crossStep = (down ? card.width : card.height) + siblingGap;
  final levelStep = (down ? card.height : card.width) + levelGap;
  final cards = <String, Offset>{};
  var leaves = 0;
  var width = 0.0;
  var height = 0.0;

  double place(String id, int depth) {
    final centres = [
      for (final child in children[id] ?? const <String>[])
        place(child, depth + 1),
    ];
    final cross = centres.isEmpty
        ? leaves++ * crossStep
        : (centres.first + centres.last) / 2;
    final level = depth * levelStep;
    final at = Offset(
      padding + (down ? cross : level),
      padding + (down ? level : cross),
    );
    cards[id] = at;
    width = math.max(width, at.dx + card.width + padding);
    height = math.max(height, at.dy + card.height + padding);
    return cross;
  }

  for (final root in children[null] ?? const <String>[]) {
    place(root, 0);
  }
  // A cycle has no root, so nothing reaches it.
  if (cards.length != items.length) {
    throw ArgumentError('Hierarchy contains a cycle');
  }
  return (cards: cards, size: Size(width, height));
}
