import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'focus_ring.dart';

/// Shows [child] while the pointer is over what it belongs to and while
/// something in it has the focus. Without a mouse there is no pointer to wait
/// for, so then it always shows.
class ShownOnHover extends StatefulWidget {
  const ShownOnHover({
    super.key,
    required this.shown,
    required this.child,
    this.duration,
  });

  /// Whether the pointer is there, or it must stay for another reason.
  final bool shown;

  /// How long it takes to come and go; the theme's motion by default.
  final Duration? duration;

  final Widget child;

  @override
  State<ShownOnHover> createState() => _ShownOnHoverState();
}

class _ShownOnHoverState extends State<ShownOnHover> {
  final _mouse = RendererBinding.instance.mouseTracker;
  bool _focused = false;

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    onFocusChange: (focused) => setState(() => _focused = focused),
    child: ListenableBuilder(
      listenable: _mouse,
      builder: (context, child) => AnimatedOpacity(
        opacity: widget.shown || _focused || !_mouse.mouseIsConnected ? 1 : 0,
        duration: motionOf(context, widget.duration),
        // Out of sight, but still there for a screen reader.
        alwaysIncludeSemantics: true,
        child: child,
      ),
      child: widget.child,
    ),
  );
}
