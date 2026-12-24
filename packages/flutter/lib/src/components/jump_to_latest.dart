import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../internal/announce.dart';
import '../internal/frame_safe_notifier.dart';
import '../internal/pressable.dart';
import '../theme/refraction_theme.dart';

/// Scrolls a list to one of its items: the one with [key], or the one at
/// [index] when the list has no keys.
typedef RefractionScrollToItem =
    void Function(Object? key, int index, {required bool animate});

/// Knows whether a list is at its newest item, and how many items came in
/// while it was not.
///
/// Tell it of every change with [updateKeys], or with [updateCount] when the
/// items have no keys. With keys, older items that are loaded above are not
/// counted as new, and an item that is removed is no longer counted.
///
/// It works with a list whose newest item is at the end, and with a `reverse`
/// list, whose newest item is at the start.
///
/// ```dart
/// final latest = RefractionJumpToLatestController(
///   scrollController: scrollController,
///   keys: [for (final message in messages) message.id],
/// );
///
/// Stack(
///   children: [
///     ListView.builder(controller: scrollController, ...),
///     Positioned(
///       bottom: 16,
///       child: RefractionJumpToLatest(controller: latest),
///     ),
///   ],
/// )
/// ```
class RefractionJumpToLatestController extends FrameSafeNotifier {
  /// The scrolling of the list.
  final ScrollController scrollController;

  /// How far from the newest item, in pixels, still counts as being at it.
  final double threshold;

  /// Whether a list that is at its newest item goes on to the next one that
  /// comes in. A `reverse` list does so by itself.
  final bool stickToEnd;

  /// How the list goes to one item. [jumpToFirstUnread] needs it; without it,
  /// that goes to the newest item.
  final RefractionScrollToItem? scrollToItem;

  /// Creates a controller of a list with [keys], or with [count] items.
  RefractionJumpToLatestController({
    required this.scrollController,
    List<Object>? keys,
    int count = 0,
    this.threshold = 32,
    this.stickToEnd = false,
    this.scrollToItem,
  }) : assert(threshold >= 0, 'threshold must not be negative'),
       _keys = keys == null ? null : List.of(keys),
       _count = keys?.length ?? count {
    scrollController.addListener(measure);
    _measureAfterFrame();
  }

  static const _duration = Duration(milliseconds: 300);

  List<Object>? _keys;
  int _count;
  List<Object> _unread = const [];
  bool _atEnd = true;
  int _newCount = 0;

  /// Whether the newest item is in view.
  bool get atEnd => _atEnd;

  /// How many items came in since the newest one was in view.
  int get newCount => _newCount;

  /// The key of the first of the new items, if the items have keys.
  Object? get firstUnreadKey => _unread.isEmpty ? null : _unread.first;

  /// The index of the first of the new items.
  int? get firstUnreadIndex {
    if (_newCount == 0) return null;
    return _keys?.indexOf(_unread.first) ?? _count - _newCount;
  }

  /// Tells of the items now, by their keys, the newest last.
  void updateKeys(List<Object> keys) {
    final before = _keys;
    if (before != null && listEquals(before, keys)) return;
    if (!_atEnd) {
      final unread = {..._unread, ..._appended(before ?? const [], keys)};
      _unread = keys.where(unread.contains).toList();
      _newCount = _unread.length;
    }
    _keys = List.of(keys);
    _count = keys.length;
    _itemsChanged();
  }

  /// Tells how many items there are now.
  void updateCount(int count) {
    assert(count >= 0, 'count must not be negative');
    if (_keys == null && count == _count) return;
    final added = _atEnd || count < _count ? 0 : count - _count;
    _newCount = (_newCount + added).clamp(0, count);
    _keys = null;
    _unread = const [];
    _count = count;
    _itemsChanged();
  }

  /// The keys after the last one that was there before: those above it are
  /// older items, not new ones.
  static Iterable<Object> _appended(List<Object> before, List<Object> now) {
    if (before.isEmpty) return now;
    final index = {for (final (i, key) in now.indexed) key: i};
    for (final key in before.reversed) {
      if (index[key] case final i?) return now.skip(i + 1);
    }
    return const [];
  }

  void _itemsChanged() {
    notifyListeners();
    if (_atEnd && stickToEnd) {
      _settle();
    } else {
      _measureAfterFrame();
    }
  }

  void _measureAfterFrame() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!isDisposed) measure();
    });
  }

  ScrollPosition? get _position {
    if (scrollController.positions.length != 1) return null;
    final position = scrollController.position;
    return position.hasContentDimensions && position.hasPixels
        ? position
        : null;
  }

  static double _end(ScrollPosition position) =>
      axisDirectionIsReversed(position.axisDirection)
      ? position.minScrollExtent
      : position.maxScrollExtent;

  /// Looks again whether the newest item is in view. Scrolling and new items do
  /// this by themselves; a list that changes its height does not.
  void measure() {
    final position = _position;
    if (position == null) return;
    final atEnd = (_end(position) - position.pixels).abs() <= threshold;
    if (atEnd == _atEnd && !(atEnd && _newCount > 0)) return;
    _atEnd = atEnd;
    if (atEnd) _markRead();
    notifyListeners();
  }

  void _markRead() {
    _unread = const [];
    _newCount = 0;
  }

  /// Goes to the newest item.
  Future<void> jump({bool animate = true}) async {
    final position = _position;
    if (position == null) return;
    if (animate) {
      await position.animateTo(
        _end(position),
        duration: _duration,
        curve: Curves.easeOut,
      );
    }
    if (!isDisposed) _settle();
  }

  /// Puts the list at its end. A list learns how long it is while it gets
  /// there, so it looks again for some frames.
  void _settle([int frames = 5]) {
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        final position = isDisposed ? null : _position;
        if (position == null) return;
        final end = _end(position);
        if (position.pixels != end && frames > 0) {
          position.jumpTo(end);
          _settle(frames - 1);
        }
        measure();
      })
      ..scheduleFrame();
  }

  /// Goes to the first of the new items, or to the newest item if there are
  /// none or the controller has no [scrollToItem].
  void jumpToFirstUnread({bool animate = true}) {
    final index = firstUnreadIndex;
    final scrollToItem = this.scrollToItem;
    if (index == null || scrollToItem == null) {
      jump(animate: animate);
      return;
    }
    scrollToItem(firstUnreadKey, index, animate: animate);
    _markRead();
    notifyListeners();
    _measureAfterFrame();
  }

  @override
  void dispose() {
    scrollController.removeListener(measure);
    super.dispose();
  }
}

