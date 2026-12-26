import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Takes the press of a finger beside [child] as one on it, so that a small
/// control needs no more room than it is drawn with.
///
/// The area is at least [least] wide and high, in the middle of the child, and
/// goes [reach] beyond it. A press in it that is nearer to a sibling, or on one,
/// is the sibling's. A mouse needs none of this, so it is there on phones and
/// tablets only.
///
/// It must be the outermost part of its widget. It cannot go beyond the parent:
/// Flutter asks nobody about a press outside of its box.
class TouchArea extends SingleChildRenderObjectWidget {
  final double least;
  final double reach;

  const TouchArea({
    super.key,
    this.least = 44,
    this.reach = 0,
    required super.child,
  });

  /// Whether the app is on a phone or a tablet.
  static bool byFinger(BuildContext context) =>
      switch (Theme.of(context).platform) {
        TargetPlatform.android || TargetPlatform.iOS => true,
        _ => false,
      };

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTouchArea(least, reach, enabled: byFinger(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderTouchArea)
      ..least = least
      ..reach = reach
      ..enabled = byFinger(context);
  }
}

class _RenderTouchArea extends RenderProxyBox {
  _RenderTouchArea(this.least, this.reach, {required this.enabled});

  // Read at the next press: nothing is laid out or painted anew.
  double least;
  double reach;
  bool enabled;

  bool _reaches(Offset position) {
    final x = math.max(reach, (least - size.width) / 2);
    final y = math.max(reach, (least - size.height) / 2);
    return position.dx >= -x &&
        position.dx < size.width + x &&
        position.dy >= -y &&
        position.dy < size.height + y;
  }

  Offset _nearest(Offset position) => Offset(
    position.dx.clamp(0.0, math.max(0.0, size.width - 1)),
    position.dy.clamp(0.0, math.max(0.0, size.height - 1)),
  );

  double _distance(Offset position) => (position - _nearest(position)).distance;

  /// Whether a sibling has the better claim to a press at [position].
  bool _isTaken(Offset position) {
    final place = parentData;
    if (place is! BoxParentData) return false;
    final distance = _distance(position);
    var taken = false;
    parent?.visitChildren((sibling) {
      final there = sibling.parentData;
      if (taken ||
          identical(sibling, this) ||
          sibling is! RenderBox ||
          there is! BoxParentData) {
        return;
      }
      final at = position + place.offset - there.offset;
      taken = sibling is _RenderTouchArea
          ? sibling._distance(at) < distance
          : sibling.size.contains(at) &&
                sibling.hitTest(BoxHitTestResult(), position: at);
    });
    return taken;
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!enabled || size.isEmpty || size.contains(position)) {
      return super.hitTest(result, position: position);
    }
    if (!_reaches(position) || _isTaken(position)) return false;
    final inside = _nearest(position);
    return result.addWithRawTransform(
      transform: MatrixUtils.forceToPoint(inside),
      position: position,
      hitTest: (result, _) => super.hitTest(result, position: inside),
    );
  }
}
