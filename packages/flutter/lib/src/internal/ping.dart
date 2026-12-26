import 'package:flutter/animation.dart';

/// How a pulse grows out of a disc, the same as `animate-ping` on the web: fast
/// at first, then slower, and gone for the last quarter of its length.
const Curve pingCurve = Interval(0, 0.75, curve: Cubic(0, 0, 0.2, 1));
