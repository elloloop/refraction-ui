import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'modifier_keys.dart';
import 'roving_grid.dart';

/// The keyboard of a group of which one is chosen, as a group of radio buttons
/// has it: Tab stops at the group once, and the arrow keys, Home and End move
/// inside it, past what cannot be chosen.
///
/// Its owner must [dispose] it.
class ChoiceKeys {
  final _focus = RovingGridFocus();
  int _count = 0;
  bool Function(int index) _enabled = (_) => true;

  /// The choice that has the focus, or -1.
  int get _focused {
    for (var i = 0; i < _count; i++) {
      if (_focus[i].hasFocus) return i;
    }
    return -1;
  }

  /// Follows the group as it is now. Tab stops at [chosen], or at the first
  /// that can be chosen while none is.
  void update({
    required int count,
    required int chosen,
    bool Function(int index)? enabled,
  }) {
    _count = count;
    _enabled = enabled ?? (_) => true;
    _focus.resize(count);
    var stop = _focused;
    if (stop < 0 && chosen >= 0 && _enabled(chosen)) stop = chosen;
    if (stop < 0) stop = nextFrom(-1, 1);
    _focus.current = stop;
  }

  /// The focus of the choice at [index].
  FocusNode operator [](int index) => _focus[index];

  /// The next that can be chosen after [from], going [step] at a time, or
  /// [from] when there is none.
  int nextFrom(int from, int step, {bool wrap = false}) {
    for (var i = 1; i <= _count; i++) {
      var to = from + step * i;
      if (wrap) to %= _count;
      if (to < 0 || to >= _count) break;
      if (_enabled(to)) return to;
    }
    return from;
  }

  /// Handles a key while the focus is in the group, and calls [onMove] with
  /// the choice it goes to.
  ///
  /// With [wrap] it goes on around the ends. With [upIsMore] the arrow up goes
  /// to the next choice, as on a scale, and not to the one before. Without
  /// [vertical] the arrows up and down are left alone, as for a row of tabs,
  /// where they scroll the page.
  KeyEventResult onKey(
    KeyEvent event, {
    required TextDirection direction,
    required ValueChanged<int> onMove,
    bool wrap = true,
    bool upIsMore = false,
    bool vertical = true,
  }) {
    final from = _focused;
    if (event is KeyUpEvent || from < 0 || shortcutModifierHeld()) {
      return KeyEventResult.ignored;
    }
    // An arrow moves the way it points, also where text runs right to left.
    final forward = direction == TextDirection.ltr ? 1 : -1;
    final down = upIsMore ? -1 : 1;
    final to = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowRight => nextFrom(from, forward, wrap: wrap),
      LogicalKeyboardKey.arrowLeft => nextFrom(from, -forward, wrap: wrap),
      LogicalKeyboardKey.arrowDown when vertical => nextFrom(
        from,
        down,
        wrap: wrap,
      ),
      LogicalKeyboardKey.arrowUp when vertical => nextFrom(
        from,
        -down,
        wrap: wrap,
      ),
      LogicalKeyboardKey.home => nextFrom(-1, 1),
      LogicalKeyboardKey.end => nextFrom(_count, -1),
      _ => null,
    };
    if (to == null) return KeyEventResult.ignored;
    if (to != from) {
      _focus.focus(to);
      onMove(to);
    }
    return KeyEventResult.handled;
  }

  void dispose() => _focus.dispose();
}

/// Gives a group of choices its keys. It cannot have the focus itself.
class ChoiceKeyListener extends StatelessWidget {
  final FocusOnKeyEventCallback onKeyEvent;
  final Widget child;

  const ChoiceKeyListener({
    super.key,
    required this.onKeyEvent,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    includeSemantics: false,
    onKeyEvent: onKeyEvent,
    child: child,
  );
}
