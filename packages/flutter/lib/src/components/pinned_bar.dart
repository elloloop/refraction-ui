import 'package:flutter/material.dart';
import '../internal/announce.dart';
import '../internal/focus_ring.dart';
import '../internal/press_look.dart';
import '../theme/hsl_color.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'icon_button.dart';

/// A message that is pinned to the top of a conversation.
@immutable
class RefractionPinnedItem {
  /// What tells this message from the others.
  final String id;

  /// Who wrote it.
  final String author;

  /// The message, or the start of it.
  final String snippet;

  /// Creates a pinned message.
  const RefractionPinnedItem({
    required this.id,
    required this.author,
    required this.snippet,
  });
}

/// The words of a [RefractionPinnedBar].
@immutable
class RefractionPinnedBarLabels {
  /// The name of the bar for a screen reader.
  final String region;

  /// The name of the button that goes to the message before.
  final String previous;

  /// The name of the button that goes to the next message.
  final String next;

  /// The name of the button that shows every pinned message.
  final String openList;

  /// The name of the button that unpins the message.
  final String unpin;

  /// The name of the button that makes the bar small.
  final String collapse;

  /// The name of the button that opens a small bar.
  final String expand;

  /// Which message is shown, such as "2 of 5".
  final String Function(int current, int total) position;

  /// The words on a small bar.
  final String Function(int total) collapsedSummary;

  /// What a screen reader says when another message is shown.
  final String Function(RefractionPinnedItem item, String position)
  announcement;

  /// Creates the words of a bar, in English unless told otherwise.
  const RefractionPinnedBarLabels({
    this.region = 'Pinned messages',
    this.previous = 'Previous pinned message',
    this.next = 'Next pinned message',
    this.openList = 'Show all pinned messages',
    this.unpin = 'Unpin message',
    this.collapse = 'Collapse pinned messages',
    this.expand = 'Expand pinned messages',
    this.position = _position,
    this.collapsedSummary = _collapsedSummary,
    this.announcement = _announcement,
  });

  static String _position(int current, int total) => '$current of $total';

  static String _collapsedSummary(int total) =>
      total == 1 ? '1 pinned message' : '$total pinned messages';

  static String _announcement(RefractionPinnedItem item, String position) {
    const most = 120;
    final flat = item.snippet.replaceAll(RegExp(r'\s+'), ' ').trim();
    final snippet = flat.characters.length <= most
        ? flat
        : '${flat.characters.take(most - 1).toString().trimRight()}…';
    return 'Pinned message $position. ${item.author}: $snippet';
  }
}

