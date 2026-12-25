import 'package:flutter/material.dart';
import '../internal/menu_look.dart';
import '../internal/select_field.dart';
import '../theme/hsl_color.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'badge.dart';
import 'dropdown_menu.dart';

/// An option representing a selectable version.
class RefractionVersionOption {
  /// The underlying value (e.g. 'v1.0.0').
  final String value;

  /// The human-readable label (e.g. 'v1.0.0 (Beta)').
  final String label;

  /// Whether this version is the latest one. If true, displays a 'Latest' badge.
  final bool isLatest;

  const RefractionVersionOption({
    required this.value,
    required this.label,
    this.isLatest = false,
  });
}

/// The look of a [RefractionVersionSelector], down to the pixel. What a field
/// leaves out comes from the theme's tokens.
class RefractionVersionSelectorStyle
    extends RefractionComponentStyle<RefractionVersionSelectorStyle>
    implements SelectFieldStyle {
  /// The fill of the field.
  @override
  final Color? background;

  /// The version chosen.
  @override
  final Color? foreground;

  /// The words shown while nothing is chosen.
  @override
  final Color? placeholderColor;

  /// The arrow at the end.
  @override
  final Color? iconColor;

  /// The outline.
  @override
  final Color? borderColor;

  /// The outline under the pointer. Defaults to [borderColor].
  @override
  final Color? hoverBorderColor;

  /// The ring while the field is open or has the keyboard's focus.
  @override
  final Color? focusRingColor;

  /// The width of the outline.
  @override
  final double? borderWidth;

  /// The corners.
  @override
  final BorderRadius? borderRadius;

  /// The least height.
  @override
  final double? height;

  /// The room inside the field.
  @override
  final EdgeInsetsGeometry? padding;

  /// The text, over the theme's body text.
  @override
  final TextStyle? textStyle;

  /// The shadows under the field.
  @override
  final List<BoxShadow>? shadow;

  /// The fill of the "Latest" badge.
  final Color? badgeBackground;

  /// The text of the "Latest" badge.
  final Color? badgeForeground;

  /// The corners of the "Latest" badge.
  final BorderRadius? badgeBorderRadius;

  /// The list, before the theme's menu style.
  @override
  final RefractionMenuStyle? menu;

  /// Creates a style. Everything is optional.
  const RefractionVersionSelectorStyle({
    this.background,
    this.foreground,
    this.placeholderColor,
    this.iconColor,
    this.borderColor,
    this.hoverBorderColor,
    this.focusRingColor,
    this.borderWidth,
    this.borderRadius,
    this.height,
    this.padding,
    this.textStyle,
    this.shadow,
    this.badgeBackground,
    this.badgeForeground,
    this.badgeBorderRadius,
    this.menu,
  });

  @override
  RefractionVersionSelectorStyle merge(RefractionVersionSelectorStyle? other) {
    if (other == null) return this;
    return RefractionVersionSelectorStyle(
      background: background ?? other.background,
      foreground: foreground ?? other.foreground,
      placeholderColor: placeholderColor ?? other.placeholderColor,
      iconColor: iconColor ?? other.iconColor,
      borderColor: borderColor ?? other.borderColor,
      hoverBorderColor:
          hoverBorderColor ?? borderColor ?? other.hoverBorderColor,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      height: height ?? other.height,
      padding: padding ?? other.padding,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      shadow: shadow ?? other.shadow,
      badgeBackground: badgeBackground ?? other.badgeBackground,
      badgeForeground: badgeForeground ?? other.badgeForeground,
      badgeBorderRadius: badgeBorderRadius ?? other.badgeBorderRadius,
      menu: menu?.merge(other.menu) ?? other.menu,
    );
  }
}

/// A field to choose one of the [versions] of something, with a "Latest" badge
/// beside the newest.
///
/// `RefractionVersionSelector` is the Flutter sibling of the `VersionSelector`
/// component from the React and Astro Refraction UI packages. It is as wide as
/// its text, or as the box it is in, and lines up with a `RefractionInput`
/// beside it. A press, Down, Up, Enter or Space opens the list; there the
/// arrows, Home and End move, Enter and Space choose, and Escape or a press
/// anywhere else closes it.
class RefractionVersionSelector extends StatelessWidget {
  /// The options exposed by the dropdown.
  final List<RefractionVersionOption> versions;

  /// The currently selected value, or `null` to show the [placeholder].
  final String? value;

  /// Called with the new value when the user picks a different option.
  final ValueChanged<String>? onChanged;

  /// Text shown when [value] is `null` or no matching version is found.
  final String placeholder;

  /// When `true`, the control is rendered with reduced opacity and ignores taps.
  final bool disabled;

  /// The look of this one selector, before the theme's own style.
  final RefractionVersionSelectorStyle? style;

  const RefractionVersionSelector({
    super.key,
    required this.versions,
    this.value,
    this.onChanged,
    this.placeholder = 'Select version...',
    this.disabled = false,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final look = RefractionComponentStyle.resolve(context, style);
    final chosen = versions
        .where((version) => value != null && version.value == value)
        .firstOrNull;
    Widget line(
      RefractionVersionOption version,
      Widget label, {
      bool active = false,
    }) => !version.isLatest
        ? label
        : Row(
            mainAxisSize: MainAxisSize.min,
            spacing: context.refractionTheme.spacingSm,
            children: [
              Flexible(child: label),
              _LatestBadge(look, active: active),
            ],
          );
    return SelectField(
      style: look,
      fills: false,
      dimmed: disabled,
      canOpen: !disabled,
      empty: chosen == null,
      choices: [
        for (final version in versions)
          SelectChoice(
            chosen: identical(version, chosen),
            onChosen: () => onChanged?.call(version.value),
            build: (active) => line(
              version,
              ChoiceLabel(version.label, chosen: identical(version, chosen)),
              active: active,
            ),
          ),
      ],
      child: chosen == null
          ? Text(placeholder)
          : line(chosen, Text(chosen.label)),
    );
  }
}

class _LatestBadge extends StatelessWidget {
  const _LatestBadge(this.style, {required this.active});

  final RefractionVersionSelectorStyle? style;

  /// Whether it is on the row that the pointer or the keyboard is on, and then
  /// has the ink of that row.
  final bool active;

  @override
  Widget build(BuildContext context) {
    final data = context.refractionTheme;
    final colors = data.colors;
    final menu = MenuLook.of(context, style?.menu);
    final fill =
        style?.badgeBackground ?? colors.primary.withValues(alpha: 0.08);
    return RefractionBadge(
      variant: RefractionBadgeVariant.secondary,
      style: RefractionBadgeStyle(
        background: fill,
        foreground:
            style?.badgeForeground ??
            (active
                ? menu.activeForeground
                // The theme's is made for the page; it must also be read on
                // its own tint, in the field and in the list.
                : ColorMath.readableOn(
                    colors.primaryText,
                    [
                      for (final surface in [
                        style?.background ?? colors.background,
                        menu.background,
                      ])
                        Color.alphaBlend(fill, surface),
                    ],
                    // A little to spare for what a screen rounds off.
                    minimum: ColorMath.textContrast + 0.1,
                  )),
        borderRadius: style?.badgeBorderRadius,
      ),
      child: const Text('Latest'),
    );
  }
}
