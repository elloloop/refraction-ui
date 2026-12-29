import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Gives its child all the width there is, as a block in a web page has it.
/// Where the width has no end the child is as wide as its content. Unlike a
/// `LayoutBuilder` it can be asked for its size before it is laid out, which a
/// grid of equal heights does.
class FillWidth extends SingleChildRenderObjectWidget {
  const FillWidth({super.key, required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderFillWidth();
}

class _RenderFillWidth extends RenderProxyBox {
  BoxConstraints _full(BoxConstraints constraints) =>
      constraints.hasBoundedWidth
      ? constraints.tighten(width: constraints.maxWidth)
      : constraints;

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      child!.getDryLayout(_full(constraints));

  @override
  void performLayout() {
    child!.layout(_full(constraints), parentUsesSize: true);
    size = child!.size;
  }
}
