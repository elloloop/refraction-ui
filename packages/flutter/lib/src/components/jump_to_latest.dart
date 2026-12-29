import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../internal/announce.dart';
import '../internal/button_colors.dart';
import '../internal/button_look.dart';
import '../internal/focus_ring.dart';
import '../internal/frame_safe_notifier.dart';
import '../internal/press_look.dart';
import '../internal/theme_measures.dart';
import '../theme/hsl_color.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'button.dart';
import '../internal/line_icons.dart';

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

  /// Whether a list that is at its end stays there: as items come in, and as
  /// the newest one grows while it is being written. A reader who scrolls up is
  /// never pulled back. A `reverse` list does so by itself.
  final bool stickToEnd;

  /// How the list goes to one item. [jumpToFirstUnread] needs it; without it,
  /// that goes to the newest item.
  final RefractionScrollToItem? scrollToItem;

  /// Creates a controller of a list with [keys], or with [count] items.
  RefractionJumpToLatestController({
    required this.scrollController,
    List<Object>? keys,
    int count = 0,
    double threshold = 32,
    this.stickToEnd = false,
    this.scrollToItem,
  }) : threshold = math.max(0, threshold),
       _keys = keys == null ? null : List.of(keys),
       _count = keys?.length ?? math.max(0, count) {
    scrollController.addListener(measure);
    _watch();
  }

  static const _duration = Duration(milliseconds: 300);

  List<Object>? _keys;
  int _count;
  List<Object> _unread = const [];
  bool _atEnd = true;
  int _newCount = 0;

  /// Whether the reader is with the end of the list, wherever that goes.
  bool _following = false;

  /// Where the list was when it was last looked at.
  double? _pixels;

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
    count = math.max(0, count);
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
      _following = true;
      _settle();
    }
  }

  /// Looks at the list after every frame, because it does not tell when it
  /// changes its height. This asks for no frame of its own.
  void _watch() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (isDisposed) return;
      if (_position case final position?) {
        _track(position);
        if (stickToEnd &&
            _following &&
            _distance(position, position.pixels) > 0 &&
            !position.isScrollingNotifier.value) {
          position.jumpTo(_end(position));
        }
        measure();
      }
      _watch();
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

  /// How much of the list comes after the view when it is at [pixels]. Nothing
  /// does while the list is pulled past its end.
  static double _distance(ScrollPosition position, double pixels) => math.max(
    0,
    axisDirectionIsReversed(position.axisDirection)
        ? pixels - _end(position)
        : _end(position) - pixels,
  );

  /// Scrolling up ends the following at once, and coming near the end starts
  /// it again. A list that grows under a reader who holds still changes
  /// nothing.
  void _track(ScrollPosition position) {
    final before = _pixels;
    final distance = _distance(position, position.pixels);
    _pixels = position.pixels;
    if (distance <= 1) {
      _following = true;
    } else if (before != position.pixels) {
      final nearer = before == null || distance < _distance(position, before);
      _following = nearer && (_following || distance <= threshold);
    }
  }

  /// Looks again whether the newest item is in view. It does this by itself
  /// when the list scrolls and after every frame.
  void measure() {
    final position = _position;
    if (position == null) return;
    _track(position);
    final atEnd = _distance(position, position.pixels) <= threshold;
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
    _following = true;
    if (animate) {
      final end = _end(position);
      await position.animateTo(end, duration: _duration, curve: Curves.easeOut);
      // The reader took hold of the list on its way.
      if (position.pixels != end &&
          _distance(position, position.pixels) > threshold) {
        _following = false;
        return;
      }
    }
    if (!isDisposed) _settle();
  }

  /// Puts the list at its end. A list learns how long it is while it gets
  /// there, so it looks again for some frames.
  void _settle([int frames = 5]) {
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        final position = isDisposed ? null : _position;
        if (position == null || !_following) return;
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

/// The look of a [RefractionJumpToLatest].
///
/// What a field leaves out comes from the theme's primary button, and then from
/// its tokens.
class RefractionJumpToLatestStyle
    extends RefractionComponentStyle<RefractionJumpToLatestStyle> {
  /// The fill.
  final Color? background;

  /// The fill under the pointer. Messages run under the button, so it should
  /// not be see-through.
  final Color? hoverBackground;

  /// The fill while it is held down. It should not be see-through either.
  final Color? pressedBackground;

  /// The text and the arrow.
  final Color? foreground;

  /// The outline. There is none unless it is set here or for buttons.
  final Color? borderColor;

  /// The outline's width.
  final double? borderWidth;

  /// The corners.
  final BorderRadius? borderRadius;

  /// The shadow.
  final List<BoxShadow>? shadow;

  /// The least height. Text that is scaled up may need more.
  final double? height;

  /// The room around the arrow and the text.
  final EdgeInsetsGeometry? padding;

  /// The room between the arrow and the text.
  final double? gap;

  /// The size of the arrow.
  final double? iconSize;

  /// The text, on top of the theme's. Its color is [foreground].
  final TextStyle? textStyle;

  /// The focus ring.
  final Color? focusRingColor;

  /// How long the button takes to come and to go. Defaults to a third more
  /// than [RefractionThemeData.motionDuration], and to nothing under reduced
  /// motion.
  final Duration? duration;

  /// Creates a style. Everything is optional.
  const RefractionJumpToLatestStyle({
    this.background,
    this.hoverBackground,
    this.pressedBackground,
    this.foreground,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.shadow,
    this.height,
    this.padding,
    this.gap,
    this.iconSize,
    this.textStyle,
    this.focusRingColor,
    this.duration,
  });

  @override
  RefractionJumpToLatestStyle merge(RefractionJumpToLatestStyle? other) {
    if (other == null) return this;
    return RefractionJumpToLatestStyle(
      background: background ?? other.background,
      hoverBackground: hoverBackground ?? other.hoverBackground,
      pressedBackground: pressedBackground ?? other.pressedBackground,
      foreground: foreground ?? other.foreground,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      borderRadius: borderRadius ?? other.borderRadius,
      shadow: shadow ?? other.shadow,
      height: height ?? other.height,
      padding: padding ?? other.padding,
      gap: gap ?? other.gap,
      iconSize: iconSize ?? other.iconSize,
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      duration: duration ?? other.duration,
    );
  }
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
  final RefractionJumpTarget jumpTo;

  /// The words on the button when nothing new came in.
  final String latestLabel;

  /// The words on the button for a number of new items.
  final String Function(int count) formatNewCount;

  /// What a screen reader says for a number of new items. Defaults to the words
  /// on the button.
  final String Function(int count)? formatAnnouncement;

  /// How long new items are collected before a screen reader says how many.
  final Duration announceDelay;

  /// The look of this one button. What it leaves out comes from the
  /// [RefractionJumpToLatestStyle] of the theme, and then from its button and
  /// its tokens.
  final RefractionJumpToLatestStyle? style;

  /// Creates a button that goes to the newest item of a list.
  const RefractionJumpToLatest({
    super.key,
    required this.controller,
    RefractionJumpTarget jumpTo = RefractionJumpTarget.latest,
    this.latestLabel = 'Jump to latest',
    this.formatNewCount = _newMessages,
    this.formatAnnouncement,
    this.announceDelay = const Duration(seconds: 1),
    this.style,
    @Deprecated('Use jumpTo') RefractionJumpTarget? target,
  }) : jumpTo = target ?? jumpTo;

  /// The old name of [jumpTo].
  @Deprecated('Use jumpTo')
  RefractionJumpTarget get target => jumpTo;

  static String _newMessages(int count) =>
      count == 1 ? '1 new message' : '$count new messages';

  @override
  State<RefractionJumpToLatest> createState() => _RefractionJumpToLatestState();
}

class _RefractionJumpToLatestState extends State<RefractionJumpToLatest> {
  Timer? _announcement;
  late int _heard;

  @override
  void initState() {
    super.initState();
    _heard = widget.controller.newCount;
    widget.controller.addListener(_onChange);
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
  void dispose() {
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
    switch (widget.jumpTo) {
      case RefractionJumpTarget.latest:
        widget.controller.jump(animate: animate);
      case RefractionJumpTarget.firstUnread:
        widget.controller.jumpToFirstUnread(animate: animate);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final RefractionThemeData(:colors) = theme;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final button = buttonLook(
      theme,
      const [],
      RefractionButtonVariant.primary,
      RefractionButtonSize.defaultSize,
    );
    final face = buttonColors(
      RefractionButtonVariant.primary,
      theme,
      hovered: false,
      enabled: true,
      style: button,
    );
    final background = style?.background ?? face.background;
    // Not the see-through hover of a button: messages run under this one.
    final hoverBackground =
        style?.hoverBackground ??
        button?.hoverBackground ??
        Color.lerp(background, colors.background, 0.1)!;
    final foreground = style?.foreground ?? face.foreground;
    // Toward the text color of the page, as on the web, or toward the page
    // where the words would be hard to read on that.
    final darker = Color.lerp(background, colors.foreground, 0.2)!;
    final pressedBackground =
        style?.pressedBackground ??
        (ColorMath.contrast(foreground, darker) >= ColorMath.textContrast
            ? darker
            : Color.lerp(background, colors.background, 0.2)!);
    final borderColor = style?.borderColor ?? face.border;
    final borderWidth =
        style?.borderWidth ?? button?.borderWidth ?? theme.lineWidth;
    final ringColor =
        style?.focusRingColor ?? button?.focusRingColor ?? colors.ring;
    final count = widget.controller.newCount;
    final visible = !widget.controller.atEnd;
    final still = MediaQuery.disableAnimationsOf(context);
    final duration = motionOf(
      context,
      style?.duration ?? theme.motionDuration * (4 / 3),
    );

    return IgnorePointer(
      ignoring: !visible,
      child: ExcludeFocus(
        excluding: !visible,
        child: ExcludeSemantics(
          excluding: !visible,
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: visible || still ? 0 : 8),
            duration: duration,
            curve: Curves.easeOut,
            builder: (context, down, child) =>
                Transform.translate(offset: Offset(0, down), child: child),
            child: AnimatedOpacity(
              opacity: visible ? 1 : 0,
              duration: duration,
              curve: Curves.easeOut,
              child: PressLook(
                onPressed: _jump,
                builder: (context, hovered, focused, pressed) => Semantics(
                  liveRegion: count > 0 && needsLiveRegion(context),
                  child: Container(
                    constraints: BoxConstraints(minHeight: style?.height ?? 44),
                    // The arrow is lighter than the text, so a little less room
                    // before it looks the same.
                    padding:
                        style?.padding ??
                        EdgeInsetsDirectional.only(
                          start: theme.spacingLg - 2,
                          end: theme.spacingLg,
                        ),
                    decoration: BoxDecoration(
                      color: pressed
                          ? pressedBackground
                          : hovered
                          ? hoverBackground
                          : background,
                      borderRadius:
                          style?.borderRadius ??
                          BorderRadius.circular(theme.radiusPill),
                      // An outline that is not seen takes its room too.
                      border: borderWidth > 0
                          ? Border.all(
                              color: borderColor ?? Colors.transparent,
                              width: borderWidth,
                            )
                          : null,
                      boxShadow: [
                        ...?style?.shadow ?? theme.elevationMd,
                        if (focused) ...[
                          BoxShadow(
                            color: ringColor,
                            spreadRadius: theme.focusRingWidth + 2,
                          ),
                          BoxShadow(color: colors.background, spreadRadius: 2),
                        ],
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: style?.gap ?? 6,
                      children: [
                        RefractionIcon(
                          RefractionIcons.arrowDown,
                          size: style?.iconSize ?? button?.iconSize ?? 16,
                          color: foreground,
                        ),
                        Flexible(
                          child: Text(
                            count > 0
                                ? widget.formatNewCount(count)
                                : widget.latestLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.resolvedTypography.body
                                .copyWith(
                                  fontWeight:
                                      theme.resolvedTypography.label.fontWeight,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                )
                                .merge(button?.textStyle)
                                .merge(style?.textStyle)
                                .copyWith(color: foreground),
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
