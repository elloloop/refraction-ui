import 'package:flutter/material.dart';

import '../internal/even_grid.dart';
import '../theme/refraction_component_style.dart';

/// The measures of a [RefractionCardGrid]. What a field leaves out is the
/// package's own.
class RefractionCardGridStyle
    extends RefractionComponentStyle<RefractionCardGridStyle> {
  /// The room between the cards, side by side and below each other.
  final double? gap;

  /// How many cards stand side by side at most.
  final int? columns;

  /// A card never gets narrower than this; fewer stand side by side instead.
  final double? minCardWidth;

  /// Creates a style. Everything is optional.
  const RefractionCardGridStyle({this.gap, this.columns, this.minCardWidth});

  @override
  RefractionCardGridStyle merge(RefractionCardGridStyle? other) {
    if (other == null) return this;
    return RefractionCardGridStyle(
      gap: gap ?? other.gap,
      columns: columns ?? other.columns,
      minCardWidth: minCardWidth ?? other.minCardWidth,
    );
  }
}

/// Cards side by side, all as wide as each other: [columns] at most, and fewer
/// where they would get narrower than [minCardWidth].
///
/// The cards of a row are as high as the tallest one, so a [Spacer] in a card
/// pushes what is below it to the bottom. For that the grid asks each card for
/// its height first, which a [LayoutBuilder] cannot tell: give a grid with one
/// in its cards a [childAspectRatio].
///
/// ```dart
/// RefractionCardGrid(
///   columns: 2,
///   children: [
///     for (final plan in plans)
///       RefractionCard(
///         paddingSize: RefractionCardPadding.standard,
///         child: Text(plan.name),
///       ),
///   ],
/// )
/// ```
class RefractionCardGrid extends StatelessWidget {
  /// The widgets to display in the grid.
  final List<Widget> children;

  /// How many cards stand side by side at most. Defaults to the
  /// [RefractionCardGridStyle.columns] of the theme, and then to 3.
  final int? columns;

  /// The minimum width each card should have. Fewer cards than [columns] stand
  /// side by side where they would get narrower. Defaults to that of the style,
  /// and then to 224.
  final double? minCardWidth;

  /// The horizontal spacing between cards in a row. Defaults to the
  /// [RefractionCardGridStyle.gap] of the style, and then to 16.
  final double? crossAxisSpacing;

  /// The vertical spacing between rows of cards. Defaults to the
  /// [RefractionCardGridStyle.gap] of the style, and then to 16.
  final double? mainAxisSpacing;

  /// The width of a card divided by its height, for cards that are all equally
  /// high. Without it a row is as high as its tallest card.
  final double? childAspectRatio;

  /// Whether the grid is as high as its cards. A grid that is not scrolls by
  /// itself, and its cards are square without a [childAspectRatio].
  final bool shrinkWrap;

  /// How the grid scrolls by itself. By default it does not, as it is typically
  /// part of a page that does; with other physics its cards are square without
  /// a [childAspectRatio].
  final ScrollPhysics? physics;

  /// The measures of this grid, before the theme's own.
  final RefractionCardGridStyle? style;

  /// Creates a responsive grid of cards.
  const RefractionCardGrid({
    super.key,
    required this.children,
    this.columns,
    this.minCardWidth,
    this.crossAxisSpacing,
    this.mainAxisSpacing,
    this.childAspectRatio,
    this.shrinkWrap = true,
    this.physics = const NeverScrollableScrollPhysics(),
    this.style,
  }) : assert(columns == null || columns > 0, 'columns must be at least 1');

  @override
  Widget build(BuildContext context) {
    final look = RefractionComponentStyle.resolve(context, style);
    final columnGap = crossAxisSpacing ?? look?.gap ?? 16;
    final rowGap = mainAxisSpacing ?? look?.gap ?? 16;
    final most = columns ?? look?.columns ?? 3;
    final least = minCardWidth ?? look?.minCardWidth ?? 224;

    final scrolls = !shrinkWrap || physics is! NeverScrollableScrollPhysics;
    if (childAspectRatio == null && !scrolls) {
      return EvenGrid(
        columns: most,
        minWidth: least,
        columnGap: columnGap,
        rowGap: rowGap,
        children: children,
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) => GridView.builder(
        shrinkWrap: shrinkWrap,
        physics: physics,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columnsThatFit(
            constraints.maxWidth,
            columns: most,
            minWidth: least,
            gap: columnGap,
          ),
          crossAxisSpacing: columnGap,
          mainAxisSpacing: rowGap,
          childAspectRatio: childAspectRatio ?? 1,
        ),
        itemCount: children.length,
        itemBuilder: (context, index) => children[index],
      ),
    );
  }
}
