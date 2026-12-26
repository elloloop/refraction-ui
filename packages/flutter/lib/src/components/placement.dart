/// The side of a control on which something opens. Where that side has no room,
/// it opens on the other one.
enum RefractionPlacement {
  /// Above it.
  top,

  /// To its right.
  right,

  /// Below it.
  bottom,

  /// To its left.
  left,
}

/// Which edges of a control and of what opens beside it are in line.
enum RefractionPlacementAlign {
  /// Those where a line of text starts: the left ones, or the right ones where
  /// the text runs from right to left. Beside the control, the upper ones.
  start,

  /// None: the middle of the one is at the middle of the other.
  center,

  /// Those where a line of text ends. Beside the control, the lower ones.
  end,
}
