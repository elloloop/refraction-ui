import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/refraction_theme.dart';

/// Lets the arrow keys move scroll views that may hold nothing that takes
/// focus. While one of them can scroll, the region is a tab stop with a ring.
///
/// For the package's own widgets. [horizontal] and [vertical] are the
/// controllers of the scroll views inside [child].
class KeyboardScrollRegion extends StatefulWidget {
  final ScrollController? horizontal;
  final ScrollController? vertical;
  final Widget child;

  const KeyboardScrollRegion({
    super.key,
    this.horizontal,
    this.vertical,
    required this.child,
  });

  @override
  State<KeyboardScrollRegion> createState() => _KeyboardScrollRegionState();
}

class _KeyboardScrollRegionState extends State<KeyboardScrollRegion> {
  static const double _step = 48;

  late final _focusNode = FocusNode(debugLabel: 'KeyboardScrollRegion')
    ..addListener(() => setState(() {}));
  bool _scrolls = false;

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  static bool _canScroll(ScrollController? controller) =>
      controller != null &&
      controller.hasClients &&
      controller.position.maxScrollExtent > 0;

  bool _onMetrics(ScrollMetricsNotification notification) {
    final scrolls =
        _canScroll(widget.horizontal) || _canScroll(widget.vertical);
    if (scrolls != _scrolls) setState(() => _scrolls = scrolls);
    return false;
  }

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    // A control inside keeps its own arrow keys.
    if (event is KeyUpEvent || !node.hasPrimaryFocus) {
      return KeyEventResult.ignored;
    }
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final (controller, sign) = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowRight => (widget.horizontal, rtl ? -1 : 1),
      LogicalKeyboardKey.arrowLeft => (widget.horizontal, rtl ? 1 : -1),
      LogicalKeyboardKey.arrowDown => (widget.vertical, 1),
      LogicalKeyboardKey.arrowUp => (widget.vertical, -1),
      _ => (null, 0),
    };
    if (!_canScroll(controller)) return KeyEventResult.ignored;
    controller!.jumpTo(
      (controller.offset + sign * _step).clamp(
        0,
        controller.position.maxScrollExtent,
      ),
    );
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollMetricsNotification>(
        onNotification: _onMetrics,
        child: Focus(
          focusNode: _focusNode,
          canRequestFocus: _scrolls,
          skipTraversal: !_scrolls,
          onKeyEvent: _onKeyEvent,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              border: _focusNode.hasPrimaryFocus
                  ? Border.all(color: context.refractionColors.ring, width: 2)
                  : null,
            ),
            child: widget.child,
          ),
        ),
      );
}
