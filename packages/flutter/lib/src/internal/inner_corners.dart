import 'dart:math' as math;

import 'package:flutter/painting.dart';

/// Corners for what lies [inset] inside [outer], round about the same middle.
/// Small ones stay half as round as those outside, or they look square.
BorderRadius innerCorners(BorderRadius outer, double inset) {
  Radius inner(Radius corner) => Radius.elliptical(
    math.max(corner.x - inset, corner.x / 2),
    math.max(corner.y - inset, corner.y / 2),
  );
  return BorderRadius.only(
    topLeft: inner(outer.topLeft),
    topRight: inner(outer.topRight),
    bottomLeft: inner(outer.bottomLeft),
    bottomRight: inner(outer.bottomRight),
  );
}
