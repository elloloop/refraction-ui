import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import '../internal/command_sections.dart';
import '../internal/pressable.dart';
import '../theme/refraction_theme.dart';
import 'highlight_text.dart';
import 'keycap.dart';

/// One result of a [RefractionCommandDialog].
class RefractionCommandDialogItem {
  /// Tells items apart; an id is listed once.
  final String id;

  /// The main line, marked where it matches the search.
  final String label;

  /// A second line, marked in the same way.
  final String? description;

  /// The id of the filter chip that it belongs to, by default its group's.
  final String? scope;

  /// A small picture before the words.
  final Widget? leading;

  /// Whether it is shown but cannot be chosen.
  final bool disabled;

  /// Creates a result.
  const RefractionCommandDialogItem({
    required this.id,
    required this.label,
    this.description,
    this.scope,
    this.leading,
    this.disabled = false,
  });
}

/// A heading and its results.
class RefractionCommandDialogGroup {
  /// The heading.
  final String heading;

  /// The results under it.
  final List<RefractionCommandDialogItem> items;

  /// The filter chip of the items that name none.
  final String? scope;

  /// Creates a group.
  const RefractionCommandDialogGroup({
    required this.heading,
    required this.items,
    this.scope,
  });
}

/// A chip that narrows the results to one scope.
class RefractionCommandDialogFilter {
  /// What items name in their scope.
  final String id;

  /// What the chip says.
  final String label;

  /// Creates a chip.
  const RefractionCommandDialogFilter({required this.id, required this.label});
}

/// Finds the groups for what was typed, at once or later.
typedef RefractionCommandSearch =
    FutureOr<List<RefractionCommandDialogGroup>> Function(String query);

/// The words that a [RefractionCommandDialog] shows and says.
class RefractionCommandDialogMessages {
  /// The name of the dialog and of its search field.
  final String title;

  /// The hint in the search field.
  final String placeholder;

  /// Shown when there is nothing to list.
  final String empty;

  /// Shown while results are on their way.
  final String loading;

  /// Shown when the search failed.
  final String error;

  /// The heading of the recent items.
  final String recentHeading;

  /// The chip that shows every scope.
  final String allFilter;

  /// The name of the row of chips.
  final String filtersLabel;

  /// Said once a search has its results.
  final String Function(int count) resultCount;

  /// Creates a set of words, English unless said otherwise.
  const RefractionCommandDialogMessages({
    this.title = 'Search',
    this.placeholder = 'Search or jump to…',
    this.empty = 'No results found.',
    this.loading = 'Searching…',
    this.error = 'The search failed. Change the text to try again.',
    this.recentHeading = 'Recent',
    this.allFilter = 'All',
    this.filtersLabel = 'Filter results',
    this.resultCount = _count,
  });

  static String _count(int count) => count == 1 ? '1 result' : '$count results';
}

/// A command palette in a dialog: a search, filter chips, recent items and
/// grouped results that the caller finds.
///
/// Around a screen, it opens and closes on ⌘K (Ctrl+K on other keyboards).
/// [show] opens it from a button. Up and Down move through the results, Enter
/// chooses one, and choosing, Escape or a press outside closes it.
///
/// ```dart
/// RefractionCommandDialog(
///   onSearch: (query) => index.find(query),
///   onSelected: (item) => open(item.id),
///   child: const Editor(),
/// )
/// ```
class RefractionCommandDialog extends StatefulWidget {
  /// The screen that its shortcut works on.
  final Widget child;

  /// Finds the results, first for an empty text.
  final RefractionCommandSearch onSearch;

  /// Called with the chosen item, after the dialog closes.
  final ValueChanged<RefractionCommandDialogItem> onSelected;

  /// The chips after "All". Without any there is no row of chips.
  final List<RefractionCommandDialogFilter> filters;

  /// What was chosen lately, newest first; shown while nothing is typed.
  final List<RefractionCommandDialogItem> recentItems;

  /// Called with the new [recentItems] when one is chosen.
  final ValueChanged<List<RefractionCommandDialogItem>>? onRecentItemsChanged;

  /// How many recent items are kept and shown.
  final int maxRecentItems;

  /// Whether a key opens it.
  final bool openShortcut;

  /// The key that opens it, by default ⌘K or Ctrl+K.
  final ShortcutActivator? shortcut;

  /// Whose keyboard, by default the one the app runs on.
  final RefractionKeyPlatform? platform;