/// The look of a [RefractionPinnedBar].
///
/// Its buttons are [RefractionIconButton]s and follow a brand's style for
/// those; [button] corrects them here alone. What a field leaves out comes from
/// the theme's tokens.
class RefractionPinnedBarStyle
    extends RefractionComponentStyle<RefractionPinnedBarStyle> {
  /// The fill.
  final Color? background;

  /// The line under the bar.
  final Color? borderColor;

  /// The width of that line.
  final double? borderWidth;

  /// The stripe at the start of the bar.
  final Color? accentColor;

  /// The width of that stripe.
  final double? accentWidth;

  /// The room between the edges and what lies in the bar.
  final EdgeInsetsGeometry? padding;

  /// The pin.
  final Color? iconColor;

  /// The size of the pin.
  final double? iconSize;

  /// The author, on top of the theme's caption.
  final TextStyle? authorStyle;

  /// The message and the words on a small bar, on top of the theme's text.
  final TextStyle? snippetStyle;

  /// "2 of 5", on top of the theme's caption.
  final TextStyle? positionStyle;

  /// The least height of the message, which can be pressed.
  final double? messageHeight;

  /// The corners of the message under the pointer.
  final BorderRadius? borderRadius;

  /// The fill of the message under the pointer.
  final Color? hoverBackground;

  /// The fill of the message while it is held down.
  final Color? pressedBackground;

  /// The author and the message under the pointer.
  final Color? hoverForeground;

  /// The focus ring of the message.
  final Color? focusRingColor;

  /// The buttons.
  final RefractionIconButtonStyle? button;

  /// Creates a style. Everything is optional.
  const RefractionPinnedBarStyle({
    this.background,
    this.borderColor,
    this.borderWidth,
    this.accentColor,
    this.accentWidth,
    this.padding,
    this.iconColor,
    this.iconSize,
    this.authorStyle,
    this.snippetStyle,
    this.positionStyle,
    this.messageHeight,
    this.borderRadius,
    this.hoverBackground,
    this.pressedBackground,
    this.hoverForeground,
    this.focusRingColor,
    this.button,
  });

  @override
  RefractionPinnedBarStyle merge(RefractionPinnedBarStyle? other) {
    if (other == null) return this;
    return RefractionPinnedBarStyle(
      background: background ?? other.background,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      accentColor: accentColor ?? other.accentColor,
      accentWidth: accentWidth ?? other.accentWidth,
      padding: padding ?? other.padding,
      iconColor: iconColor ?? other.iconColor,
      iconSize: iconSize ?? other.iconSize,
      authorStyle: other.authorStyle?.merge(authorStyle) ?? authorStyle,
      snippetStyle: other.snippetStyle?.merge(snippetStyle) ?? snippetStyle,
      positionStyle: other.positionStyle?.merge(positionStyle) ?? positionStyle,
      messageHeight: messageHeight ?? other.messageHeight,
      borderRadius: borderRadius ?? other.borderRadius,
      hoverBackground: hoverBackground ?? other.hoverBackground,
      pressedBackground: pressedBackground ?? other.pressedBackground,
      hoverForeground: hoverForeground ?? other.hoverForeground,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      button: button?.merge(other.button) ?? other.button,
    );
  }
}

/// The pinned messages of a conversation, one at a time, in a bar above it.
///
/// It keeps its place by the message, not by the number: when one above it is
/// unpinned, the same message stays. Without [items] it draws nothing.
///
/// ```dart
/// RefractionPinnedBar(
///   items: [
///     for (final message in pinned)
///       RefractionPinnedItem(
///         id: message.id,
///         author: message.author,
///         snippet: message.text,
///       ),
///   ],
///   onOpen: (item) => showMessage(item.id),
///   onUnpin: (item) => unpin(item.id),
/// )
/// ```
class RefractionPinnedBar extends StatefulWidget {
  /// The pinned messages, in the order that the buttons go through.
  final List<RefractionPinnedItem> items;

  /// The message shown. Give it to control the bar; otherwise the bar keeps it.
  final int? index;

  /// The message shown at first, when [index] is not given.
  final int initialIndex;

  /// Called with the message that a button goes to.
  final ValueChanged<int>? onIndexChanged;

  /// Goes to a message. Without it a press on the message does nothing.
  final ValueChanged<RefractionPinnedItem>? onOpen;

  /// Shows every pinned message. Without it there is no button for that.
  final VoidCallback? onOpenList;

  /// Unpins a message. Without it there is no button for that.
  final ValueChanged<RefractionPinnedItem>? onUnpin;

  /// Whether the bar is small. Give it to control that; otherwise the bar keeps
  /// it.
  final bool? collapsed;

  /// Whether the bar is small at first, when [collapsed] is not given.
  final bool initiallyCollapsed;

  /// Called when the reader makes the bar small or opens it.
  final ValueChanged<bool>? onCollapsedChanged;

  /// The words of the bar.
  final RefractionPinnedBarLabels labels;

  /// The look of this one bar. What it leaves out comes from the
  /// [RefractionPinnedBarStyle] of the theme, and then from its tokens.
  final RefractionPinnedBarStyle? style;

  /// Creates a bar of pinned messages.
  const RefractionPinnedBar({
    super.key,
    required this.items,
    this.index,
    this.initialIndex = 0,
    this.onIndexChanged,
    this.onOpen,
    this.onOpenList,
    this.onUnpin,
    this.collapsed,
    this.initiallyCollapsed = false,
    this.onCollapsedChanged,
    this.labels = const RefractionPinnedBarLabels(),
    this.style,
  });

