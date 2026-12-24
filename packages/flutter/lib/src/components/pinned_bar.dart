import 'package:flutter/material.dart';
import '../internal/announce.dart';
import '../internal/pressable.dart';
import '../theme/refraction_theme.dart';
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
    final colors = theme.colors;
    final labels = widget.labels;
    final collapsed = _isCollapsed;
    final muted = theme.textStyle.copyWith(
      color: colors.mutedForeground,
      fontSize: 14,
    );

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: labels.region,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.background,
          border: BorderDirectional(
            start: BorderSide(color: colors.primary, width: 2),
            bottom: BorderSide(color: colors.border),
          ),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(10, 4, 8, 5),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final narrow = constraints.maxWidth < _narrow;
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    spacing: 8,
                    children: [
                      Icon(
                        Icons.push_pin_outlined,
                        size: 16,
                        color: colors.mutedForeground,
                      ),
                      Expanded(
                        child: collapsed
                            ? Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                child: Text(
                                  labels.collapsedSummary(widget.items.length),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: muted,
                                ),
                              )
                            : _snippet(),
                      ),
                      if (!collapsed && !narrow) _controls(),
                      MergeSemantics(
                        key: const ValueKey('toggle'),
                        child: Semantics(
                          expanded: !collapsed,
                          child: RefractionIconButton(
                            icon: Icon(
                              collapsed ? Icons.unfold_more : Icons.unfold_less,
                            ),
                            label: collapsed ? labels.expand : labels.collapse,
                            size: RefractionIconButtonSize.sm,
                            onPressed: _toggle,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (!collapsed && narrow)
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: _controls(),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _snippet() {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final item = widget.items[_index];
    final onOpen = widget.onOpen;

    Widget body(Color? background, Color author, Color snippet, bool focused) =>
        Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          alignment: AlignmentDirectional.centerStart,
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(theme.radiusMd),
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(theme.radiusMd),
            border: focused ? Border.all(color: colors.ring, width: 2) : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.author,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textStyle.copyWith(
                  color: author,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                item.snippet,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textStyle.copyWith(color: snippet, fontSize: 14),
              ),
            ],
          ),
        );

    return Semantics(
      container: true,
      liveRegion: needsLiveRegion(context),
      child: onOpen == null
          ? MergeSemantics(
              child: body(
                null,
                colors.foreground,
                colors.mutedForeground,
                false,
              ),
            )
          : Pressable(
              onPressed: () => onOpen(item),
              semanticHint: _position,
              builder: (context, hovered, focused) => hovered
                  ? body(
                      colors.accent,
                      colors.accentForeground,
                      colors.accentForeground,
                      focused,
                    )
                  : body(
                      null,
                      colors.foreground,
                      colors.mutedForeground,
                      focused,
                    ),
            ),
    );
  }

  Widget _controls() {
    final theme = context.refractionTheme;
    final labels = widget.labels;
    final item = widget.items[_index];
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            _position,
            style: theme.textStyle.copyWith(
              color: theme.colors.mutedForeground,
              fontSize: 12,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        for (final (icon, label, onPressed) in [
          if (widget.items.length > 1) ...[
            (Icons.keyboard_arrow_up, labels.previous, () => _go(-1)),
            (Icons.keyboard_arrow_down, labels.next, () => _go(1)),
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
          ),
      ],
    );
  }
}
