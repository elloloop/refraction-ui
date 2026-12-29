import 'package:flutter/material.dart';

import '../internal/notice_panel.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../internal/line_icons.dart';

/// Visual tone for a [RefractionAlert].
///
/// Selects the color palette — background, foreground, border — applied to
/// the alert. See [RefractionAlert] for typical usage.
enum RefractionAlertVariant {
  /// A notice without a status, in the muted colors of the theme.
  ///
  /// Best for general announcements that do not imply success or failure.
  standard,

  /// Indicates an error or destructive condition.
  ///
  /// A tint of [RefractionColors.destructive] with words in
  /// [RefractionColors.destructiveText]. Use for failures, deletions, or other
  /// negative outcomes the user should not miss.
  destructive,

  /// Indicates a non-blocking warning the user should consider.
  ///
  /// A tint of [RefractionColors.warning] with words in
  /// [RefractionColors.warningText]. Use for cautions, deprecations, or
  /// "are you sure?" notices that are not yet errors.
  warning,

  /// Indicates a successful operation.
  ///
  /// A tint of [RefractionColors.success] with words in
  /// [RefractionColors.successText]. Use to confirm a completed action.
  success,

  /// Something to know that is neither good nor bad.
  ///
  /// A tint of [RefractionColors.info] with words in
  /// [RefractionColors.infoText].
  info,
}

/// The look of an [RefractionAlert], down to the pixel.
///
/// What a field leaves out comes from the theme's tokens. [variants] corrects
/// single variants, and wins over the fields beside it.
class RefractionAlertStyle
    extends RefractionComponentStyle<RefractionAlertStyle> {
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
  final Map<RefractionAlertVariant, RefractionAlertStyle> variants;

  /// Creates a style. Everything is optional.
  const RefractionAlertStyle({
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
  RefractionAlertStyle merge(RefractionAlertStyle? other) {
    if (other == null) return this;
    return RefractionAlertStyle(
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

  /// The style of one alert: its variant's corrections, then the fields that
  /// hold for every one.
  RefractionAlertStyle of(RefractionAlertVariant variant) =>
      variants[variant]?.merge(this) ?? this;

  /// The style of one alert in [context], with [own] before the theme's.
  static RefractionAlertStyle? resolve(
    BuildContext context,
    RefractionAlertStyle? own,
    RefractionAlertVariant variant,
  ) {
    final themed = RefractionTheme.of(
      context,
    ).data.componentStyle<RefractionAlertStyle>()?.of(variant);
    return own?.of(variant).merge(themed) ?? themed;
  }
}

/// A prominent banner for surfacing status, warnings, or errors.
///
/// Displays a [title], a [description] or both, and an optional
/// trailing [action] widget. The [variant] selects the color palette and, for a
/// status, the icon that tells it without color; see [RefractionAlertVariant]
/// for guidance.
///
/// It looks like a `RefractionCallout`, and a screen reader says it when it
/// appears, whatever its variant. In React and Astro it is a `Callout` with
/// `role="alert"`.
///
/// ```dart
/// RefractionAlert(
///   title: 'Could not save changes',
///   description: 'Please check your network connection and retry.',
///   variant: RefractionAlertVariant.destructive,
/// )
/// ```
///
/// See also `RefractionCallout` (`callout.dart`) for a block that belongs to the
/// content around it, and is read where it stands.
class RefractionAlert extends StatelessWidget {
  /// Leading icon in place of the one of the [variant], and tinted like it.
  /// [RefractionAlertVariant.standard] has none of its own.
  final Widget? icon;

  /// Whether there is an icon at all. Without one, say the status in words,
  /// because color alone does not tell it to everyone.
  final bool showIcon;

  /// Headline displayed in bold; the primary message.
  final String? title;

  /// The level of the [title] as a heading for a screen reader, from 1 to 6.
  /// Defaults to 5; pick the one that fits the outline of the page.
  final int headingLevel;

  /// Optional secondary line of supporting text.
  final String? description;

  /// The supporting text as a widget, in place of [description]: words with a
  /// link in them, or a list. Text in it is in the color of the [variant],
  /// unless the style gives a description color.
  final Widget? child;

  /// Color palette applied to the banner. Defaults to
  /// [RefractionAlertVariant.standard].
  final RefractionAlertVariant variant;

  /// Optional trailing widget — typically an action button such as
  /// `Retry` or `Dismiss`. It goes below the text where the two do not fit side
  /// by side.
  final Widget? action;

  /// The look of this one alert, before the theme's own alert style.
  final RefractionAlertStyle? style;

  /// Creates a [RefractionAlert].
  ///
  /// It takes a [title], a [description] or a [child], or a title with one of
  /// them.
  const RefractionAlert({
    super.key,
    this.icon,
    this.showIcon = true,
    this.title,
    this.headingLevel = 5,
    this.description,
    this.variant = RefractionAlertVariant.standard,
    this.action,
    this.style,
    this.child,
  }) : assert(
         title != null || description != null || child != null,
         'An alert needs a title, a description or a child',
       ),
       assert(
         headingLevel >= 1 && headingLevel <= 6,
         'headingLevel must be from 1 to 6',
       ),
       assert(
         description == null || child == null,
         'An alert has a description or a child, not both',
       );

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final colors = data.colors;
    final style = RefractionAlertStyle.resolve(context, this.style, variant);
    final (look, defaultIcon) = switch (variant) {
      RefractionAlertVariant.standard => (plainNotice(data), null),
      RefractionAlertVariant.destructive => (
        statusNotice(colors.destructiveText, colors.destructiveText),
        const RefractionIcon(RefractionIcons.errorCircle),
      ),
      RefractionAlertVariant.warning => (
        statusNotice(colors.warning, colors.warningText),
        const RefractionIcon(RefractionIcons.warningTriangle),
      ),
      RefractionAlertVariant.success => (
        statusNotice(colors.success, colors.successText),
        const RefractionIcon(RefractionIcons.successCircle),
      ),
      RefractionAlertVariant.info => (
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
      announced: true,
      headingLevel: headingLevel,
      icon: showIcon ? icon ?? defaultIcon : null,
      title: title,
      description: description,
      action: action,
      child: child,
    );
  }
}
