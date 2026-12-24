import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import '../internal/pressable.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';

/// What the rows of a [RefractionListItemGroup] are for.
enum RefractionListKind {
  /// Places to go, such as conversations. Tab stops at every row.
  navigation,

  /// Things to choose from, such as people. Tab stops at the list once, and
  /// the arrow keys, Home and End move between the rows.
  choice,
}

/// How tall a [RefractionListItem] is.
enum RefractionListItemDensity {
  /// At least 44 pixels.
  compact(44, 6),

  /// At least 56 pixels.
  comfortable(56, 10);

  const RefractionListItemDensity(this._minHeight, this._padding);

  final double _minHeight;
  final double _padding;
}

/// A column of [RefractionListItem]s that says what they are for.
///
/// ```dart
/// RefractionListItemGroup(
///   kind: RefractionListKind.choice,
///   children: [
///     for (final person in people)
///       RefractionListItem(
///         title: Text(person.name),
///         selected: chosen == person,
///         onTap: () => choose(person),
///       ),
///   ],
/// )
/// ```
class RefractionListItemGroup extends StatefulWidget {
  /// What the rows are for.
  final RefractionListKind kind;

  /// The rows.
  final List<Widget> children;

  /// Creates a column of rows.
  const RefractionListItemGroup({
    super.key,
    required this.kind,
    required this.children,
  });

  @override
  State<RefractionListItemGroup> createState() =>
      _RefractionListItemGroupState();
}

class _RefractionListItemGroupState extends State<RefractionListItemGroup> {
  final _rows = <_RefractionListItemState>{};
  _RefractionListItemState? _tabStop;
  bool _scheduled = false;

  bool get _isChoice => widget.kind == RefractionListKind.choice;

  void _add(_RefractionListItemState row) {
    _rows.add(row);
    _scheduleTabStop();
  }

  void _remove(_RefractionListItemState row) {
    _rows.remove(row);
    if (_tabStop == row) _tabStop = null;
    _scheduleTabStop();
  }

  /// The rows that can have focus, from top to bottom.
  List<_RefractionListItemState> _inOrder() {
    double top(_RefractionListItemState row) =>
        (row.context.findRenderObject()! as RenderBox)
            .localToGlobal(Offset.zero, ancestor: context.findRenderObject())
            .dy;
    return [
      for (final row in _rows)
        if (row.widget.onTap != null) row,
    ]..sort((a, b) => top(a).compareTo(top(b)));
  }

  /// The order of the rows is known once they are laid out.
  void _scheduleTabStop() {
    if (_scheduled) return;
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      if (mounted) _placeTabStop();
    });
  }

  void _placeTabStop() {
    final rows = _inOrder();
    if (!rows.contains(_tabStop)) {
      _tabStop =
          rows.where((row) => row.widget.selected).firstOrNull ??
          rows.firstOrNull;
    }
    for (final row in _rows) {
      row._focusNode.skipTraversal = _isChoice && row != _tabStop;
    }
  }

  void _onRowFocused(_RefractionListItemState row) {
    _tabStop = row;
    _placeTabStop();
  }

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    final keyboard = HardwareKeyboard.instance;
    if (!_isChoice ||
        event is KeyUpEvent ||
        keyboard.isAltPressed ||
        keyboard.isControlPressed ||
        keyboard.isMetaPressed) {
      return KeyEventResult.ignored;
    }
    final rows = _inOrder();
    final now = rows.indexWhere((row) => row._focusNode.hasPrimaryFocus);
    if (now == -1) return KeyEventResult.ignored;
    final next = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowDown => now + 1,
      LogicalKeyboardKey.arrowUp => now - 1,
      LogicalKeyboardKey.home => 0,
      LogicalKeyboardKey.end => rows.length - 1,
      _ => null,
    };
    if (next == null) return KeyEventResult.ignored;
    final row = rows[next.clamp(0, rows.length - 1)];
    row._focusNode.requestFocus();
    Scrollable.ensureVisible(
      row.context,
      alignmentPolicy: next < now
          ? ScrollPositionAlignmentPolicy.keepVisibleAtStart
          : ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
    );
    return KeyEventResult.handled;
  }

  @override
  void didUpdateWidget(RefractionListItemGroup oldWidget) {
    super.didUpdateWidget(oldWidget);
    _scheduleTabStop();
  }

  @override
  Widget build(BuildContext context) => _GroupScope(
    group: this,
    kind: widget.kind,
    child: Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: _onKeyEvent,
      child: Semantics(
        role: SemanticsRole.list,
        explicitChildNodes: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 2,
          children: widget.children,
        ),
      ),
    ),
  );
}

class _GroupScope extends InheritedWidget {
  final _RefractionListItemGroupState group;
  final RefractionListKind kind;

  const _GroupScope({
    required this.group,
    required this.kind,
    required super.child,
  });

  @override
  bool updateShouldNotify(_GroupScope oldWidget) => kind != oldWidget.kind;
}

/// A row that can be opened or chosen: a [title] with a [meta] at its end, a
/// [subtitle], and slots before and after them.
///
/// The [selected] row has a bar as well as a colour. [emphasized] sets a row
/// apart that has not been read. Without [onTap] the row is only text.
///
/// ```dart
/// RefractionListItem(
///   leading: RefractionAvatar(fallback: 'AL'),
///   title: const Text('Ada Lovelace'),
///   subtitle: const Text('The notes are ready'),
///   meta: const Text('09:41'),
///   emphasized: true,
///   onTap: openConversation,
/// )
/// ```
///
/// See also:
///
///  * [RefractionListItemGroup], which holds the rows and moves the focus.
///  * [RefractionNavItem], a destination of the whole application.
class RefractionListItem extends StatefulWidget {
  /// The first line, such as a name. Cut to one line.
  final Widget title;