/// Where a [RefractionJumpToLatest] goes.
enum RefractionJumpTarget {
  /// To the newest item.
  latest,

  /// To the first item that came in while the reader was elsewhere.
  firstUnread,
}

/// A button over a list that goes back to its newest item, with the number of
/// items that came in meanwhile. It is hidden while that item is in view.
///
/// A screen reader says the number of new items, not more often than every
/// [announceDelay].
class RefractionJumpToLatest extends StatefulWidget {
  /// Knows where the list is.
  final RefractionJumpToLatestController controller;

  /// Where a press goes.
  final RefractionJumpTarget target;

  /// The words on the button when nothing new came in.
  final String latestLabel;

  /// The words on the button for a number of new items.
  final String Function(int count) formatNewCount;

  /// What a screen reader says for a number of new items. Defaults to the words
  /// on the button.
  final String Function(int count)? formatAnnouncement;

  /// How long new items are collected before a screen reader says how many.
  final Duration announceDelay;

  /// Creates a button that goes to the newest item of a list.
  const RefractionJumpToLatest({
    super.key,
    required this.controller,
    this.target = RefractionJumpTarget.latest,
    this.latestLabel = 'Jump to latest',
    this.formatNewCount = _newMessages,
    this.formatAnnouncement,
    this.announceDelay = const Duration(seconds: 1),
  });

  static String _newMessages(int count) =>
      count == 1 ? '1 new message' : '$count new messages';

  @override
  State<RefractionJumpToLatest> createState() => _RefractionJumpToLatestState();
}

class _RefractionJumpToLatestState extends State<RefractionJumpToLatest>
    with WidgetsBindingObserver {
  Timer? _announcement;
  late int _heard;

  @override
  void initState() {
    super.initState();
    _heard = widget.controller.newCount;
    widget.controller.addListener(_onChange);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didUpdateWidget(RefractionJumpToLatest old) {
    super.didUpdateWidget(old);
    if (old.controller == widget.controller) return;
    old.controller.removeListener(_onChange);
    widget.controller.addListener(_onChange);
    _announcement?.cancel();
    _heard = widget.controller.newCount;
  }

  @override
  void didChangeMetrics() => widget.controller._measureAfterFrame();

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _announcement?.cancel();
    widget.controller.removeListener(_onChange);
    super.dispose();
  }

  void _onChange() {
    final count = widget.controller.newCount;
    if (count == 0) {
      _announcement?.cancel();
    } else if (count > _heard && !(_announcement?.isActive ?? false)) {
      _announcement = Timer(widget.announceDelay, () {
        final format = widget.formatAnnouncement ?? widget.formatNewCount;
        announce(context, format(widget.controller.newCount));
      });
    }
    _heard = count;
    setState(() {});
  }

  void _jump() {
    final animate = !MediaQuery.disableAnimationsOf(context);
    switch (widget.target) {
      case RefractionJumpTarget.latest:
        widget.controller.jump(animate: animate);
      case RefractionJumpTarget.firstUnread:
        widget.controller.jumpToFirstUnread(animate: animate);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final count = widget.controller.newCount;
    final visible = !widget.controller.atEnd;
    final still = MediaQuery.disableAnimationsOf(context);
    final duration = still ? Duration.zero : const Duration(milliseconds: 200);

    return IgnorePointer(
      ignoring: !visible,
      child: ExcludeFocus(
        excluding: !visible,
        child: ExcludeSemantics(
          excluding: !visible,
          child: AnimatedSlide(
            offset: Offset(0, visible || still ? 0 : 0.2),
            duration: duration,
            curve: Curves.easeOut,
            child: AnimatedOpacity(
              opacity: visible ? 1 : 0,
              duration: duration,
              curve: Curves.easeOut,
              child: Pressable(
                onPressed: _jump,
                builder: (context, hovered, focused) => Semantics(
                  liveRegion: count > 0 && needsLiveRegion(context),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 44),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: hovered
                          ? Color.lerp(colors.primary, colors.background, 0.1)
                          : colors.primary,
                      borderRadius: BorderRadius.circular(theme.radiusPill),
                      border: Border.all(color: colors.border),
                      boxShadow: [
                        ...?theme.elevationMd,
                        if (focused) ...[
                          BoxShadow(color: colors.ring, spreadRadius: 4),
                          BoxShadow(color: colors.background, spreadRadius: 2),
                        ],
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 8,
                      children: [
                        Icon(
                          Icons.arrow_downward,
                          size: 16,
                          color: colors.primaryForeground,
                        ),
                        Flexible(
                          child: Text(
                            count > 0
                                ? widget.formatNewCount(count)
                                : widget.latestLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textStyle.copyWith(
                              color: colors.primaryForeground,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ],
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
