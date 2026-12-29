import 'package:flutter/material.dart';
import '../internal/corrected_style.dart';
import '../internal/menu_look.dart';
import '../internal/select_field.dart';
import '../internal/select_size.dart';
import '../theme/hsl_color.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'badge.dart';
import 'dropdown_menu.dart';
import 'select.dart';

/// An option representing a selectable version.
class RefractionVersionOption {
  /// The underlying value (e.g. 'v1.0.0').
  final String value;

  /// The human-readable label (e.g. 'v1.0.0 (Beta)').
  final String label;

  /// Whether this version is the latest one, which has a badge.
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

  /// The outline and ring of an invalid field.
  final Color? invalidColor;

  /// The ring while the field is open or has the keyboard's focus.
  @override
  final Color? focusRingColor;

  /// The width of the outline.
  @override
  final double? borderWidth;

  /// The corners.
  @override
  final BorderRadius? borderRadius;

  /// The least height. Replaces the one of the size.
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

  /// How much shows of a field that is disabled, from 0 to 1.
  final double? disabledOpacity;

  /// What is different in a field of one size, before the other fields of this
  /// style.
  final Map<RefractionSelectSize, RefractionVersionSelectorStyle> sizes;

  /// Creates a style. Everything is optional.
  const RefractionVersionSelectorStyle({
    this.background,
    this.foreground,
    this.placeholderColor,
    this.iconColor,
    this.borderColor,
    this.hoverBorderColor,
    this.invalidColor,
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
    this.disabledOpacity,
    this.sizes = const {},
  });

  /// This style with what it says about [size].
  RefractionVersionSelectorStyle of(RefractionSelectSize size) =>
      sizes[size]?.merge(this) ?? this;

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
      invalidColor: invalidColor ?? other.invalidColor,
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
      disabledOpacity: disabledOpacity ?? other.disabledOpacity,
      sizes: sizes.isEmpty ? other.sizes : sizes,
    );
  }
}

/// A field to choose one of the [versions] of something, with a "Latest" badge
/// beside the newest.
///
/// Without a [value] it keeps the choice itself, from the [initialValue] on,
/// and [onChanged] only tells you of it.
///
/// `RefractionVersionSelector` is the Flutter sibling of the `VersionSelector`
/// component from the React and Astro Refraction UI packages. It is as wide as
/// its text, or as the box it is in, and lines up with a `RefractionInput`
/// beside it. A press, Down, Up, Enter or Space opens the list; there the
/// arrows, Home and End move, Enter and Space choose, and Escape or a press
/// anywhere else closes it.
class RefractionVersionSelector extends StatefulWidget {
  /// The options exposed by the dropdown.
  final List<RefractionVersionOption> versions;

  /// The currently selected value. Without it the field keeps the choice itself.
  final String? value;

  /// The version chosen at first, for a field that keeps the choice itself. Not
  /// together with [value].
  final String? initialValue;

  /// Called with the new value when the user picks a different option.
  final ValueChanged<String>? onChanged;

  /// Text shown while nothing is chosen, or no matching version is found.
  final String placeholder;

  /// What the badge of the newest version says.
  final String latestLabel;

  /// When `true`, the field is rendered with reduced opacity and ignores taps.
  final bool disabled;

  /// Whether the choice is wrong, or missing: the outline and the ring say so,
  /// and so does a screen reader. It is also while the `RefractionField` around
  /// it has an error.
  final bool invalid;

  /// What a screen reader calls the field, where no `RefractionField` around it
  /// has a label.
  final String semanticLabel;

  /// The height, which grows with larger text, and the least width. Without it
  /// the field has the usual ones.
  final RefractionSelectSize? size;

  /// The look of this one selector, before the theme's own style.
  final RefractionVersionSelectorStyle? style;

  const RefractionVersionSelector({
    super.key,
    required this.versions,
    this.value,
    this.initialValue,
    this.onChanged,
    this.placeholder = 'Select version...',
    this.latestLabel = 'Latest',
    this.disabled = false,
    this.invalid = false,
    this.semanticLabel = 'Version',
    this.size,
    this.style,
  }) : assert(
         value == null || initialValue == null,
         'A version selector has a value or an initialValue, not both.',
       );

  @override
  State<RefractionVersionSelector> createState() =>
      _RefractionVersionSelectorState();
}

class _RefractionVersionSelectorState extends State<RefractionVersionSelector> {
  late String? _own = widget.initialValue;

  @override
  void didUpdateWidget(RefractionVersionSelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Taken back from outside: nothing is chosen, whatever was chosen here.
    if (widget.value == null && oldWidget.value != null) _own = null;
  }

  void _choose(String chosen) {
    if (widget.value == null) setState(() => _own = chosen);
    widget.onChanged?.call(chosen);
  }

  @override
  Widget build(BuildContext context) {
    final versions = widget.versions;
    final value = widget.value ?? _own;
    final (height, text) = selectMeasures(context.refractionTheme, widget.size);
    final look = correctedStyle(
      context,
      widget.style,
      (style) => style.of(widget.size ?? RefractionSelectSize.defaultSize),
    );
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
              _LatestBadge(widget.latestLabel, look, active: active),
            ],
          );
    return SelectField(
      style: look,
      semanticLabel: widget.semanticLabel,
      semanticValue: chosen == null
          ? widget.placeholder
          : chosen.isLatest
          ? '${chosen.label}, ${widget.latestLabel}'
          : chosen.label,
      height: height,
      textStyle: text,
      fills: false,
      minWidth: switch (widget.size) {
        RefractionSelectSize.sm => 100,
        RefractionSelectSize.lg => 180,
        _ => 140,
      },
      dimmed: widget.disabled,
      disabledOpacity: look?.disabledOpacity,
      canOpen: !widget.disabled,
      invalid: widget.invalid,
      invalidColor: look?.invalidColor,
      maxListHeight: 240,
      empty: chosen == null,
      choices: [
        for (final version in versions)
          SelectChoice(
            chosen: identical(version, chosen),
            label: version.label,
            onChosen: () => _choose(version.value),
            build: (active) => line(
              version,
              ChoiceLabel(version.label, chosen: identical(version, chosen)),
              active: active,
            ),
          ),
      ],
      child: chosen == null
          ? Text(widget.placeholder)
          : line(chosen, Text(chosen.label)),
    );
  }
}

class _LatestBadge extends StatelessWidget {
  const _LatestBadge(this.label, this.style, {required this.active});

  final String label;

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
      child: Text(label),
    );
  }
}