  @override
  State<RefractionPinnedBar> createState() => _RefractionPinnedBarState();
}

class _RefractionPinnedBarState extends State<RefractionPinnedBar> {
  /// Below this width the buttons go under the message, which would have no
  /// room beside them.
  static const double _narrow = 480;

  late bool _collapsed = widget.initiallyCollapsed;

  /// The message shown, by its place and by what it is.
  late int _index;
  late String? _id;

  @override
  void initState() {
    super.initState();
    _index = _clamp(widget.index ?? widget.initialIndex);
    _id = _idAt(_index);
  }

  int _clamp(int index) =>
      widget.items.isEmpty ? 0 : index.clamp(0, widget.items.length - 1);

  String? _idAt(int index) =>
      widget.items.isEmpty ? null : widget.items[index].id;

  @override
  void didUpdateWidget(RefractionPinnedBar old) {
    super.didUpdateWidget(old);
    final before = _id;
    final moved = widget.items.indexWhere((item) => item.id == _id);
    _index = _clamp(widget.index ?? (moved >= 0 ? moved : _index));
    _id = _idAt(_index);
    if (_id != before) _announce();
  }

  String get _position =>
      widget.labels.position(_index + 1, widget.items.length);

  void _announce() {
    if (_id == null) return;
    announce(
      context,
      widget.labels.announcement(widget.items[_index], _position),
    );
  }

  void _go(int by) {
    final next = (_index + by) % widget.items.length;
    if (widget.index == null) {
      setState(() {
        _index = next;
        _id = _idAt(next);
      });
      _announce();
    }
    widget.onIndexChanged?.call(next);
  }

  bool get _isCollapsed => widget.collapsed ?? _collapsed;

