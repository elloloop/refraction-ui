import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Gives [child] the whole width of a wide place, and lets it scroll sideways
/// in one that is too narrow for it. Unlike a [LayoutBuilder] it can be
/// measured, as a dialog does.
class FillOrScroll extends StatefulWidget {
  final Widget child;

  const FillOrScroll({super.key, required this.child});

  @override
  State<FillOrScroll> createState() => _FillOrScrollState();
}

class _FillOrScrollState extends State<FillOrScroll> {
  final _room = _Room();

  @override
  Widget build(BuildContext context) => _Place(
    room: _room,
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      // Its owner cuts it, at the corners that it has.
      clipBehavior: Clip.none,
      child: _Content(room: _room, child: widget.child),
    ),
  );
}

/// What a scroll view keeps from its child: the least width of its place.
class _Room {
  double width = 0;
  _RenderContent? content;
}

class _Place extends SingleChildRenderObjectWidget {
  final _Room room;

  const _Place({required this.room, required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderPlace(room);
}

class _RenderPlace extends RenderProxyBox {
  _RenderPlace(this._room);

  final _Room _room;

  @override
  void performLayout() {
    if (_room.width != constraints.minWidth) {
      _room.width = constraints.minWidth;
      invokeLayoutCallback((_) => _room.content?.markNeedsLayout());
    }
    super.performLayout();
  }
}

class _Content extends SingleChildRenderObjectWidget {
  final _Room room;

  const _Content({required this.room, required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderContent(room);
}

class _RenderContent extends RenderProxyBox {
  _RenderContent(this._room) {
    _room.content = this;
  }

  final _Room _room;

  @override
  void performLayout() {
    child!.layout(
      constraints.copyWith(
        minWidth: math.max(constraints.minWidth, _room.width),
      ),
      parentUsesSize: true,
    );
    size = constraints.constrain(child!.size);
  }
}
