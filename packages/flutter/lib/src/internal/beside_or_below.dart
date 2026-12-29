import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Puts [content] beside [rail], or below it where the content would get less
/// than [contentMinWidth].
///
/// A layout builder could not do this: it has no size of its own, which a
/// dialog around it asks for.
class BesideOrBelow extends MultiChildRenderObjectWidget {
  /// The most room the rail takes beside the content.
  final double railMaxWidth;

  final double contentMinWidth;

  /// The room between the two.
  final double gap;

  BesideOrBelow({
    super.key,
    required this.railMaxWidth,
    required this.contentMinWidth,
    required this.gap,
    required Widget rail,
    required Widget content,
  }) : super(children: [rail, content]);

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderBesideOrBelow(
    railMaxWidth: railMaxWidth,
    contentMinWidth: contentMinWidth,
    gap: gap,
    textDirection: Directionality.of(context),
  );

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderBesideOrBelow).update(
      railMaxWidth: railMaxWidth,
      contentMinWidth: contentMinWidth,
      gap: gap,
      textDirection: Directionality.of(context),
    );
  }
}

class _ParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderBesideOrBelow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _ParentData> {
  _RenderBesideOrBelow({
    required double railMaxWidth,
    required double contentMinWidth,
    required double gap,
    required TextDirection textDirection,
  }) : _railMaxWidth = railMaxWidth,
       _contentMinWidth = contentMinWidth,
       _gap = gap,
       _textDirection = textDirection;

  double _railMaxWidth;
  double _contentMinWidth;
  double _gap;
  TextDirection _textDirection;

  void update({
    required double railMaxWidth,
    required double contentMinWidth,
    required double gap,
    required TextDirection textDirection,
  }) {
    if (railMaxWidth == _railMaxWidth &&
        contentMinWidth == _contentMinWidth &&
        gap == _gap &&
        textDirection == _textDirection) {
      return;
    }
    _railMaxWidth = railMaxWidth;
    _contentMinWidth = contentMinWidth;
    _gap = gap;
    _textDirection = textDirection;
    markNeedsLayout();
  }

  RenderBox get _rail => firstChild!;
  RenderBox get _content => lastChild!;

  double get _railWidth =>
      math.min(_railMaxWidth, _rail.getMaxIntrinsicWidth(double.infinity));

  /// The width of the rail beside the content, or null where the content goes
  /// below it.
  double? _besideWidth(double width) {
    final rail = _railWidth;
    return width - rail - _gap >= _contentMinWidth ? rail : null;
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _ParentData) child.parentData = _ParentData();
  }

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    _rail.getMinIntrinsicWidth(double.infinity),
    _content.getMinIntrinsicWidth(double.infinity),
  );

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _railWidth +
      _gap +
      math.max(
        _contentMinWidth,
        _content.getMaxIntrinsicWidth(double.infinity),
      );

  double _heightFor(
    double width,
    double Function(RenderBox child, double width) heightOf,
  ) {
    final rail = _besideWidth(width);
    return rail == null
        ? heightOf(_rail, width) + _gap + heightOf(_content, width)
        : math.max(
            heightOf(_rail, rail),
            heightOf(_content, width - rail - _gap),
          );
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
    final beside = _besideWidth(width);
    final height = constraints.maxHeight;
    final rail = layoutChild(
      _rail,
      BoxConstraints(maxWidth: beside ?? width, maxHeight: height),
    );
    final contentWidth = beside == null ? width : width - beside - _gap;
    final content = layoutChild(
      _content,
      BoxConstraints(
        minWidth: contentWidth,
        maxWidth: contentWidth,
        // Beside the rail it is at least as high as the rail.
        minHeight: beside == null ? 0 : math.min(rail.height, height),
        maxHeight: beside == null
            ? math.max(0, height - rail.height - _gap)
            : height,
      ),
    );
    if (place) {
      final rtl = _textDirection == TextDirection.rtl;
      (_rail.parentData! as _ParentData).offset = Offset(
        rtl ? width - rail.width : 0,
        0,
      );
      (_content.parentData! as _ParentData).offset = beside == null
          ? Offset(0, rail.height + _gap)
          : Offset(rtl ? 0 : beside + _gap, 0);
    }
    return constraints.constrain(
      Size(
        width,
        beside == null
            ? rail.height + _gap + content.height
            : math.max(rail.height, content.height),
      ),
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
