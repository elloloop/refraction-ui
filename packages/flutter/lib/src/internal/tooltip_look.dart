import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../components/placement.dart';
import '../components/tooltip.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'place_beside.dart';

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

  double get _borderWidth => _style?.borderWidth ?? 0;

  BoxDecoration get decoration => BoxDecoration(
    color: _style?.background ?? _theme.colors.primary,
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
      const EdgeInsets.symmetric(horizontal: 10, vertical: 6);

  BoxConstraints get constraints =>
      BoxConstraints(maxWidth: _style?.maxWidth ?? 320);

  Color get foreground =>
      _style?.textStyle?.color ??
      _style?.foreground ??
      _theme.colors.primaryForeground;

  TextStyle get textStyle => _theme.resolvedTypography.caption
      .copyWith(color: foreground, fontWeight: FontWeight.w500, height: 4 / 3)
      .merge(_style?.textStyle);

  /// How long a tooltip takes to appear.
  Duration get duration =>
      _style?.duration ?? const Duration(milliseconds: 150);

  /// The gap between a tooltip and its child.
  static const double gap = 6;

  /// Where a tooltip goes: on [side] of the child, [gap] from its edge, on
  /// another side when only there is room, and inside the window. A style's
  /// vertical offset is counted from the middle of the child instead.
  Offset place(
    TooltipPositionContext position, {
    RefractionPlacement side = RefractionPlacement.top,
    TextDirection direction = TextDirection.ltr,
    double gap = gap,
  }) {
    final fromMiddle = _style?.verticalOffset;
    final size = fromMiddle == null
        ? position.targetSize
        : Size(position.targetSize.width, fromMiddle * 2);
    return placeBeside(
      trigger: Rect.fromCenter(
        center: position.target,
        width: size.width,
        height: size.height,
      ),
      size: position.tooltipSize,
      window: (Offset.zero & position.overlaySize).deflate(windowMargin),
      side: side,
      direction: direction,
      gap: fromMiddle == null ? gap : 0,
    ).at;
  }
}
