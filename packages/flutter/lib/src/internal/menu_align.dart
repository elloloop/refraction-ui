import 'package:flutter/widgets.dart';

import '../components/placement.dart';

/// Lines a menu up with its trigger, with [probe] among its rows and
/// [alignment] in its style.
///
/// A [MenuAnchor] only knows where the start of a menu goes. It asks for that
/// place once the menu is laid out, so what [probe] has then measured tells how
/// far the menu must move for its middle or its end.
class MenuAlign {
  double _width = 0;

  /// A row without a height that is as wide as the menu.
  late final Widget probe = _WidthProbe((width) => _width = width);

  /// Which edges of the trigger and the menu are in line.
  Alignment alignment(
    RefractionPlacementAlign align,
    TextDirection direction,
  ) => _MenuAlignment(this, align, direction);
}

class _MenuAlignment extends Alignment {
  _MenuAlignment(this.menu, this.align, this.direction)
    : super(switch (align) {
        RefractionPlacementAlign.start => -1,
        RefractionPlacementAlign.center => 0,
        RefractionPlacementAlign.end => 1,
      }, 1);

  final MenuAlign menu;
  final RefractionPlacementAlign align;
  final TextDirection direction;

  /// Where the start of the menu goes: its right edge where the text runs from
  /// right to left.
  @override
  Offset withinRect(Rect rect) {
    final shift = (rect.width - menu._width) * (x + 1) / 2;
    return switch (direction) {
      TextDirection.ltr => rect.bottomLeft + Offset(shift, 0),
      TextDirection.rtl => rect.bottomRight - Offset(shift, 0),
    };
  }
}

class _WidthProbe extends LeafRenderObjectWidget {
  const _WidthProbe(this.onWidth);

  final ValueChanged<double> onWidth;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderWidthProbe(onWidth);
}

class _RenderWidthProbe extends RenderBox {
  _RenderWidthProbe(this.onWidth);

  final ValueChanged<double> onWidth;

  @override
  double computeMinIntrinsicWidth(double height) => 0;

  @override
  double computeMaxIntrinsicWidth(double height) => 0;

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      constraints.constrain(Size(constraints.maxWidth, 0));

  @override
  void performLayout() {
    size = getDryLayout(constraints);
    onWidth(size.width);
  }
}
