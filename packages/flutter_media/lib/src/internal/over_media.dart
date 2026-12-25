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

  /// The theme's own black, in either mode: behind a video that does not fill
  /// its box, and over one that waits.
  Color get mediaShade =>
      colors.background.computeLuminance() <
          colors.foreground.computeLuminance()
      ? colors.background
      : colors.foreground;

  /// An icon button on a picture: [own] first, then a round one with a fill.
  /// Only the ghost variant changes; the others have a fill already.
  RefractionIconButtonStyle overMediaButton(
    RefractionIconButtonStyle? own, {
    required double dimension,
    required double iconSize,
  }) {
    const variant = RefractionButtonVariant.ghost;
    final given = own?.button;
    final base = RefractionButtonStyle(
      background: overMediaFill,
      hoverBackground: colors.accent,
      foreground: colors.foreground,
      hoverForeground: colors.accentForeground,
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
