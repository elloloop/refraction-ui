import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

/// How things look that lie on a picture. Nobody knows what the picture shows,
/// so each brings a fill of its own, nearly solid, with a thin line around it:
/// that reads on a light picture and on a dark one, in either mode.
extension OverMedia on RefractionThemeData {
  Color get overMediaFill => colors.background.withValues(alpha: 0.9);

  Color get overMediaEdge => colors.foreground.withValues(alpha: 0.2);

  double get overMediaEdgeWidth => math.max(1, borderWidth);

  /// The look of a ghost [RefractionButton] on a picture, over the theme's
  /// own, so that it has a fill and an edge to be seen by.
  RefractionButtonStyle overMediaGhostButton() {
    const variant = RefractionButtonVariant.ghost;
    final given = componentStyle<RefractionButtonStyle>();
    final base = RefractionButtonStyle(
      background: overMediaFill,
      hoverBackground: colors.accent,
      foreground: colors.foreground,
      hoverForeground: colors.accentForeground,
      borderColor: overMediaEdge,
      borderWidth: overMediaEdgeWidth,
      shadow: elevationSm,
    );
    return RefractionButtonStyle(
      variants: {
        ...?given?.variants,
        variant: given?.variants[variant]?.merge(base) ?? base,
      },
    ).merge(given);
  }

  /// An icon button on a picture: [own] first, then a round one with a fill.
  /// Only the ghost variant changes; the others have a fill already. [hover]
  /// is its fill and its icon under the pointer.
  RefractionIconButtonStyle overMediaButton(
    RefractionIconButtonStyle? own, {
    required double dimension,
    required double iconSize,
    (Color, Color)? hover,
  }) {
    const variant = RefractionButtonVariant.ghost;
    final given = own?.button;
    final base = RefractionButtonStyle(
      background: overMediaFill,
      hoverBackground: hover?.$1 ?? colors.accent,
      foreground: colors.foreground,
      hoverForeground: hover?.$2 ?? colors.accentForeground,
      borderColor: overMediaEdge,
      borderWidth: overMediaEdgeWidth,
      borderRadius: BorderRadius.circular(radiusPill),
      shadow: elevationSm,
    );
    return RefractionIconButtonStyle(
          button: RefractionButtonStyle(
            variants: {
              ...?given?.variants,
              variant:
                  given?.of(variant, RefractionButtonSize.icon).merge(base) ??
                  base,
            },
          ).merge(given),
        )
        .merge(own)
        .merge(
          RefractionIconButtonStyle(dimension: dimension, iconSize: iconSize),
        );
  }
}
