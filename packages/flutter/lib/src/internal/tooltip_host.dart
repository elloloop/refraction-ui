import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'tooltip_look.dart';

/// A [Tooltip] with the look of the package: under a mouse, on a long press,
/// and while the keyboard's focus is on [child] or on something in it. Escape
/// hides it.
///
/// A screen reader does not hear it: who uses it says what it hears instead.
class TooltipHost extends StatefulWidget {
  /// Creates a tooltip with a [message] or a [richMessage].
  const TooltipHost({
    super.key,
    required this.look,
    required this.child,
    this.message,
    this.richMessage,
    this.textStyle,
    this.waitDuration = const Duration(milliseconds: 300),
    this.focusDelay = Duration.zero,
    this.closeOnEscape = true,
    this.enabled = true,
    this.position,
  });

  final TooltipLook look;
  final String? message;
  final InlineSpan? richMessage;
  final TextStyle? textStyle;

  /// How long the pointer rests on [child] before it shows.
  final Duration waitDuration;

  /// How long the focus does.
  final Duration focusDelay;
  final bool closeOnEscape;

  /// Turns the tooltip off without rebuilding [child], which would lose its
  /// focus.
  final bool enabled;

  /// Where it goes; above [child] without one.
  final TooltipPositionDelegate? position;
  final Widget child;

  @override
  State<TooltipHost> createState() => _TooltipHostState();
}

class _TooltipHostState extends State<TooltipHost> {
  final _tooltip = GlobalKey<TooltipState>();

  /// [Tooltip] leaves the tree around its child when it is turned off; the key
  /// keeps the child, and its focus, through that.
  final _child = GlobalKey();

  bool _focused = false;
  Timer? _wait;

  @override
  void dispose() {
    _wait?.cancel();
    super.dispose();
  }

  void _onFocusChange(bool focused) {
    _focused = focused;
    _wait?.cancel();
    if (!focused) {
      Tooltip.dismissAllToolTips();
    } else if (FocusManager.instance.highlightMode ==
        FocusHighlightMode.traditional) {
      if (widget.focusDelay > Duration.zero) {
        _wait = Timer(widget.focusDelay, _show);
      } else {
        // The control that loses the focus may hear of it after this one, and
        // hides every tooltip.
        scheduleMicrotask(_show);
      }
    }
  }

  void _show() {
    if (_focused && widget.enabled) {
      _tooltip.currentState?.ensureTooltipVisible();
    }
  }

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    if (!widget.closeOnEscape ||
        event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape) {
      return KeyEventResult.ignored;
    }
    _wait?.cancel();
    // The next Escape reaches a dialog around the control. Flutter does the
    // same by itself from 3.50 on.
    return Tooltip.dismissAllToolTips()
        ? KeyEventResult.handled
        : KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    includeSemantics: false,
    onFocusChange: _onFocusChange,
    onKeyEvent: _onKeyEvent,
    child: TooltipVisibility(
      visible: widget.enabled,
      child: Tooltip(
        key: _tooltip,
        message: widget.message,
        richMessage: widget.richMessage,
        excludeFromSemantics: true,
        waitDuration: widget.waitDuration,
        textStyle: widget.textStyle,
        constraints: widget.look.constraints,
        decoration: widget.look.decoration,
        padding: widget.look.padding,
        preferBelow: false,
        verticalOffset: widget.look.verticalOffset ?? 24,
        positionDelegate: widget.position,
        child: KeyedSubtree(key: _child, child: widget.child),
      ),
    ),
  );
}
