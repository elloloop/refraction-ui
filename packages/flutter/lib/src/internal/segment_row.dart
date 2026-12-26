import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A row of segments, each as wide as its content.
///
/// In a wider place they share the room that is left, so that no part of their
/// track stays empty. In a narrower one the widest give way first, down to the
/// width of the others.
class SegmentRow extends MultiChildRenderObjectWidget {
  const SegmentRow({super.key, required super.children});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSegmentRow(Directionality.of(context));

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderObject renderObject,
  ) {
    (renderObject as _RenderSegmentRow).textDirection = Directionality.of(
      context,
    );
  }
}

class _SegmentParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderSegmentRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _SegmentParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _SegmentParentData> {
  _RenderSegmentRow(this._textDirection);

  TextDirection _textDirection;

  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _SegmentParentData) {
      child.parentData = _SegmentParentData();
    }
  }

  /// The width of each segment when the row may be from [min] to [max] wide.
  List<double> _widths(double min, double max) {
    final widths = [
      for (final child in getChildrenAsList())
        // Whole pixels, so that the edges of the segments stay sharp.
        child.getMaxIntrinsicWidth(double.infinity).ceilToDouble(),
    ];
    if (widths.isEmpty) return widths;
    final total = widths.reduce((a, b) => a + b);
    if (total < min) {
      final share = (min - total) / widths.length;
      return [for (final width in widths) width + share];
    }
    if (total <= max) return widths;
    // The width that the widest are cut to, found from the narrowest up.
    var room = max;
    var limit = 0.0;
    final sorted = [...widths]..sort();
    for (final (i, width) in sorted.indexed) {
      limit = room / (sorted.length - i);
      if (width > limit) break;
      room -= width;
    }
    return [for (final width in widths) math.min(width, limit)];
  }

  Size _place(BoxConstraints constraints, {required bool dry}) {
    final widths = _widths(constraints.minWidth, constraints.maxWidth);
    final children = getChildrenAsList();
    var height = 0.0;
    for (final (i, child) in children.indexed) {
      height = math.max(height, child.getMaxIntrinsicHeight(widths[i]));
    }
    final size = constraints.constrain(
      Size(widths.fold(0, (sum, width) => sum + width), height),
    );
    if (dry) return size;
    var x = _textDirection == TextDirection.ltr ? 0.0 : size.width;
    for (final (i, child) in children.indexed) {
      child.layout(BoxConstraints.tight(Size(widths[i], size.height)));
      if (_textDirection == TextDirection.rtl) x -= widths[i];
      (child.parentData! as _SegmentParentData).offset = Offset(x, 0);
      if (_textDirection == TextDirection.ltr) x += widths[i];
    }
    return size;
  }

  @override
  void performLayout() => size = _place(constraints, dry: false);

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _place(constraints, dry: true);

  @override
  double computeMinIntrinsicWidth(double height) =>
      computeMaxIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _widths(0, double.infinity).fold(0, (sum, width) => sum + width);

  @override
  double computeMinIntrinsicHeight(double width) =>
      computeMaxIntrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _place(BoxConstraints(maxWidth: width), dry: true).height;

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToHighestActualBaseline(baseline);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}
