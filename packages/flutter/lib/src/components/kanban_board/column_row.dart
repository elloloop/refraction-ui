import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Columns side by side with [gap] between them, all as high as the highest.
///
/// An [IntrinsicHeight] cannot do this: the cards of a column scroll, and what
/// scrolls cannot say how high it would like to be.
class ColumnRow extends MultiChildRenderObjectWidget {
  final double gap;

  const ColumnRow({super.key, required this.gap, required super.children});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderColumnRow(gap, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderColumnRow)
        ..gap = gap
        ..textDirection = Directionality.of(context);
}

class _ColumnParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderColumnRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ColumnParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _ColumnParentData> {
  _RenderColumnRow(this._gap, this._textDirection);

  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _ColumnParentData) {
      child.parentData = _ColumnParentData();
    }
  }

  @override
  void performLayout() {
    final columns = getChildrenAsList();
    var height = constraints.minHeight;
    for (final column in columns) {
      column.layout(
        BoxConstraints(maxHeight: constraints.maxHeight),
        parentUsesSize: true,
      );
      height = math.max(height, column.size.height);
    }
    var width = 0.0;
    for (final (index, column) in columns.indexed) {
      column.layout(
        BoxConstraints(minHeight: height, maxHeight: height),
        parentUsesSize: true,
      );
      width += column.size.width + (index == 0 ? 0 : _gap);
    }
    size = constraints.constrain(Size(width, height));
    var start = 0.0;
    for (final column in columns) {
      (column.parentData! as _ColumnParentData).offset = Offset(
        _textDirection == TextDirection.ltr
            ? start
            : size.width - start - column.size.width,
        0,
      );
      start += column.size.width + _gap;
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}
