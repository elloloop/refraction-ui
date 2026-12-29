import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/refraction_theme.dart';
import 'focus_ring.dart';
import 'selectable_words.dart';

/// Lets the keys a browser scrolls with move scroll views that may hold nothing
/// that takes focus: the arrows, Page Up and Down, Space and Shift+Space, and
/// Home and End. While one of them can scroll, the region is a tab stop with a ring.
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

  /// How far outside the region the outline stands. It lies inside the edge by
  /// default.
  final double? ringGap;

  /// Whether Home and End go to the top and the bottom. Off for an owner that
  /// has its own way there.
  final bool homeAndEnd;

  /// The region's focus, for an owner that moves focus to it and disposes it.
  final FocusNode? focusNode;

  /// Whether the region is a Tab stop also while nothing in it scrolls, for a
  /// region that a reader goes to for what it holds.
  final bool keepsTabStop;

  const KeyboardScrollRegion({
    super.key,
    this.horizontal,
    this.vertical,
    this.focusNode,
    this.semanticLabel,
    this.ringColor,
    this.borderRadius,
    this.ringGap,
    this.homeAndEnd = true,
    this.keepsTabStop = false,
    required this.child,
  });

  @override
  State<KeyboardScrollRegion> createState() => _KeyboardScrollRegionState();
}

class _KeyboardScrollRegionState extends State<KeyboardScrollRegion> {
  /// What a browser scrolls for an arrow key.
  static const double _step = 40;

  /// How much of what is in view a browser scrolls for a page.
  static const double _page = 0.875;

  late final FocusNode _focusNode;
  bool _scrolls = false;

  bool get _stops => _scrolls || widget.keepsTabStop;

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
    final keys = HardwareKeyboard.instance;
    // A control inside keeps its own keys. Selected words do not use these.
    if (event is KeyUpEvent ||
        !(node.hasPrimaryFocus ||
            FocusManager.instance.primaryFocus is SelectionFocusNode) ||
        keys.isControlPressed ||
        keys.isMetaPressed ||
        keys.isAltPressed) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    // Shift with any key but Space widens a selection.
    if (keys.isShiftPressed && key != LogicalKeyboardKey.space) {
      return KeyEventResult.ignored;
    }
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final vertical = widget.vertical;
    final (
      ScrollController? controller,
      double? Function(ScrollPosition) to,
    ) = switch (key) {
      LogicalKeyboardKey.arrowRight => (
        widget.horizontal,
        (p) => p.pixels + (rtl ? -_step : _step),
      ),
      LogicalKeyboardKey.arrowLeft => (
        widget.horizontal,
        (p) => p.pixels + (rtl ? _step : -_step),
      ),
      LogicalKeyboardKey.arrowDown => (vertical, (p) => p.pixels + _step),
      LogicalKeyboardKey.arrowUp => (vertical, (p) => p.pixels - _step),
      LogicalKeyboardKey.pageDown => (
        vertical,
        (p) => p.pixels + p.viewportDimension * _page,
      ),
      LogicalKeyboardKey.pageUp => (
        vertical,
        (p) => p.pixels - p.viewportDimension * _page,
      ),
      LogicalKeyboardKey.space => (
        vertical,
        (p) =>
            p.pixels +
            (keys.isShiftPressed ? -_page : _page) * p.viewportDimension,
      ),
      LogicalKeyboardKey.home when widget.homeAndEnd => (
        vertical,
        (p) => p.minScrollExtent,
      ),
      LogicalKeyboardKey.end when widget.homeAndEnd => (
        vertical,
        (p) => p.maxScrollExtent,
      ),
      _ => (null, (p) => null),
    };
    if (!_canScroll(controller)) return KeyEventResult.ignored;
    final position = controller!.position;
    controller.jumpTo(
      to(position)!.clamp(position.minScrollExtent, position.maxScrollExtent),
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
      focusable: _stops ? true : null,
      focused: _stops ? _focusNode.hasPrimaryFocus : null,
      child: region,
    );
  }

  Widget _region(BuildContext context, {required bool named}) =>
      NotificationListener<ScrollMetricsNotification>(
        onNotification: _onMetrics,
        child: Focus(
          focusNode: _focusNode,
          canRequestFocus: _stops,
          skipTraversal: !_stops,
          includeSemantics: !named,
          onKeyEvent: _onKeyEvent,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration:
                focusRing(
                  shown: _focusNode.hasPrimaryFocus,
                  color: widget.ringColor ?? context.refractionColors.ring,
                  width: context.refractionTheme.focusRingWidth,
                  borderRadius: widget.borderRadius,
                  gap:
                      widget.ringGap ?? -context.refractionTheme.focusRingWidth,
                ) ??
                const BoxDecoration(),
            child: widget.child,
          ),
        ),
      );
}
