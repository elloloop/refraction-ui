import 'dart:math' as math;
import 'dart:ui';

import '../components/placement.dart';

/// The room that something open beside a control keeps from the edges of the
/// window.
const windowMargin = 8.0;

/// Where something of [size] goes beside [trigger]: on [side], or on another
/// one when only there is room, and always inside [window]. Both are in the
/// same coordinates.
({RefractionPlacement side, Offset at}) placeBeside({
  required Rect trigger,
  required Size size,
  required Rect window,
  required RefractionPlacement side,
  RefractionPlacementAlign align = RefractionPlacementAlign.center,
  TextDirection direction = TextDirection.ltr,
  double gap = 0,
  double shift = 0,
}) {
  double room(RefractionPlacement side) =>
      switch (side) {
        RefractionPlacement.top => trigger.top - window.top,
        RefractionPlacement.bottom => window.bottom - trigger.bottom,
        RefractionPlacement.left => trigger.left - window.left,
        RefractionPlacement.right => window.right - trigger.right,
      } -
      gap;
  bool beside(RefractionPlacement side) =>
      side == RefractionPlacement.left || side == RefractionPlacement.right;
  bool fits(RefractionPlacement side) =>
      room(side) >= (beside(side) ? size.width : size.height);
  RefractionPlacement across(RefractionPlacement side) => switch (side) {
    RefractionPlacement.top => RefractionPlacement.bottom,
    RefractionPlacement.bottom => RefractionPlacement.top,
    RefractionPlacement.left => RefractionPlacement.right,
    RefractionPlacement.right => RefractionPlacement.left,
  };

  // A narrow window has room on neither side of it, only below or above.
  final wanted = beside(side) && !fits(side) && !fits(across(side))
      ? RefractionPlacement.bottom
      : side;
  final placed = !fits(wanted) && room(across(wanted)) > room(wanted)
      ? across(wanted)
      : wanted;

  double along(double from, double to, double length, {required bool forward}) {
    final free = to - from - length;
    final start = switch (align) {
      RefractionPlacementAlign.start => forward ? 0.0 : free,
      RefractionPlacementAlign.center => free / 2,
      RefractionPlacementAlign.end => forward ? free : 0.0,
    };
    return from + start + (forward ? shift : -shift);
  }

  final at = Offset(
    switch (placed) {
      RefractionPlacement.left => trigger.left - gap - size.width,
      RefractionPlacement.right => trigger.right + gap,
      _ => along(
        trigger.left,
        trigger.right,
        size.width,
        forward: direction == TextDirection.ltr,
      ),
    },
    switch (placed) {
      RefractionPlacement.top => trigger.top - gap - size.height,
      RefractionPlacement.bottom => trigger.bottom + gap,
      _ => along(trigger.top, trigger.bottom, size.height, forward: true),
    },
  );
  double inside(double at, double length, double from, double to) =>
      at.clamp(from, math.max(from, to - length));
  return (
    side: placed,
    at: Offset(
      inside(at.dx, size.width, window.left, window.right),
      inside(at.dy, size.height, window.top, window.bottom),
    ),
  );
}