  /// The words that it shows.
  final RefractionCommandDialogMessages messages;

  /// Creates the palette around [child].
  const RefractionCommandDialog({
    super.key,
    required this.child,
    required this.onSearch,
    required this.onSelected,
    this.filters = const [],
    this.recentItems = const [],
    this.onRecentItemsChanged,
    this.maxRecentItems = 5,
    this.openShortcut = true,
    this.shortcut,
    this.platform,
    this.messages = const RefractionCommandDialogMessages(),
  }) : assert(maxRecentItems >= 0, 'maxRecentItems must not be < 0');

  /// Opens the palette. [closeShortcut] closes it again from inside.
  static Future<void> show(
    BuildContext context, {
    required RefractionCommandSearch onSearch,
    required ValueChanged<RefractionCommandDialogItem> onSelected,
    List<RefractionCommandDialogFilter> filters = const [],
    List<RefractionCommandDialogItem> recentItems = const [],
    ValueChanged<List<RefractionCommandDialogItem>>? onRecentItemsChanged,
    int maxRecentItems = 5,
    ShortcutActivator? closeShortcut,
    RefractionCommandDialogMessages messages =
        const RefractionCommandDialogMessages(),
  }) async {
    final theme = RefractionTheme.of(context).data;
    final chosen = await showDialog<RefractionCommandDialogItem>(
      context: context,
      builder: (context) => RefractionTheme(
        data: theme,
        child: Dialog(
          backgroundColor: theme.colors.popover,
          surfaceTintColor: Colors.transparent,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(theme.borderRadius * 1.5),
            side: BorderSide(color: theme.colors.border),
          ),
          child: SizedBox(
            width: 560,
            height: 420,
            child: _Palette(
              onSearch: onSearch,
              filters: filters,
              recentItems: recentItems,
              maxRecentItems: maxRecentItems,
              closeShortcut: closeShortcut,
              messages: messages,
            ),
          ),
        ),
      ),
    );
    if (chosen == null) return;
    onRecentItemsChanged?.call(
      mergeRecent(recentItems, chosen, maxRecentItems),
    );
    onSelected(chosen);
  }

  @override
  State<RefractionCommandDialog> createState() =>
      _RefractionCommandDialogState();
}

class _RefractionCommandDialogState extends State<RefractionCommandDialog> {
  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  ShortcutActivator get _activator {
    final apple =
        (widget.platform ?? RefractionKeyPlatform.current) ==
        RefractionKeyPlatform.apple;
    return widget.shortcut ??
        SingleActivator(LogicalKeyboardKey.keyK, meta: apple, control: !apple);
  }

