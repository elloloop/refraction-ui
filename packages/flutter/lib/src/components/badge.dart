import 'dart:ui' show SemanticsRole;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../internal/button_look.dart';
import '../internal/link_address.dart';
import '../internal/pressable.dart';
import '../internal/theme_measures.dart';
import '../internal/touch_area.dart';
import '../theme/hsl_color.dart';
import '../theme/refraction_colors.dart';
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
  /// for text and [RefractionColors.input] for the outline. Use when the
  /// surrounding surface is already colored.
  outline,

  /// Says that something went well or is on, using [RefractionColors.success].
  success,

  /// Asks for attention before something fails, using
  /// [RefractionColors.warning].
  warning,

  /// Stands out in the brand's second colour, [RefractionColors.tertiary],
  /// and says nothing about a status.
  tertiary,

  /// Says that something moves the right way, using
  /// [RefractionColors.positive].
  positive,

  /// Says that something may go wrong, using [RefractionColors.caution].
  caution,

  /// Says that something is finished, using [RefractionColors.done].
  done;

  /// Whether it says how something is, and not only what it is.
  bool get _isStatus => switch (this) {
    destructive || success || warning || positive || caution || done => true,
    primary || secondary || outline || tertiary => false,
  };

  /// The fill, the text and the outline.
  (Color, Color, Color?) _colorsIn(RefractionColors colors) => switch (this) {
    primary => (colors.primary, colors.primaryForeground, null),
    secondary => (colors.secondary, colors.secondaryForeground, null),
    destructive => (colors.destructive, colors.destructiveForeground, null),
    outline => (Colors.transparent, colors.foreground, colors.input),
    success => (colors.success, colors.successForeground, null),
    warning => (colors.warning, colors.warningForeground, null),
    tertiary => (colors.tertiary, colors.tertiaryForeground, null),
    positive => (colors.positive, colors.positiveForeground, null),
    caution => (colors.caution, colors.cautionForeground, null),
    done => (colors.done, ColorMath.onColor(colors.done), null),
  };
}

/// The size of a [RefractionBadge].
enum RefractionBadgeSize {
  /// 18 high, to stand beside a line of text.
  sm,

  /// 22 high. The default.
  md,
}

/// The look of a [RefractionBadge].
///
/// What a field leaves out comes from the theme's tokens. [variants] and
/// [sizes] correct single variants and sizes; a size wins over a variant, and
/// both win over the fields beside them.
class RefractionBadgeStyle
    extends RefractionComponentStyle<RefractionBadgeStyle> {
  /// The fill.
  final Color? background;

  /// The fill of a badge with an `onPressed` under the pointer. Defaults to a
  /// little less of [background].
  final Color? hoverBackground;

  /// The text and icons.
  final Color? foreground;

  /// The outline. A variant without one gets it when this is set.
  final Color? borderColor;

  /// The outline's width. Every variant keeps room for it, so that they are
  /// all the same size.
  final double? borderWidth;

  /// The ring around a badge that has the keyboard's focus.
  final Color? focusRingColor;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The room around the content.
  final EdgeInsetsGeometry? padding;

  /// The room between the icon and the [RefractionBadge.child].
  final double? gap;

  /// The text, on top of the theme's. Its color is [foreground].
  final TextStyle? textStyle;

  /// The shadows around the badge.
  final List<BoxShadow>? shadow;

  /// Corrections for single variants.
  final Map<RefractionBadgeVariant, RefractionBadgeStyle> variants;

  /// Corrections for single sizes.
  final Map<RefractionBadgeSize, RefractionBadgeStyle> sizes;

  /// Creates a style. Everything is optional.
  const RefractionBadgeStyle({
    this.background,
    this.hoverBackground,
    this.foreground,
    this.borderColor,
    this.borderWidth,
    this.focusRingColor,
    this.borderRadius,
    this.padding,
    this.gap,
    this.textStyle,
    this.shadow,
    this.variants = const {},
    this.sizes = const {},
  });

  @override
  RefractionBadgeStyle merge(RefractionBadgeStyle? other) {
    if (other == null) return this;
    return RefractionBadgeStyle(
      background: background ?? other.background,
      hoverBackground:
          hoverBackground ??
          (background == null ? other.hoverBackground : null),
      foreground: foreground ?? other.foreground,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      borderRadius: borderRadius ?? other.borderRadius,
      padding: padding ?? other.padding,
      gap: gap ?? other.gap,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      shadow: shadow ?? other.shadow,
      variants: variants.isEmpty ? other.variants : variants,
      sizes: sizes.isEmpty ? other.sizes : sizes,
    );
  }

  /// The style of one badge: its size's and variant's corrections, then the
  /// fields that hold for every badge.
  RefractionBadgeStyle of(
    RefractionBadgeVariant variant, [
    RefractionBadgeSize size = RefractionBadgeSize.md,
  ]) {
    final base = variants[variant]?.merge(this) ?? this;
    return sizes[size]?.merge(base) ?? base;
  }

  /// The style of one badge in [context], with [own] before the theme's.
  static RefractionBadgeStyle? resolve(
    BuildContext context,
    RefractionBadgeStyle? own,
    RefractionBadgeVariant variant, [
    RefractionBadgeSize size = RefractionBadgeSize.md,
  ]) {
    final themed = RefractionTheme.of(
      context,
    ).data.componentStyle<RefractionBadgeStyle>()?.of(variant, size);
    return own?.of(variant, size).merge(themed) ?? themed;
  }
}

