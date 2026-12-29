import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A title and its status on one line, from the top. The title takes the room
/// the status leaves and wraps in it; where that is less than [titleBasis] the
/// status goes below the title.
class TitleRow extends MultiChildRenderObjectWidget {
  TitleRow({
    super.key,
    required Widget title,
    required Widget status,
    required this.gap,
    required this.runGap,
  }) : super(children: [title, status]);

  /// The least width of a title that has the status beside it.
  static const double titleBasis = 128;

  final double gap;
  final double runGap;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTitleRow(gap, runGap, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderTitleRow)
      ..gap = gap
      ..runGap = runGap
      ..direction = Directionality.of(context);
  }
}

class _TitleParent extends ContainerBoxParentData<RenderBox> {}

typedef _Placed = ({Size size, Offset title, Offset status});

class _RenderTitleRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _TitleParent>,
        RenderBoxContainerDefaultsMixin<RenderBox, _TitleParent> {
  _RenderTitleRow(this._gap, this._runGap, this._direction);

  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  double _runGap;
  set runGap(double value) {
    if (value == _runGap) return;
    _runGap = value;
    markNeedsLayout();
  }

  TextDirection _direction;
  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _TitleParent) child.parentData = _TitleParent();
  }

  _Placed _place(double maxWidth, ChildLayouter layout) {
    final status = layout(lastChild!, BoxConstraints(maxWidth: maxWidth));
    final left = maxWidth - status.width - _gap;
    final beside = left >= TitleRow.titleBasis;
    final title = layout(
      firstChild!,
      BoxConstraints(maxWidth: beside ? left : maxWidth),
    );
    final width = maxWidth.isFinite
        ? maxWidth
        : title.width + _gap + status.width;
    double x(double start, double childWidth) =>
        _direction == TextDirection.ltr ? start : width - start - childWidth;
    return (
      size: Size(
        width,
        beside
            ? math.max(title.height, status.height)
            : title.height + _runGap + status.height,
      ),
      title: Offset(x(0, title.width), 0),
      status: beside
          ? Offset(x(width - status.width, status.width), 0)
          : Offset(x(0, status.width), title.height + _runGap),
    );
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      constraints.constrain(
        _place(constraints.maxWidth, ChildLayoutHelper.dryLayoutChild).size,
      );

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    firstChild!.getMinIntrinsicWidth(height),
    lastChild!.getMinIntrinsicWidth(height),
  );

  @override
  double computeMaxIntrinsicWidth(double height) =>
      firstChild!.getMaxIntrinsicWidth(height) +
      _gap +
      lastChild!.getMaxIntrinsicWidth(height);

  @override
  double computeMinIntrinsicHeight(double width) =>
      _place(width, ChildLayoutHelper.dryLayoutChild).size.height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  void performLayout() {
    final placed = _place(constraints.maxWidth, ChildLayoutHelper.layoutChild);
    size = constraints.constrain(placed.size);
    (firstChild!.parentData! as _TitleParent).offset = placed.title;
    (lastChild!.parentData! as _TitleParent).offset = placed.status;
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