  bool _onKey(KeyEvent event) {
    final activator = _activator;
    if (!widget.openShortcut ||
        !activator.accepts(event, HardwareKeyboard.instance) ||
        !(ModalRoute.of(context)?.isCurrent ?? true)) {
      return false;
    }
    RefractionCommandDialog.show(
      context,
      onSearch: widget.onSearch,
      onSelected: widget.onSelected,
      filters: widget.filters,
      recentItems: widget.recentItems,
      onRecentItemsChanged: widget.onRecentItemsChanged,
      maxRecentItems: widget.maxRecentItems,
      closeShortcut: activator,
      messages: widget.messages,
    );
    return true;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// What is inside the dialog. It pops the chosen item.
class _Palette extends StatefulWidget {
  const _Palette({
    required this.onSearch,
    required this.filters,
    required this.recentItems,
    required this.maxRecentItems,
    required this.closeShortcut,
    required this.messages,
  });

  final RefractionCommandSearch onSearch;
  final List<RefractionCommandDialogFilter> filters;
  final List<RefractionCommandDialogItem> recentItems;
  final int maxRecentItems;
  final ShortcutActivator? closeShortcut;
  final RefractionCommandDialogMessages messages;

  @override
  State<_Palette> createState() => _PaletteState();
}

class _PaletteState extends State<_Palette> {
  final _text = TextEditingController();
  final _scroll = ScrollController();
  String _query = '';
  String? _filter;
  List<RefractionCommandDialogGroup> _groups = const [];
  bool _loading = false;
  bool _failed = false;

  /// The search that is wanted now; answers to older ones are dropped.
  int _request = 0;

  /// The place of the marked result among those that can be chosen.
  int _active = 0;

  @override
  void initState() {
    super.initState();
    _search('');
  }

  @override
  void dispose() {
    _text.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _search(String query) async {
    final request = ++_request;
    _query = query;
    _active = 0;
    _failed = false;
    try {
      final found = widget.onSearch(query);
      if (found is Future<List<RefractionCommandDialogGroup>>) {
        setState(() => _loading = true);
        final groups = await found;
        if (!mounted || request != _request) return;
        _show(groups);
      } else {
        _show(found);
      }
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'refraction_ui',
          context: ErrorDescription('while searching the command dialog'),
        ),
      );
      if (!mounted || request != _request) return;
      _failed = true;
      _show(const []);
      _announce(widget.messages.error);
    }
  }

  void _show(List<RefractionCommandDialogGroup> groups) {
    setState(() {
      _groups = groups;
      _loading = false;
    });
    _toTop();
    if (_query.trim().isNotEmpty && !_failed) _announceCount();
  }

  void _announceCount() => _announce(
    widget.messages.resultCount(
      _sections().fold(0, (sum, section) => sum + section.items.length),
    ),
  );

  void _announce(String message) {
    // The first answer may come before the first frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      SemanticsService.sendAnnouncement(
        View.of(context),
        message,
        Directionality.of(context),
      );
    });
  }

  void _toTop() {
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  List<CommandSection> _sections() => commandSections(
    groups: _groups,
    recent: widget.recentItems,
    query: _query,
    filter: _filter,
    maxRecent: widget.maxRecentItems,
    recentHeading: widget.messages.recentHeading,
  );

  /// The headings, as strings, and the items under them.
  List<Object> _rows() => [
    if (!_loading)
      for (final section in _sections()) ...[section.heading, ...section.items],
  ];

  static List<RefractionCommandDialogItem> _choosable(List<Object> rows) => [
    for (final row in rows.whereType<RefractionCommandDialogItem>())
      if (!row.disabled) row,
  ];

  double _extent(BuildContext context, Object row) {
    final scaler = MediaQuery.textScalerOf(context);
    final small = scaler.scale(12) * 1.5;
    if (row is! RefractionCommandDialogItem) return small + 16;
    final words =
        scaler.scale(14) * 1.5 + (row.description == null ? 0 : small);
    return words + 16 < 44 ? 44 : words + 16;
  }

  void _move(int by) {
    final rows = _rows();
    final items = _choosable(rows);
    if (items.isEmpty) return;
    setState(() => _active = (_active + by) % items.length);
    if (!_scroll.hasClients) return;
    var top = 0.0;
    var index = 0;
    while (rows[index] != items[_active]) {
      top += _extent(context, rows[index++]);
    }
    final bottom = top + _extent(context, rows[index]);
    final position = _scroll.position;
    // The first item brings its heading back with it.
    if (_active == 0) {
      _scroll.jumpTo(0);
    } else if (top < position.pixels) {
      _scroll.jumpTo(top);
    } else if (bottom > position.pixels + position.viewportDimension) {
      _scroll.jumpTo(bottom - position.viewportDimension);
    }
  }

  /// Up, Down and Enter are for the results; every other key is the field's.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    final keyboard = HardwareKeyboard.instance;
    // With a modifier, or while an input method composes, so are these.
    if (event is KeyUpEvent ||
        _text.value.composing.isValid ||
        keyboard.isShiftPressed ||
        keyboard.isControlPressed ||
        keyboard.isMetaPressed ||
        keyboard.isAltPressed) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowDown) {
      _move(1);
    } else if (key == LogicalKeyboardKey.arrowUp) {
      _move(-1);
    } else if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter) {
      _chooseActive();
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  void _chooseActive() {
    final items = _choosable(_rows());
    if (items.isNotEmpty) Navigator.of(context).pop(items[_active]);
  }

  void _pickFilter(String? filter) {
    setState(() {
      _filter = filter;
      _active = 0;
    });
    _toTop();
    _announceCount();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final messages = widget.messages;
    final muted = theme.textStyle.copyWith(color: colors.mutedForeground);
    final rows = _rows();
    final items = _choosable(rows);
    final active = items.isEmpty ? null : items[_active];
    final close = widget.closeShortcut;
    final status = _loading
        ? messages.loading
        : _failed
        ? messages.error
        : rows.isEmpty
        ? messages.empty
        : null;

    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      label: messages.title,
      explicitChildNodes: true,
      child: CallbackShortcuts(
        bindings: {?close: () => Navigator.of(context).pop()},
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Focus(
              canRequestFocus: false,
              skipTraversal: true,
              onKeyEvent: _onKey,
              child: Semantics(
                label: messages.title,
                child: TextField(
                  controller: _text,
                  autofocus: true,
                  autocorrect: false,
                  textInputAction: TextInputAction.search,
                  onChanged: _search,
                  // The keyboard's own action key on a phone.
                  onEditingComplete: _chooseActive,
                  style: theme.textStyle.copyWith(color: colors.foreground),
                  decoration: InputDecoration(
                    hintText: messages.placeholder,
                    hintStyle: muted,
                    prefixIcon: ExcludeSemantics(
                      child: Icon(
                        Icons.search,
                        size: 20,
                        color: colors.mutedForeground,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 16),
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),
            Divider(height: 1, color: colors.border),
            if (widget.filters.isNotEmpty) _chips(context),
            if (status != null)
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    spacing: 12,
                    children: [
                      if (_loading &&
                          !(MediaQuery.maybeDisableAnimationsOf(context) ??
                              false))
                        const ExcludeSemantics(
                          child: SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          status,
                          style: muted,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              Expanded(
                child: ListView.builder(
                  controller: _scroll,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  itemCount: rows.length,
                  itemExtentBuilder: (index, _) => index < rows.length
                      ? _extent(context, rows[index])
                      : null,
                  itemBuilder: (context, index) => switch (rows[index]) {
                    final RefractionCommandDialogItem item => _result(
                      context,
                      item,
                      item == active,
                    ),
                    final heading => Semantics(
                      header: true,
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(
                          '$heading',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: muted.copyWith(
                            fontSize: 12,
                            height: 1.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _chips(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.messages.filtersLabel,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          spacing: 8,
          children: [
            for (final (id, label) in [
              (null, widget.messages.allFilter),
              for (final filter in widget.filters) (filter.id, filter.label),
            ])
              MergeSemantics(
                child: Semantics(
                  inMutuallyExclusiveGroup: true,
                  checked: id == _filter,
                  child: Pressable(
                    onPressed: () => _pickFilter(id),
                    builder: (context, hovered, focused) {
                      final chosen = id == _filter;
                      final color = chosen
                          ? colors.primaryForeground
                          : colors.foreground;
                      return Container(
                        constraints: const BoxConstraints(minHeight: 36),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: chosen
                              ? colors.primary
                              : hovered
                              ? colors.accent
                              : colors.background,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: focused ? colors.ring : colors.border,
                            width: focused ? 2 : 1,
                          ),
                        ),
                        // A tick as well as the fill, so colour is not alone.
                        child: Row(
                          spacing: 4,
                          children: [
                            if (chosen)
                              ExcludeSemantics(
                                child: Icon(
                                  Icons.check,
                                  size: 14,
                                  color: color,
                                ),
                              ),
                            Text(
                              label,
                              style: theme.textStyle.copyWith(
                                color: color,
                                fontWeight: chosen ? FontWeight.w600 : null,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _result(
    BuildContext context,
    RefractionCommandDialogItem item,
    bool active,
  ) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final terms = RefractionHighlightText.splitQuery(_query);
    final description = item.description;
    Widget line(String text, TextStyle style) => RefractionHighlightText(
      text,
      terms: terms,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: style,
    );
    final main = theme.textStyle.copyWith(
      color: active ? colors.accentForeground : colors.foreground,
      fontSize: 14,
      height: 1.5,
    );

    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: active,
        enabled: !item.disabled,
        child: MouseRegion(
          onHover: (_) {
            if (item.disabled || active) return;
            setState(() => _active = _choosable(_rows()).indexOf(item));
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: item.disabled ? null : () => Navigator.of(context).pop(item),
            child: Opacity(
              opacity: item.disabled ? 0.5 : 1,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: active ? colors.accent : null,
                  borderRadius: BorderRadius.circular(theme.radiusSm),
                ),
                child: Row(
                  spacing: 12,
                  children: [
                    if (item.leading case final leading?)
                      ExcludeSemantics(child: leading),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          line(item.label, main),
                          if (description != null)
                            line(
                              description,
                              main.copyWith(
                                fontSize: 12,
                                color: active
                                    ? colors.accentForeground
                                    : colors.mutedForeground,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
