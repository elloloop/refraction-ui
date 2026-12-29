import 'package:flutter/material.dart';

import '../internal/at_least_wide.dart';
import '../internal/card_surface.dart';
import '../internal/corrected_style.dart';
import '../internal/overlay_surface.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'button.dart';

/// Tone that tints the [RefractionEmptyState] icon chip.
///
/// Mirrors the React/Astro `EmptyState` tones. [neutral] uses the theme's
/// muted palette; the other tones are a tint of the theme's status color, with
/// the icon in the shade of it that reads on both light and dark surfaces.
enum RefractionEmptyStateTone {
  /// Muted, palette-derived chip.
  neutral,

  /// Chip in the theme's success color.
  success,

  /// Chip in the theme's warning color.
  warning,

  /// Chip in the theme's destructive color.
  danger,
}

/// The look of a [RefractionEmptyState], down to the pixel.
///
/// What a field leaves out comes from the theme's tokens. [tones] corrects
/// single tones, and wins over the fields beside it.
class RefractionEmptyStateStyle
    extends RefractionComponentStyle<RefractionEmptyStateStyle> {
  /// The fill of a bordered one.
  final Color? background;

  /// The outline of a bordered one.
  final Color? borderColor;

  /// The width of that outline.
  final double? borderWidth;

  /// The corners of a bordered one.
  final BorderRadius? borderRadius;

  /// The shadow of a bordered one. There is none by default.
  final List<BoxShadow>? shadow;

  /// The room around the content.
  final EdgeInsetsGeometry? padding;

  /// The fill of the chip around the icon.
  final Color? iconBackground;

  /// The icon.
  final Color? iconColor;

  /// The size of the icon.
  final double? iconSize;

  /// The width and height of the chip around the icon.
  final double? chipSize;

  /// The corners of the chip. It is a circle by default.
  final BorderRadius? chipRadius;

  /// The room between the chip and the title.
  final double? iconGap;

  /// The title.
  final Color? foreground;

  /// The title, on top of the theme's title text. Its color is [foreground].
  final TextStyle? titleStyle;

  /// The text under the title.
  final Color? descriptionColor;

  /// The text under the title, on top of the theme's body text. Its color is
  /// [descriptionColor].
  final TextStyle? descriptionStyle;

  /// The room between the title and the text under it.
  final double? descriptionGap;

  /// The widest a line of that text gets.
  final double? descriptionWidth;

  /// The room between the text and the actions.
  final double? actionsGap;

  /// Corrections for single tones, such as the chip of the
  /// [RefractionEmptyStateTone.success] ones.
  final Map<RefractionEmptyStateTone, RefractionEmptyStateStyle> tones;

  /// Creates a style. Everything is optional.
  const RefractionEmptyStateStyle({
    this.background,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.shadow,
    this.padding,
    this.iconBackground,
    this.iconColor,
    this.iconSize,
    this.chipSize,
    this.chipRadius,
    this.iconGap,
    this.foreground,
    this.titleStyle,
    this.descriptionColor,
    this.descriptionStyle,
    this.descriptionGap,
    this.descriptionWidth,
    this.actionsGap,
    this.tones = const {},
  });

  /// The style of one empty state: its tone's corrections, then the fields that
  /// hold for every one.
  RefractionEmptyStateStyle of(RefractionEmptyStateTone tone) =>
      tones[tone]?.merge(this) ?? this;

  @override
  RefractionEmptyStateStyle merge(RefractionEmptyStateStyle? other) {
    if (other == null) return this;
    return RefractionEmptyStateStyle(
      background: background ?? other.background,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      shadow: shadow ?? other.shadow,
      padding: padding ?? other.padding,
      iconBackground: iconBackground ?? other.iconBackground,
      iconColor: iconColor ?? other.iconColor,
      iconSize: iconSize ?? other.iconSize,
      chipSize: chipSize ?? other.chipSize,
      chipRadius: chipRadius ?? other.chipRadius,
      iconGap: iconGap ?? other.iconGap,
      foreground: foreground ?? other.foreground,
      titleStyle: other.titleStyle?.merge(titleStyle) ?? titleStyle,
      descriptionColor: descriptionColor ?? other.descriptionColor,
      descriptionStyle:
          other.descriptionStyle?.merge(descriptionStyle) ?? descriptionStyle,
      descriptionGap: descriptionGap ?? other.descriptionGap,
      descriptionWidth: descriptionWidth ?? other.descriptionWidth,
      actionsGap: actionsGap ?? other.actionsGap,
      tones: tones.isEmpty ? other.tones : tones,
    );
  }
}

/// A centered column for empty / zero-result states and inline confirmations.
///
/// Renders an optional tone-tinted icon chip, a [title], optional
/// [description], and an optional [actions] row. It is as wide as what it is
/// in, and the lines of the title are about as long as each other. Pass [bordered] to wrap the
/// content in a card surface. Mirrors the React/Astro `EmptyState`.
///
/// ```dart
/// RefractionEmptyState(
///   icon: const Icon(Icons.inbox_outlined),
///   title: const Text('No messages'),
///   description: const Text('When you get one, it shows up here.'),
///   actions: [RefractionButton(onPressed: refresh, child: const Text('Refresh'))],
/// )
/// ```
class RefractionEmptyState extends StatelessWidget {
  /// Optional icon rendered inside the tone-tinted chip. A screen reader skips
  /// it.
  final Widget? icon;

  /// Tone that tints the icon chip. Defaults to
  /// [RefractionEmptyStateTone.neutral].
  final RefractionEmptyStateTone tone;

  /// Primary heading.
  final Widget title;

