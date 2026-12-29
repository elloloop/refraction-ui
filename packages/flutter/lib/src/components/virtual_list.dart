import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../internal/keyboard_scroll_region.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';

/// Which end of a [RefractionVirtualList] it holds on to.
enum RefractionVirtualListAnchor {
  /// A list read from the top.
  start,

  /// A history, such as a chat: it opens at the bottom, short content sits at
  /// the bottom, and it follows new items while the reader is at the end.
  end,
}

/// Where an item lands in the view when a list is scrolled to it.
enum RefractionVirtualListAlign {
  /// Move as little as shows it: not at all if it is already in view.
  auto,

  /// At the top.
  start,

  /// In the middle.
  center,

  /// At the bottom.
  end,
}

/// The items in view: from [start] up to, and without, [end].
typedef RefractionVisibleRange = ({int start, int end});

/// Scrolls a [RefractionVirtualList] from outside. It does nothing while no
/// list holds it.
class RefractionVirtualListController {
  _RefractionVirtualListState<Object?>? _state;

  /// Shows the item at [index], or the nearest one there is. [duration]
  /// animates the way there, unless the system asks for less motion.
  void scrollToIndex(
    int index, {
    RefractionVirtualListAlign align = RefractionVirtualListAlign.auto,
    Duration duration = Duration.zero,
  }) => _state?._scrollToIndex(index, align, duration);

  /// Shows the item with [key]. An unknown key does nothing.
  void scrollToKey(
    Object key, {
    RefractionVirtualListAlign align = RefractionVirtualListAlign.auto,
    Duration duration = Duration.zero,
  }) {
    final index = _state?._indexes[key];
    if (index != null) _state!._scrollToIndex(index, align, duration);
  }

  /// Goes to the end. A list anchored there follows new items again. [duration]
  /// animates the way there, unless the system asks for less motion.
  void scrollToEnd({Duration duration = Duration.zero}) =>
      _state?._scrollToEnd(duration);

  /// Whether the end of the list is in view.
  bool get isAtEnd => _state?._atEnd ?? false;
}

/// The look of a [RefractionVirtualList].
///
/// What a field leaves out comes from the theme's tokens. The items have their
/// own look.
class RefractionVirtualListStyle
    extends RefractionComponentStyle<RefractionVirtualListStyle> {
  /// The ring around the list while it has the keyboard's focus.
  final Color? focusRingColor;

  /// Creates a style. Everything is optional.
  const RefractionVirtualListStyle({this.focusRingColor});

  @override
  RefractionVirtualListStyle merge(RefractionVirtualListStyle? other) =>
      RefractionVirtualListStyle(
        focusRingColor: focusRingColor ?? other?.focusRingColor,
      );
}

/// A long list of items of any height that builds only those near the view.
///
/// Items are known by their [itemKey]. When older items are put before them or
/// new ones after, what the reader is looking at does not move, except that a
/// list anchored at the end follows new items while the reader is there. Items
/// added or removed in the middle may move the view.
///
/// The focused item stays built while the reader scrolls. An item that is
/// scrolled far away, or passed over by a jump, is thrown out with its state,
/// so keep what must last outside the item. If a jump throws out the focused
/// item, the list takes the focus.
///
/// The list takes focus while it can scroll: arrows, Page Up, Page Down, Home
/// and End move it. A screen reader is told a list and its items.
///
/// ```dart
/// RefractionVirtualList<Message>(
///   items: messages,
///   itemKey: (message) => message.id,
///   anchor: RefractionVirtualListAnchor.end,
///   itemBuilder: (context, message, index) => Text(message.body),
/// )
/// ```
class RefractionVirtualList<T> extends StatefulWidget {
  /// Every item. Give a new list to change them.
  final List<T> items;

  /// Names an item. No two items have the same key.
  final Object Function(T item) itemKey;

  /// Draws one item.
  final Widget Function(BuildContext context, T item, int index) itemBuilder;

  /// Which end the list holds on to.
  final RefractionVirtualListAnchor anchor;

  /// Scrolls the list from outside.
  final RefractionVirtualListController? controller;

  /// A guess at an item's height, used to decide how far past the view to
  /// build.
  final double estimatedItemSize;

  /// How many items of [estimatedItemSize] are built past each edge.
  final int overscan;

  /// How close to the end still counts as at the end, in pixels.
  final double atEndThreshold;

  /// Told at the start, and then whenever the end comes into or leaves view.
  final ValueChanged<bool>? onAtEndChange;

