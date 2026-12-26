import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Gives its child [width], or the least the child can be drawn in if that is
/// more. This is how a browser sizes a table: wrap first, then scroll.
///
/// For the package's own tables, inside a view that scrolls sideways.
class AtLeastWide extends SingleChildRenderObjectWidget {
  final double width;

  const AtLeastWide({super.key, required this.width, required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderAtLeastWide(width);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderProxyBox renderObject,
  ) {
    (renderObject as _RenderAtLeastWide).width = width;
  }
}

class _RenderAtLeastWide extends RenderProxyBox {
  _RenderAtLeastWide(this._width);

  double _width;

  set width(double value) {
    if (value == _width) return;
    _width = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final width = math.max(
      _width,
      child!.getMinIntrinsicWidth(double.infinity),
    );
    child!.layout(BoxConstraints.tightFor(width: width), parentUsesSize: true);
    size = constraints.constrain(child!.size);
  }
}
