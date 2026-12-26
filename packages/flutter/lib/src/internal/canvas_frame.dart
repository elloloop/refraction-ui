import 'package:flutter/material.dart';

import '../theme/refraction_theme.dart';
import 'theme_measures.dart';

/// The frame of a diagram on a canvas: a fill, a line around it and round
/// corners, where what is moved past the edge ends.
///
/// It is as large as there is room, and [height] high in a page that scrolls,
/// where there is no end to the room.
class CanvasFrame extends StatelessWidget {
  /// What a screen reader calls the diagram.
  final String semanticLabel;

  final Color background;

  /// The colour of the line. Defaults to that of every border.
  final Color? borderColor;

  final double borderWidth;

  /// The corners. Defaults to those of a card.
  final BorderRadius? borderRadius;

  final double height;

  final Widget child;

  const CanvasFrame({
    super.key,
    required this.semanticLabel,
    required this.background,
    required this.borderColor,
    required this.borderWidth,
    required this.borderRadius,
    required this.height,
    required this.child,
  });

  /// The width of a line that a style says nothing about. A theme without
  /// borders still needs one here, or nothing would end the canvas.
  static double lineWidth(BuildContext context) =>
      context.refractionTheme.lineWidth;

  /// Whether the canvas is on a device for fingers, where its zoom buttons
  /// stand further apart.
  static bool usesFinger(BuildContext context) =>
      switch (Theme.of(context).platform) {
        TargetPlatform.android || TargetPlatform.iOS => true,
        _ => false,
      };

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final radius = borderRadius ?? BorderRadius.circular(theme.radiusLg);
    return Semantics(
      container: true,
      label: semanticLabel,
      explicitChildNodes: true,
      child: LimitedBox(
        maxHeight: height,
        child: Container(
          clipBehavior: Clip.antiAlias,
          padding: EdgeInsets.all(borderWidth),
          decoration: BoxDecoration(color: background, borderRadius: radius),
          foregroundDecoration: BoxDecoration(
            borderRadius: radius,
            // A line of no width is still drawn, one device pixel thin.
            border: borderWidth > 0
                ? Border.all(
                    color: borderColor ?? theme.colors.border,
                    width: borderWidth,
                  )
                : null,
          ),
          child: child,
        ),
      ),
    );
  }
}
