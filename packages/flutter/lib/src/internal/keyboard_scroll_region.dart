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

  /// What a screen reader calls the region when it has the focus. Without it,
  /// the focus is told with what is around the region.
  final String? semanticLabel;

  /// The outline while the region has the focus. The theme's ring by default.
  final Color? ringColor;

  /// The corners of that outline, where the region has some.
  final BorderRadius? borderRadius;

  /// The region's focus, for an owner that moves focus to it and disposes it.
  final FocusNode? focusNode;

  const KeyboardScrollRegion({
    super.key,
    this.horizontal,
    this.vertical,
    this.focusNode,
    this.semanticLabel,
    this.ringColor,
    this.borderRadius,
    required this.child,
  });

  @override
  State<KeyboardScrollRegion> createState() => _KeyboardScrollRegionState();
}

class _KeyboardScrollRegionState extends State<KeyboardScrollRegion> {
  static const double _step = 48;

  late final FocusNode _focusNode;
  bool _scrolls = false;

  @override
  void initState() {
    super.initState();
    _focusNode =
        widget.focusNode ?? FocusNode(debugLabel: 'KeyboardScrollRegion');
    _focusNode.addListener(_onFocus);
  }

  void _onFocus() => setState(() {});

  @override
  void dispose() {
    _focusNode.removeListener(_onFocus);
    if (widget.focusNode == null) _focusNode.dispose();
    super.dispose();
  }

  static bool _canScroll(ScrollController? controller) =>
      controller != null &&
      controller.hasClients &&
      controller.position.maxScrollExtent > controller.position.minScrollExtent;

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
      LogicalKeyboardKey.arrowDown ||
      LogicalKeyboardKey.pageDown => (widget.vertical, 1),
      LogicalKeyboardKey.arrowUp ||
      LogicalKeyboardKey.pageUp => (widget.vertical, -1),
      _ => (null, 0),
    };
    if (!_canScroll(controller)) return KeyEventResult.ignored;
    final position = controller!.position;
    final page =
        event.logicalKey == LogicalKeyboardKey.pageDown ||
        event.logicalKey == LogicalKeyboardKey.pageUp;
    controller.jumpTo(
      (position.pixels +
              sign * (page ? position.viewportDimension * 0.9 : _step))
          .clamp(position.minScrollExtent, position.maxScrollExtent),
    );
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final label = widget.semanticLabel;
    final region = _region(context, named: label != null);
    if (label == null) return region;
    // The name and the focus are said of one thing.
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      focusable: _scrolls ? true : null,
      focused: _scrolls ? _focusNode.hasPrimaryFocus : null,
      child: region,
    );
  }

  Widget _region(BuildContext context, {required bool named}) =>
      NotificationListener<ScrollMetricsNotification>(
        onNotification: _onMetrics,
        child: Focus(
          focusNode: _focusNode,
          canRequestFocus: _scrolls,
          skipTraversal: !_scrolls,
          includeSemantics: !named,
          onKeyEvent: _onKeyEvent,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: widget.borderRadius,
              border: _focusNode.hasPrimaryFocus
                  ? Border.all(
                      color: widget.ringColor ?? context.refractionColors.ring,
                      width: context.refractionTheme.focusRingWidth,
                    )
                  : null,
            ),
            child: widget.child,
          ),
        ),
      );
}
