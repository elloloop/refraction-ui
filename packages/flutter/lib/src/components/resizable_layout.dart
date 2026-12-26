import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../internal/focus_ring.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// The look of a [RefractionResizableLayout]. What a field leaves out comes
/// from the theme's tokens.
class RefractionResizableLayoutStyle
    extends RefractionComponentStyle<RefractionResizableLayoutStyle> {
  /// The line between two panels.
  final Color? dividerColor;

  /// That line under the pointer and while it is dragged.
  final Color? dividerActiveColor;

  /// The width of the line.
  final double? dividerWidth;

  /// The width of the line under the pointer and while it is dragged.
  final double? dividerActiveWidth;

  /// The room between two panels. All of it can be grabbed.
  final double? dividerExtent;

  /// The ring around the line that has the keyboard's focus.
  final Color? focusRingColor;

  /// The width of that ring. Zero leaves it out.
  final double? focusRingWidth;

  /// Creates a style. Everything is optional.
  const RefractionResizableLayoutStyle({
    this.dividerColor,
    this.dividerActiveColor,
    this.dividerWidth,
    this.dividerActiveWidth,
    this.dividerExtent,
    this.focusRingColor,
    this.focusRingWidth,
  });

  @override
  RefractionResizableLayoutStyle merge(RefractionResizableLayoutStyle? other) {
    if (other == null) return this;
    return RefractionResizableLayoutStyle(
      dividerColor: dividerColor ?? other.dividerColor,
      dividerActiveColor: dividerActiveColor ?? other.dividerActiveColor,
      dividerWidth: dividerWidth ?? other.dividerWidth,
      dividerActiveWidth: dividerActiveWidth ?? other.dividerActiveWidth,
      dividerExtent: dividerExtent ?? other.dividerExtent,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      focusRingWidth: focusRingWidth ?? other.focusRingWidth,
    );
  }
}

/// A split-view layout with draggable handles to resize the panels.
/// Supports both horizontal and vertical orientations.
///
/// With the keyboard, the arrow keys step a handle and Home and End take it as
/// far as it goes.
class RefractionResizableLayout extends StatefulWidget {
  /// The widgets to display within the resizable panels.
  final List<Widget> children;

  /// The orientation of the layout (horizontal or vertical).
  final Axis direction;

  /// Initial sizes in percentages (0.0 to 100.0). Should sum to 100.
  final List<double>? defaultSizes;

  /// Minimum sizes in percentages (0.0 to 100.0) for each panel.
  final List<double>? minSizes;

  /// Maximum sizes in percentages (0.0 to 100.0) for each panel.
  final List<double>? maxSizes;

  /// Callback when a resize operation changes the sizes.
  final ValueChanged<List<double>>? onResize;

  /// What a screen reader calls a handle; it adds the size of the panel before
  /// it.
  final String dividerLabel;

  /// The look of this one layout. What it leaves out comes from the
  /// [RefractionResizableLayoutStyle] of the theme, and then from its tokens.
  final RefractionResizableLayoutStyle? style;

  const RefractionResizableLayout({
    super.key,
    required this.children,
    this.direction = Axis.horizontal,
    this.defaultSizes,
    this.minSizes,
    this.maxSizes,
    this.onResize,
    this.dividerLabel = 'Resize',
    this.style,
  }) : assert(
         children.length >= 2,
         'RefractionResizableLayout requires at least 2 children.',
       );

  @override
  State<RefractionResizableLayout> createState() =>
      _RefractionResizableLayoutState();
}

class _RefractionResizableLayoutState extends State<RefractionResizableLayout> {
  static const double _dividerExtent = 8;

  /// How far one press of an arrow key moves a handle, in percent.
  static const double _keyStep = 5;

  late List<double> _sizes;
  int? _resizingIndex;
  int? _hoveredIndex;
  int? _focusedIndex;

  /// The sizes when the drag began, and how far it has gone since. A pointer
  /// that comes back from beyond a limit then meets the line where it left it.
  List<double> _sizesBefore = const [];
  double _dragged = 0;

  bool get _horizontal => widget.direction == Axis.horizontal;

  /// Sizes count from the start: on the right when read from right to left.
  bool get _reversed =>
      _horizontal && Directionality.of(context) == TextDirection.rtl;

  @override
  void initState() {
    super.initState();
    _initSizes();
  }

