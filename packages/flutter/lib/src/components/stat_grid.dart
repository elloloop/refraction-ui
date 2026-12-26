import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../internal/card_surface.dart';
import '../internal/even_grid.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// Whether the value of a stat is good or bad news. It sets its color.
enum RefractionStatTone {
  /// Neither.
  standard,

  /// Good news, in the theme's success color.
  positive,

  /// Bad news, in the theme's destructive color.
  negative,

  /// Something to look at, in the theme's warning color.
  caution,
}

/// What the stats of a [RefractionStatGrid] stand on.
enum RefractionStatGridVariant {
  /// Large figures on the page.
  plain,

  /// A card for each figure.
  card,
}

/// Which comes first in a stat of a [RefractionStatGrid].
enum RefractionStatGridLayout {
  /// The value, and its label below it.
  valueFirst,

  /// The label, and its value below it: the usual order on a dashboard.
  labelFirst,
}

/// The look of a [RefractionStatGrid]. What a field leaves out comes from the
/// theme's tokens; a text style is laid over the one they give.
class RefractionStatGridStyle
    extends RefractionComponentStyle<RefractionStatGridStyle> {
  /// The value of a plain stat. Its color defaults to
  /// [RefractionColors.primaryText].
  final TextStyle? valueStyle;

  /// The value in a card. Its color defaults to
  /// [RefractionColors.cardForeground].
  final TextStyle? cardValueStyle;

  /// The value of each tone, on the page and in a card. What it leaves out is
  /// the theme's.
  final Map<RefractionStatTone, Color> valueColors;

  /// The label. Its color defaults to [RefractionColors.mutedForeground].
  final TextStyle? labelStyle;

  /// The line that explains the figure. Its color defaults to
  /// [RefractionColors.mutedForeground].
  final TextStyle? descriptionStyle;

  /// The room between plain stats. Defaults to 32.
  final double? gap;

  /// The room between cards. Defaults to 12.
  final double? cardGap;

  /// The room between a value, its label and its description.
  final double? itemGap;

  /// The least width of a stat. Where the columns would get narrower there are
  /// fewer of them. Defaults to 192.
  final double? itemWidth;

  /// The fill of a card.
  final Color? cardBackground;

  /// The outline of a card.
  final Color? cardBorderColor;

  /// The outline's width of a card. `0` draws none.
  final double? cardBorderWidth;

  /// The corners of a card.
  final BorderRadius? cardBorderRadius;

  /// The shadows under a card.
  final List<BoxShadow>? cardShadow;

  /// The room inside a card.
  final EdgeInsetsGeometry? cardPadding;

  /// Creates a style. Everything is optional.
  const RefractionStatGridStyle({
    this.valueStyle,
    this.cardValueStyle,
    this.valueColors = const {},
    this.labelStyle,
    this.descriptionStyle,
    this.gap,
    this.cardGap,
    this.itemGap,
    this.itemWidth,
    this.cardBackground,
    this.cardBorderColor,
    this.cardBorderWidth,
    this.cardBorderRadius,
    this.cardShadow,
    this.cardPadding,
  });

  @override
  RefractionStatGridStyle merge(RefractionStatGridStyle? other) {
    if (other == null) return this;
    return RefractionStatGridStyle(
      valueStyle: other.valueStyle?.merge(valueStyle) ?? valueStyle,
      cardValueStyle:
          other.cardValueStyle?.merge(cardValueStyle) ?? cardValueStyle,
      valueColors: valueColors.isEmpty ? other.valueColors : valueColors,
      labelStyle: other.labelStyle?.merge(labelStyle) ?? labelStyle,
      descriptionStyle:
          other.descriptionStyle?.merge(descriptionStyle) ?? descriptionStyle,
      gap: gap ?? other.gap,
      cardGap: cardGap ?? other.cardGap,
      itemGap: itemGap ?? other.itemGap,
      itemWidth: itemWidth ?? other.itemWidth,
      cardBackground: cardBackground ?? other.cardBackground,
      cardBorderColor: cardBorderColor ?? other.cardBorderColor,
      cardBorderWidth: cardBorderWidth ?? other.cardBorderWidth,
      cardBorderRadius: cardBorderRadius ?? other.cardBorderRadius,
      cardShadow: cardShadow ?? other.cardShadow,
      cardPadding: cardPadding ?? other.cardPadding,
    );
  }
}

/// One stat of a [RefractionStatGrid].
class RefractionStatGridItem {
  /// The figure.
  final Widget value;

  /// What the figure is of.
  final Widget label;

  /// A line that explains the figure: how it was counted, or what it was before.
  final Widget? description;

  /// Whether the figure is good or bad news.
  final RefractionStatTone tone;

  /// Creates a [RefractionStatGridItem].
  const RefractionStatGridItem({
    required this.value,
    required this.label,
    this.description,
    this.tone = RefractionStatTone.standard,
  });
}

