import 'package:flutter/widgets.dart';

import 'choice_area.dart';
import 'pressable.dart';

/// Draws a pressable area for its state now, with whether it is held down.
typedef PressLookBuilder = Widget Function(
  BuildContext context,
  bool hovered,
  bool focused,
  bool pressed,
);

/// A [Pressable] whose [builder] also gets whether it is held down, for a
/// widget that keeps no state of its own.
class PressLook extends StatelessWidget {
  /// What a press does. Without it the area is disabled.
  final VoidCallback? onPressed;

  /// Whether a press leads to another place.
  final bool link;

  /// Where it leads, as [Pressable.linkUrl].
  final Uri? linkUrl;

  /// What a screen reader says after the name.
  final String? semanticHint;

  /// Holds the area's focus, for an owner that moves it.
  final FocusNode? focusNode;

  final PressLookBuilder builder;

  const PressLook({
    super.key,
    required this.onPressed,
    required this.builder,
    this.link = false,
    this.linkUrl,
    this.semanticHint,
    this.focusNode,
  });

  /// The fill while held down, where the style gives none: that under the
  /// pointer, a little nearer to the text. Touch has no pointer to show first,
  /// so it must be seen by itself.
  static Color fill(Color hover, Color foreground) =>
      Color.lerp(hover, foreground, 0.06)!;

  @override
  Widget build(BuildContext context) => _Held(
    builder: (context, held, onPressedChanged) => Pressable(
      onPressed: onPressed,
      link: link,
      linkUrl: linkUrl,
      semanticHint: semanticHint,
      focusNode: focusNode,
      onPressedChanged: onPressedChanged,
      builder: (context, hovered, focused) =>
          // A link with an address alone can be held down too.
          builder(
            context,
            hovered,
            focused,
            held && (onPressed != null || linkUrl != null),
          ),
    ),
  );
}

/// A [ChoiceArea] whose [builder] also gets whether it is held down, for a
/// widget that keeps no state of its own.
class ChoiceLook extends StatelessWidget {
  /// What a press does. Without it the area can only be read.
  final VoidCallback? onPressed;

  /// Whether the control is dimmed and takes no input.
  final bool disabled;

  /// Holds the area's focus, for an owner that moves it.
  final FocusNode? focusNode;

  final PressLookBuilder builder;

  const ChoiceLook({
    super.key,
    required this.onPressed,
    required this.builder,
    this.disabled = false,
    this.focusNode,
  });

  @override
  Widget build(BuildContext context) => _Held(
    builder: (context, held, onPressedChanged) => ChoiceArea(
      onPressed: onPressed,
      disabled: disabled,
      focusNode: focusNode,
      onPressedChanged: onPressedChanged,
      builder: (context, hovered, focused) => builder(
        context,
        hovered,
        focused,
        held && onPressed != null && !disabled,
      ),
    ),
  );
}

/// Remembers whether the area that [builder] makes is held down.
class _Held extends StatefulWidget {
  final Widget Function(
    BuildContext context,
    bool held,
    ValueChanged<bool> onPressedChanged,
  )
  builder;

  const _Held({required this.builder});

  @override
  State<_Held> createState() => _HeldState();
}

class _HeldState extends State<_Held> {
  bool _held = false;

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _held, (held) => setState(() => _held = held));
}
