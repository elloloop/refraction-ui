import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../theme/refraction_theme.dart';

/// The room a panel keeps from the window's edges.
const _margin = 8.0;

/// Where a panel of at most [wanted] goes beside [anchor] inside [window]:
/// below when there is room, otherwise on the side with more of it.
({Rect area, bool below}) placePanel({
  required Rect anchor,
  required Rect window,
  required Size wanted,
  required TextDirection direction,
  double gap = 4,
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

/// Shows a panel beside [child] in the overlay, inside the window.
///
/// The panel stays a descendant of [child]'s place in the tree, so keys
/// pressed in it reach the [Focus] around this widget.
class AnchoredPanel extends StatelessWidget {
  final OverlayPortalController controller;
  final Widget child;
  final WidgetBuilder panelBuilder;

  /// The panel's width; the child's own width when null.
  final double? width;
  final double maxHeight;

  const AnchoredPanel({
    super.key,
    required this.controller,
    required this.child,
    required this.panelBuilder,
    required this.maxHeight,
    this.width,
  });

  @override
  Widget build(BuildContext context) => OverlayPortal.overlayChildLayoutBuilder(
    controller: controller,
    overlayChildBuilder: (context, info) {
      final anchor = MatrixUtils.transformRect(
        info.childPaintTransform,
        Offset.zero & info.childSize,
      );
      final media = MediaQuery.of(context);
      final window = Rect.fromLTRB(
        _margin,
        media.padding.top + _margin,
        info.overlaySize.width - _margin,
        info.overlaySize.height -
            math.max(media.padding.bottom, media.viewInsets.bottom) -
            _margin,
      );
      final place = placePanel(
        anchor: anchor,
        window: window,
        wanted: Size(width ?? anchor.width, maxHeight),
        direction: Directionality.of(context),
      );
      // A panel above the child grows upwards from it.
      return Stack(
        children: [
          Positioned(
            left: place.area.left,
            width: place.area.width,
            top: place.below ? place.area.top : null,
            bottom: place.below
                ? null
                : info.overlaySize.height - place.area.bottom,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: place.area.height),
              child: Builder(builder: panelBuilder),
            ),
          ),
        ],
      );
    },
    child: child,
  );
}

/// Scrolls a list of rows of one height so that row [index] shows, and the
/// first and the last with the [padding] the list has around its rows.
void revealRow(
  ScrollController controller,
  int index,
  double extent, {
  EdgeInsets padding = EdgeInsets.zero,
}) {
  if (!controller.hasClients || index < 0) return;
  final position = controller.position;
  final top = index * extent;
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
