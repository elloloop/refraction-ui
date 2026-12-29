import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A price and what it is for: side by side on one baseline, from the side the
/// reader starts at, or one below the other where both do not fit.
class PriceRow extends MultiChildRenderObjectWidget {
  PriceRow({
    super.key,
    required Widget price,
    Widget? period,
    required this.gap,
  }) : super(children: [price, ?period]);

  /// Between the price and the period beside it.
  final double gap;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderPriceRow(gap, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderPriceRow)
      ..gap = gap
      ..direction = Directionality.of(context);
  }
}

class _PriceParent extends ContainerBoxParentData<RenderBox> {}

class _RenderPriceRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _PriceParent>,
        RenderBoxContainerDefaultsMixin<RenderBox, _PriceParent> {
  _RenderPriceRow(this._gap, this._direction);

  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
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
    if (child.parentData is! _PriceParent) child.parentData = _PriceParent();
  }

  bool _oneLine(Size price, Size period, double width) =>
      price.width + _gap + period.width <= width;

  Size _sizeFor(BoxConstraints constraints) {
    final loose = BoxConstraints(maxWidth: constraints.maxWidth);
    final price = firstChild!.getDryLayout(loose);
    final second = childAfter(firstChild!);
    if (second == null) return constraints.constrain(price);
    final period = second.getDryLayout(loose);
    return constraints.constrain(
      _oneLine(price, period, constraints.maxWidth)
          ? Size(
              price.width + _gap + period.width,
              math.max(price.height, period.height),
            )
          : Size(
              math.max(price.width, period.width),
              price.height + period.height,
            ),
    );
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      _sizeFor(constraints);

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    firstChild!.getMinIntrinsicWidth(height),
    lastChild!.getMinIntrinsicWidth(height),
  );

  @override
  double computeMaxIntrinsicWidth(double height) {
    final price = firstChild!.getMaxIntrinsicWidth(height);
    return childCount == 1
        ? price
        : price + _gap + lastChild!.getMaxIntrinsicWidth(height);
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _sizeFor(BoxConstraints(maxWidth: width)).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  void performLayout() {
    final loose = BoxConstraints(maxWidth: constraints.maxWidth);
    final price = firstChild!;
    final period = childAfter(price);
    price.layout(loose, parentUsesSize: true);
    period?.layout(loose, parentUsesSize: true);
    final beside =
        period != null &&
        _oneLine(price.size, period.size, constraints.maxWidth);
    var priceTop = 0.0;
    var periodTop = price.size.height;
    var height = price.size.height;
    var width = price.size.width;
    if (beside) {
      final first = price.getDistanceToBaseline(TextBaseline.alphabetic) ?? 0;
      final second = period.getDistanceToBaseline(TextBaseline.alphabetic) ?? 0;
      priceTop = math.max(0, second - first);
      periodTop = math.max(0, first - second);
      height = math.max(
        priceTop + price.size.height,
        periodTop + period.size.height,
      );
      width += _gap + period.size.width;
    } else if (period != null) {
      height += period.size.height;
      width = math.max(width, period.size.width);
    }
    size = constraints.constrain(Size(width, height));
    void place(RenderBox child, double start, double top) {
      (child.parentData! as _PriceParent).offset = Offset(
        _direction == TextDirection.ltr
            ? start
            : size.width - start - child.size.width,
        top,
      );
    }

    place(price, 0, priceTop);
    if (period != null) {
      place(period, beside ? price.size.width + _gap : 0, periodTop);
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
