import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../internal/card_surface.dart';
import '../internal/corrected_style.dart';
import '../internal/even_grid.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';

/// The look of a [RefractionProgressDisplay]. What a field leaves out comes
/// from the theme's tokens; a text style is laid over the one they give.
class RefractionProgressDisplayStyle
    extends RefractionComponentStyle<RefractionProgressDisplayStyle> {
  /// The part that is done. Defaults to [RefractionColors.primary].
  final Color? color;

  /// The part that is left. Defaults to a tint of
  /// [RefractionColors.mutedForeground].
  final Color? trackColor;

  /// The label.
  final TextStyle? labelStyle;

  /// The height of a linear bar that is given no size. Defaults to 8.
  final double? height;

  /// The corners of a linear bar.
  final BorderRadius? borderRadius;

  /// The width and height of a circle that is given no size. Defaults to 48.
  final double? diameter;

  /// The look of single sizes, before the fields that hold for all, such as a
  /// [height] of 16 and a [diameter] of 80 for the largest.
  final Map<ProgressDisplaySize, RefractionProgressDisplayStyle> sizes;

  /// The width of the line of a circle. Defaults to 4.
  final double? strokeWidth;

  /// The room between the label and the bar or circle.
  final double? spacing;

  /// The time to the next value. Defaults to twice
  /// [RefractionThemeData.motionDuration], 300 milliseconds.
  final Duration? duration;

  /// Creates a style. Everything is optional.
  const RefractionProgressDisplayStyle({
    this.color,
    this.trackColor,
    this.labelStyle,
    this.height,
    this.borderRadius,
    this.diameter,
    this.sizes = const {},
    this.strokeWidth,
    this.spacing,
    this.duration,
  });

  @override
  RefractionProgressDisplayStyle merge(RefractionProgressDisplayStyle? other) {
    if (other == null) return this;
    return RefractionProgressDisplayStyle(
      color: color ?? other.color,
      trackColor: trackColor ?? other.trackColor,
      labelStyle: other.labelStyle?.merge(labelStyle) ?? labelStyle,
      height: height ?? other.height,
      borderRadius: borderRadius ?? other.borderRadius,
      diameter: diameter ?? other.diameter,
      sizes: {
        ...other.sizes,
        for (final MapEntry(:key, :value) in sizes.entries)
          key: value.merge(other.sizes[key]),
      },
      strokeWidth: strokeWidth ?? other.strokeWidth,
      spacing: spacing ?? other.spacing,
      duration: duration ?? other.duration,
    );
  }

  /// The style of a progress of [size]: the corrections for that size, then the
  /// fields that hold for every size.
  RefractionProgressDisplayStyle of(ProgressDisplaySize size) =>
      sizes[size]?.merge(this) ?? this;
}

/// The shape of a [RefractionProgressDisplay].
enum ProgressDisplayType {
  /// A bar, with its label above it.
  linear,

  /// A circle, with its label below it.
  circular,
}

/// The sizes of a [RefractionProgressDisplay].
enum ProgressDisplaySize {
  /// A bar 4 high, a circle of 32.
  sm,

  /// A bar 8 high, a circle of 48 (default).
  md,

  /// A bar 12 high, a circle of 64.
  lg,
}

/// How much of something is done, as a bar or a circle with a label.
///
/// ```dart
/// const RefractionProgressDisplay(value: 18, max: 25, label: 'Lessons')
/// ```
///
/// See also:
///
///  * [RefractionStatsGrid], the figures of the same page.
///  * [RefractionBadgeDisplay], badges that are earned on the way.
class RefractionProgressDisplay extends StatelessWidget {
  /// The part that is done, 0 to [max]. Values outside this range are clamped.
  final double value;

  /// Where it ends. Defaults to 100, so that [value] is a percentage.
  final double max;

  /// What this is the progress of: above a bar, below a circle.
  final String? label;

  /// What a screen reader calls it instead of [label].
  final String? semanticLabel;

  /// Drawn in the place of [label], where words alone are not enough. A screen
  /// reader says [semanticLabel] or [label] for it, and without both its own
  /// words.
  final Widget? labelChild;

  /// A bar or a circle. Defaults to a bar.
  final ProgressDisplayType type;