  /// Told which items are in view whenever that changes.
  final ValueChanged<RefractionVisibleRange>? onRangeChange;

  /// Whether new items at the end are read out while the reader is there, as
  /// for a chat or a log.
  final bool announceNewItems;

  /// Names the list for a screen reader.
  final String? semanticLabel;

  /// The look of this one list, before the theme's own style.
  final RefractionVirtualListStyle? style;

  /// Creates a list.
  const RefractionVirtualList({
    super.key,
    required this.items,
    required this.itemKey,
    required this.itemBuilder,
    this.anchor = RefractionVirtualListAnchor.start,
    this.controller,
    this.estimatedItemSize = 48,
    this.overscan = 4,
    this.atEndThreshold = 32,
    this.onAtEndChange,
    this.onRangeChange,
    this.announceNewItems = false,
    this.semanticLabel,
    this.style,
  }) : assert(estimatedItemSize > 0, 'estimatedItemSize must be more than 0'),
       assert(overscan >= 0, 'overscan must not be negative'),
       assert(atEndThreshold >= 0, 'atEndThreshold must not be negative');

  @override
  State<RefractionVirtualList<T>> createState() =>
      _RefractionVirtualListState<T>();
}

/// The item the view counts from: the ones before it grow upwards and the ones
/// after it downwards, so that adding at either end moves nothing.
typedef _Pivot = ({Object key, bool above});

class _RefractionVirtualListState<T> extends State<RefractionVirtualList<T>> {
  final _scroll = ScrollController();
  final _focusNode = FocusNode(debugLabel: 'RefractionVirtualList');
  final _center = GlobalKey();
  final _built = <Object, BuildContext>{};
  var _keys = <Object>[];
  var _indexes = <Object, int>{};
  _Pivot? _pivot;

  /// The newest item since the list was made, to be read out.
  Object? _arrived;
  late bool _atEnd = _toEnd;
  bool? _toldAtEnd;
  RefractionVisibleRange? _toldRange;
  double _maxExtent = 0;
  double _pixels = 0;
  Object? _focused;
  bool _scheduled = false;

  /// Counts what has asked the view to move, so a late correction is dropped.
  int _steer = 0;

  /// Set after a jump that may have gone past what there is to show.
  bool _clamp = false;

  bool get _toEnd => widget.anchor == RefractionVirtualListAnchor.end;

  /// The top of the view for a list anchored at the start, the bottom for one
  /// anchored at the end.
  double get _origin => _toEnd ? 1 : 0;

  _Pivot? get _rest => _keys.isEmpty
      ? null
      : (key: _toEnd ? _keys.last : _keys.first, above: _toEnd);

  /// How many items are above the point the view counts from.
  int get _split {
    final pivot = _pivot;
    if (pivot == null) return 0;
    return _indexes[pivot.key]! + (pivot.above ? 1 : 0);
  }

  void _readKeys() {
    _keys = [for (final item in widget.items) widget.itemKey(item)];
    _indexes = {for (final (i, key) in _keys.indexed) key: i};
    assert(_indexes.length == _keys.length, 'item keys must be unique');
  }

  @override
  void initState() {
    super.initState();
    _readKeys();
    _pivot = _rest;
    widget.controller?._state = this;
    _schedule();
  }

