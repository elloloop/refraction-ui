import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import '../internal/focus_ring.dart';
import '../internal/pane_sizes.dart';
import '../internal/theme_measures.dart';
import '../internal/touch_area.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'resizable_pane_options.dart';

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

  /// The width of the line under the pointer and while it is dragged. It takes
  /// no room.
  final double? dividerActiveWidth;

  /// The room between two panels, with the line in the middle. Never less than
  /// the line, which is all there is by default.
  final double? dividerExtent;

  /// The width of the part that can be grabbed, which lies over the panels and
  /// takes no room. At least 24 on a phone or a tablet unless it is set here.
  final double? dividerGrabExtent;

  /// How long the line takes to change under the pointer.
  final Duration? dividerDuration;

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
    this.dividerGrabExtent,
    this.dividerDuration,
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
      dividerGrabExtent: dividerGrabExtent ?? other.dividerGrabExtent,
      dividerDuration: dividerDuration ?? other.dividerDuration,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      focusRingWidth: focusRingWidth ?? other.focusRingWidth,
    );
  }
}

/// Panels side by side, or one above the other, with a line between them that is
/// dragged to resize them.
///
/// With the keyboard, the arrow keys step a line, Home and End take it as far
/// as it goes, and Enter closes or opens a panel beside it that can collapse.
///
/// ```dart
/// RefractionResizableLayout(
///   defaultSizes: const [30, 70],
///   minSizes: const [20, 40],
///   children: const [NoteList(), Note()],
/// )
/// ```
///
/// Sizes in pixels and panels that collapse are said in [panes].
///
/// Panels side by side in a place with no end below, such as a page that
/// scrolls, are as high as the highest of them. Each then has to be able to say
/// how high it would be, which a [LayoutBuilder] in it cannot.
///
/// A panel may come and go: the others share its room while it is away, and it
/// has its former size when it returns. Give such children a [Key], so that they
/// are known again.
class RefractionResizableLayout extends StatefulWidget {
  /// The widgets to display within the resizable panels.
  final List<Widget> children;

  /// Whether the panels stand side by side or one above the other.
  final Axis orientation;

  /// Initial sizes in percentages (0.0 to 100.0). Should sum to 100. The panels
  /// are equal without them, or when there is not one for each panel.
  final List<double>? defaultSizes;

  /// Minimum sizes in percentages (0.0 to 100.0) for each panel.
  final List<double>? minSizes;

  /// Maximum sizes in percentages (0.0 to 100.0) for each panel.
  final List<double>? maxSizes;

  /// Sizes in pixels, and panels that collapse: one entry for each panel, in
  /// their order. What an entry sets goes before the three lists of percentages.
  final List<RefractionResizablePaneOptions>? panes;

  /// Which panels are closed, one entry for each, when the app keeps track of
  /// it itself. Change it in [onCollapsedChanged].
  final List<bool>? collapsed;

  /// The panels that are closed at first, when [collapsed] is not given.
  final List<bool>? initialCollapsed;

  /// Called when a panel was closed or opened: by its line, or with the Enter
  /// key on it.
  final ValueChanged<List<bool>>? onCollapsedChanged;

  /// Called with the new sizes whenever a line moves: pixels for a panel whose
  /// size is in pixels, percentages for the others, and 0 for a closed one.
  final ValueChanged<List<double>>? onSizesChanged;

  /// What a screen reader calls a line; it adds the size of the panel before it.
  final String dividerLabel;

  /// What it calls each line, where there are several: the first is between the
  /// first two panels. A line that has none is called [dividerLabel].
  final List<String>? dividerLabels;

  /// The look of this one layout. What it leaves out comes from the
  /// [RefractionResizableLayoutStyle] of the theme, and then from its tokens.
  final RefractionResizableLayoutStyle? style;

  /// Creates a layout with a line between each two of its [children].
  const RefractionResizableLayout({
    super.key,
    required this.children,
    Axis? orientation,
    @Deprecated('Use orientation') Axis? direction,
    this.defaultSizes,
    this.minSizes,
    this.maxSizes,
    this.panes,
    this.collapsed,
    this.initialCollapsed,
    this.onCollapsedChanged,
    ValueChanged<List<double>>? onSizesChanged,
    @Deprecated('Use onSizesChanged') ValueChanged<List<double>>? onResize,
    this.dividerLabel = 'Resize',
    this.dividerLabels,
    this.style,
  }) : orientation = orientation ?? direction ?? Axis.horizontal,
       onSizesChanged = onSizesChanged ?? onResize;