  /// How high the bar is, or how wide the circle. Defaults to
  /// [ProgressDisplaySize.md].
  final ProgressDisplaySize? size;

  /// The colour of the part that is done. Defaults to that of [style], and
  /// then to the theme's primary color.
  final Color? color;

  /// The look of this progress. What it leaves out comes from the
  /// [RefractionProgressDisplayStyle] of the theme, and then from its tokens.
  final RefractionProgressDisplayStyle? style;

  /// Creates a [RefractionProgressDisplay].
  const RefractionProgressDisplay({
    super.key,
    required this.value,
    this.max = 100,
    this.label,
    this.semanticLabel,
    this.labelChild,
    this.type = ProgressDisplayType.linear,
    this.size,
    this.color,
    this.style,
  });

  /// The round ends of a circle's line reach over it, and would close it before
  /// it is full.
  static const double _longestOpenLine = 0.96;

  ProgressDisplaySize get _size => size ?? ProgressDisplaySize.md;

  /// The height of the bar or the width of the circle.
  double _extent(BuildContext context) {
    final linear = type == ProgressDisplayType.linear;
    double? extent(RefractionProgressDisplayStyle? from) =>
        linear ? from?.height : from?.diameter;
    double? of(RefractionProgressDisplayStyle? from) =>
        extent(from?.sizes[_size]) ??
        // The plain fields are for one that is given no size.
        (_size == ProgressDisplaySize.md ? extent(from) : null);
    return of(style) ??
        of(
          context.refractionTheme
              .componentStyle<RefractionProgressDisplayStyle>(),
        ) ??
        switch (_size) {
          ProgressDisplaySize.sm => linear ? 4 : 32,
          ProgressDisplaySize.md => linear ? 8 : 48,
          ProgressDisplaySize.lg => linear ? 12 : 64,
        };
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final look = correctedStyle(context, style, (each) => each.of(_size));

    final linear = type == ProgressDisplayType.linear;
    final done = max > 0 ? value / max : 0.0;
    final fraction = done.isNaN ? 0.0 : done.clamp(0.0, 1.0);
    final said = '${(fraction * 100).round()}%';
    final trackColor =
        look?.trackColor ?? colors.mutedForeground.withValues(alpha: 0.2);
    final valueColor = AlwaysStoppedAnimation<Color>(
      color ?? look?.color ?? colors.primary,
    );

    final indicator = TweenAnimationBuilder<double>(
      tween: Tween(end: fraction),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : look?.duration ?? theme.motionDuration * 2,
      curve: Curves.easeOut,
      builder: (context, drawn, _) => linear
          ? LinearProgressIndicator(
              value: drawn,
              semanticsValue: said,
              backgroundColor: trackColor,
              valueColor: valueColor,
              minHeight: _extent(context),
              borderRadius:
                  look?.borderRadius ?? BorderRadius.circular(theme.radiusPill),
            )
          : SizedBox.square(
              dimension: _extent(context),
              child: CircularProgressIndicator(
                value: drawn < 1 ? math.min(drawn, _longestOpenLine) : drawn,
                semanticsValue: said,
                backgroundColor: trackColor,
                valueColor: valueColor,
                strokeWidth: look?.strokeWidth ?? 4,
                // The line stays inside the size of the circle.
                strokeAlign: CircularProgressIndicator.strokeAlignInside,
                // A round cap would leave a dot where nothing is done.
                strokeCap: drawn > 0 ? StrokeCap.round : StrokeCap.butt,
              ),
            ),
    );

    final labelStyle = theme.resolvedTypography.label
        .copyWith(color: colors.foreground, height: 1.375)
        .merge(look?.labelStyle);
    final align = linear ? null : TextAlign.center;
    final name = semanticLabel ?? label;
    final text = switch ((labelChild, label)) {
      (final child?, _) => DefaultTextStyle.merge(
        style: labelStyle,
        textAlign: align,
        child: ExcludeSemantics(excluding: name != null, child: child),
      ),
      (null, final label?) => Text(
        label,
        semanticsLabel: semanticLabel,
        textAlign: align,
        style: labelStyle,
      ),
      _ => null,
    };

    // The label and the progress are read as one.
    return MergeSemantics(
      child: Semantics(
        // A [Text] label says its own name.
        label: labelChild != null
            ? name
            : label == null
            ? semanticLabel
            : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: linear
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.center,
          spacing: look?.spacing ?? theme.spacingSm,
          children: linear ? [?text, indicator] : [indicator, ?text],
        ),
      ),
    );
  }
}

