import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Lets its child be as wide as it likes, or where that is more than there is,
/// gives it what there is, so that it can go on to a second line.
class AtMostWide extends SingleChildRenderObjectWidget {
  const AtMostWide({super.key, required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderAtMostWide();
}

class _RenderAtMostWide extends RenderProxyBox {
  Size _layout(BoxConstraints constraints, ChildLayouter layoutChild) {
    final free = constraints.copyWith(maxWidth: double.infinity);
    final wanted = layoutChild(child!, free);
    if (wanted.width <= constraints.maxWidth) return wanted;
    return layoutChild(child!, constraints);
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      constraints.constrain(
        _layout(constraints, ChildLayoutHelper.dryLayoutChild),
      );

  @override
  void performLayout() {
    size = constraints.constrain(
      _layout(constraints, ChildLayoutHelper.layoutChild),
    );
  }
}
