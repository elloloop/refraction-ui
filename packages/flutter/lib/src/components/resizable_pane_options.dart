import 'package:flutter/foundation.dart';

/// A length along a [RefractionResizableLayout]: a share of it, or a number of
/// logical pixels that stays when the layout gets wider or narrower.
@immutable
class RefractionPaneSize {
  /// The percentage of the layout (0.0 to 100.0), or the number of pixels.
  final double value;

  /// Whether [value] is a number of logical pixels.
  final bool inPixels;

  /// A share of the layout, from 0.0 to 100.0.
  const RefractionPaneSize.percent(this.value) : inPixels = false;

  /// A number of logical pixels.
  const RefractionPaneSize.px(this.value) : inPixels = true;

  @override
  bool operator ==(Object other) =>
      other is RefractionPaneSize &&
      other.value == value &&
      other.inPixels == inPixels;

  @override
  int get hashCode => Object.hash(value, inPixels);

  @override
  String toString() => '$value${inPixels ? 'px' : '%'}';
}

/// How one panel of a [RefractionResizableLayout] is sized. What is left out
/// has no limit and does not collapse.
///
/// ```dart
/// RefractionResizableLayout(
///   panes: const [
///     RefractionResizablePaneOptions(
///       defaultSize: .px(280),
///       minSize: .px(200),
///       collapsible: true,
///     ),
///     RefractionResizablePaneOptions(),
///   ],
///   children: const [NoteList(), Note()],
/// )
/// ```
@immutable
class RefractionResizablePaneOptions {
  /// The size it starts with. A panel in pixels keeps them when the layout gets
  /// wider or narrower; the others share what is left in the ratio of their
  /// percentages. Without one it takes its part of what the others leave.
  final RefractionPaneSize? defaultSize;

  /// The smallest it can be.
  final RefractionPaneSize? minSize;

  /// The largest it can be.
  final RefractionPaneSize? maxSize;

  /// Whether it closes when a handle is dragged below half of its smallest
  /// size, and with the Enter key on that handle. It opens with the size it
  /// had.
  final bool collapsible;

  /// What stays of it when it is closed, such as a strip of icons. Without it
  /// the panel is not shown at all.
  final RefractionPaneSize collapsedSize;

  /// Creates the options of one panel. Everything is optional.
  const RefractionResizablePaneOptions({
    this.defaultSize,
    this.minSize,
    this.maxSize,
    this.collapsible = false,
    this.collapsedSize = const RefractionPaneSize.percent(0),
  });
}
