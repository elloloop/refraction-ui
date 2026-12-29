import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// The two groups of a bar: at its two ends on one line, or, where they do not
/// both fit, the second under the first and still at the end.
class ToolbarLayout extends MultiChildRenderObjectWidget {
  /// The room between the groups on one line.
  final double gap;

  /// The room between the two lines.
  final double lineGap;

  ToolbarLayout({
    super.key,
    required Widget start,
    required Widget end,
    this.gap = 8,
    this.lineGap = 4,
  }) : super(children: [start, end]);

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderToolbar(gap, lineGap, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderToolbar)
      ..gap = gap
      ..lineGap = lineGap
      ..direction = Directionality.of(context)
      ..markNeedsLayout();
  }
}

class _Part extends ContainerBoxParentData<RenderBox> {}

class _RenderToolbar extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _Part>,
        RenderBoxContainerDefaultsMixin<RenderBox, _Part> {
  _RenderToolbar(this.gap, this.lineGap, this.direction);

  double gap;
  double lineGap;
  TextDirection direction;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _Part) child.parentData = _Part();
  }

  @override
  void performLayout() {
    final width = constraints.maxWidth;
    final start = firstChild!;
    final end = lastChild!;
    final within = BoxConstraints(maxWidth: width);
    start.layout(within, parentUsesSize: true);
    end.layout(within, parentUsesSize: true);
    final one = start.size.width + gap + end.size.width <= width;
    final height = one
        ? math.max(start.size.height, end.size.height)
        : start.size.height + lineGap + end.size.height;
    size = constraints.constrain(Size(width, height));

    void place(RenderBox child, {required bool atEnd, required double top}) {
      final right = atEnd == (direction == TextDirection.ltr);
      (child.parentData! as _Part).offset = Offset(
        right ? size.width - child.size.width : 0,
        top,
      );
    }

    place(start, atEnd: false, top: one ? (height - start.size.height) / 2 : 0);
    place(
      end,
      atEnd: true,
      top: one ? (height - end.size.height) / 2 : start.size.height + lineGap,
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}
