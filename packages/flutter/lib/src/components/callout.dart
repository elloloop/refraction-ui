import 'package:flutter/material.dart';

import '../internal/notice_panel.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// Visual tone for a [RefractionCallout].
enum RefractionCalloutVariant {
  /// A hint without a status, in the muted colors of the theme.
  standard,

  /// Indicates a successful operation.
  success,

  /// Indicates a non-blocking warning.
  warning,

  /// Indicates an error or destructive condition.
  error,

  /// Specific informational variant (often blue or brand color).
  info,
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

/// A stylized, prominent banner used for hints, warnings, or highlights.
///
/// Displays an icon that tells its [variant] without color, an optional
/// [title], a required [description], and an optional trailing [action].
class RefractionCallout extends StatelessWidget {
  /// Leading icon in place of the one of the [variant], and tinted like it.
  final Widget? icon;

  /// Whether there is an icon at all. Without one, say the status in words,
  /// because color alone does not tell it to everyone.
  final bool showIcon;

  /// Optional headline displayed in bold.
  final String? title;

  /// The main content of the callout.
  final String description;

  /// Color palette applied to the callout. Defaults to
  /// [RefractionCalloutVariant.standard].
  final RefractionCalloutVariant variant;

  /// Optional trailing widget, typically a button.
  final Widget? action;

  /// The look of this one callout, before the theme's own callout style.
  final RefractionCalloutStyle? style;

  /// Creates a [RefractionCallout].
  const RefractionCallout({
    super.key,
    this.icon,
    this.showIcon = true,
    this.title,
    required this.description,
    this.variant = RefractionCalloutVariant.standard,
    this.action,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final style = RefractionCalloutStyle.resolve(context, this.style, variant);
    final (look, defaultIcon) = switch (variant) {
      RefractionCalloutVariant.standard => (
        plainNotice(data),
        Icons.lightbulb_outline,
      ),
      RefractionCalloutVariant.success => (
        statusNotice(colors.success, colors.successText),
        Icons.check_circle_outline,
      ),
      RefractionCalloutVariant.warning => (
        statusNotice(colors.warning, colors.warningText),
        Icons.warning_amber_rounded,
      ),
      RefractionCalloutVariant.error => (
        statusNotice(colors.destructive, colors.destructiveText),
        Icons.cancel_outlined,
      ),
      RefractionCalloutVariant.info => (
        statusNotice(colors.info, colors.infoText),
        Icons.info_outline,
      ),
    };

    return Semantics(
      container: true,
      child: NoticePanel(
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
        iconSize: style?.iconSize,
        titleStyle: style?.titleStyle,
        descriptionStyle: style?.descriptionStyle,
        icon: showIcon ? icon ?? Icon(defaultIcon) : null,
        title: title,
        description: description,
        action: action,
      ),
    );
  }
}
