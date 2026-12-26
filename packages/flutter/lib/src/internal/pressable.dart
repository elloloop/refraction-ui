import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'press_actions.dart';

/// Draws a pressable area for its state now.
typedef PressableBuilder = Widget Function(
  BuildContext context,
  bool hovered,
  bool focused,
);

/// Tells an owner when a press begins and ends, at a time when the owner may
/// rebuild.
mixin PressReport<T extends StatefulWidget> on State<T> {
  /// The owner's callback now.
  ValueChanged<bool>? get onPressedChanged;

  /// An area that is disabled while it is held down ends its press in the
  /// middle of a build. Its owner then hears of it after the frame.
  void reportPress(bool pressed) {
    final scheduler = SchedulerBinding.instance;
    if (scheduler.schedulerPhase != SchedulerPhase.persistentCallbacks) {
      onPressedChanged?.call(pressed);
    } else {
      scheduler.addPostFrameCallback((_) {
        if (mounted) onPressedChanged?.call(pressed);
      });
    }
  }
}

/// An area that acts as one button: a tap, Enter or Space presses it, and a
/// screen reader reads the text inside it as its name.
///
/// For the package's own widgets; it draws nothing itself. [builder] gets
/// whether the pointer is over it and whether the keyboard's focus ring shows.
class Pressable extends StatefulWidget {
  /// What a press does. Without it the area is disabled.
  final VoidCallback? onPressed;

  /// Whether it waits for what a press began. It takes no other press, but the
  /// focus stays on it.
  final bool busy;

  /// Whether a press opens another place: a screen reader then says "link",
  /// not "button".
  final bool link;

  /// What a screen reader says after the name.
  final String? semanticHint;

  /// Holds the area's focus, for an owner that moves it.
  final FocusNode? focusNode;

  /// Told when the keyboard's focus ring shows and goes.
  final ValueChanged<bool>? onFocusShown;

  /// Told when a press begins and ends, for a look of its own.
  final ValueChanged<bool>? onPressedChanged;

  final PressableBuilder builder;

  const Pressable({
    super.key,
    required this.onPressed,
    required this.builder,
    this.busy = false,
    this.link = false,
    this.semanticHint,
    this.focusNode,
    this.onFocusShown,
    this.onPressedChanged,
  });

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> with PressReport {
  bool _hovered = false;
  bool _focused = false;

  @override
  ValueChanged<bool>? get onPressedChanged => widget.onPressedChanged;

  @override
  Widget build(BuildContext context) {
    final onPressed = widget.busy ? null : widget.onPressed;
    final enabled = onPressed != null;
    final focusable = enabled || widget.busy;
    final reports = enabled && onPressedChanged != null;
    return MergeSemantics(
      child: Semantics(
        button: !widget.link,
        link: widget.link,
        enabled: enabled,
        hint: widget.semanticHint,
        // The detector reports hover only after a key press on a touch device,
        // so a mouse on a tablet needs its own region.
        child: MouseRegion(
          cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: FocusableActionDetector(
            enabled: focusable,
            focusNode: widget.focusNode,
            mouseCursor: MouseCursor.defer,
            onShowFocusHighlight: (shown) {
              setState(() => _focused = shown);
              widget.onFocusShown?.call(shown);
            },
            actions: pressActions(onPressed),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onPressed,
              onTapDown: reports ? (_) => reportPress(true) : null,
              onTapUp: reports ? (_) => reportPress(false) : null,
              onTapCancel: reports ? () => reportPress(false) : null,
              child: widget.builder(
                context,
                enabled && _hovered,
                focusable && _focused,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
