import 'package:flutter/widgets.dart';

/// Where the tile keyed by one of [ids] is now, for a list that keeps the state
/// of a tile that moves. Null for an id that two entries share: a list cannot
/// put two states in one place, so those are built by their position.
int? indexById(Iterable<String> ids, Key key) {
  int? found;
  var index = 0;
  for (final id in ids) {
    if (ValueKey(id) == key) {
      if (found != null) return null;
      found = index;
    }
    index++;
  }
  return found;
}
