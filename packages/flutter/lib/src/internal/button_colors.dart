import 'package:flutter/material.dart';

import '../components/button.dart';
import '../theme/refraction_theme_data.dart';

/// What a button of [variant] is painted with in its state now: what [style]
/// says, and the tokens of [theme] for what it leaves out.
({Color background, Color foreground, Color? border}) buttonColors(
  RefractionButtonVariant variant,
  RefractionThemeData theme, {
  required bool hovered,
  required bool enabled,
  RefractionButtonStyle? style,
}) {
  final colors = theme.colors;
  final (Color background, Color foreground, Color? border) = switch (variant) {
    RefractionButtonVariant.primary => (
      hovered ? colors.primary.withValues(alpha: 0.9) : colors.primary,
      colors.primaryForeground,
      null,
    ),
    RefractionButtonVariant.destructive => (
      hovered ? colors.destructive.withValues(alpha: 0.9) : colors.destructive,
      colors.destructiveForeground,
      null,
    ),
    RefractionButtonVariant.secondary => (
      hovered ? colors.secondary.withValues(alpha: 0.8) : colors.secondary,
      colors.secondaryForeground,
      null,
    ),
    RefractionButtonVariant.soft => (
      hovered ? colors.primarySoft.withValues(alpha: 0.8) : colors.primarySoft,
      colors.primarySoftForeground,
      null,
    ),
    RefractionButtonVariant.tertiary => (
      hovered ? colors.tertiary.withValues(alpha: 0.9) : colors.tertiary,
      colors.tertiaryForeground,
      null,
    ),
    // The fill of an input, which it often stands beside. Its words can be read
    // on whatever lies under it.
    RefractionButtonVariant.outline => (
      hovered ? colors.accent : colors.background,
      hovered ? colors.accentForeground : colors.foreground,
      colors.input,
    ),
    RefractionButtonVariant.ghost => (
      hovered ? colors.accent : Colors.transparent,
      hovered ? colors.accentForeground : colors.foreground,
      null,
    ),
    RefractionButtonVariant.link => (
      Colors.transparent,
      colors.primaryText,
      null,
    ),
  };
  final own = (
    background:
        (hovered ? style?.hoverBackground : null) ??
        style?.background ??
        background,
    foreground:
        (hovered ? style?.hoverForeground : null) ??
        style?.foreground ??
        foreground,
    border: style?.borderColor ?? border,
  );
  if (enabled) return own;
  // Dimmed from what it is, so that a transparent fill stays transparent.
  final opacity = style?.disabledOpacity ?? theme.disabledOpacity;
  Color dimmed(Color color) => color.withValues(alpha: color.a * opacity);
  return (
    background: dimmed(own.background),
    foreground: dimmed(own.foreground),
    border: own.border == null ? null : dimmed(own.border!),
  );
}