  /// The second line, such as the start of a message. Cut to one line.
  final Widget? subtitle;

  /// At the end of the first line, such as a time. Never cut.
  final Widget? meta;

  /// Before the text, such as an avatar.
  final Widget? leading;

  /// After the text, such as a count. It must not be a control: see [action].
  final Widget? trailing;

  /// A control of its own at the end of the row, such as a
  /// [RefractionIconButton]. Not in a [RefractionListKind.choice] group, whose
  /// rows are one choice each.
  final Widget? action;

  /// Whether this is the chosen row, or the one that is open.
  final bool selected;

  /// Sets the row apart, for one that has not been read.
  final bool emphasized;

  /// What a press does. Without it the row is only text.
  final VoidCallback? onTap;

  /// Replaces what a screen reader says for the row, other than its [action].
  final String? semanticLabel;

  /// How tall the row is.
  final RefractionListItemDensity density;

  /// Creates a row.
  const RefractionListItem({
    super.key,
    required this.title,
    this.subtitle,
    this.meta,
    this.leading,
    this.trailing,
    this.action,
    this.selected = false,
    this.emphasized = false,
    this.onTap,
    this.semanticLabel,
    this.density = RefractionListItemDensity.comfortable,
  });

  @override
  State<RefractionListItem> createState() => _RefractionListItemState();
}

class _RefractionListItemState extends State<RefractionListItem> {
  late final _focusNode = FocusNode()..addListener(_onFocusChange);
  _RefractionListItemGroupState? _group;
  bool _hovered = false;

  void _onFocusChange() {
    if (_focusNode.hasPrimaryFocus) _group?._onRowFocused(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final group = context
        .dependOnInheritedWidgetOfExactType<_GroupScope>()
        ?.group;
    if (group == _group) return;
    _group?._remove(this);
    _group = group;
    group?._add(this);
  }

  @override
  void didUpdateWidget(RefractionListItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((widget.onTap == null) != (oldWidget.onTap == null)) {
      _group?._scheduleTabStop();
    }
  }

  @override
  void dispose() {
    _group?._remove(this);
    _focusNode.dispose();
    super.dispose();
  }

  Widget _content(RefractionThemeData theme, {required bool focused}) {
    final colors = theme.colors;
    final emphasized = widget.emphasized;
    final quiet = emphasized ? colors.foreground : colors.mutedForeground;

    Widget line(Widget child, TextStyle style) => DefaultTextStyle(
      style: style,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      child: child,
    );

    return Semantics(
      label: widget.semanticLabel,
      selected: widget.selected,
      excludeSemantics: widget.semanticLabel != null,
      child: Container(
        constraints: BoxConstraints(minHeight: widget.density._minHeight),
        padding: EdgeInsets.symmetric(
          horizontal: 12,
          vertical: widget.density._padding,
        ),
        foregroundDecoration: focused
            ? BoxDecoration(
                borderRadius: BorderRadius.circular(theme.radiusMd),
                border: Border.all(color: colors.ring, width: 2),
              )
            : null,
        child: Row(
          spacing: 12,
          children: [
            ?widget.leading,
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    spacing: 8,
                    children: [
                      Expanded(
                        child: line(
                          widget.title,
                          theme.textStyle.copyWith(
                            color: colors.foreground,
                            fontSize: 14,
                            fontWeight: emphasized
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ),
                      if (widget.meta != null)
                        line(
                          widget.meta!,
                          theme.textStyle.copyWith(
                            color: quiet,
                            fontSize: 12,
                            fontWeight: emphasized ? FontWeight.w600 : null,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                    ],
                  ),
                  if (widget.subtitle != null)
                    line(
                      widget.subtitle!,
                      theme.textStyle.copyWith(color: quiet, fontSize: 14),
                    ),
                ],
              ),
            ),
            if (widget.trailing != null)
              DefaultTextStyle(
                style: theme.textStyle.copyWith(
                  color: colors.mutedForeground,
                  fontSize: 12,
                ),
                child: widget.trailing!,
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    assert(
      widget.action == null || !(_group?._isChoice ?? false),
      'a row of a choice group is one choice, so it cannot hold an action',
    );
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final onTap = widget.onTap;

    return Semantics(
      role: _group == null ? null : SemanticsRole.listItem,
      container: true,
      explicitChildNodes: true,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: widget.selected
                ? colors.accent
                : _hovered && onTap != null
                ? colors.muted
                : null,
            borderRadius: BorderRadius.circular(theme.radiusMd),
          ),
          child: Stack(
            children: [
              Row(
                children: [
                  Expanded(
                    child: onTap == null
                        ? MergeSemantics(child: _content(theme, focused: false))
                        : Pressable(
                            focusNode: _focusNode,
                            onPressed: onTap,
                            builder: (context, _, focused) =>
                                _content(theme, focused: focused),
                          ),
                  ),
                  if (widget.action != null)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 4),
                      child: widget.action,
                    ),
                ],
              ),
              if (widget.selected)
                PositionedDirectional(
                  start: 0,
                  top: 8,
                  bottom: 8,
                  width: 4,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.primary,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
