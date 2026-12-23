import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// The focus of a grid of buttons that is one stop for the Tab key: the arrow
/// keys, Home and End move inside it, and Tab comes back to the last cell.
///
/// Home and End stay in the row; with Control or Command they go to the first
/// and the last cell. Its owner must [dispose] it.
class RovingGridFocus {
  final _nodes = <FocusNode>[];
  int _current = 0;

  /// The cell that Tab goes to.
  int get current => _current;

  /// Holds [count] cells.
  void resize(int count) {
    while (_nodes.length > count) {
      _nodes.removeLast().dispose();
    }
    while (_nodes.length < count) {
      final node = FocusNode();
      node.addListener(() {
        if (!node.hasFocus) return;
        _current = _nodes.indexOf(node);
        // The focus manager still goes through its nodes, and they may not
        // change before it is done.
        scheduleMicrotask(_mark);
      });
      _nodes.add(node);
    }
    current = _current;
  }

  set current(int index) {
    _current = _nodes.isEmpty ? 0 : index.clamp(0, _nodes.length - 1);
    _mark();
  }

  /// Lets the Tab key stop only at the current cell.
  void _mark() {
    for (final (i, node) in _nodes.indexed) {
      node.skipTraversal = i != _current;
    }
  }

  /// The focus of the cell at [index].
  FocusNode operator [](int index) => _nodes[index];

  /// Moves the focus to the cell at [index], and the cell into view.
  void focus(int index) {
    current = index;
    if (_nodes.isEmpty) return;
    // A cell that is not built yet takes the focus once it is.
    final node = _nodes[_current]..requestFocus();
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        final cell = node.context;
        if (cell == null || !cell.mounted) return;
        for (final policy in [
          ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
          ScrollPositionAlignmentPolicy.keepVisibleAtStart,
        ]) {
          Scrollable.ensureVisible(cell, alignmentPolicy: policy);
        }
      })
      ..scheduleFrame();
  }

  /// Where [key] goes from [from] in a grid of [count] cells, or null if it is
  /// not a key of the grid.
  static int? next(
    LogicalKeyboardKey key, {
    required int from,
    required int count,
    required int columns,
    bool toEdge = false,
    TextDirection direction = TextDirection.ltr,
  }) {
    if (count <= 0) return null;
    final last = count - 1;
    final rowStart = from - from % columns;
    final forward = direction == TextDirection.ltr ? 1 : -1;
    final to = switch (key) {
      LogicalKeyboardKey.arrowRight => from + forward,
      LogicalKeyboardKey.arrowLeft => from - forward,
      LogicalKeyboardKey.arrowUp => from < columns ? from : from - columns,
      LogicalKeyboardKey.arrowDown =>
        // From above a short last row, to its end.
        from ~/ columns == last ~/ columns ? from : from + columns,
      LogicalKeyboardKey.home => toEdge ? 0 : rowStart,
      LogicalKeyboardKey.end => toEdge ? last : rowStart + columns - 1,
      _ => null,
    };
    return to?.clamp(0, last);
  }

  /// Handles a key while the focus is on a cell. [reveal] is called before a
  /// cell that may be out of view gets the focus.
  KeyEventResult onKey(
    KeyEvent event, {
    required int columns,
    required TextDirection direction,
    ValueChanged<int>? reveal,
  }) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final keyboard = HardwareKeyboard.instance;
    final to = next(
      event.logicalKey,
      from: _current,
      count: _nodes.length,
      columns: columns,
      toEdge: keyboard.isControlPressed || keyboard.isMetaPressed,
      direction: direction,
    );
    if (to == null) return KeyEventResult.ignored;
    if (to != _current) {
      reveal?.call(to);
      focus(to);
    }
    return KeyEventResult.handled;
  }

  void dispose() {
    for (final node in _nodes) {
      node.dispose();
    }
    _nodes.clear();
  }
}