/// A small pill-shaped label used to highlight status, count, or category.
///
/// Wraps an arbitrary [child] (typically a [Text]) in a rounded container
/// styled by [variant], in one of two [size]s.
///
/// ```dart
/// RefractionBadge(
///   variant: RefractionBadgeVariant.secondary,
///   child: Text('New'),
/// )
/// ```
///
/// With an [href] or an [onPressed] it is a link to what it is about:
///
/// ```dart
/// RefractionBadge(
///   variant: RefractionBadgeVariant.outline,
///   href: 'https://example.com/releases',
///   child: const Text('Release notes'),
/// )
/// ```
///
/// A badge that does something rather than lead somewhere says so with
/// `link: false`, and is then a button.
///
/// See also:
///
///  * [RefractionStatusBadge], with a dot or an icon in front of the words.
class RefractionBadge extends StatelessWidget {
  /// The widget displayed inside the badge — typically a short [Text].
  final Widget child;

  /// Color treatment applied to the badge. Defaults to
  /// [RefractionBadgeVariant.primary].
  final RefractionBadgeVariant variant;

  /// How large the badge is. Defaults to [RefractionBadgeSize.md].
  final RefractionBadgeSize size;

  /// A decorative icon in front of the [child]. It has the colour of the words.
  final Widget? icon;

  /// What a press does. The badge then answers the pointer and takes the
  /// keyboard's focus.
  final VoidCallback? onPressed;

  /// The address that the badge leads to. In a web page the browser follows
  /// it where there is no [onPressed]; elsewhere only [onPressed] can.
  final String? href;

  /// Whether a press leads somewhere else, so that a screen reader says "link",
  /// or does something here, so that it says "button". In a web page a badge
  /// without an [href] is a button either way.
  final bool link;

  /// Whether a screen reader says the words when they change. By default it
  /// does so for a variant that says how something is, such as
  /// [RefractionBadgeVariant.success]. A badge that can be pressed does not.
  final bool? announced;

  /// The look of this one badge. What it leaves out comes from the
  /// [RefractionBadgeStyle] of the theme, and then from its tokens.
  final RefractionBadgeStyle? style;

  /// Creates a [RefractionBadge] containing [child].
  const RefractionBadge({
    super.key,
    required this.child,
    this.variant = RefractionBadgeVariant.primary,
    this.size = RefractionBadgeSize.md,
    this.icon,
    this.onPressed,
    this.href,
    this.link = true,
    this.announced,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final address = linkAddress(href);
    if (onPressed == null && address == null) {
      if (!(announced ?? variant._isStatus)) return _pill(context);
      return Semantics(
        container: true,
        // A status is live by itself on the web, and refuses to be told so as
        // well; elsewhere the live region is what gets it announced.
        role: kIsWeb ? SemanticsRole.status : null,
        liveRegion: !kIsWeb,
        child: _pill(context),
      );
    }
    return TouchArea(
      child: Pressable(
        onPressed: onPressed,
        linkUrl: address,
        link: link || address != null,
        builder: (context, hovered, focused) =>
            _pill(context, hovered: hovered, focused: focused),
      ),
    );
  }

  Widget _pill(
    BuildContext context, {
    bool hovered = false,
    bool focused = false,
  }) {
    final theme = RefractionTheme.of(context).data;
    final style = RefractionBadgeStyle.resolve(
      context,
      this.style,
      variant,
      size,
    );
    final (fill, text, border) = variant._colorsIn(theme.colors);
    final foreground = style?.foreground ?? text;
    final small = size == RefractionBadgeSize.sm;
    final caption = theme.resolvedTypography.caption;
    final fontSize = (caption.fontSize ?? 12) * (small ? 11 / 12 : 1);
    final borderRadius =
        style?.borderRadius ?? BorderRadius.circular(theme.badgeRadius);

    var background = style?.background ?? fill;
    if (hovered) {
      background =
          style?.hoverBackground ??
          switch (variant) {
            RefractionBadgeVariant.outline when style?.background == null =>
              theme.colors.accent,
            RefractionBadgeVariant.secondary => background.withValues(
              alpha: background.a * 0.8,
            ),
            _ => background.withValues(alpha: background.a * 0.9),
          };
    }

    // The outline takes another pixel on each side.
    final padding =
        style?.padding ??
        EdgeInsets.symmetric(
          horizontal: theme.spacingXs * (small ? 1.75 : 2.25),
          vertical: small ? 0 : theme.spacingXs / 2,
        );
    final decoration = BoxDecoration(
      color: background,
      borderRadius: borderRadius,
      boxShadow: style?.shadow,
      border: Border.all(
        color: style?.borderColor ?? border ?? Colors.transparent,
        width: style?.borderWidth ?? theme.lineWidth,
      ),
    );
    final content = IconTheme.merge(
      data: IconThemeData(color: foreground),
      child: DefaultTextStyle(
        style: caption
            .copyWith(
              fontSize: fontSize,
              // A status is a step heavier than the other badges, for whoever
              // cannot tell its colour.
              fontWeight: variant._isStatus ? FontWeight.w600 : FontWeight.w500,
              height: 16 / fontSize,
            )
            .merge(style?.textStyle)
            .copyWith(color: foreground),
        child: icon == null
            ? child
            : Row(
                mainAxisSize: MainAxisSize.min,
                spacing: style?.gap ?? theme.spacingXs,
                children: [
                  ExcludeSemantics(
                    child: IconTheme.merge(
                      data: IconThemeData(size: theme.spacingMd),
                      child: icon!,
                    ),
                  ),
                  Flexible(child: child),
                ],
              ),
      ),
    );
    if (onPressed == null && linkAddress(href) == null) {
      return Container(
        padding: padding,
        decoration: decoration,
        child: content,
      );
    }
    return ButtonBox(
      padding: padding,
      decoration: decoration,
      focusRing: focused ? style?.focusRingColor ?? theme.colors.ring : null,
      child: content,
    );
  }
}
