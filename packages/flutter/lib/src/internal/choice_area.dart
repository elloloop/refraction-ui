import 'package:flutter/material.dart';

import 'pointer_focus.dart';
import 'press_actions.dart';
import 'pressable.dart' show PressReport, PressableBuilder;

/// The input of a control that is switched on or chosen: a tap, Enter or Space
/// presses it.
///
/// For the package's own widgets; it draws nothing, and what a screen reader
/// is told is its owner's to say. [builder] gets whether the pointer is over
/// it and whether the keyboard's focus ring shows.
class ChoiceArea extends StatefulWidget {
  /// What a press does. Without it the area can only be read.
  final VoidCallback? onPressed;

  /// Whether the control is dimmed and takes no input.
  final bool disabled;

  /// Holds the area's focus, for an owner that moves it. A tap then gives it
  /// the focus, so that the keys go on from there.
  final FocusNode? focusNode;

  /// Told when a press begins and ends, for a look of its own.
  final ValueChanged<bool>? onPressedChanged;

  final PressableBuilder builder;

  const ChoiceArea({
    super.key,
    required this.onPressed,
    required this.builder,
    this.disabled = false,
    this.focusNode,
    this.onPressedChanged,
  });

  @override
  State<ChoiceArea> createState() => _ChoiceAreaState();
}

class _ChoiceAreaState extends State<ChoiceArea> with PressReport {
  bool _hovered = false;
  bool _focused = false;

  @override
  ValueChanged<bool>? get onPressedChanged => widget.onPressedChanged;

  @override
  Widget build(BuildContext context) {
    final onPressed = widget.disabled ? null : widget.onPressed;
    final enabled = onPressed != null;
    final reports = enabled && onPressedChanged != null;
    return MouseRegion(
      cursor: widget.disabled
          ? SystemMouseCursors.forbidden
          : enabled
          ? SystemMouseCursors.click
          : MouseCursor.defer,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      // A press may give it the focus, which shows no ring then.
      child: PointerFocus(
        builder: (context, byPointer) => Focus(
          canRequestFocus: false,
          skipTraversal: true,
          includeSemantics: false,
          onKeyEvent: onceForHeldSpace,
          child: FocusableActionDetector(
            enabled: enabled,
            focusNode: widget.focusNode,
            mouseCursor: MouseCursor.defer,
            onShowFocusHighlight: (shown) => setState(() => _focused = shown),
            actions: pressActions(onPressed),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: enabled
                  ? () {
                      widget.focusNode?.requestFocus();
                      onPressed();
                    }
                  : null,
              onTapDown: reports ? (_) => reportPress(true) : null,
              onTapUp: reports ? (_) => reportPress(false) : null,
              onTapCancel: reports ? () => reportPress(false) : null,
              child: widget.builder(
                context,
                enabled && _hovered,
                enabled && _focused && !byPointer,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
