import 'package:flutter/rendering.dart';

/// A grid whose last row stands in the middle where it is not full.
class CentredLastRow extends SliverGridDelegateWithFixedCrossAxisCount {
  /// How many tiles the grid has.
  final int count;

  const CentredLastRow({
    required this.count,
    required super.crossAxisCount,
    super.crossAxisSpacing,
    super.mainAxisSpacing,
    super.childAspectRatio,
  });

  @override
  SliverGridLayout getLayout(SliverConstraints constraints) {
    final layout = super.getLayout(constraints);
    final last = count % crossAxisCount;
    if (last == 0) return layout;
    final tile =
        (constraints.crossAxisExtent -
            crossAxisSpacing * (crossAxisCount - 1)) /
        crossAxisCount;
    final shift = (crossAxisCount - last) * (tile + crossAxisSpacing) / 2;
    return _Shifted(
      layout,
      from: count - last,
      by: axisDirectionIsReversed(constraints.crossAxisDirection)
          ? -shift
          : shift,
    );
  }

  @override
  bool shouldRelayout(CentredLastRow oldDelegate) =>
      oldDelegate.count != count || super.shouldRelayout(oldDelegate);
}

/// [layout] with the tiles from number [from] on moved across.
class _Shifted extends SliverGridLayout {
  final SliverGridLayout layout;
  final int from;
  final double by;

  const _Shifted(this.layout, {required this.from, required this.by});

  @override
  double computeMaxScrollOffset(int childCount) =>
      layout.computeMaxScrollOffset(childCount);

  @override
  int getMinChildIndexForScrollOffset(double scrollOffset) =>
      layout.getMinChildIndexForScrollOffset(scrollOffset);

  @override
  int getMaxChildIndexForScrollOffset(double scrollOffset) =>
      layout.getMaxChildIndexForScrollOffset(scrollOffset);

  @override
  SliverGridGeometry getGeometryForChildIndex(int index) {
    final at = layout.getGeometryForChildIndex(index);
    if (index < from) return at;
    return SliverGridGeometry(
      scrollOffset: at.scrollOffset,
      crossAxisOffset: at.crossAxisOffset + by,
      mainAxisExtent: at.mainAxisExtent,
      crossAxisExtent: at.crossAxisExtent,
    );
  }
}