/// Key figures side by side: large numbers on a landing page, or a row of cards
/// on a dashboard.
///
/// The number of columns follows the number of stats, up to three, unless
/// [columns] sets it. There are fewer where the stats would get narrower than
/// [RefractionStatGridStyle.itemWidth].
///
/// ```dart
/// RefractionStatGrid(
///   variant: RefractionStatGridVariant.card,
///   layout: RefractionStatGridLayout.labelFirst,
///   columns: RefractionStatGrid.auto,
///   items: const [
///     RefractionStatGridItem(
///       label: Text('Revenue'),
///       value: Text(r'$48.2k'),
///       description: Text('+12% vs last month'),
///       tone: RefractionStatTone.positive,
///     ),
///     RefractionStatGridItem(label: Text('Orders'), value: Text('1,284')),
///   ],
/// )
/// ```
///
/// Mirrors the `@refraction-ui/stat-grid` React component.
class RefractionStatGrid extends StatelessWidget {
  /// For [columns]: as many as fit, each at least
  /// [RefractionStatGridStyle.itemWidth] wide. A few stats then stay close to
  /// each other at the start.
  static const int auto = EvenGrid.asManyAsFit;

  /// The stats, in order.
  final List<RefractionStatGridItem> items;

  /// The most columns there are, or [auto]. Without it, one or two stats get a
  /// column each and more share three.
  final int? columns;

  /// What the stats stand on.
  final RefractionStatGridVariant variant;

  /// Which comes first in a stat, the value or its label.
  final RefractionStatGridLayout layout;

  /// The room between items. Defaults to that of [style], and then to 32, or to
  /// 12 between cards.
  final double? gap;

  /// What a screen reader calls the stats together.
  final String? semanticLabel;

  /// The look of this grid. What it leaves out comes from the
  /// [RefractionStatGridStyle] of the theme, and then from its tokens.
  final RefractionStatGridStyle? style;

  /// Creates a [RefractionStatGrid].
  const RefractionStatGrid({
    super.key,
    required this.items,
    this.columns,
    this.variant = RefractionStatGridVariant.plain,
    this.layout = RefractionStatGridLayout.valueFirst,
    this.gap,
    this.semanticLabel,
    this.style,
  });

  bool get _isCard => variant == RefractionStatGridVariant.card;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final look = RefractionComponentStyle.resolve(context, style);
    final gap =
        this.gap ??
        (_isCard ? look?.cardGap ?? theme.spacingMd : look?.gap ?? 32);

    return Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.list,
      label: semanticLabel,
      child: EvenGrid(
        columns: columns ?? items.length.clamp(1, 3),
        minWidth: look?.itemWidth ?? 192,
        columnGap: gap,
        rowGap: gap,
        // On the page nothing shows how high a stat is.
        sameHeight: _isCard,
        children: [for (final item in items) _stat(context, look, item)],
      ),
    );
  }

  /// The value's text, without its tone.
  TextStyle _valueStyle(BuildContext context, RefractionStatGridStyle? look) {
    final theme = context.refractionTheme;
    final headline = theme.resolvedTypography.headline.copyWith(
      color: _isCard ? theme.colors.cardForeground : theme.colors.primaryText,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    if (!_isCard) return headline.merge(look?.valueStyle);
    const smaller = 0.8;
    return headline
        .apply(
          fontSizeFactor: smaller,
          letterSpacingFactor: headline.letterSpacing == null ? 1 : smaller,
        )
        .merge(look?.cardValueStyle);
  }

  Widget _stat(
    BuildContext context,
    RefractionStatGridStyle? look,
    RefractionStatGridItem item,
  ) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final type = theme.resolvedTypography;
    final tone =
        look?.valueColors[item.tone] ??
        switch (item.tone) {
          RefractionStatTone.standard => null,
          RefractionStatTone.positive => colors.successText,
          RefractionStatTone.negative => colors.destructiveText,
          RefractionStatTone.caution => colors.warningText,
        };

    final value = DefaultTextStyle(
      style: _valueStyle(context, look).copyWith(color: tone),
      child: item.value,
    );
    final label = DefaultTextStyle(
      style: type.body
          .copyWith(color: colors.mutedForeground, height: 1.375)
          .merge(look?.labelStyle),
      child: item.label,
    );
    final labelFirst = layout == RefractionStatGridLayout.labelFirst;
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: look?.itemGap ?? theme.spacingXs,
      children: [
        if (labelFirst) label,
        value,
        if (!labelFirst) label,
        if (item.description case final description?)
          DefaultTextStyle(
            style: type.caption
                .copyWith(color: colors.mutedForeground, height: 1.375)
                .merge(look?.descriptionStyle),
            child: description,
          ),
      ],
    );

    // A figure and what it is of are read as one.
    return Semantics(
      container: true,
      role: SemanticsRole.listItem,
      child: _isCard
          ? Container(
              padding:
                  look?.cardPadding ?? EdgeInsets.all(theme.cardPadding / 1.5),
              decoration: cardSurface(
                theme,
                background: look?.cardBackground,
                borderColor: look?.cardBorderColor,
                borderWidth: look?.cardBorderWidth ?? theme.lineWidth,
                borderRadius: look?.cardBorderRadius,
                shadow: look?.cardShadow,
              ),
              child: words,
            )
          : words,
    );
  }
}