  /// The level of the [title] for a screen reader, from 1 to 6. Defaults to 3;
  /// pick the one that fits the outline of the page.
  final int headingLevel;

  /// Optional supporting copy.
  final Widget? description;

  /// Optional action row, centered under the description.
  final List<Widget>? actions;

  /// When true, wraps the content in a bordered card surface.
  final bool bordered;

  /// The look of this one, before the theme's own empty state style.
  final RefractionEmptyStateStyle? style;

  /// Creates a [RefractionEmptyState].
  const RefractionEmptyState({
    super.key,
    this.icon,
    this.tone = RefractionEmptyStateTone.neutral,
    required this.title,
    this.headingLevel = 3,
    this.description,
    this.actions,
    this.bordered = false,
    this.style,
  }) : assert(
         headingLevel >= 1 && headingLevel <= 6,
         'headingLevel must be from 1 to 6',
       );

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final style = correctedStyle(context, this.style, (s) => s.of(tone));
    final colors = data.colors;
    final type = data.resolvedTypography;
    final (chip, iconColor) = switch (tone) {
      RefractionEmptyStateTone.neutral => (
        colors.muted,
        colors.mutedForeground,
      ),
      RefractionEmptyStateTone.success => (
        colors.success.withValues(alpha: 0.08),
        colors.successText,
      ),
      RefractionEmptyStateTone.warning => (
        colors.warning.withValues(alpha: 0.08),
        colors.warningText,
      ),
      RefractionEmptyStateTone.danger => (
        colors.destructiveText.withValues(alpha: 0.08),
        colors.destructiveText,
      ),
    };
    final chipSize = style?.chipSize ?? 48;

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          ExcludeSemantics(
            child: Container(
              width: chipSize,
              height: chipSize,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: style?.iconBackground ?? chip,
                borderRadius:
                    style?.chipRadius ?? BorderRadius.circular(data.radiusPill),
              ),
              child: IconTheme.merge(
                data: IconThemeData(
                  color: style?.iconColor ?? iconColor,
                  size: style?.iconSize ?? 24,
                ),
                child: icon!,
              ),
            ),
          ),
          SizedBox(height: style?.iconGap ?? data.spacingLg),
        ],
        Semantics(
          container: true,
          header: true,
          headingLevel: headingLevel,
          child: DefaultTextStyle.merge(
            textAlign: TextAlign.center,
            style: type.title
                .apply(fontSizeFactor: 0.9)
                .merge(style?.titleStyle)
                .copyWith(color: style?.foreground ?? colors.foreground),
            child: BalancedLines(child: title),
          ),
        ),
        if (description != null) ...[
          SizedBox(height: style?.descriptionGap ?? data.spacingXs),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: style?.descriptionWidth ?? 416,
            ),
            child: DefaultTextStyle.merge(
              textAlign: TextAlign.center,
              style: type.body
                  .merge(style?.descriptionStyle)
                  .copyWith(
                    color: style?.descriptionColor ?? colors.mutedForeground,
                  ),
              child: description!,
            ),
          ),
        ],
        if (actions != null && actions!.isNotEmpty) ...[
          SizedBox(height: style?.actionsGap ?? 20),
          // A screen reader takes the buttons in the order the reader sees
          // them, also where only this part of the app reads right to left.
          Semantics(
            container: true,
            explicitChildNodes: true,
            textDirection: Directionality.of(context),
            child: Wrap(
              spacing: data.spacingSm,
              runSpacing: data.spacingSm,
              alignment: WrapAlignment.center,
              children: [
                for (final action in actions!)
                  // Ours fills the width it is offered; here it is as wide as
                  // its text.
                  action is RefractionButton
                      ? IntrinsicWidth(child: action)
                      : action,
              ],
            ),
          ),
        ],
      ],
    );

    return FillWidth(
      child: Container(
        padding:
            style?.padding ??
            EdgeInsets.symmetric(horizontal: data.spacingXl, vertical: 40),
        decoration: bordered
            ? cardSurface(
                data,
                background: style?.background,
                borderColor: style?.borderColor,
                borderWidth: style?.borderWidth ?? data.lineWidth,
                borderRadius: style?.borderRadius,
                shadow: style?.shadow ?? const [],
              )
            : null,
        child: content,
      ),
    );
  }
}

/// A thin preset of [RefractionEmptyState] with [bordered] defaulting to
/// `true`, for inline confirmation states (e.g. "Check your email").
///
/// Mirrors the React `ConfirmationCard`.
class RefractionConfirmationCard extends StatelessWidget {
  /// Optional icon rendered inside the tone-tinted chip.
  final Widget? icon;

  /// Tone that tints the icon chip.
  final RefractionEmptyStateTone tone;

  /// Primary heading.
  final Widget title;

  /// The level of the [title] for a screen reader, from 1 to 6. Defaults to 3.
  final int headingLevel;

  /// Optional supporting copy.
  final Widget? description;

  /// Optional action row.
  final List<Widget>? actions;

  /// When true (the default), wraps the content in a bordered card surface.
  final bool bordered;

  /// The look of this one, before the theme's own empty state style.
  final RefractionEmptyStateStyle? style;

  /// Creates a [RefractionConfirmationCard].
  const RefractionConfirmationCard({
    super.key,
    this.icon,
    this.tone = RefractionEmptyStateTone.neutral,
    required this.title,
    this.headingLevel = 3,
    this.description,
    this.actions,
    this.bordered = true,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    return RefractionEmptyState(
      icon: icon,
      tone: tone,
      title: title,
      headingLevel: headingLevel,
      description: description,
      actions: actions,
      bordered: bordered,
      style: style,
    );
  }
}
