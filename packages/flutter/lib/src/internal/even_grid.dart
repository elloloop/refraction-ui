import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// How many columns of at least [minWidth] stand side by side in [width], with
/// [gap] between them: [columns] at most, and always [least], however narrow
/// those get.
int columnsThatFit(
  double width, {
  required int columns,
  required double minWidth,
  required double gap,
  int least = 1,
}) {
  final most = math.max(1, columns);
  if (!width.isFinite || minWidth + gap <= 0) return most;
  return ((width + gap) / (minWidth + gap)).floor().clamp(
    math.min(math.max(1, least), most),
    most,
  );
}

/// Puts its children in rows, all as wide as each other: [columns] side by side
/// at most, and fewer where they would get narrower than [minWidth]. A row is as
/// high as its tallest child.
///
/// A layout builder could not do this: it has no size of its own, which a
/// dialog around it asks for.
class EvenGrid extends MultiChildRenderObjectWidget {
  /// The [columns] of a grid that has as many as fit: a few children then stay
  /// close to each other at the start, with room behind them.
  static const int asManyAsFit = 1 << 20;

  /// How many children stand side by side at most.
  final int columns;

  /// How many stand side by side in any case, even narrower than [minWidth].
  final int leastColumns;

  /// The least width of a child, where there is room for it.
  final double minWidth;

  /// The room between the columns.
  final double columnGap;

  /// The room between the rows.
  final double rowGap;

  /// Whether the children of a row are made as high as the tallest one. Each
  /// then has to know its height before it is laid out, which a layout builder
  /// does not.
  final bool sameHeight;

  const EvenGrid({
    super.key,
    required this.columns,
    this.leastColumns = 1,
    required this.minWidth,
    required this.columnGap,
    required this.rowGap,
    this.sameHeight = true,
    required super.children,
  });

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderEvenGrid(
    columns: columns,
    leastColumns: leastColumns,
    minWidth: minWidth,
    columnGap: columnGap,
    rowGap: rowGap,
    sameHeight: sameHeight,
    textDirection: Directionality.of(context),
  );

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderEvenGrid).update(
      columns: columns,
      leastColumns: leastColumns,
      minWidth: minWidth,
      columnGap: columnGap,
      rowGap: rowGap,
      sameHeight: sameHeight,
      textDirection: Directionality.of(context),
    );
  }
}

class _ParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderEvenGrid extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _ParentData> {
  _RenderEvenGrid({
    required int columns,
    required int leastColumns,
    required double minWidth,
    required double columnGap,
    required double rowGap,
    required bool sameHeight,
    required TextDirection textDirection,
  }) : _columns = columns,
       _leastColumns = leastColumns,
       _minWidth = minWidth,
       _columnGap = columnGap,
       _rowGap = rowGap,
       _sameHeight = sameHeight,
       _textDirection = textDirection;

  int _columns;
  int _leastColumns;
  double _minWidth;
  double _columnGap;
  double _rowGap;
  bool _sameHeight;
  TextDirection _textDirection;

  void update({
    required int columns,
    required int leastColumns,
    required double minWidth,
    required double columnGap,
    required double rowGap,
    required bool sameHeight,
    required TextDirection textDirection,
  }) {
    if (columns == _columns &&
        leastColumns == _leastColumns &&
        minWidth == _minWidth &&
        columnGap == _columnGap &&
        rowGap == _rowGap &&
        sameHeight == _sameHeight &&
        textDirection == _textDirection) {
      return;
    }
    _columns = columns;
    _leastColumns = leastColumns;
    _minWidth = minWidth;
    _columnGap = columnGap;
    _rowGap = rowGap;
    _sameHeight = sameHeight;
    _textDirection = textDirection;
    markNeedsLayout();
  }

  double _widest(double Function(RenderBox child) widthOf) =>
      getChildrenAsList().map(widthOf).fold(0, math.max);

  int _countIn(double width) => columnsThatFit(
    width,
    columns: _columns,
    minWidth: _minWidth,
    gap: _columnGap,
    least: _leastColumns,
  );

  /// The width of a child where [count] stand side by side.
  double _share(double width, int count) =>
      math.max(0, (width - _columnGap * (count - 1)) / count);

  Iterable<List<RenderBox>> _rows(int count) sync* {
    final children = getChildrenAsList();
    for (var start = 0; start < children.length; start += count) {
      yield children.sublist(start, math.min(start + count, children.length));
    }
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _ParentData) child.parentData = _ParentData();
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _widest((child) => child.getMinIntrinsicWidth(double.infinity));

  @override
  double computeMaxIntrinsicWidth(double height) {
    final count = math.min(_columns, childCount);
    return _widest((child) => child.getMaxIntrinsicWidth(double.infinity)) *
            count +
        _columnGap * math.max(0, count - 1);
  }

  double _heightFor(
    double width,
    double Function(RenderBox child, double width) heightOf,
  ) {
    final count = _countIn(width);
    final share = _share(width, count);
    var height = 0.0;
    for (final (index, row) in _rows(count).indexed) {
      if (index > 0) height += _rowGap;
      height += row.map((child) => heightOf(child, share)).fold(0, math.max);
    }
    return height;
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _heightFor(width, (child, width) => child.getMinIntrinsicHeight(width));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _heightFor(width, (child, width) => child.getMaxIntrinsicHeight(width));

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToFirstActualBaseline(baseline);

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _layout(constraints, ChildLayoutHelper.dryLayoutChild, place: false);

  @override
  void performLayout() {
    size = _layout(constraints, ChildLayoutHelper.layoutChild, place: true);
  }

  Size _layout(
    BoxConstraints constraints,
    Size Function(RenderBox child, BoxConstraints constraints) layoutChild, {
    required bool place,
  }) {
    final width = constraints.hasBoundedWidth
        ? constraints.maxWidth
        : getMaxIntrinsicWidth(double.infinity);
    final count = _countIn(width);
    final share = _share(width, count);
    final rtl = _textDirection == TextDirection.rtl;
    var y = 0.0;
    for (final (index, row) in _rows(count).indexed) {
      if (index > 0) y += _rowGap;
      final box = BoxConstraints.tightFor(
        width: share,
        height: _sameHeight
            ? row
                  .map((child) => child.getMaxIntrinsicHeight(share))
                  .fold<double>(0, math.max)
            : null,
      );
      var tallest = 0.0;
      for (final (column, child) in row.indexed) {
        tallest = math.max(tallest, layoutChild(child, box).height);
        if (!place) continue;
        final start = column * (share + _columnGap);
        (child.parentData! as _ParentData).offset = Offset(
          rtl ? width - start - share : start,
          y,
        );
      }
      y += tallest;
    }
    return constraints.constrain(Size(width, y));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