/// What a figure in a [RefractionStatsGrid] means.
enum RefractionStatColor {
  /// Nothing in particular.
  defaultColor,

  /// The one that matters most.
  primary,

  /// Something good.
  success,

  /// Something to watch.
  warning,

  /// Something bad.
  destructive,
}

/// One figure of a [RefractionStatsGrid].
@immutable
class RefractionStat {
  /// What the figure counts.
  final String label;

  /// The figure, as it is written: `'18'` or `'\$12.4k'`.
  final String value;

  /// An icon above the figure, or an emoji in a [Text]. A screen reader does
  /// not say it.
  final Widget? icon;

  /// What the figure means. Defaults to [RefractionStatColor.defaultColor].
  final RefractionStatColor color;

  /// Creates a figure.
  const RefractionStat({
    required this.label,
    required this.value,
    this.icon,
    this.color = RefractionStatColor.defaultColor,
  });
}

/// The look of a [RefractionStatsGrid]. What a field leaves out comes from the
/// theme's tokens; a text style is laid over the one they give.
class RefractionStatsGridStyle
    extends RefractionComponentStyle<RefractionStatsGridStyle> {
  /// The room between the cards. Defaults to 16.
  final double? gap;

  /// The least width of a card, before fewer stand in a row. Defaults to 112.
  final double? minCardWidth;

  /// The fill of every card. Without it a card has the theme's, or a tint of
  /// the color of its figure.
  final Color? background;

  /// The figure and the icon. Without it they have the color of the figure.
  final Color? foreground;

  /// The outline of a card.
  final Color? borderColor;

  /// The shadows under a card.
  final List<BoxShadow>? shadow;

  /// Corrections for the cards of single colors, such as another [background]
  /// where a figure is something bad. They win over the fields beside them.
  final Map<RefractionStatColor, RefractionStatsGridStyle> colors;

  /// The width of a card's outline. `0` draws none.
  final double? borderWidth;

  /// The corners of a card.
  final BorderRadius? borderRadius;

  /// The room inside a card.
  final EdgeInsetsGeometry? padding;

  /// The size of the icon. Defaults to 24.
  final double? iconSize;

  /// The figure. Its color is [foreground].
  final TextStyle? valueStyle;

  /// The label under the figure.
  final TextStyle? labelStyle;

  /// Creates a style. Everything is optional.
  const RefractionStatsGridStyle({
    this.gap,
    this.minCardWidth,
    this.background,
    this.foreground,
    this.borderColor,
    this.shadow,
    this.colors = const {},
    this.borderWidth,
    this.borderRadius,
    this.padding,
    this.iconSize,
    this.valueStyle,
    this.labelStyle,
  });

  @override
  RefractionStatsGridStyle merge(RefractionStatsGridStyle? other) {
    if (other == null) return this;
    return RefractionStatsGridStyle(
      gap: gap ?? other.gap,
      minCardWidth: minCardWidth ?? other.minCardWidth,
      background: background ?? other.background,
      foreground: foreground ?? other.foreground,
      borderColor: borderColor ?? other.borderColor,
      shadow: shadow ?? other.shadow,
      colors: {
        ...other.colors,
        for (final MapEntry(:key, :value) in colors.entries)
          key: value.merge(other.colors[key]),
      },
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      padding: padding ?? other.padding,
      iconSize: iconSize ?? other.iconSize,
      valueStyle: other.valueStyle?.merge(valueStyle) ?? valueStyle,
      labelStyle: other.labelStyle?.merge(labelStyle) ?? labelStyle,
    );
  }

  /// The style of the card of a figure of [color].
  RefractionStatsGridStyle of(RefractionStatColor color) =>
      colors[color]?.merge(this) ?? this;
}

