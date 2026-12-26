import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Puts [label] in the middle of a row, between two lines that share the rest
/// of the width. A long label goes on to a second line, and leaves each line
/// at least [lineMinWidth].
///
/// A row could not do this: it gives the label either all it asks for or a
/// fixed part of the width.
class BetweenLines extends MultiChildRenderObjectWidget {
  final double lineMinWidth;

  BetweenLines({
    super.key,
    required Widget line,
    required Widget label,
    this.lineMinWidth = 16,
  }) : super(children: [line, label, line]);

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderBetweenLines(lineMinWidth);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderBetweenLines).lineMinWidth = lineMinWidth;
  }
}

class _ParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderBetweenLines extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _ParentData> {
  _RenderBetweenLines(this._lineMinWidth);

  double _lineMinWidth;
  set lineMinWidth(double value) {
    if (value == _lineMinWidth) return;
    _lineMinWidth = value;
    markNeedsLayout();
  }

  RenderBox get _label => childAfter(firstChild!)!;

  double _labelMaxWidth(double width) => math.max(0, width - 2 * _lineMinWidth);

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _ParentData) child.parentData = _ParentData();
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _label.getMinIntrinsicWidth(double.infinity) + 2 * _lineMinWidth;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _label.getMaxIntrinsicWidth(double.infinity) + 2 * _lineMinWidth;

  @override
  double computeMinIntrinsicHeight(double width) =>
      _label.getMinIntrinsicHeight(_labelMaxWidth(width));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _label.getMaxIntrinsicHeight(_labelMaxWidth(width));

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToHighestActualBaseline(baseline);

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _layout(constraints, ChildLayoutHelper.dryLayoutChild, place: false);

  @override
  void performLayout() {
    size = _layout(constraints, ChildLayoutHelper.layoutChild, place: true);
  }

  Size _layout(
    BoxConstraints constraints,
    ChildLayouter layoutChild, {
    required bool place,
  }) {
    final label = layoutChild(
      _label,
      BoxConstraints(maxWidth: _labelMaxWidth(constraints.maxWidth)),
    );
    final width = constraints.hasBoundedWidth
        ? constraints.maxWidth
        : label.width + 2 * _lineMinWidth;
    final lineWidth = (width - label.width) / 2;
    final lines = BoxConstraints.tightFor(width: lineWidth);
    final line = layoutChild(firstChild!, lines);
    layoutChild(lastChild!, lines);
    final size = constraints.constrain(
      Size(width, math.max(label.height, line.height)),
    );
    if (place) {
      void put(RenderBox child, double left, double height) {
        (child.parentData! as _ParentData).offset = Offset(
          left,
          (size.height - height) / 2,
        );
      }

      put(firstChild!, 0, line.height);
      put(_label, lineWidth, label.height);
      put(lastChild!, lineWidth + label.width, line.height);
    }
    return size;
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