  /// The former name of [orientation].
  @Deprecated('Use orientation')
  Axis get direction => orientation;

  /// The former name of [onSizesChanged].
  @Deprecated('Use onSizesChanged')
  ValueChanged<List<double>>? get onResize => onSizesChanged;

  @override
  State<RefractionResizableLayout> createState() =>
      _RefractionResizableLayoutState();
}

class _RefractionResizableLayoutState extends State<RefractionResizableLayout> {
  late PaneSizes _sizes;

  /// Which panel is which: its key, or its place among the children.
  late List<Object> _ids;

  /// What the panels that have gone had, for when they return.
  final Map<Object, KeptPane> _gone = {};

  /// Whether a line was moved. Until then the sizes are the ones that the app
  /// gives, also when a panel comes or goes.
  bool _moved = false;

  @override
  void initState() {
    super.initState();
    _ids = _readIds();
    _sizes = _readSizes();
  }

  @override
  void didUpdateWidget(covariant RefractionResizableLayout oldWidget) {
    super.didUpdateWidget(oldWidget);
    final ids = _readIds();
    final rules = _readRules();
    final same = ids.length == _ids.length && ids.indexed.every(_isInPlace);
    if (!same) {
      _sizes = _moved ? _carryOver(ids, rules) : _readSizes();
      _ids = ids;
    } else if (rules.indexed.any(
      (rule) => rule.$2.size.inPixels != _sizes.panes[rule.$1].size.inPixels,
    )) {
      _sizes = _readSizes();
    } else {
      _sizes = _sizes.withRules(rules);
    }
    // One that does not collapse any more opens.
    _sizes = _sizes.withCollapsed(_sizes.collapsed);
  }

  bool _isInPlace((int, Object) id) => _ids[id.$1] == id.$2;

  List<Object> _readIds() {
    final known = <Object>{};
    return [
      for (final (index, child) in widget.children.indexed)
        // The same key twice names neither of them.
        if (child.key case final key? when known.add(key)) key else index,
    ];
  }

  List<PaneRule> _readRules() => paneRules(
    widget.children.length,
    panes: widget.panes,
    defaultSizes: widget.defaultSizes,
    minSizes: widget.minSizes,
    maxSizes: widget.maxSizes,
  );

  PaneSizes _readSizes() => PaneSizes.initial(
    _readRules(),
    widget.collapsed ?? widget.initialCollapsed ?? const [],
  );

  PaneSizes _carryOver(List<Object> ids, List<PaneRule> rules) {
    final before = {
      for (final (index, id) in _ids.indexed) id: _sizes.keptAt(index),
    };
    final carried = PaneSizes.carriedOver(
      rules,
      kept: [for (final id in ids) before[id] ?? _gone[id]],
      coming: [for (final id in ids) !before.containsKey(id)],
      room: _sizes.room,
    );
    _gone
      ..addAll(before)
      ..removeWhere((id, _) => ids.contains(id));
    return carried;
  }

