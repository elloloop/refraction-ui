import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A row of segments, each as wide as its content, with [spacing] between two.
///
/// In a wider place they share the room that is left, so that no part of their
/// track stays empty: each as much of it, or with [equal] so that all are as
/// wide, where their content lets them. A narrower one has to scroll.
class SegmentRow extends MultiChildRenderObjectWidget {
  final double spacing;
  final bool equal;

  const SegmentRow({
    super.key,
    this.spacing = 0,
    this.equal = false,
    required super.children,
  });

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSegmentRow(Directionality.of(context), spacing, equal);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderObject renderObject,
  ) {
    (renderObject as _RenderSegmentRow)
      ..textDirection = Directionality.of(context)
      ..spacing = spacing
      ..equal = equal;
  }
}

class _SegmentParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderSegmentRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _SegmentParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _SegmentParentData> {
  _RenderSegmentRow(this._textDirection, this._spacing, this._equal);

  TextDirection _textDirection;

  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  double _spacing;

  set spacing(double value) {
    if (value == _spacing) return;
    _spacing = value;
    markNeedsLayout();
  }

  bool _equal;

  set equal(bool value) {
    if (value == _equal) return;
    _equal = value;
    markNeedsLayout();
  }

  /// What lies between the segments, together.
  double get _spaces => _spacing * math.max(0, childCount - 1);

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _SegmentParentData) {
      child.parentData = _SegmentParentData();
    }
  }

  /// The width of each segment where the row is at least [min] wide.
  List<double> _widths(double min) {
    final widths = [
      for (final child in getChildrenAsList())
        // Not rounded to whole pixels, as a browser lays text out.
        child.getMaxIntrinsicWidth(double.infinity),
    ];
    if (widths.isEmpty) return widths;
    final left = min - _spaces - widths.reduce((a, b) => a + b);
    if (left <= 0) return widths;
    if (_equal) {
      // One whose content is wider than its part keeps that width, and the
      // others share what is left.
      final widest = [...widths]..sort((a, b) => b.compareTo(a));
      var room = min - _spaces;
      var part = room / widths.length;
      for (final (i, width) in widest.indexed) {
        if (width <= part) break;
        room -= width;
        part = room / (widths.length - i - 1);
      }
      return [for (final width in widths) math.max(width, part)];
    }
    final share = left / widths.length;
    return [for (final width in widths) width + share];
  }

  Size _place(BoxConstraints constraints, {required bool dry}) {
    final widths = _widths(constraints.minWidth);
    final children = getChildrenAsList();
    var height = 0.0;
    for (final (i, child) in children.indexed) {
      height = math.max(height, child.getMaxIntrinsicHeight(widths[i]));
    }
    final size = constraints.constrain(
      Size(widths.fold(_spaces, (sum, width) => sum + width), height),
    );
    if (dry) return size;
    var x = _textDirection == TextDirection.ltr ? 0.0 : size.width;
    for (final (i, child) in children.indexed) {
      child.layout(BoxConstraints.tight(Size(widths[i], size.height)));
      if (_textDirection == TextDirection.rtl) x -= widths[i];
      (child.parentData! as _SegmentParentData).offset = Offset(x, 0);
      if (_textDirection == TextDirection.ltr) x += widths[i] + _spacing;
      if (_textDirection == TextDirection.rtl) x -= _spacing;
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
      _widths(0).fold(_spaces, (sum, width) => sum + width);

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
