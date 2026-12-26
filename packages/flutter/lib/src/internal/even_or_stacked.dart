import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Puts its children side by side, all as wide as each other, or one below the
/// other where one of them would have to break its text. They stay side by side
/// where a single word is too long for the whole width: it breaks either way.
///
/// A layout builder could not do this: it has no size of its own, which a
/// dialog around it asks for.
class EvenOrStacked extends MultiChildRenderObjectWidget {
  /// The room between the children.
  final double gap;

  const EvenOrStacked({super.key, required this.gap, required super.children});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderEvenOrStacked(gap, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderEvenOrStacked).update(
        gap,
        Directionality.of(context),
      );
}

class _ParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderEvenOrStacked extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _ParentData> {
  _RenderEvenOrStacked(this._gap, this._textDirection);

  double _gap;
  TextDirection _textDirection;

  void update(double gap, TextDirection textDirection) {
    if (gap == _gap && textDirection == _textDirection) return;
    _gap = gap;
    _textDirection = textDirection;
    markNeedsLayout();
  }

  double get _gaps => _gap * (childCount - 1);

  double _widest(double Function(RenderBox child) widthOf) =>
      getChildrenAsList().map(widthOf).fold(0, math.max);

  /// The width that each child wants for its text to stay on one line.
  double get _wanted =>
      _widest((child) => child.getMaxIntrinsicWidth(double.infinity));

  double _share(double width) => (width - _gaps) / childCount;

  double get _longestWord =>
      _widest((child) => child.getMinIntrinsicWidth(double.infinity));

  bool _even(double width) => _share(width) >= _wanted || _longestWord > width;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _ParentData) child.parentData = _ParentData();
  }

  @override
  double computeMinIntrinsicWidth(double height) => _longestWord;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _wanted * childCount + _gaps;

  double _heightFor(
    double width,
    double Function(RenderBox child, double width) heightOf,
  ) {
    final children = getChildrenAsList();
    return _even(width)
        ? children.map((c) => heightOf(c, _share(width))).fold(0, math.max)
        : children.fold(_gaps, (sum, c) => sum + heightOf(c, width));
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
    final even = _even(width);
    final rtl = _textDirection == TextDirection.rtl;
    final share = BoxConstraints.tightFor(width: even ? _share(width) : width);
    var (x, y, tallest) = (0.0, 0.0, 0.0);
    for (final child in getChildrenAsList()) {
      final box = layoutChild(child, share);
      if (place) {
        (child.parentData! as _ParentData).offset = even
            ? Offset(rtl ? width - x - box.width : x, 0)
            : Offset(0, y);
      }
      x += box.width + _gap;
      y += box.height + _gap;
      tallest = math.max(tallest, box.height);
    }
    return constraints.constrain(Size(width, even ? tallest : y - _gap));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