  void _change(PaneSizes next) {
    final before = _sizes.collapsed;
    setState(() {
      _sizes = next;
      _moved = true;
    });
    widget.onSizesChanged?.call([...next.sizes]);
    if (next.collapsed.indexed.any((pane) => pane.$2 != before[pane.$1])) {
      widget.onCollapsedChanged?.call([...next.collapsed]);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Also after a drag that the app did not go along with.
    if (widget.collapsed case final collapsed?) {
      _sizes = _sizes.withCollapsed(collapsed);
    }
    final theme = context.refractionTheme;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final line = style?.dividerWidth ?? theme.lineWidth;
    final extent = math.max(line, style?.dividerExtent ?? 0);
    final grabbed =
        style?.dividerGrabExtent ??
        [
          line + 8,
          extent,
          if (TouchArea.byFinger(context)) 24.0,
        ].reduce(math.max);

    return LayoutBuilder(
      builder: (context, constraints) {
        final whole = widget.orientation == Axis.horizontal
            ? constraints.maxWidth
            : constraints.maxHeight;
        assert(
          whole.isFinite,
          'A RefractionResizableLayout shares the room that it is given, so it '
          'cannot stand where there is no end to it along its panes.',
        );
        // Side by side with no end below, they are as high as the highest.
        final asHighAsContent =
            widget.orientation == Axis.horizontal &&
            !constraints.hasBoundedHeight;
        final count = _ids.length;
        _sizes = _sizes.inRoom(math.max(0, whole - (count - 1) * extent));
        final lengths = _sizes.place();
        final starts = [0.0];
        for (final length in lengths) {
          starts.add(starts.last + length + extent);
        }

        Widget pane(int index) => _inReadingOrder(
          2 * index,
          Visibility(
            // Nobody tabs into what has no room.
            visible:
                !_sizes.collapsed[index] || _sizes.panes[index].rail.value > 0,
            maintainState: true,
            // What is too large for its pane stays out of the next.
            child: ClipRect(child: widget.children[index]),
          ),
        );

        return Stack(
          clipBehavior: Clip.none,
          children: [
            if (asHighAsContent)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: extent,
                  children: [
                    for (final (index, id) in _ids.indexed)
                      SizedBox(
                        key: ValueKey(id),
                        width: lengths[index],
                        child: pane(index),
                      ),
                  ],
                ),
              )
            else
              for (final (index, id) in _ids.indexed)
                _at(
                  start: starts[index],
                  length: lengths[index],
                  key: ValueKey(id),
                  child: pane(index),
                ),
            // Over the panels, so that a line is easy to grab.
            for (var index = 0; index < count - 1; index++)
              _buildDivider(
                index,
                center: starts[index + 1] - extent / 2,
                grabbed: math.min(grabbed, whole),
                whole: whole,
                line: line,
                style: style,
              ),
          ],
        );
      },
    );
  }

  /// [child] with a place along the layout, as wide or high as the layout.
  Widget _at({
    required double start,
    required double length,
    required Key key,
    required Widget child,
  }) => widget.orientation == Axis.horizontal
      ? PositionedDirectional(
          key: key,
          start: start,
          width: length,
          top: 0,
          bottom: 0,
          child: child,
        )
      : PositionedDirectional(
          key: key,
          top: start,
          height: length,
          start: 0,
          end: 0,
          child: child,
        );

  Widget _buildDivider(
    int index, {
    required double center,
    required double grabbed,
    required double whole,
    required double line,
    required RefractionResizableLayoutStyle? style,
  }) {
    // At an edge of the layout all of it stays within reach.
    final start = (center - grabbed / 2).clamp(0.0, whole - grabbed);
    final before = center - start;
    final after = start + grabbed - center;
    final around = math.min(before, after);
    return _at(
      start: start,
      length: grabbed,
      key: ValueKey(('divider', index)),
      child: _inReadingOrder(
        2 * index + 1,
        _ResizableDivider(
          index: index,
          sizes: _sizes,
          onChanged: _change,
          orientation: widget.orientation,
          label:
              widget.dividerLabels?.elementAtOrNull(index) ??
              widget.dividerLabel,
          width: line,
          around: widget.orientation == Axis.horizontal
              ? EdgeInsetsDirectional.only(
                  start: before - around,
                  end: after - around,
                )
              : EdgeInsets.only(top: before - around, bottom: after - around),
          style: style,
        ),
      ),
    );
  }

  /// [child] read as the [place]th part from the start of the layout: the
  /// dividers lie over the panes, but each is read between its two.
  Widget _inReadingOrder(int place, Widget child) => Semantics(
    container: true,
    explicitChildNodes: true,
    sortKey: OrdinalSortKey(place.toDouble()),
    child: child,
  );
}

/// The line between two panels with the part around it that can be grabbed.
class _ResizableDivider extends StatefulWidget {
  final int index;
  final PaneSizes sizes;
  final ValueChanged<PaneSizes> onChanged;
  final Axis orientation;
  final String label;

  /// The width of the line at rest.
  final double width;

  /// What puts the line in its place where that is not the middle.
  final EdgeInsetsGeometry around;
  final RefractionResizableLayoutStyle? style;

  const _ResizableDivider({
    required this.index,
    required this.sizes,
    required this.onChanged,
    required this.orientation,
    required this.label,
    required this.width,
    required this.around,
    required this.style,
  });

  @override
  State<_ResizableDivider> createState() => _ResizableDividerState();
}

class _ResizableDividerState extends State<_ResizableDivider> {
  /// How far one press of an arrow key moves the line, in percent.
  static const double _keyStep = 5;

  bool _hovered = false;
  bool _focused = false;

  /// The sizes when the drag began, null when there is none, and how far it has
  /// gone since. A pointer that comes back from beyond a limit then meets the
  /// line where it left it.
  PaneSizes? _before;
  double _dragged = 0;