  void _toggle() {
    final collapsed = !_isCollapsed;
    if (widget.collapsed == null) setState(() => _collapsed = collapsed);
    widget.onCollapsedChanged?.call(collapsed);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) return const SizedBox.shrink();
    final theme = context.refractionTheme;
    final RefractionThemeData(:colors) = theme;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final labels = widget.labels;
    final collapsed = _isCollapsed;
    final background = style?.background ?? colors.background;
    final quiet = ColorMath.readableOn(colors.mutedForeground, [background]);
    final borderWidth = style?.borderWidth ?? theme.borderWidth;
    final accentWidth = style?.accentWidth ?? 2;

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: labels.region,
      child: Container(
        decoration: BoxDecoration(
          color: background,
          border: BorderDirectional(
            start: accentWidth > 0
                ? BorderSide(
                    color: style?.accentColor ?? colors.primary,
                    width: accentWidth,
                  )
                : BorderSide.none,
            bottom: borderWidth > 0
                ? BorderSide(
                    color: style?.borderColor ?? colors.border,
                    width: borderWidth,
                  )
                : BorderSide.none,
          ),
        ),
        // With the stripe, and with the room in the last button, both icons
        // stand as far from the edge as a page's own text.
        padding:
            style?.padding ??
            EdgeInsetsDirectional.fromSTEB(
              theme.spacingLg - accentWidth,
              theme.spacingXs,
              theme.spacingSm,
              theme.spacingXs,
            ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final narrow = constraints.maxWidth < _narrow;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  spacing: theme.spacingXs,
                  children: [
                    Icon(
                      Icons.push_pin_outlined,
                      size: style?.iconSize ?? 16,
                      color: style?.iconColor ?? quiet,
                    ),
                    Expanded(
                      child: collapsed
                          ? Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: theme.spacingSm,
                              ),
                              child: Text(
                                labels.collapsedSummary(widget.items.length),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.resolvedTypography.body
                                    .copyWith(color: quiet)
                                    .merge(style?.snippetStyle),
                              ),
                            )
                          : _snippet(style, quiet),
                    ),
                    if (!collapsed && !narrow) _controls(style, quiet),
                    MergeSemantics(
                      key: const ValueKey('toggle'),
                      child: Semantics(
                        expanded: !collapsed,
                        child: RefractionIconButton(
                          icon: Icon(
                            collapsed ? Icons.expand_more : Icons.expand_less,
                          ),
                          label: collapsed ? labels.expand : labels.collapse,
                          size: RefractionIconButtonSize.sm,
                          onPressed: _toggle,
                          style: style?.button,
                        ),
                      ),
                    ),
                  ],
                ),
                if (!collapsed && narrow)
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: _controls(style, quiet),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _snippet(RefractionPinnedBarStyle? style, Color quiet) {
    final theme = context.refractionTheme;
    final RefractionThemeData(:colors, resolvedTypography: type) = theme;
    final item = widget.items[_index];
    final onOpen = widget.onOpen;
    final radius = style?.borderRadius ?? BorderRadius.circular(theme.radiusSm);

    Widget body({
      bool hovered = false,
      bool focused = false,
      bool pressed = false,
    }) {
      final fill = style?.hoverBackground ?? colors.accent;
      final over = hovered || pressed
          ? style?.hoverForeground ?? colors.accentForeground
          : null;
      return AnimatedContainer(
        duration: motionOf(context),
        curve: theme.motionCurve,
        decoration: BoxDecoration(
          color: pressed
              ? style?.pressedBackground ??
                    PressLook.fill(fill, colors.foreground)
              : hovered
              ? fill
              : fill.withValues(alpha: 0),
          borderRadius: radius,
        ),
        child: Container(
          constraints: BoxConstraints(minHeight: style?.messageHeight ?? 44),
          padding: EdgeInsets.symmetric(
            horizontal: theme.spacingSm,
            vertical: 2,
          ),
          alignment: AlignmentDirectional.centerStart,
          // Inside the edge: there is no room beside the message for more.
          foregroundDecoration:
              focusRing(
                shown: focused,
                color: style?.focusRingColor ?? colors.ring,
                width: theme.focusRingWidth,
                borderRadius: radius,
                gap: -theme.focusRingWidth,
              ) ??
              const BoxDecoration(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.author,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: type.caption
                    .copyWith(
                      color: colors.foreground,
                      fontWeight: FontWeight.w600,
                    )
                    .merge(style?.authorStyle)
                    .copyWith(color: over),
              ),
              Text(
                item.snippet,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: type.body
                    .copyWith(color: quiet)
                    .merge(style?.snippetStyle)
                    .copyWith(color: over),
              ),
            ],
          ),
        ),
      );
    }

    return Semantics(
      container: true,
      liveRegion: needsLiveRegion(context),
      child: onOpen == null
          ? MergeSemantics(child: body())
          : PressLook(
              onPressed: () => onOpen(item),
              semanticHint: _position,
              builder: (context, hovered, focused, pressed) =>
                  body(hovered: hovered, focused: focused, pressed: pressed),
            ),
    );
  }

  Widget _controls(RefractionPinnedBarStyle? style, Color quiet) {
    final theme = context.refractionTheme;
    final labels = widget.labels;
    final item = widget.items[_index];
    final many = widget.items.length > 1;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 2,
      children: [
        // The place of the only message says nothing.
        if (many)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: theme.spacingXs),
            child: Text(
              _position,
              style: theme.resolvedTypography.caption
                  .copyWith(
                    color: quiet,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  )
                  .merge(style?.positionStyle),
            ),
          ),
        for (final (icon, label, onPressed) in [
          if (many) ...[
            (Icons.chevron_left, labels.previous, () => _go(-1)),
            (Icons.chevron_right, labels.next, () => _go(1)),
          ],
          if (widget.onOpenList case final open?)
            (Icons.format_list_bulleted, labels.openList, open),
          if (widget.onUnpin case final unpin?)
            (Icons.close, labels.unpin, () => unpin(item)),
        ])
          RefractionIconButton(
            key: ValueKey(icon),
            icon: Icon(icon),
            label: label,
            size: RefractionIconButtonSize.sm,
            onPressed: onPressed,
            style: style?.button,
          ),
      ],
    );
  }
}
