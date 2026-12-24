import 'package:flutter/widgets.dart';

/// Draws a pressable area for its state now.
typedef PressableBuilder =
    Widget Function(BuildContext context, bool hovered, bool focused);

/// An area that acts as one button: a tap, Enter or Space presses it, and a
/// screen reader reads the text inside it as its name.
///
/// For the package's own widgets; it draws nothing itself. [builder] gets
/// whether the pointer is over it and whether the keyboard's focus ring shows.
class Pressable extends StatefulWidget {
  /// What a press does. Without it the area is disabled.
  final VoidCallback? onPressed;

  /// Whether a press opens another place: a screen reader then says "link",
  /// not "button".
  final bool link;

  /// What a screen reader says after the name.
  final String? semanticHint;

  /// Holds the area's focus, for an owner that moves it.
  final FocusNode? focusNode;

  final PressableBuilder builder;

  const Pressable({
    super.key,
    required this.onPressed,
    required this.builder,
    this.link = false,
    this.semanticHint,
    this.focusNode,
  });

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final onPressed = widget.onPressed;
    final enabled = onPressed != null;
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
            enabled: enabled,
            focusNode: widget.focusNode,
            mouseCursor: MouseCursor.defer,
            onShowFocusHighlight: (shown) => setState(() => _focused = shown),
            actions: {
              ActivateIntent: CallbackAction<ActivateIntent>(
                onInvoke: (_) => onPressed?.call(),
              ),
            },
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onPressed,
              child: widget.builder(
                context,
                enabled && _hovered,
                enabled && _focused,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