  bool get _horizontal => widget.orientation == Axis.horizontal;

  /// Sizes count from the start: on the right when read from right to left.
  bool get _reversed =>
      _horizontal && Directionality.of(context) == TextDirection.rtl;

  @override
  void didUpdateWidget(covariant _ResizableDivider oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Other panels than those that the drag began with.
    if (widget.sizes.panes.length != oldWidget.sizes.panes.length) {
      _before = null;
    }
  }

  void _startDrag(DragStartDetails _) => setState(() {
    _before = widget.sizes;
    _dragged = 0;
  });

  void _drag(DragUpdateDetails details) {
    final before = _before;
    if (before == null || before.room <= 0) return;
    _dragged += _reversed ? -details.primaryDelta! : details.primaryDelta!;
    widget.onChanged(before.moved(widget.index, _dragged / before.room * 100));
  }

  void _endDrag() => setState(() => _before = null);

  void _step(double percent) =>
      widget.onChanged(widget.sizes.stepped(widget.index, percent));

  void _goTo({required bool end}) =>
      widget.onChanged(widget.sizes.movedToLimit(widget.index, end: end));

  void _toggle() => widget.onChanged(widget.sizes.toggledAt(widget.index));

  String _said(PaneSizes sizes) => '${sizes.percentAt(widget.index).round()}%';

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final style = widget.style;
    final active = _hovered || _before != null;
    final width = active
        ? style?.dividerActiveWidth ?? widget.width + 2
        : widget.width;
    final (less, more) = !_horizontal
        ? (LogicalKeyboardKey.arrowUp, LogicalKeyboardKey.arrowDown)
        : _reversed
        ? (LogicalKeyboardKey.arrowRight, LogicalKeyboardKey.arrowLeft)
        : (LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.arrowRight);
    final collapses = widget.sizes.collapsibleAt(widget.index) != null;

    return MouseRegion(
      cursor: _horizontal
          ? SystemMouseCursors.resizeLeftRight
          : SystemMouseCursors.resizeUpDown,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Semantics(
        slider: true,
        label: widget.label,
        value: _said(widget.sizes),
        increasedValue: _said(widget.sizes.stepped(widget.index, _keyStep)),
        decreasedValue: _said(widget.sizes.stepped(widget.index, -_keyStep)),
        onIncrease: () => _step(_keyStep),
        onDecrease: () => _step(-_keyStep),
        onTap: collapses ? _toggle : null,
        child: CallbackShortcuts(
          bindings: {
            SingleActivator(less): () => _step(-_keyStep),
            SingleActivator(more): () => _step(_keyStep),
            const SingleActivator(LogicalKeyboardKey.home): () =>
                _goTo(end: false),
            const SingleActivator(LogicalKeyboardKey.end): () =>
                _goTo(end: true),
            if (collapses)
              const SingleActivator(
                LogicalKeyboardKey.enter,
                includeRepeats: false,
              ): _toggle,
          },
          child: FocusableActionDetector(
            mouseCursor: MouseCursor.defer,
            onShowFocusHighlight: (shown) => setState(() => _focused = shown),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              // The line stays under the pointer, also when the drag had to be
              // told from a scroll first.
              dragStartBehavior: DragStartBehavior.down,
              onHorizontalDragStart: _horizontal ? _startDrag : null,
              onHorizontalDragUpdate: _horizontal ? _drag : null,
              onHorizontalDragEnd: _horizontal ? (_) => _endDrag() : null,
              onHorizontalDragCancel: _horizontal ? _endDrag : null,
              onVerticalDragStart: _horizontal ? null : _startDrag,
              onVerticalDragUpdate: _horizontal ? null : _drag,
              onVerticalDragEnd: _horizontal ? null : (_) => _endDrag(),
              onVerticalDragCancel: _horizontal ? null : _endDrag,
              child: Padding(
                padding: widget.around,
                child: Center(
                  child: AnimatedContainer(
                    duration: motionOf(context, style?.dividerDuration),
                    curve: theme.motionCurve,
                    width: _horizontal ? width : double.infinity,
                    height: _horizontal ? double.infinity : width,
                    color: active
                        ? style?.dividerActiveColor ?? theme.colors.primary
                        : style?.dividerColor ?? theme.colors.border,
                    foregroundDecoration: focusRing(
                      shown: _focused,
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
}
