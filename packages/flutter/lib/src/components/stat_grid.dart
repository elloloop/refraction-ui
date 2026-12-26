import 'package:flutter/material.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The look of a [RefractionStatGrid]. What a field leaves out comes from the
/// theme's tokens; a text style is laid over the one they give.
class RefractionStatGridStyle
    extends RefractionComponentStyle<RefractionStatGridStyle> {
  /// The value. Its color defaults to [RefractionColors.primaryText].
  final TextStyle? valueStyle;

  /// The label. Its color defaults to [RefractionColors.mutedForeground].
  final TextStyle? labelStyle;

  /// The room between items. Defaults to 32.
  final double? gap;

  /// The room between a value and its label.
  final double? spacing;

  /// Creates a style. Everything is optional.
  const RefractionStatGridStyle({
    this.valueStyle,
    this.labelStyle,
    this.gap,
    this.spacing,
  });

  @override
  RefractionStatGridStyle merge(RefractionStatGridStyle? other) {
    if (other == null) return this;
    return RefractionStatGridStyle(
      valueStyle: other.valueStyle?.merge(valueStyle) ?? valueStyle,
      labelStyle: other.labelStyle?.merge(labelStyle) ?? labelStyle,
      gap: gap ?? other.gap,
      spacing: spacing ?? other.spacing,
    );
  }
}

/// Data structure representing a single stat item in the [RefractionStatGrid].
class RefractionStatGridItem {
  /// The primary value displayed prominently.
  final Widget value;

  /// The descriptive label shown below the value.
  final Widget label;

  /// Creates a [RefractionStatGridItem].
  const RefractionStatGridItem({required this.value, required this.label});
}

/// RefractionStatGrid — a marketing-style grid of stat callouts.
///
/// Each item shows a large bold value and a small muted label. The grid
/// automatically computes the column count from the number of items, or you can
/// override it with [columns].
///
/// Mirrors the react-stat-grid / astro-stat-grid equivalents.
class RefractionStatGrid extends StatelessWidget {
  /// The stat items to display in the grid.
  final List<RefractionStatGridItem> items;

  /// Number of columns. Defaults to auto calculation based on item count.
  final int? columns;

  /// Spacing between items. Defaults to that of [style], and then to 32.
  final double? gap;

  /// The look of this grid. What it leaves out comes from the
  /// [RefractionStatGridStyle] of the theme, and then from its tokens.
  final RefractionStatGridStyle? style;

  /// Creates a [RefractionStatGrid].
  const RefractionStatGrid({
    super.key,
    required this.items,
    this.columns,
    this.gap,
    this.style,
  });

  /// Below this width the items stand under one another.
  static const double _narrow = 600;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final themed = theme.componentStyle<RefractionStatGridStyle>();
    final look = style?.merge(themed) ?? themed;
    final type = theme.resolvedTypography;
    final gap = this.gap ?? look?.gap ?? 32;

    final valueStyle = type.headline
        .copyWith(
          color: theme.colors.primaryText,
          fontFeatures: const [FontFeature.tabularFigures()],
        )
        .merge(look?.valueStyle);
    final labelStyle = type.body
        .copyWith(color: theme.colors.mutedForeground)
        .merge(look?.labelStyle);

    // A value and its label are read as one.
    Widget stat(RefractionStatGridItem item) => MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: look?.spacing ?? theme.spacingXs,
        children: [
          DefaultTextStyle(style: valueStyle, child: item.value),
          DefaultTextStyle(style: labelStyle, child: item.label),
        ],
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final wanted = columns ?? items.length.clamp(1, 3);
        final count = constraints.maxWidth < _narrow ? 1 : wanted;
        return Column(
          mainAxisSize: MainAxisSize.min,
          spacing: gap,
          children: [
            for (var start = 0; start < items.length; start += count)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: gap,
                children: [
                  for (var i = start; i < start + count; i++)
                    Expanded(
                      child: i < items.length
                          ? stat(items[i])
                          : const SizedBox.shrink(),
                    ),
                ],
              ),
          ],
        );
      },
    );
  }
}