  @override
  void didUpdateWidget(RefractionVirtualList<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      if (oldWidget.controller?._state == this) {
        oldWidget.controller!._state = null;
      }
      widget.controller?._state = this;
    }
    final before = _keys;
    _readKeys();
    if (before.isNotEmpty &&
        _keys.isNotEmpty &&
        _keys.last != before.last &&
        !before.contains(_keys.last)) {
      _arrived = _keys.last;
    }
    if (before.isEmpty ||
        oldWidget.anchor != widget.anchor ||
        _restsAfter(before)) {
      _pivot = _rest;
      if (_scroll.hasClients) _scroll.position.correctPixels(0);
    } else {
      _pivot = _survivor(before);
    }
    _schedule();
  }

  /// Whether a reader at the end can be kept there by counting from the new
  /// last item: when that keeps every item on its side, or when so many came
  /// that walking to them would build them all.
  bool _restsAfter(List<Object> before) {
    if (!_toEnd || !_atEnd) return false;
    if (_keys.isEmpty) return true;
    if (_keys.last == before.last) return false;
    if (_pivot == (key: before.last, above: true)) return true;
    final last = _indexes[before.last];
    return last == null || _keys.length - 1 - last > 50;
  }

  /// The pivot, or the nearest item to it that is still there.
  _Pivot? _survivor(List<Object> before) {
    final pivot = _pivot;
    if (pivot == null || _indexes.containsKey(pivot.key)) return pivot;
    final at = before.indexOf(pivot.key);
    for (var step = 1; step < before.length; step++) {
      for (final (index, above) in [(at - step, true), (at + step, false)]) {
        if (index >= 0 &&
            index < before.length &&
            _indexes.containsKey(before[index])) {
          return (key: before[index], above: above);
        }
      }
    }
    return _rest;
  }

  @override
  void dispose() {
    if (widget.controller?._state == this) widget.controller!._state = null;
    _scroll.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _schedule() {
    if (_scheduled) return;
    _scheduled = true;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        _scheduled = false;
        if (mounted) _settle();
      })
      ..ensureVisualUpdate();
  }

  /// The built items that are laid out, with their top and bottom in the view.
  Map<int, (double, double)> _laidOut() {
    final list = context.findRenderObject()!;
    final places = <int, (double, double)>{};
    for (final MapEntry(:key, :value) in _built.entries) {
      final index = _indexes[key];
      final box = value.findRenderObject();
      if (index == null || box is! RenderBox || !box.attached) continue;
      RenderObject? node = box;
      while (node != null &&
          node.parentData is! SliverMultiBoxAdaptorParentData) {
        node = node.parent;
      }
      // An item kept for its focus is not placed anywhere.
      if ((node?.parentData as SliverMultiBoxAdaptorParentData?)?.keptAlive ??
          true) {
        continue;
      }
      final top = box.localToGlobal(Offset.zero, ancestor: list).dy;
      places[index] = (top, top + box.size.height);
    }
    return places;
  }

  /// Runs after a frame: puts short content back in place, keeps a jump within
  /// the content, and reports what is in view.
  void _settle() {
    if (!_scroll.hasClients) return;
    final position = _scroll.position;
    final height = position.viewportDimension;
    // Follow items added at the end, or an item there that grew.
    if (_toEnd &&
        _atEnd &&
        position.pixels == _pixels &&
        position.maxScrollExtent > _maxExtent + 0.5 &&
        !position.isScrollingNotifier.value) {
      _maxExtent = position.maxScrollExtent;
      _pixels = position.maxScrollExtent;
      position.jumpTo(position.maxScrollExtent);
      _schedule();
      return;
    }
    final places = _laidOut();

    final short =
        places.length == _keys.length &&
        places.values.fold<double>(0, (sum, p) => sum + p.$2 - p.$1) <= height;
    if (short && (_pivot != _rest || position.pixels != 0)) {
      setState(() => _pivot = _rest);
      position.jumpTo(0);
      _schedule();
      return;
    }
    if (_clamp) {
      _clamp = false;
      final double last = math.max(
        position.minScrollExtent,
        position.maxScrollExtent,
      );
      final inside = position.pixels.clamp(position.minScrollExtent, last);
      if (inside != position.pixels) {
        position.jumpTo(inside);
        _schedule();
        return;
      }
    }
    // The view counts from one item, so the content can stop short of an edge
    // without the scroll view knowing.
    if (!short && !position.isScrollingNotifier.value) {
      final first = places[0];
      final last = places[_keys.length - 1];
      final gap = last != null && last.$2 < height - 0.5
          ? last.$2 - height
          : first != null && first.$1 > 0.5
          ? first.$1
          : 0.0;
      if (gap != 0) {
        position.jumpTo(position.pixels + gap);
        _schedule();
        return;
      }
    }
    _report(places, height);
  }

  void _report(Map<int, (double, double)> places, double height) {
    final position = _scroll.position;
    _maxExtent = position.maxScrollExtent;
    _pixels = position.pixels;
    // The last item itself says how far the end is. The scroll view does not
    // know where its content stops while it counts from below the view.
    final last = places[_keys.length - 1];
    final left = last != null
        ? last.$2 - height
        : position.maxScrollExtent - position.pixels;
    final atEnd = left <= widget.atEndThreshold;
    if (atEnd != _atEnd) setState(() => _atEnd = atEnd);
    if (_toldAtEnd != atEnd) {
      _toldAtEnd = atEnd;
      widget.onAtEndChange?.call(atEnd);
    }
    final seen = [
      for (final MapEntry(:key, :value) in places.entries)
        if (value.$2 > 0.5 && value.$1 < height - 0.5) key,
    ]..sort();
    final range = seen.isEmpty
        ? (start: 0, end: 0)
        : (start: seen.first, end: seen.last + 1);
    if (_toldRange != range) {
      _toldRange = range;
      widget.onRangeChange?.call(range);
    }
  }

  /// Counts the view from [pivot], with that point [fromTop] pixels down.
  void _jump(_Pivot pivot, double fromTop) {
    final focused = _indexes[_focused];
    final split = _indexes[pivot.key]! + (pivot.above ? 1 : 0);
    // An item that changes sides is built anew.
    if (focused != null && (focused < _split) != (focused < split)) {
      _focusNode.requestFocus();
    }
    setState(() => _pivot = pivot);
    final position = _scroll.position;
    position.jumpTo(_origin * position.viewportDimension - fromTop);
    _clamp = true;
    _schedule();
  }

  /// The top and bottom of an item that is not built, counted from the nearest
  /// built one with the estimated size for each item between.
  (double, double)? _guess(Map<int, (double, double)> places, int target) {
    if (places.isEmpty) return null;
    final size = widget.estimatedItemSize;
    final first = places.keys.reduce(math.min);
    final last = places.keys.reduce(math.max);
    final top = target > last
        ? places[last]!.$2 + (target - last - 1) * size
        : places[first]!.$1 - (first - target) * size;
    return (top, top + size);
  }

  void _scrollToIndex(
    int index,
    RefractionVirtualListAlign align,
    Duration duration,
  ) {
    if (_keys.isEmpty || !_scroll.hasClients) return;
    final target = index.clamp(0, _keys.length - 1);
    final key = _keys[target];
    final position = _scroll.position;
    final height = position.viewportDimension;
    final places = _laidOut();
    var place = places[target];
    final animate =
        duration > Duration.zero && !MediaQuery.disableAnimationsOf(context);
    final steer = ++_steer;
    var to = align;
    if (to == RefractionVirtualListAlign.auto) {
      if (place != null && place.$1 >= -0.5 && place.$2 <= height + 0.5) return;
      final tall = place != null && place.$2 - place.$1 > height;
      final first = places.keys.fold(_keys.length, math.min);
      final above = place != null ? place.$1 < 0 : target < first;
      to = above || tall
          ? RefractionVirtualListAlign.start
          : RefractionVirtualListAlign.end;
    }

    // A row not yet built is travelled to where it is thought to be.
    final built = place != null;
    if (animate) place ??= _guess(places, target);

    if (place != null) {
      final (top, bottom) = place;
      final move = switch (to) {
        RefractionVirtualListAlign.start => top,
        RefractionVirtualListAlign.center => (top + bottom - height) / 2,
        _ => bottom - height,
      };
      // Past the ends of what is known, the extents are still a guess.
      final goal = position.pixels + move;
      if (animate) {
        position
            .animateTo(goal, duration: duration, curve: Curves.easeOut)
            .whenComplete(() {
              if (!mounted) return;
              // On the way the real heights were measured: aim once more,
              // unless the reader has taken over.
              if (!built && steer == _steer) {
                _scrollToIndex(target, to, Duration.zero);
              }
              _clamp = true;
              _schedule();
            });
      } else {
        position.jumpTo(goal);
        _clamp = true;
        _schedule();
      }
      return;
    }

    switch (to) {
      case RefractionVirtualListAlign.start:
        _jump((key: key, above: false), 0);
      case RefractionVirtualListAlign.center:
        _jump((key: key, above: false), height / 2);
        // Its height is known only once it is built.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final built = mounted ? _laidOut()[target] : null;
          if (built == null) return;
          position.jumpTo(position.pixels + (built.$2 - built.$1) / 2);
          _clamp = true;
          _schedule();
        });
      case _:
        _jump((key: key, above: true), height);
    }
  }

  void _scrollToEnd([Duration duration = Duration.zero]) {
    if (_keys.isEmpty || !_scroll.hasClients) return;
    final last = _keys.length - 1;
    if (duration > Duration.zero && !MediaQuery.disableAnimationsOf(context)) {
      return _scrollToIndex(last, RefractionVirtualListAlign.end, duration);
    }
    _steer++;
    _atEnd = true;
    _jump((key: _keys.last, above: true), _scroll.position.viewportDimension);
  }

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    // Someone editing text in a row keeps Home and End for the cursor.
    final editing = FocusManager.instance.primaryFocus?.context
        ?.findAncestorStateOfType<EditableTextState>();
    final keys = HardwareKeyboard.instance;
    if (event is KeyUpEvent ||
        editing != null ||
        keys.isShiftPressed ||
        keys.isControlPressed ||
        keys.isMetaPressed ||
        keys.isAltPressed) {
      return KeyEventResult.ignored;
    }
    if (event.logicalKey == LogicalKeyboardKey.home) {
      _scrollToIndex(0, RefractionVirtualListAlign.start, Duration.zero);
    } else if (event.logicalKey == LogicalKeyboardKey.end) {
      _scrollToEnd();
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  Widget _item(BuildContext context, int index) {
    final key = _keys[index];
    Widget child = widget.itemBuilder(context, widget.items[index], index);
    if (widget.announceNewItems && key == _arrived && _atEnd) {
      child = Semantics(container: true, liveRegion: true, child: child);
    }
    return _Item(
      key: ValueKey(key),
      id: key,
      built: _built,
      onFocusChange: (focused) {
        if (focused) {
          _focused = key;
        } else if (_focused == key) {
          _focused = null;
        }
      },
      // One node for the item and its place, right under the list's.
      child: Semantics(
        container: true,
        role: SemanticsRole.listItem,
        child: IndexedSemantics(index: index, child: child),
      ),
    );
  }

  /// The items above or below the point the view counts from.
  Widget _sliver({
    required int count,
    required int Function(int) index,
    Key? key,
  }) => SliverSemantics(
    key: key,
    // Each side of the point counted from is told as a list, as an item's
    // parent must be one. An empty side is told as nothing.
    container: count > 0,
    explicitChildNodes: count > 0,
    role: count > 0 ? SemanticsRole.list : null,
    sliver: SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, i) => _item(context, index(i)),
        childCount: count,
        addSemanticIndexes: false,
        findChildIndexCallback: (childKey) {
          final at = _indexes[(childKey as ValueKey<Object>).value];
          if (at == null) return null;
          // The mapping is its own reverse, up or down.
          final i = (at - index(0)).abs();
          return i < count && index(i) == at ? i : null;
        },
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final split = _split;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        includeSemantics: false,
        onKeyEvent: _onKeyEvent,
        child: KeyboardScrollRegion(
          vertical: _scroll,
          focusNode: _focusNode,
          semanticLabel: widget.semanticLabel,
          // Outside the list, as the outline of a page.
          ringGap: context.refractionTheme.focusRingWidth,
          // Its own go to the first and last item, built or not.
          homeAndEnd: false,
          ringColor: RefractionComponentStyle.resolve(
            context,
            widget.style,
          )?.focusRingColor,
          child: NotificationListener<ScrollMetricsNotification>(
            onNotification: (notification) {
              if (notification.depth == 0) _schedule();
              return false;
            },
            child: NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                if (notification.depth == 0) _schedule();
                return false;
              },
              child: Listener(
                // The reader's own scrolling ends a scroll that was asked for.
                onPointerDown: (_) => _steer++,
                onPointerSignal: (_) => _steer++,
                child: Scrollbar(
                  controller: _scroll,
                  child: CustomScrollView(
                    controller: _scroll,
                    center: _center,
                    anchor: _origin,
                    semanticChildCount: _keys.length,
                    scrollCacheExtent: ScrollCacheExtent.pixels(
                      widget.overscan * widget.estimatedItemSize,
                    ),
                    slivers: [
                      _sliver(count: split, index: (i) => split - 1 - i),
                      _sliver(
                        key: _center,
                        count: _keys.length - split,
                        index: (i) => split + i,
                      ),
                    ],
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

/// Lets the list find a built item, and keeps it built while it has focus.
class _Item extends StatefulWidget {
  final Object id;
  final Map<Object, BuildContext> built;
  final ValueChanged<bool> onFocusChange;
  final Widget child;

  const _Item({
    super.key,
    required this.id,
    required this.built,
    required this.onFocusChange,
    required this.child,
  });

  @override
  State<_Item> createState() => _ItemState();
}

class _ItemState extends State<_Item> with AutomaticKeepAliveClientMixin {
  bool _focused = false;

  @override
  bool get wantKeepAlive => _focused;

  @override
  void initState() {
    super.initState();
    widget.built[widget.id] = context;
  }

  @override
  void dispose() {
    // The item may already be built anew elsewhere in the list.
    if (widget.built[widget.id] == context) widget.built.remove(widget.id);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    widget.built[widget.id] = this.context;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onFocusChange: (focused) {
        _focused = focused;
        updateKeepAlive();
        widget.onFocusChange(focused);
      },
      child: widget.child,
    );
  }
}
