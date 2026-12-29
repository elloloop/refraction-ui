import 'package:flutter/material.dart';

import '../internal/notice_panel.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../internal/line_icons.dart';

/// Visual tone for a [RefractionCallout].
enum RefractionCalloutVariant {
  /// A hint without a status, in the muted colors of the theme.
  standard,

  /// Indicates a successful operation.
  success,

  /// Indicates a non-blocking warning.
  warning,

  /// Indicates an error or destructive condition.
  destructive,

  /// Specific informational variant (often blue or brand color).
  info;

  /// The old name of [destructive].
  @Deprecated('Use destructive')
  static const error = destructive;
}

/// The look of a [RefractionCallout], down to the pixel.
///
/// What a field leaves out comes from the theme's tokens. [variants] corrects
/// single variants, and wins over the fields beside it.
class RefractionCalloutStyle
    extends RefractionComponentStyle<RefractionCalloutStyle> {
  /// The fill.
  final Color? background;

  /// The icon and the title.
  final Color? foreground;

  /// The text under the title.
  final Color? descriptionColor;

  /// The outline.
  final Color? borderColor;

  /// The outline's width.
  final double? borderWidth;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The shadow. There is none by default.
  final List<BoxShadow>? shadow;

  /// The room around the content.
  final EdgeInsetsGeometry? padding;

  /// The room between the icon, the text and what follows it.
  final double? gap;

  /// The room between the title and the text under it.
  final double? titleGap;

  /// The size of the icon.
  final double? iconSize;

  /// The title, on top of the theme's body text. Its color is [foreground].
  final TextStyle? titleStyle;

  /// The text under the title, on top of the theme's body text. Its color is
  /// [descriptionColor].
  final TextStyle? descriptionStyle;

  /// Corrections for single variants.
  final Map<RefractionCalloutVariant, RefractionCalloutStyle> variants;

  /// Creates a style. Everything is optional.
  const RefractionCalloutStyle({
    this.background,
    this.foreground,
    this.descriptionColor,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.shadow,
    this.padding,
    this.gap,
    this.titleGap,
    this.iconSize,
    this.titleStyle,
    this.descriptionStyle,
    this.variants = const {},
  });

  @override
  RefractionCalloutStyle merge(RefractionCalloutStyle? other) {
    if (other == null) return this;
    return RefractionCalloutStyle(
      background: background ?? other.background,
      foreground: foreground ?? other.foreground,
      descriptionColor: descriptionColor ?? other.descriptionColor,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      shadow: shadow ?? other.shadow,
      padding: padding ?? other.padding,
      gap: gap ?? other.gap,
      titleGap: titleGap ?? other.titleGap,
      iconSize: iconSize ?? other.iconSize,
      titleStyle: other.titleStyle?.merge(titleStyle) ?? titleStyle,
      descriptionStyle:
          other.descriptionStyle?.merge(descriptionStyle) ?? descriptionStyle,
      variants: variants.isEmpty ? other.variants : variants,
    );
  }

  /// The style of one callout: its variant's corrections, then the fields that
  /// hold for every one.
  RefractionCalloutStyle of(RefractionCalloutVariant variant) =>
      variants[variant]?.merge(this) ?? this;

  /// The style of one callout in [context], with [own] before the theme's.
  static RefractionCalloutStyle? resolve(
    BuildContext context,
    RefractionCalloutStyle? own,
    RefractionCalloutVariant variant,
  ) {
    final themed = RefractionTheme.of(
      context,
    ).data.componentStyle<RefractionCalloutStyle>()?.of(variant);
    return own?.of(variant).merge(themed) ?? themed;
  }
}

/// A block for a hint, a warning or a highlight among other content.
///
/// It has a [title], a [description] or a [child], or a title with one of
/// them, and an optional [action]. The icon of a status tells it without color.
class RefractionCallout extends StatelessWidget {
  /// Leading icon in place of the one of the [variant], and tinted like it.
  /// [RefractionCalloutVariant.standard] has none of its own.
  final Widget? icon;

  /// Whether there is an icon at all. Without one, say the status in words,
  /// because color alone does not tell it to everyone.
  final bool showIcon;

  /// Optional headline displayed in bold.
  final String? title;

  /// The level of the [title] as a heading for a screen reader, from 1 to 6.
  /// Defaults to 5; pick the one that fits the outline of the page.
  final int headingLevel;

  /// The main content of the callout.
  final String? description;

  /// The main content as a widget, in place of [description]: words with a
  /// link in them, or a list. Text in it is in the color of the [variant],
  /// unless the style gives a description color.
  final Widget? child;

  /// Color palette applied to the callout. Defaults to
  /// [RefractionCalloutVariant.standard].
  final RefractionCalloutVariant variant;

  /// Optional trailing widget, typically a button. It goes below the text
  /// where the two do not fit side by side.
  final Widget? action;

  /// Whether a screen reader says the callout when it appears, title and text
  /// as one. Defaults to true for [RefractionCalloutVariant.destructive] alone.
  final bool? liveRegion;

  /// The look of this one callout, before the theme's own callout style.
  final RefractionCalloutStyle? style;

  /// Creates a [RefractionCallout].
  const RefractionCallout({
    super.key,
    this.icon,
    this.showIcon = true,
    this.title,
    this.headingLevel = 5,
    this.description,
    this.variant = RefractionCalloutVariant.standard,
    this.action,
    this.liveRegion,
    this.style,
    this.child,
  }) : assert(
         title != null || description != null || child != null,
         'A callout needs a title, a description or a child',
       ),
       assert(
         description == null || child == null,
         'A callout has a description or a child, not both',
       ),
       assert(
         headingLevel >= 1 && headingLevel <= 6,
         'headingLevel must be from 1 to 6',
       );

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final style = RefractionCalloutStyle.resolve(context, this.style, variant);
    final (look, defaultIcon) = switch (variant) {
      RefractionCalloutVariant.standard => (plainNotice(data), null),
      RefractionCalloutVariant.success => (
        statusNotice(colors.success, colors.successText),
        const RefractionIcon(RefractionIcons.successCircle),
      ),
      RefractionCalloutVariant.warning => (
        statusNotice(colors.warning, colors.warningText),
        const RefractionIcon(RefractionIcons.warningTriangle),
      ),
      RefractionCalloutVariant.destructive => (
        statusNotice(colors.destructiveText, colors.destructiveText),
        const RefractionIcon(RefractionIcons.errorCircle),
      ),
      RefractionCalloutVariant.info => (
        statusNotice(colors.info, colors.infoText),
        const RefractionIcon(RefractionIcons.infoCircle),
      ),
    };

    return NoticePanel(
      data: data,
      background: style?.background ?? look.background,
      foreground: style?.foreground ?? look.foreground,
      borderColor: style?.borderColor ?? look.border,
      descriptionColor: style?.descriptionColor,
      borderWidth: style?.borderWidth,
      borderRadius: style?.borderRadius,
      shadow: style?.shadow,
      padding: style?.padding,
      gap: style?.gap,
      titleGap: style?.titleGap,
      iconSize: style?.iconSize,
      titleStyle: style?.titleStyle,
      descriptionStyle: style?.descriptionStyle,
      announced: liveRegion ?? variant == RefractionCalloutVariant.destructive,
      headingLevel: headingLevel,
      icon: showIcon ? icon ?? defaultIcon : null,
      title: title,
      description: description,
      action: action,
      child: child,
    );
  }
}