/// The figures that show how far someone has got, each in a card.
///
/// ```dart
/// const RefractionStatsGrid(
///   stats: [
///     RefractionStat(
///       label: 'Lessons done',
///       value: '18',
///       color: RefractionStatColor.primary,
///     ),
///     RefractionStat(label: 'Right answers', value: '94%'),
///   ],
/// )
/// ```
///
/// `RefractionStatGrid` is the one for the claims of a landing page: large
/// figures without a card.
class RefractionStatsGrid extends StatelessWidget {
  /// The figures.
  final List<RefractionStat> stats;

  /// The most that stand in a row; fewer do where a card would get too narrow.
  /// Defaults to 3.
  final int columns;

  /// What a screen reader calls the figures together.
  final String semanticLabel;

  /// The look of this grid. What it leaves out comes from the
  /// [RefractionStatsGridStyle] of the theme, and then from its tokens.
  final RefractionStatsGridStyle? style;

  /// Creates a grid of figures.
  const RefractionStatsGrid({
    super.key,
    required this.stats,
    this.columns = 3,
    this.semanticLabel = 'Progress statistics',
    this.style,
  }) : assert(columns > 0, 'columns must be at least 1');

  @override
  Widget build(BuildContext context) {
    final data = context.refractionTheme;
    final look = RefractionComponentStyle.resolve(context, style);
    final gap = look?.gap ?? data.spacingLg;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      // A region has a name.
      role: semanticLabel.isEmpty ? null : SemanticsRole.region,
      label: semanticLabel,
      child: EvenGrid(
        columns: columns,
        minWidth: look?.minCardWidth ?? 112,
        columnGap: gap,
        rowGap: gap,
        children: [for (final stat in stats) _card(context, stat)],
      ),
    );
  }

  Widget _card(BuildContext context, RefractionStat stat) {
    final data = context.refractionTheme;
    final look = correctedStyle(context, style, (each) => each.of(stat.color));
    final colors = data.colors;
    final type = data.resolvedTypography;
    final (tint, words) = switch (stat.color) {
      RefractionStatColor.defaultColor => (null, colors.cardForeground),
      RefractionStatColor.primary => (colors.primary, colors.primaryText),
      RefractionStatColor.success => (colors.success, colors.successText),
      RefractionStatColor.warning => (colors.warning, colors.warningText),
      RefractionStatColor.destructive => (
        colors.destructiveText,
        colors.destructiveText,
      ),
    };
    final value = type.title.apply(fontSizeFactor: 1.2);

    // A figure and its label are read as one.
    return MergeSemantics(
      child: _ProgressCard(
        padding: look?.padding,
        decoration: cardSurface(
          data,
          background:
              look?.background ??
              // Opaque, or its own shadow would show through it.
              (tint == null
                  ? null
                  : Color.alphaBlend(
                      tint.withValues(alpha: 0.06),
                      colors.background,
                    )),
          borderColor:
              look?.borderColor ??
              (tint == null ? null : words.withValues(alpha: 0.2)),
          borderWidth: look?.borderWidth ?? data.lineWidth,
          borderRadius: look?.borderRadius,
          shadow: look?.shadow,
        ),
        icon: stat.icon,
        iconSize: look?.iconSize ?? 24,
        iconColor: look?.foreground ?? words,
        children: [
          Text(
            stat.value,
            textAlign: TextAlign.center,
            style: value
                .copyWith(
                  height: 1.25,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.025 * (value.fontSize ?? 24),
                  fontFeatures: const [FontFeature.tabularFigures()],
                )
                .merge(look?.valueStyle)
                .copyWith(color: look?.foreground ?? words),
          ),
          Text(
            stat.label,
            textAlign: TextAlign.center,
            style: type.body
                .copyWith(height: 1.375, color: colors.mutedForeground)
                .merge(look?.labelStyle),
          ),
        ],
      ),
    );
  }
}

/// One badge of a [RefractionBadgeDisplay].
@immutable
class RefractionProgressBadge {
  /// The name of the badge.
  final String name;

  /// What the badge is for, which a screen reader says after its name.
  final String? description;

  /// Its icon, or an emoji in a [Text]. A screen reader does not say it.
  final Widget icon;

  /// Whether it has been earned.
  final bool isUnlocked;

  /// Creates a badge.
  const RefractionProgressBadge({
    required this.name,
    this.description,
    required this.icon,
    required this.isUnlocked,
  });
}

