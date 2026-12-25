import 'package:flutter/material.dart';
import '../internal/button_colors.dart';
import '../internal/button_look.dart';
import '../internal/label_tooltip.dart';
import '../internal/pressable.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'button.dart';

/// How large a [RefractionIconButton] is drawn, unless the theme's control
/// heights or a [RefractionIconButtonStyle] say otherwise.
enum RefractionIconButtonSize {
  /// A 28 pixel square with a 14 pixel icon.
  xs(28, 14),

  /// A 32 pixel square with a 16 pixel icon.
  sm(32, 16),

  /// A 36 pixel square with a 16 pixel icon.
  md(36, 16);

  const RefractionIconButtonSize(this.dimension, this.iconSize);

  /// The width and height of the square.
  final double dimension;

  /// The size of the icon unless the button is given another.
  final double iconSize;
}

/// The look of a [RefractionIconButton], down to the pixel.
///
/// What a field leaves out comes from the theme's tokens. [sizes] corrects
/// single sizes, and wins over the fields beside it.
class RefractionIconButtonStyle
    extends RefractionComponentStyle<RefractionIconButtonStyle> {
  /// The fill, icon colour, outline, corners, focus ring and shadow of each
  /// variant. What it leaves out comes from the theme's [RefractionButtonStyle].
  /// Its height, padding and text are not read.
  final RefractionButtonStyle? button;

  /// The fill of a [RefractionButtonVariant.ghost] toggle that is on.
  final Color? pressedBackground;

  /// The icon of a [RefractionButtonVariant.ghost] toggle that is on.
  final Color? pressedForeground;

  /// The edge of a [RefractionButtonVariant.ghost] toggle that is on.
  final Color? pressedBorderColor;

  /// The width and height of the square.
  final double? dimension;

  /// The icon's size.
  final double? iconSize;

  /// Corrections for single sizes.
  final Map<RefractionIconButtonSize, RefractionIconButtonStyle> sizes;

  /// Creates a style. Everything is optional.
  const RefractionIconButtonStyle({
    this.button,
    this.pressedBackground,
    this.pressedForeground,
    this.pressedBorderColor,
    this.dimension,
    this.iconSize,
    this.sizes = const {},
  });

  @override
  RefractionIconButtonStyle merge(RefractionIconButtonStyle? other) {
    if (other == null) return this;
    return RefractionIconButtonStyle(
      button: button?.merge(other.button) ?? other.button,
      pressedBackground: pressedBackground ?? other.pressedBackground,
      pressedForeground: pressedForeground ?? other.pressedForeground,
      pressedBorderColor: pressedBorderColor ?? other.pressedBorderColor,
      dimension: dimension ?? other.dimension,
      iconSize: iconSize ?? other.iconSize,
      sizes: sizes.isEmpty ? other.sizes : sizes,
    );
  }

  /// The style of one button: its size's corrections, then the fields that hold
  /// for every size.
  RefractionIconButtonStyle of(RefractionIconButtonSize size) =>
      sizes[size]?.merge(this) ?? this;
}

/// A button that is only an icon, and always has a name.
///
/// [label] is what a screen reader says and what the tooltip shows, under a
/// mouse, on a long press and while the keyboard's focus is on the button. Give
/// [pressed] to make it a toggle.
///
/// The button takes at least [minTapTarget] in both directions, 44 pixels
/// unless told otherwise, so that a finger can hit it however small it is drawn.
///
/// ```dart
/// RefractionIconButton(
///   icon: const Icon(Icons.format_bold),
///   label: 'Bold',
///   pressed: isBold,
///   onPressed: toggleBold,
/// )
/// ```
///
/// See also:
///
///  * [RefractionButton], a button with text.
class RefractionIconButton extends StatelessWidget {
  /// The icon. An [Icon] takes its size and colour from the button.
  final Widget icon;

  /// The button's name: what a screen reader says, and the tooltip.
  final String label;

  /// What a press does. Without it the button is disabled.
  final VoidCallback? onPressed;

  /// The button's colours.
  final RefractionButtonVariant variant;

  /// How large the button is drawn.
  final RefractionIconButtonSize size;

  /// The icon's size. Defaults to the one of [size].
  final double? iconSize;

  /// The least width and height that answer to a press.
  final double minTapTarget;

  /// Whether a toggle is on. Leave it out for a button that is not a toggle.
  ///
  /// Only [RefractionButtonVariant.ghost] is drawn differently while on. For
  /// another look, change [variant] with the state.
  final bool? pressed;

  /// Whether [label] shows as a tooltip.
  final bool showTooltip;

  /// The look of this one button, before the theme's own icon button style.
  final RefractionIconButtonStyle? style;

  /// Creates a button that is only an icon.
  const RefractionIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.variant = RefractionButtonVariant.ghost,
    this.size = RefractionIconButtonSize.md,
    this.iconSize,
    this.minTapTarget = 44,
    this.pressed,
    this.showTooltip = true,
    this.style,
  }) : assert(label != '', 'an icon needs a label to have a name'),
       assert(iconSize == null || iconSize > 0, 'iconSize must be more than 0'),
       assert(minTapTarget >= 0, 'minTapTarget must not be negative');

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final own = style?.of(size);
    final themed = theme.componentStyle<RefractionIconButtonStyle>()?.of(size);
    final look = own?.merge(themed) ?? themed;
    var button = buttonLook(
      theme,
      [own?.button, themed?.button],
      variant,
      RefractionButtonSize.icon,
    );
    if (pressed == true && variant == RefractionButtonVariant.ghost) {
      // An edge as well as the fill: a button under the pointer has the same
      // fill, and colour is not the only sign of a toggle that is on.
      button = RefractionButtonStyle(
        background: look?.pressedBackground ?? theme.colors.accent,
        foreground: look?.pressedForeground ?? theme.colors.accentForeground,
        borderColor:
            look?.pressedBorderColor ??
            theme.colors.accentForeground.withValues(alpha: 0.2),
      ).merge(button);
    }
    final dimension =
        look?.dimension ??
        switch (size) {
          RefractionIconButtonSize.xs => theme.controlHeightSm - 4,
          RefractionIconButtonSize.sm => theme.controlHeightSm,
          RefractionIconButtonSize.md => theme.controlHeightMd,
        };
    final enabled = onPressed != null;

    return LabelTooltip(
      label: label,
      enabled: showTooltip && enabled,
      child: Pressable(
        onPressed: onPressed,
        builder: (context, hovered, focused) {
          final colors = buttonColors(
            variant,
            theme,
            hovered: hovered,
            enabled: enabled,
            style: button,
          );
          return Semantics(
            label: label,
            toggled: pressed,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: minTapTarget,
                minHeight: minTapTarget,
              ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: ButtonBox(
                  constraints: BoxConstraints.tightFor(
                    width: dimension,
                    height: dimension,
                  ),
                  focusRing: focused
                      ? button?.focusRingColor ?? theme.colors.ring
                      : null,
                  decoration: BoxDecoration(
                    color: colors.background,
                    borderRadius:
                        button?.borderRadius ??
                        BorderRadius.circular(theme.radiusMd),
                    boxShadow: button?.shadow,
                    border: colors.border == null
                        ? null
                        : Border.all(
                            color: colors.border!,
                            width: button?.borderWidth ?? theme.borderWidth,
                          ),
                  ),
                  child: Center(
                    child: ExcludeSemantics(
                      child: IconTheme.merge(
                        data: IconThemeData(
                          size: iconSize ?? look?.iconSize ?? size.iconSize,
                          color: colors.foreground,
                        ),
                        child: icon,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
