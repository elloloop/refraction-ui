import 'package:flutter/widgets.dart';

/// Tells the focus that a press gave from the focus that the keyboard moved.
///
/// A press on a tab takes the focus, so that the arrow keys go on from there.
/// Flutter then shows a focus ring for a mouse, which a browser does not.
///
/// Put it inside what handles the keys: a key that is handled goes no further
/// up.
class PointerFocus extends StatefulWidget {
  /// Draws the group. `pressed` is true from a press until a key is used or
  /// the focus leaves: no ring shows then.
  final Widget Function(BuildContext context, bool pressed) builder;

  const PointerFocus({super.key, required this.builder});

  @override
  State<PointerFocus> createState() => _PointerFocusState();
}

class _PointerFocusState extends State<PointerFocus> {
  bool _pressed = false;

  void _set(bool pressed) {
    if (_pressed != pressed) setState(() => _pressed = pressed);
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (_) => _set(true),
    child: Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onFocusChange: (focused) {
        if (!focused) _set(false);
      },
      onKeyEvent: (_, _) {
        _set(false);
        return KeyEventResult.ignored;
      },
      child: Builder(builder: (context) => widget.builder(context, _pressed)),
    ),
  );
}