  @override
  void didUpdateWidget(covariant RefractionResizableLayout oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.defaultSizes != oldWidget.defaultSizes ||
        widget.children.length != oldWidget.children.length) {
      if (widget.children.length != _sizes.length) {
        _initSizes();
      }
    }
  }

  void _initSizes() {
    int length = widget.children.length;
    if (widget.defaultSizes != null && widget.defaultSizes!.length == length) {
      _sizes = List.from(widget.defaultSizes!);
    } else {
      double equalSize = 100.0 / length;
      _sizes = List.filled(length, equalSize);
    }
  }

  double _getMinSize(int index) {
    if (widget.minSizes != null && widget.minSizes!.length > index) {
      return widget.minSizes![index];
    }
    return 0.0;
  }

  double _getMaxSize(int index) {
    if (widget.maxSizes != null && widget.maxSizes!.length > index) {
      return widget.maxSizes![index];
    }
    return 100.0;
  }

  double _clamp(double value, double min, double max) {
    if (value < min) return min;
    if (value > max) return max;
    return value;
  }

  void _onPanStart(int index) {
    _sizesBefore = List.of(_sizes);
    _dragged = 0;
    setState(() => _resizingIndex = index);
  }

  void _onPanUpdate(DragUpdateDetails details, int index, double totalSize) {
    if (_resizingIndex == null || totalSize <= 0) return;
    final delta = _horizontal ? details.delta.dx : details.delta.dy;
    _dragged += _reversed ? -delta : delta;
    _move(index, _sizesBefore, _dragged / totalSize * 100);
  }

  /// The sizes [from] with [delta] percent more for the panel before a handle,
  /// as far as the limits of both panels allow.
  List<double> _resized(int index, List<double> from, double delta) {
    final total = from[index] + from[index + 1];
    final wanted = _clamp(
      from[index] + delta,
      _getMinSize(index),
      _getMaxSize(index),
    );
    final after = _clamp(
      total - wanted,
      _getMinSize(index + 1),
      _getMaxSize(index + 1),
    );
    return List.of(from)
      ..[index] = total - after
      ..[index + 1] = after;
  }

  void _move(int index, List<double> from, double delta) {
    setState(() => _sizes = _resized(index, from, delta));
    widget.onResize?.call(_sizes);
  }

  void _step(int index, double delta) => _move(index, _sizes, delta);

  void _onPanEnd() => setState(() => _resizingIndex = null);

  Widget _buildDivider(BuildContext context, int index, double totalSize) {
    final theme = context.refractionTheme;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final active = _hoveredIndex == index || _resizingIndex == index;
    final extent = style?.dividerExtent ?? _dividerExtent;
    final line = style?.dividerWidth ?? math.max(1.0, theme.borderWidth);
    final width = active ? style?.dividerActiveWidth ?? line + 2 : line;
    final (less, more) = !_horizontal
        ? (LogicalKeyboardKey.arrowUp, LogicalKeyboardKey.arrowDown)
        : _reversed
        ? (LogicalKeyboardKey.arrowRight, LogicalKeyboardKey.arrowLeft)
        : (LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.arrowRight);
    String stands(double delta) =>
        '${_resized(index, _sizes, delta)[index].round()}%';

    return MouseRegion(
      cursor: _horizontal
          ? SystemMouseCursors.resizeLeftRight
          : SystemMouseCursors.resizeUpDown,
      onEnter: (_) => setState(() => _hoveredIndex = index),
      onExit: (_) => setState(() => _hoveredIndex = null),
      child: Semantics(
        slider: true,
        label: widget.dividerLabel,
        value: '${_sizes[index].round()}%',
        increasedValue: stands(_keyStep),
        decreasedValue: stands(-_keyStep),
        onIncrease: () => _step(index, _keyStep),
        onDecrease: () => _step(index, -_keyStep),
        child: CallbackShortcuts(
          bindings: {
            SingleActivator(less): () => _step(index, -_keyStep),
            SingleActivator(more): () => _step(index, _keyStep),
            const SingleActivator(LogicalKeyboardKey.home): () =>
                _step(index, -100),
            const SingleActivator(LogicalKeyboardKey.end): () =>
                _step(index, 100),
          },
          child: FocusableActionDetector(
            mouseCursor: MouseCursor.defer,
            onShowFocusHighlight: (shown) => setState(
              () => _focusedIndex = shown
                  ? index
                  : _focusedIndex == index
                  ? null
                  : _focusedIndex,
            ),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onPanStart: (_) => _onPanStart(index),
              onPanUpdate: (details) => _onPanUpdate(details, index, totalSize),
              onPanEnd: (_) => _onPanEnd(),
              onPanCancel: _onPanEnd,
              child: SizedBox(
                width: _horizontal ? extent : double.infinity,
                height: _horizontal ? double.infinity : extent,
                child: Center(
                  child: AnimatedContainer(
                    duration: motionOf(context),
                    curve: theme.motionCurve,
                    width: _horizontal ? width : double.infinity,
                    height: _horizontal ? double.infinity : width,
                    color: active
                        ? style?.dividerActiveColor ?? theme.colors.primary
                        : style?.dividerColor ?? theme.colors.border,
                    foregroundDecoration: focusRing(
                      shown: _focusedIndex == index,
                      color: style?.focusRingColor ?? theme.colors.ring,
                      width: style?.focusRingWidth ?? theme.focusRingWidth,
                      gap: 0,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double maxConstraint = widget.direction == Axis.horizontal
            ? constraints.maxWidth
            : constraints.maxHeight;

        final double dividerSize =
            RefractionComponentStyle.resolve(
              context,
              widget.style,
            )?.dividerExtent ??
            _dividerExtent;
        final int numDividers = widget.children.length - 1;
        final double totalSizeForChildren =
            maxConstraint - (numDividers * dividerSize);

        List<Widget> flexChildren = [];
        for (int i = 0; i < widget.children.length; i++) {
          flexChildren.add(
            Flexible(
              flex: (_sizes[i] * 1000).toInt().clamp(
                1,
                double.maxFinite.toInt(),
              ),
              child: SizedBox(
                width: widget.direction == Axis.horizontal
                    ? double.infinity
                    : null,
                height: widget.direction == Axis.vertical
                    ? double.infinity
                    : null,
                child: widget.children[i],
              ),
            ),
          );

          if (i < widget.children.length - 1) {
            flexChildren.add(_buildDivider(context, i, totalSizeForChildren));
          }
        }

        return Flex(
          direction: widget.direction,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: flexChildren,
        );
      },
    );
  }
}
