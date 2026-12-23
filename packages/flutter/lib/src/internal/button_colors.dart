import 'package:flutter/material.dart';
import '../components/button.dart';
import '../theme/refraction_colors.dart';

/// What a button of [variant] is painted with in its state now.
({Color background, Color foreground, Color? border}) buttonColors(
  RefractionButtonVariant variant,
  RefractionColors colors, {
  required bool hovered,
  required bool enabled,
}) {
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
    RefractionButtonVariant.outline || RefractionButtonVariant.ghost => (
      hovered ? colors.accent : Colors.transparent,
      hovered ? colors.accentForeground : colors.foreground,
      variant == RefractionButtonVariant.outline ? colors.input : null,
    ),
    RefractionButtonVariant.link => (Colors.transparent, colors.primary, null),
  };
  if (enabled) {
    return (background: background, foreground: foreground, border: border);
  }
  // Halved from what it is, so that a transparent fill stays transparent.
  Color dimmed(Color color) => color.withValues(alpha: color.a * 0.5);
  return (
    background: dimmed(background),
    foreground: dimmed(foreground),
    border: border == null ? null : dimmed(border),
  );
}
