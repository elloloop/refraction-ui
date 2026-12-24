import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../internal/frame_safe_notifier.dart';
import '../internal/label_tooltip.dart';
import '../internal/pressable.dart';
import '../theme/refraction_theme.dart';

/// Whether a [RefractionCollapsibleRail] is wide or small, and in a narrow
/// window whether it is open over the page.
class RefractionCollapsibleRailController extends FrameSafeNotifier {
  /// Called when the reader makes the rail of a wide window small or wide, such
  /// as to remember it. What it is in a narrow window is not remembered.
  final ValueChanged<bool>? onCollapsedChanged;

  /// Creates a controller. Give [collapsed] what [onCollapsedChanged] told last.
  RefractionCollapsibleRailController({
    bool collapsed = false,
    this.onCollapsedChanged,
  }) : _collapsed = collapsed,
       _chosen = collapsed;

  bool _overlay = false;
  bool _open = true;
  bool _collapsed;

  /// What the reader chose in a wide window.
  bool _chosen;

  /// Whether the window is so narrow that the rail lies over the page.
  bool get isOverlay => _overlay;

  /// Whether the rail is on screen. In a wide window it always is.
  bool get isOpen => _open;

  /// Whether the rail is small, with room for icons only.
  bool get isCollapsed => _collapsed;

  void _set({bool? open, required bool collapsed}) {
    final changed = collapsed != _collapsed;
    if (!changed && (open ?? _open) == _open) return;
    _open = open ?? _open;
    _collapsed = collapsed;
    if (changed && !_overlay) {
      _chosen = collapsed;
      onCollapsedChanged?.call(collapsed);
    }
    notifyListeners();
  }

  void _setOverlay(bool overlay) {
    if (overlay == _overlay) return;
    _overlay = overlay;
    _open = !overlay;
    _collapsed = overlay || _chosen;
    notifyListeners();
  }

  /// Makes the rail wide.
  void expand() => _set(collapsed: false);

  /// Makes the rail small.
  void collapse() => _set(collapsed: true);

  /// Makes a small rail wide and a wide one small. A rail that is closed opens.
  void toggle() => _open ? _set(collapsed: !_collapsed) : open();

  /// Opens the rail over the page of a narrow window.
  void open() {
    if (_overlay && !_open) _set(open: true, collapsed: true);
  }

  /// Closes the rail over the page of a narrow window.
  void close() {
    if (_overlay && _open) _set(open: false, collapsed: true);
  }
}

/// The surface that a [RefractionCollapsibleRail] is drawn on, which the button
/// on its edge matches.
enum RefractionRailTone {
  /// A plain surface.
  normal,

  /// The tertiary surface.
  tertiary,
}

/// A page with a rail at its side that can be made small, with room for icons
/// only.
///
/// In a window narrower than [breakpoint] the rail is hidden, and
/// [RefractionCollapsibleRailController.open] slides it over the page. A press
/// beside it or the Escape key closes it again.
///
/// A press on an empty place of the rail makes it small or wide, as does the
/// round button on its edge.
///
/// ```dart
/// RefractionCollapsibleRail(
///   controller: controller,
///   railBuilder: (context) => Navigation(small: controller.isCollapsed),
///   child: page,
/// )
/// ```
class RefractionCollapsibleRail extends StatefulWidget {
  /// The width of the round button, half of which hangs over the page.
  static const double _toggleSize = 24;

  /// Knows how wide the rail is.
  final RefractionCollapsibleRailController controller;

  /// What is in the rail. It is built again when the rail changes, with its new
  /// width.
  final WidgetBuilder railBuilder;

  /// The page beside the rail.
  final Widget child;

  /// The width of the rail.
  final double expandedWidth;

  /// The width of a small rail.
  final double collapsedWidth;

  /// The width of a window below which the rail lies over the page.
  final double breakpoint;

  /// The surface that the rail is drawn on.
  final RefractionRailTone tone;

  /// Whether there is a round button on the edge of the rail.
  final bool showEdgeToggle;

  /// The name of the round button on a small rail.
  final String expandLabel;

  /// The name of the round button on a wide rail.
  final String collapseLabel;

  /// The name of the place beside an open rail, which closes it.
  final String closeLabel;

  /// Creates a page with a rail at its side.
  const RefractionCollapsibleRail({
    super.key,
    required this.controller,
    required this.railBuilder,
    required this.child,
    this.expandedWidth = 224,
    this.collapsedWidth = 64,
    this.breakpoint = 768,
    this.tone = RefractionRailTone.normal,
    this.showEdgeToggle = true,
    this.expandLabel = 'Expand navigation',
    this.collapseLabel = 'Collapse navigation',
    this.closeLabel = 'Close navigation',
  });

  @override
  State<RefractionCollapsibleRail> createState() =>
      _RefractionCollapsibleRailState();
}

class _RefractionCollapsibleRailState extends State<RefractionCollapsibleRail> {
  final _railFocus = FocusNode(skipTraversal: true);
  FocusNode? _opener;
  late bool _wasOpen;

  RefractionCollapsibleRailController get _rail => widget.controller;

  bool get _isOverlayOpen => _rail.isOverlay && _rail.isOpen;

