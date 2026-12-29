import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/refraction_theme.dart';
import 'window_media.dart';

/// The room a panel keeps from the window's edges.
const _margin = 8.0;

/// The gap between a panel and what it opens beside.
const _gap = 4.0;

/// Where a panel may be in an overlay of [size]: clear of its edges, of what the
/// device covers and of the keyboard.
Rect panelWindow(BuildContext context, Size size) {
  final media = windowMediaOf(context);
  return Rect.fromLTRB(
    _margin,
    media.padding.top + _margin,
    size.width - _margin,
    size.height -
        math.max(media.padding.bottom, media.viewInsets.bottom) -
        _margin,
  );
}

/// Where a panel of at most [wanted] goes beside [anchor] inside [window]:
/// below when there is room, otherwise on the side with more of it.
({Rect area, bool below}) placePanel({
  required Rect anchor,
  required Rect window,
  required Size wanted,
  required TextDirection direction,
  double gap = _gap,
}) {
  final below = window.bottom - anchor.bottom - gap;
  final above = anchor.top - gap - window.top;
  final goesBelow = below >= wanted.height || below >= above;
  final height = math.max(
    0.0,
    math.min(wanted.height, goesBelow ? below : above),
  );
  final width = math.min(wanted.width, window.width);
  final start = direction == TextDirection.ltr
      ? anchor.left
      : anchor.right - width;
  final left = start.clamp(window.left, window.right - width);
  final top = goesBelow ? anchor.bottom + gap : anchor.top - gap - height;
  return (area: Rect.fromLTWH(left, top, width, height), below: goesBelow);
}

/// Which side of its child an [AnchoredPanel] is on. It is known once the panel
/// is laid out, so it is read while drawing, not while building.
class PanelSide {
  bool below = true;

  static PanelSide? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_PanelSideScope>()?.side;
}

class _PanelSideScope extends InheritedWidget {
  const _PanelSideScope({required this.side, required super.child});

  final PanelSide side;

  @override
  bool updateShouldNotify(_PanelSideScope oldWidget) => side != oldWidget.side;
}

/// Shows a panel beside [child] in the overlay, inside the window.
///
/// The panel stays a descendant of [child]'s place in the tree, so keys
/// pressed in it reach the [Focus] around this widget.
class AnchoredPanel extends StatefulWidget {
  final OverlayPortalController controller;
  final Widget child;
  final WidgetBuilder panelBuilder;

  /// The panel's width; the child's own width when null.
  final double? width;

  /// The least width, for a panel beside a narrow child.
  final double minWidth;
  final double maxHeight;

  const AnchoredPanel({
    super.key,
    required this.controller,
    required this.child,
    required this.panelBuilder,
    required this.maxHeight,
    this.width,
    this.minWidth = 0,
  });

  @override
  State<AnchoredPanel> createState() => _AnchoredPanelState();
}

class _AnchoredPanelState extends State<AnchoredPanel> {
  final _side = PanelSide();

  @override
  Widget build(BuildContext context) => OverlayPortal.overlayChildLayoutBuilder(
    controller: widget.controller,
    overlayChildBuilder: (context, info) {
      final anchor = MatrixUtils.transformRect(
        info.childPaintTransform,
        Offset.zero & info.childSize,
      );
      return CustomSingleChildLayout(
        delegate: PanelLayout(
          anchor: anchor,
          window: panelWindow(context, info.overlaySize),
          width: math.max(widget.width ?? anchor.width, widget.minWidth),
          maxHeight: widget.maxHeight,
          direction: Directionality.of(context),
          side: _side,
        ),
        child: _PanelSideScope(
          side: _side,
          child: Builder(builder: widget.panelBuilder),
        ),
      );
    },
    child: widget.child,
  );
}

/// Puts a panel that is as high as what is in it beside [anchor]: below it when
/// it fits there, otherwise on the side with more room.
class PanelLayout extends SingleChildLayoutDelegate {
  final Rect anchor;
  final Rect window;
  final double width;
  final double maxHeight;
  final TextDirection direction;

  const PanelLayout({
    required this.anchor,
    required this.window,
    required this.width,
    required this.direction,
    this.maxHeight = double.infinity,
    this.side,
  });

  /// Told which side the panel went to.
  final PanelSide? side;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final below = window.bottom - anchor.bottom - _gap;
    final above = anchor.top - _gap - window.top;
    return BoxConstraints(
      minWidth: math.min(width, window.width),
      maxWidth: math.min(width, window.width),
      maxHeight: math.max(0, math.min(maxHeight, math.max(below, above))),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final place = placePanel(
      anchor: anchor,
      window: window,
      wanted: childSize,
      direction: direction,
    );
    side?.below = place.below;
    return place.area.topLeft;
  }

  @override
  bool shouldRelayout(PanelLayout oldDelegate) =>
      anchor != oldDelegate.anchor ||
      window != oldDelegate.window ||
      width != oldDelegate.width ||
      maxHeight != oldDelegate.maxHeight ||
      direction != oldDelegate.direction;
}

/// Scrolls a list of rows of one height so that row [index] shows, and the
/// first and the last with the [padding] the list has around its rows. A
/// [centered] row goes to the middle, as far as the list goes.
void revealRow(
  ScrollController controller,
  int index,
  double extent, {
  EdgeInsets padding = EdgeInsets.zero,
  bool centered = false,
}) {
  if (!controller.hasClients || index < 0) return;
  final position = controller.position;
  final top = index * extent;
  if (centered) {
    final middle =
        padding.top + top - (position.viewportDimension - extent) / 2;
    controller.jumpTo(middle.clamp(0.0, position.maxScrollExtent));
    return;
  }
  final bottom = top + extent + padding.vertical - position.viewportDimension;
  if (top < position.pixels) {
    controller.jumpTo(top);
  } else if (bottom > position.pixels) {
    controller.jumpTo(bottom);
  }
}

/// The surface of a panel: the popover colours, an edge and a shadow.
class PanelSurface extends StatelessWidget {
  final Widget child;

  const PanelSurface({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    return Material(
      color: theme.colors.popover,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(theme.radiusMd),
        side: BorderSide(color: theme.colors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}
