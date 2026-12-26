import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../components/tooltip.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';

/// What every tooltip of the package is drawn with: the one a caller places
/// and the names of controls without a visible text.
class TooltipLook {
  /// The look in [context]: [own] first, then the theme's style, and the
  /// tokens.
  TooltipLook.of(BuildContext context, [RefractionTooltipStyle? own])
    : _theme = context.refractionTheme,
      _style = RefractionComponentStyle.resolve(context, own);

  final RefractionThemeData _theme;
  final RefractionTooltipStyle? _style;

  double get _borderWidth =>
      _style?.borderWidth ?? math.max(1, _theme.borderWidth);

  BoxDecoration get decoration => BoxDecoration(
    color: _style?.background ?? _theme.colors.popover,
    // Small, as the tooltip is, also in a theme with round corners.
    borderRadius:
        _style?.borderRadius ??
        BorderRadius.circular(math.min(8, _theme.radiusSm)),
    border: _borderWidth == 0
        ? null
        : Border.all(
            color: _style?.borderColor ?? _theme.colors.border,
            width: _borderWidth,
          ),
    boxShadow: _style?.shadow ?? _theme.elevationMd,
  );

  /// The room around the text.
  EdgeInsetsGeometry get padding =>
      _style?.padding ??
      EdgeInsets.symmetric(
        horizontal: _theme.spacingMd,
        vertical: _theme.spacingSm,
      );

  /// The size of the whole box, whose text is at most as wide as the style
  /// says.
  BoxConstraints get constraints => BoxConstraints(
    maxWidth: (_style?.maxWidth ?? 320) + padding.horizontal + _borderWidth * 2,
  );

  Color get foreground =>
      _style?.textStyle?.color ?? _theme.colors.popoverForeground;

  TextStyle get textStyle => _theme.resolvedTypography.caption
      .copyWith(color: foreground, fontWeight: FontWeight.w500)
      .merge(_style?.textStyle);

  /// From the middle of the child to the tooltip.
  double get verticalOffset => _style?.verticalOffset ?? 24;
}