  @override
  void initState() {
    super.initState();
    _wasOpen = _isOverlayOpen;
    _rail.addListener(_onChange);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _measure();
  }

  @override
  void didUpdateWidget(RefractionCollapsibleRail old) {
    super.didUpdateWidget(old);
    if (old.controller != _rail) {
      old.controller.removeListener(_onChange);
      _rail.addListener(_onChange);
      _wasOpen = _isOverlayOpen;
    }
    _measure();
  }

  @override
  void dispose() {
    _rail.removeListener(_onChange);
    _railFocus.dispose();
    super.dispose();
  }

  void _measure() =>
      _rail._setOverlay(MediaQuery.sizeOf(context).width < widget.breakpoint);

  void _onChange() {
    final open = _isOverlayOpen;
    if (open != _wasOpen) {
      _wasOpen = open;
      if (open) _opener = FocusManager.instance.primaryFocus;
      final opener = _opener;
      // What gets the focus can only take it once it is no longer excluded.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || open != _isOverlayOpen) return;
        if (open) {
          (_railFocus.traversalDescendants.firstOrNull ?? _railFocus)
              .requestFocus();
        } else if (opener?.context?.mounted ?? false) {
          opener!.requestFocus();
        }
      });
      if (!open) _opener = null;
    }
    setState(() {});
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (!_isOverlayOpen ||
        event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape) {
      return KeyEventResult.ignored;
    }
    _rail.close();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final overlay = _rail.isOverlay;
    final overlayOpen = _isOverlayOpen;
    final hidden = overlay && !_rail.isOpen;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 200);

    return LayoutBuilder(
      builder: (context, constraints) {
        final wanted = _rail.isCollapsed
            ? widget.collapsedWidth
            : widget.expandedWidth;
        // Beside an open rail there is always a place to press to close it.
        final width = overlay
            ? math.min(wanted, constraints.maxWidth * 0.8)
            : wanted;
        const half = RefractionCollapsibleRail._toggleSize / 2;

        return Focus(
          canRequestFocus: false,
          skipTraversal: true,
          includeSemantics: false,
          onKeyEvent: _onKey,
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              AnimatedPositionedDirectional(
                duration: duration,
                curve: Curves.easeInOut,
                start: overlay ? 0 : width,
                end: 0,
                top: 0,
                bottom: 0,
                child: ExcludeFocus(
                  excluding: overlayOpen,
                  child: widget.child,
                ),
              ),
              if (overlayOpen)
                ModalBarrier(
                  color: Colors.black.withValues(alpha: 0.4),
                  semanticsLabel: widget.closeLabel,
                  onDismiss: _rail.close,
                ),
              AnimatedPositionedDirectional(
                key: const ValueKey('rail'),
                duration: duration,
                curve: Curves.easeInOut,
                // The button hangs over the edge, and only a press inside the
                // box of its parent reaches it.
                start: hidden ? -width - half : 0,
                width: width + half,
                top: 0,
                bottom: 0,
                child: ExcludeFocus(
                  excluding: hidden,
                  child: ExcludeSemantics(
                    excluding: hidden,
                    child: Focus(
                      focusNode: _railFocus,
                      canRequestFocus: overlayOpen,
                      includeSemantics: false,
                      child: Stack(
                        children: [
                          PositionedDirectional(
                            start: 0,
                            end: half,
                            top: 0,
                            bottom: 0,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              excludeFromSemantics: true,
                              onTap: _rail.toggle,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  boxShadow: overlayOpen
                                      ? theme.elevationLg
                                      : null,
                                ),
                                child: widget.railBuilder(context),
                              ),
                            ),
                          ),
                          if (widget.showEdgeToggle)
                            PositionedDirectional(
                              end: 0,
                              top: 12,
                              child: _toggle(),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _toggle() {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final still = MediaQuery.disableAnimationsOf(context);
    final collapsed = _rail.isCollapsed;
    final label = collapsed ? widget.expandLabel : widget.collapseLabel;
    return LabelTooltip(
      label: label,
      child: Pressable(
        onPressed: _rail.toggle,
        builder: (context, hovered, focused) {
          final (background, border, foreground) = switch (widget.tone) {
            RefractionRailTone.normal => (
              hovered ? colors.muted : colors.card,
              colors.border,
              colors.foreground,
            ),
            RefractionRailTone.tertiary when hovered => (
              colors.primary,
              colors.primary,
              colors.primaryForeground,
            ),
            RefractionRailTone.tertiary => (
              colors.tertiary,
              colors.border,
              colors.tertiaryForeground,
            ),
          };
          return Semantics(
            label: label,
            expanded: !collapsed,
            child: AnimatedScale(
              scale: hovered && !still ? 1.1 : 1,
              duration: const Duration(milliseconds: 150),
              child: Container(
                width: RefractionCollapsibleRail._toggleSize,
                height: RefractionCollapsibleRail._toggleSize,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: background,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: focused ? colors.ring : border,
                    width: focused ? 2 : 1,
                  ),
                  boxShadow: theme.elevationSm,
                ),
                // The icon points the other way when read from right to left.
                child: Icon(
                  collapsed
                      ? Icons.arrow_forward_ios
                      : Icons.arrow_back_ios_new,
                  size: 10,
                  color: foreground,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
