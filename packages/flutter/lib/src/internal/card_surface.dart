import 'package:flutter/widgets.dart';

import '../theme/refraction_theme_data.dart';
import 'focus_ring.dart';

/// The surface of a card: fill, outline, corners and shadow. What is left out
/// comes from the theme, so every card-like widget starts from the same look.
BoxDecoration cardSurface(
  RefractionThemeData data, {
  Color? background,
  Color? borderColor,
  double? borderWidth,
  BorderRadius? borderRadius,
  List<BoxShadow>? shadow,
}) {
  final width = borderWidth ?? data.borderWidth;
  return BoxDecoration(
    color: background ?? data.colors.card,
    borderRadius: borderRadius ?? BorderRadius.circular(data.radiusLg),
    // A line of no width is still drawn, one device pixel thin.
    border: width > 0
        ? Border.all(color: borderColor ?? data.colors.border, width: width)
        : null,
    boxShadow: shadow ?? data.cardShadow,
  );
}

/// The outline around a card that has the keyboard's focus or is the chosen
/// one. Painted over the card, so nothing inside it moves.
BoxDecoration cardRing(
  RefractionThemeData data, {
  required Color color,
  double? width,
  BorderRadius? borderRadius,
}) => BoxDecoration(
  borderRadius: borderRadius ?? BorderRadius.circular(data.radiusLg),
  border: Border.all(color: color, width: width ?? data.focusRingWidth),
);

/// The outline around a card that can be pressed and has the keyboard's focus.
/// It stands a little off the card, as around every other control.
BoxDecoration? cardFocusRing(
  RefractionThemeData data, {
  required bool shown,
  Color? color,
  BorderRadius? borderRadius,
}) => focusRing(
  shown: shown,
  color: color ?? data.colors.ring,
  width: data.focusRingWidth,
  borderRadius: borderRadius ?? BorderRadius.circular(data.radiusLg),
);

/// The outline of a card under the pointer, where the card can be pressed.
Color cardHoverBorder(RefractionThemeData data) =>
    data.colors.foreground.withValues(alpha: 0.25);

/// The fill of a card under the pointer: a little closer to its text, in a
/// light theme as in a dark one.
Color cardHover(RefractionThemeData data, Color background) => Color.alphaBlend(
  data.colors.foreground.withValues(alpha: 0.04),
  background,
);
