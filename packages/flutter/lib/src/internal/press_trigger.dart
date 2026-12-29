import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

/// Makes [child] open and close something: a tap, Enter or Space on it, or a
/// tap of a screen reader calls [onPressed].
///
/// A [child] that is itself a button does its own work as well. A screen reader
/// hears of it as one button that is expanded or collapsed. A [child] that is
/// turned off opens and closes nothing.
class PressTrigger extends StatefulWidget {
  /// Whether what it opens is open.
  final bool isOpen;

  final VoidCallback onPressed;

  /// A focus node around [child], to find what in it takes the focus.
  final FocusNode? focusNode;

  final Widget child;

  const PressTrigger({
    super.key,
    required this.isOpen,
    required this.onPressed,
    this.focusNode,
    required this.child,
  });

  @override
  State<PressTrigger> createState() => _PressTriggerState();
}

class _PressTriggerState extends State<PressTrigger> {
  final _child = GlobalKey();

  static const _presses = [
    SingleActivator(LogicalKeyboardKey.enter, includeRepeats: false),
    SingleActivator(LogicalKeyboardKey.numpadEnter, includeRepeats: false),
    SingleActivator(LogicalKeyboardKey.space, includeRepeats: false),
  ];

  @override
  void dispose() {
    FocusManager.instance.removeEarlyKeyEventHandler(_onKey);
    super.dispose();
  }

  /// A tap of a screen reader, which comes past the gestures: a child that is a
  /// button gets it as well.
  void _onSemanticTap() {
    _tapOf(_child.currentContext!.findRenderObject()!)?.call();
    _press();
  }

  void _press() {
    final child = _child.currentContext!.findRenderObject()!;
    if (_enabledOf(child) ?? true) widget.onPressed();
  }

  void _onFocusChange(bool focused) => focused
      ? FocusManager.instance.addEarlyKeyEventHandler(_onKey)
      : FocusManager.instance.removeEarlyKeyEventHandler(_onKey);

  /// The keys that press a child that is a button, which keeps them to itself:
  /// so they are read before it gets them, and left to it.
  KeyEventResult _onKey(KeyEvent event) {
    final focused = FocusManager.instance.primaryFocus?.context;
    if (focused?.findAncestorWidgetOfExactType<EditableText>() == null &&
        _presses.any((key) => key.accepts(event, HardwareKeyboard.instance))) {
      _press();
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: true,
      expanded: widget.isOpen,
      onTap: _onSemanticTap,
      child: Focus(
        focusNode: widget.focusNode,
        canRequestFocus: false,
        skipTraversal: true,
        includeSemantics: false,
        onFocusChange: _onFocusChange,
        child: RawGestureDetector(
          key: _child,
          // Also between the parts of a trigger, as a button is.
          behavior: HitTestBehavior.opaque,
          gestures: {
            _SharedTap: GestureRecognizerFactoryWithHandlers<_SharedTap>(
              _SharedTap.new,
              (tap) => tap.onTap = _press,
            ),
          },
          child: widget.child,
        ),
      ),
    ),
  );
}

/// What a tap of a screen reader does in [object] or the first thing in it that
/// takes one.
VoidCallback? _tapOf(RenderObject object) {
  var tap = switch (object) {
    RenderSemanticsAnnotations(:final properties) => properties.onTap,
    RenderSemanticsGestureHandler(:final onTap) => onTap,
    _ => null,
  };
  if (tap == null) {
    object.visitChildrenForSemantics((child) => tap ??= _tapOf(child));
  }
  return tap;
}

/// Whether the first thing in [object] that says so is turned on, or null where
/// nothing says, as under a child that is no control.
bool? _enabledOf(RenderObject object) {
  var enabled = object is RenderSemanticsAnnotations
      ? object.properties.enabled
      : null;
  if (enabled == null) {
    object.visitChildrenForSemantics((child) => enabled ??= _enabledOf(child));
  }
  return enabled;
}

/// A tap that counts for the trigger also when its child takes it for itself.
class _SharedTap extends TapGestureRecognizer {
  @override
  void rejectGesture(int pointer) => acceptGesture(pointer);
}
