import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Puts actions side by side, each as wide as its content, and goes on in the
/// next line where they do not fit.
///
/// A [Wrap] offers each child the whole width, which a field or a select fills,
/// and leaves out its own gaps when it is asked how wide it would like to be.
class ActionRow extends MultiChildRenderObjectWidget {
  /// The room between the actions, and between the lines.
  final double gap;

  /// Whether the actions of a line share the width that is left of it.
  final bool fill;

  const ActionRow({
    super.key,
    required this.gap,
    this.fill = false,
    required super.children,
  });

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderActionRow(gap, fill, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderActionRow).update(
        gap,
        fill,
        Directionality.of(context),
      );
}

class _ParentData extends ContainerBoxParentData<RenderBox> {}

/// An action and the width it gets.
typedef _Placed = ({RenderBox child, double width});

class _RenderActionRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _ParentData> {
  _RenderActionRow(this._gap, this._fill, this._textDirection);

  double _gap;
  bool _fill;
  TextDirection _textDirection;

  void update(double gap, bool fill, TextDirection textDirection) {
    if (gap == _gap && fill == _fill && textDirection == _textDirection) return;
    _gap = gap;
    _fill = fill;
    _textDirection = textDirection;
    markNeedsLayout();
  }

  /// The actions of each line in a row of this [width].
  List<List<_Placed>> _lines(double width) {
    final lines = <List<_Placed>>[];
    final left = <double>[];
    for (final child in getChildrenAsList()) {
      final wanted = math.min(
        width,
        child.getMaxIntrinsicWidth(double.infinity),
      );
      if (lines.isEmpty ||
          wanted + _gap > left.last + precisionErrorTolerance) {
        lines.add([]);
        left.add(width - wanted);
      } else {
        left.last -= wanted + _gap;
      }
      lines.last.add((child: child, width: wanted));
    }
    if (!_fill) return lines;
    return [
      for (final (index, line) in lines.indexed)
        [
          for (final (:child, width: wanted) in line)
            (child: child, width: wanted + left[index] / line.length),
        ],
    ];
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _ParentData) child.parentData = _ParentData();
  }

  @override
  double computeMinIntrinsicWidth(double height) => getChildrenAsList()
      .map((child) => child.getMinIntrinsicWidth(double.infinity))
      .fold(0, math.max);

  @override
  double computeMaxIntrinsicWidth(double height) => getChildrenAsList()
      .map((child) => child.getMaxIntrinsicWidth(double.infinity))
      .fold(_gap * math.max(0, childCount - 1), (sum, width) => sum + width);

  double _heightFor(
    double width,
    double Function(RenderBox child, double width) heightOf,
  ) {
    final lines = _lines(width);
    return lines
        .map(
          (line) => line
              .map((placed) => heightOf(placed.child, placed.width))
              .fold(0.0, math.max),
        )
        .fold(_gap * math.max(0, lines.length - 1), (sum, line) => sum + line);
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
    final wanted = getMaxIntrinsicWidth(double.infinity);
    final width = _fill && constraints.hasBoundedWidth
        ? constraints.maxWidth
        : math.min(constraints.maxWidth, wanted);
    final rtl = _textDirection == TextDirection.rtl;
    var top = 0.0;
    var bottom = 0.0;
    for (final line in _lines(width)) {
      final boxes = [
        for (final (:child, width: own) in line)
          layoutChild(child, BoxConstraints.tightFor(width: own)),
      ];
      final height = boxes.map((box) => box.height).fold(0.0, math.max);
      if (place) {
        var x = 0.0;
        for (final (index, box) in boxes.indexed) {
          (line[index].child.parentData! as _ParentData).offset = Offset(
            rtl ? width - x - box.width : x,
            top + (height - box.height) / 2,
          );
          x += box.width + _gap;
        }
      }
      bottom = top + height;
      top = bottom + _gap;
    }
    return constraints.constrain(Size(width, bottom));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
