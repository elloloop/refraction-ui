import 'package:flutter/widgets.dart';

import '../components/placement.dart';

/// Lines a menu up with its trigger, with [probe] among its rows and
/// [alignment] in its style.
///
/// A [MenuAnchor] only knows where the start of a menu goes. It asks for that
/// place once the menu is laid out, so what [probe] has then measured tells how
/// far the menu must move for its middle or its end.
class MenuAlign {
  /// The room a menu keeps from the window's edges.
  static const margin = 8.0;

  /// For a menu that opens at a point, such as a context menu: where it does
  /// not fit after the point, it ends at it.
  final bool atPoint;

  MenuAlign({this.atPoint = false});

  double _width = 0;
  double _window = double.infinity;

  /// A row without a height that is as wide as the menu.
  late final Widget probe = _WidthProbe((width, window) {
    _width = width;
    _window = window;
  });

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
    var start = switch (direction) {
      TextDirection.ltr => rect.left + shift,
      TextDirection.rtl => rect.right - shift,
    };
    if (menu.atPoint) {
      switch (direction) {
        case TextDirection.ltr:
          if (start + menu._width > menu._window - MenuAlign.margin) {
            start -= menu._width;
          }
        case TextDirection.rtl:
          if (start - menu._width < MenuAlign.margin) start += menu._width;
      }
    }
    // A menu keeps the point it is given while it is on the screen at all, so
    // the margin is kept here.
    final least =
        MenuAlign.margin + (direction == TextDirection.rtl ? menu._width : 0);
    final most = least + menu._window - menu._width - 2 * MenuAlign.margin;
    return Offset(most < least ? start : start.clamp(least, most), rect.bottom);
  }
}

class _WidthProbe extends LeafRenderObjectWidget {
  const _WidthProbe(this.onWidth);

  /// Takes the menu's width and the window's.
  final void Function(double width, double window) onWidth;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderWidthProbe(onWidth, MediaQuery.sizeOf(context).width);

  @override
  void updateRenderObject(BuildContext context, _RenderWidthProbe probe) =>
      probe.window = MediaQuery.sizeOf(context).width;
}

class _RenderWidthProbe extends RenderBox {
  _RenderWidthProbe(this.onWidth, this._window);

  final void Function(double width, double window) onWidth;

  double _window;

  set window(double value) {
    if (value == _window) return;
    _window = value;
    markNeedsLayout();
  }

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
    onWidth(size.width, _window);
  }
}