/// The look of a [RefractionBadgeDisplay]. What a field leaves out comes from
/// the theme's tokens; a text style is laid over the one they give.
class RefractionBadgeDisplayStyle
    extends RefractionComponentStyle<RefractionBadgeDisplayStyle> {
  /// The room between the badges. Defaults to 16.
  final double? gap;

  /// The least width of a badge, before fewer stand in a row. Defaults to 96.
  final double? minBadgeWidth;

  /// The fill of a badge that has been earned.
  final Color? background;

  /// The words and the icon of a badge that has been earned.
  final Color? foreground;

  /// The outline of a badge that has been earned.
  final Color? borderColor;

  /// The shadows under a badge that has been earned.
  final List<BoxShadow>? shadow;

  /// The fill of a badge still to be earned, none unless you set it.
  final Color? lockedBackground;

  /// The words and the icon of a badge still to be earned.
  final Color? lockedForeground;

  /// The outline of a badge still to be earned.
  final Color? lockedBorderColor;

  /// The shadows under a badge still to be earned, none unless you set them.
  final List<BoxShadow>? lockedShadow;

  /// How much of the icon of a locked badge shows. Defaults to 0.5.
  final double? lockedIconOpacity;

  /// The width of a badge's outline. `0` draws none.
  final double? borderWidth;

  /// The corners of a badge.
  final BorderRadius? borderRadius;

  /// The room inside a badge.
  final EdgeInsetsGeometry? padding;

  /// The size of the icon. Defaults to 30.
  final double? iconSize;

  /// The name of a badge. Its color is that of the badge.
  final TextStyle? nameStyle;

  /// The word under the name of a locked badge. Its color is that of the badge.
  final TextStyle? statusStyle;

  /// Creates a style. Everything is optional.
  const RefractionBadgeDisplayStyle({
    this.gap,
    this.minBadgeWidth,
    this.background,
    this.foreground,
    this.borderColor,
    this.shadow,
    this.lockedBackground,
    this.lockedForeground,
    this.lockedBorderColor,
    this.lockedShadow,
    this.lockedIconOpacity,
    this.borderWidth,
    this.borderRadius,
    this.padding,
    this.iconSize,
    this.nameStyle,
    this.statusStyle,
  });

  @override
  RefractionBadgeDisplayStyle merge(RefractionBadgeDisplayStyle? other) {
    if (other == null) return this;
    return RefractionBadgeDisplayStyle(
      gap: gap ?? other.gap,
      minBadgeWidth: minBadgeWidth ?? other.minBadgeWidth,
      background: background ?? other.background,
      foreground: foreground ?? other.foreground,
      borderColor: borderColor ?? other.borderColor,
      shadow: shadow ?? other.shadow,
      lockedBackground: lockedBackground ?? other.lockedBackground,
      lockedForeground: lockedForeground ?? other.lockedForeground,
      lockedBorderColor: lockedBorderColor ?? other.lockedBorderColor,
      lockedShadow: lockedShadow ?? other.lockedShadow,
      lockedIconOpacity: lockedIconOpacity ?? other.lockedIconOpacity,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      padding: padding ?? other.padding,
      iconSize: iconSize ?? other.iconSize,
      nameStyle: other.nameStyle?.merge(nameStyle) ?? nameStyle,
      statusStyle: other.statusStyle?.merge(statusStyle) ?? statusStyle,
    );
  }
}

/// Badges to earn. One still to be earned is faded and says so in words.
///
/// ```dart
/// const RefractionBadgeDisplay(
///   badges: [
///     RefractionProgressBadge(
///       name: 'First week',
///       description: 'Learned on seven days in a row',
///       icon: Text('🔥'),
///       isUnlocked: true,
///     ),
///   ],
/// )
/// ```
class RefractionBadgeDisplay extends StatelessWidget {
  /// The badges.
  final List<RefractionProgressBadge> badges;

  /// The most that stand in a row; fewer do where a badge would get too narrow.
  /// Defaults to 4.
  final int columns;

  /// The word under a badge still to be earned. Defaults to "Locked".
  final String lockedLabel;

  /// What a screen reader calls the badges together.
  final String? semanticLabel;

  /// The look of these badges. What it leaves out comes from the
  /// [RefractionBadgeDisplayStyle] of the theme, and then from its tokens.
  final RefractionBadgeDisplayStyle? style;

