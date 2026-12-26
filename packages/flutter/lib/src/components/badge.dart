import 'package:flutter/material.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// Visual style for a [RefractionBadge].
enum RefractionBadgeVariant {
  /// High-emphasis badge using [RefractionColors.primary]. Use to highlight
  /// an active or featured state.
  primary,

  /// Lower-emphasis badge using [RefractionColors.secondary]. Use for
  /// neutral metadata such as tags.
  secondary,

  /// Indicates an error or destructive state, using
  /// [RefractionColors.destructive]. Use sparingly, for failures.
  destructive,

  /// Transparent badge with a border, using [RefractionColors.foreground]
  /// for text and [RefractionColors.border] for the outline. Use when the
  /// surrounding surface is already colored.
  outline,

  /// Says that something went well or is on, using [RefractionColors.success].
  success,

  /// Asks for attention before something fails, using
  /// [RefractionColors.warning].
  warning;

  /// Whether it says how something is, and not only what it is.
  bool get _isStatus => switch (this) {
    destructive || success || warning => true,
    primary || secondary || outline => false,
  };
}

/// The look of a [RefractionBadge].
///
/// What a field leaves out comes from the theme's tokens. [variants] correct
/// single variants and win over the fields beside them.
class RefractionBadgeStyle
    extends RefractionComponentStyle<RefractionBadgeStyle> {
  /// The fill.
  final Color? background;

  /// The text and icons.
  final Color? foreground;

  /// The outline. A variant without one gets it when this is set.
  final Color? borderColor;

  /// The outline's width. Every variant keeps room for it, so that they are
  /// all the same size.
  final double? borderWidth;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The room around the content.
  final EdgeInsetsGeometry? padding;

  /// The text, on top of the theme's. Its color is [foreground].
  final TextStyle? textStyle;

  /// Corrections for single variants.
  final Map<RefractionBadgeVariant, RefractionBadgeStyle> variants;

  /// Creates a style. Everything is optional.
  const RefractionBadgeStyle({
    this.background,
    this.foreground,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.padding,
    this.textStyle,
    this.variants = const {},
  });

  @override
  RefractionBadgeStyle merge(RefractionBadgeStyle? other) {
    if (other == null) return this;
    return RefractionBadgeStyle(
      background: background ?? other.background,
      foreground: foreground ?? other.foreground,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      padding: padding ?? other.padding,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      variants: variants.isEmpty ? other.variants : variants,
    );
  }

  /// The style of one badge: its variant's corrections, then the fields that
  /// hold for every badge.
  RefractionBadgeStyle of(RefractionBadgeVariant variant) =>
      variants[variant]?.merge(this) ?? this;

  /// The style of one badge in [context], with [own] before the theme's.
  static RefractionBadgeStyle? resolve(
    BuildContext context,
    RefractionBadgeStyle? own,
    RefractionBadgeVariant variant,
  ) {
    final themed = RefractionTheme.of(
      context,
    ).data.componentStyle<RefractionBadgeStyle>()?.of(variant);
    return own?.of(variant).merge(themed) ?? themed;
  }
}

/// A small pill-shaped label used to highlight status, count, or category.
///
/// Wraps an arbitrary [child] (typically a [Text]) in a rounded container
/// styled by [variant]. Mirrors the shadcn-ui `Badge` primitive shipped in
/// the React and Astro Refraction UI packages.
///
/// ```dart
/// RefractionBadge(
///   variant: RefractionBadgeVariant.secondary,
///   child: Text('New'),
/// )
/// ```
class RefractionBadge extends StatelessWidget {
  /// The widget displayed inside the badge — typically a short [Text].
  final Widget child;

  /// Color treatment applied to the badge. Defaults to
  /// [RefractionBadgeVariant.primary].
  final RefractionBadgeVariant variant;

  /// The look of this one badge. What it leaves out comes from the
  /// [RefractionBadgeStyle] of the theme, and then from its tokens.
  final RefractionBadgeStyle? style;

  /// Creates a [RefractionBadge] containing [child].
  const RefractionBadge({
    super.key,
    required this.child,
    this.variant = RefractionBadgeVariant.primary,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final theme = RefractionTheme.of(context).data;
    final colors = theme.colors;
    final style = RefractionBadgeStyle.resolve(context, this.style, variant);
    final (background, text, border) = switch (variant) {
      RefractionBadgeVariant.primary => (
        colors.primary,
        colors.primaryForeground,
        null,
      ),
      RefractionBadgeVariant.secondary => (
        colors.secondary,
        colors.secondaryForeground,
        null,
      ),
      RefractionBadgeVariant.destructive => (
        colors.destructive,
        colors.destructiveForeground,
        null,
      ),
      RefractionBadgeVariant.outline => (
        Colors.transparent,
        colors.foreground,
        colors.border,
      ),
      RefractionBadgeVariant.success => (
        colors.success,
        colors.successForeground,
        null,
      ),
      RefractionBadgeVariant.warning => (
        colors.warning,
        colors.warningForeground,
        null,
      ),
    };
    final foreground = style?.foreground ?? text;

    return Container(
      padding:
          style?.padding ??
          EdgeInsets.symmetric(
            horizontal: theme.spacingXs * 2.5,
            vertical: theme.spacingXs / 2,
          ),
      decoration: BoxDecoration(
        color: style?.background ?? background,
        borderRadius:
            style?.borderRadius ?? BorderRadius.circular(theme.radiusPill),
        border: Border.all(
          color: style?.borderColor ?? border ?? Colors.transparent,
          width: style?.borderWidth ?? theme.borderWidth,
        ),
      ),
      child: IconTheme.merge(
        data: IconThemeData(color: foreground),
        child: DefaultTextStyle(
          style: theme.resolvedTypography.caption
              .copyWith(
                // A status is a step heavier than the other badges, for
                // whoever cannot tell its colour.
                fontWeight: variant._isStatus
                    ? FontWeight.w600
                    : FontWeight.w500,
                height: 4 / 3,
              )
              .merge(style?.textStyle)
              .copyWith(color: foreground),
          child: child,
        ),
      ),
    );
  }
}