  /// Creates a list of badges.
  const RefractionBadgeDisplay({
    super.key,
    required this.badges,
    this.columns = 4,
    this.lockedLabel = 'Locked',
    this.semanticLabel,
    this.style,
  }) : assert(columns > 0, 'columns must be at least 1');

  static const _greyscale = ColorFilter.matrix([
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0, 0, 0, 1, 0, //
  ]);

  @override
  Widget build(BuildContext context) {
    final data = context.refractionTheme;
    final look = RefractionComponentStyle.resolve(context, style);
    final gap = look?.gap ?? data.spacingLg;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.list,
      // Read in the order of the list also from right to left.
      textDirection: Directionality.of(context),
      label: semanticLabel,
      child: EvenGrid(
        columns: columns,
        minWidth: look?.minBadgeWidth ?? 96,
        columnGap: gap,
        rowGap: gap,
        children: [for (final badge in badges) _badge(data, look, badge)],
      ),
    );
  }

  Widget _badge(
    RefractionThemeData data,
    RefractionBadgeDisplayStyle? look,
    RefractionProgressBadge badge,
  ) {
    final colors = data.colors;
    final type = data.resolvedTypography;
    final open = badge.isUnlocked;
    final words = open
        ? look?.foreground ?? colors.cardForeground
        : look?.lockedForeground ?? colors.mutedForeground;
    final about = switch (badge.description) {
      final description? => '${badge.name}: $description',
      null => badge.name,
    };

    return Semantics(
      container: true,
      role: SemanticsRole.listItem,
      label: open ? about : '$about (${lockedLabel.toLowerCase()})',
      excludeSemantics: true,
      child: _ProgressCard(
        padding: look?.padding,
        decoration: cardSurface(
          data,
          background: open
              ? look?.background
              : look?.lockedBackground ?? Colors.transparent,
          borderColor: open ? look?.borderColor : look?.lockedBorderColor,
          borderWidth: look?.borderWidth ?? data.lineWidth,
          borderRadius: look?.borderRadius,
          shadow: open ? look?.shadow : look?.lockedShadow ?? const [],
        ),
        // Only the icon fades: the words stay readable.
        icon: open
            ? badge.icon
            : Opacity(
                opacity: look?.lockedIconOpacity ?? 0.5,
                child: ColorFiltered(
                  colorFilter: _greyscale,
                  child: badge.icon,
                ),
              ),
        iconSize: look?.iconSize ?? 30,
        iconColor: words,
        children: [
          Text(
            badge.name,
            textAlign: TextAlign.center,
            style: type.body
                .copyWith(height: 1.375, fontWeight: FontWeight.w500)
                .merge(look?.nameStyle)
                .copyWith(color: words),
          ),
          if (!open)
            Text(
              lockedLabel,
              textAlign: TextAlign.center,
              style: type.caption
                  .copyWith(height: 1.375)
                  .merge(look?.statusStyle)
                  .copyWith(color: words),
            ),
        ],
      ),
    );
  }
}

/// A card with an icon over its words, all in the middle.
class _ProgressCard extends StatelessWidget {
  final EdgeInsetsGeometry? padding;
  final BoxDecoration decoration;
  final Widget? icon;
  final double iconSize;
  final Color iconColor;
  final List<Widget> children;

  const _ProgressCard({
    required this.padding,
    required this.decoration,
    required this.icon,
    required this.iconSize,
    required this.iconColor,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final data = context.refractionTheme;
    return Container(
      padding:
          padding ??
          EdgeInsets.symmetric(
            horizontal: data.cardPadding / 2,
            vertical: data.cardPadding / 1.5,
          ),
      decoration: decoration,
      child: Column(
        spacing: data.spacingXs,
        children: [
          if (icon case final icon?)
            Padding(
              padding: EdgeInsets.only(bottom: data.spacingXs),
              child: ExcludeSemantics(
                child: IconTheme.merge(
                  data: IconThemeData(size: iconSize, color: iconColor),
                  child: DefaultTextStyle(
                    style: data.textStyle.copyWith(
                      fontSize: iconSize,
                      height: 1,
                      color: iconColor,
                    ),
                    child: icon,
                  ),
                ),
              ),
            ),
          ...children,
        ],
      ),
    );
  }
}
