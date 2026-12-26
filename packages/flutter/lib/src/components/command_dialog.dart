import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../internal/announce.dart';
import '../internal/choice_keys.dart';
import '../internal/command_sections.dart';
import '../internal/focus_ring.dart';
import '../internal/menu_look.dart';
import '../internal/overlay_surface.dart';
import '../internal/palette.dart';
import '../internal/pressable.dart';
import '../internal/theme_measures.dart';
import '../internal/touch_area.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'command.dart';
import 'dialog.dart';
import 'dropdown_menu.dart';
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

  /// An icon or a face before the words. A screen reader does not hear of it.
  final Widget? icon;

  /// Whether it is shown but cannot be chosen.
  final bool disabled;

  /// Creates a result.
  const RefractionCommandDialogItem({
    required this.id,
    required this.label,
    this.description,
    this.scope,
    Widget? icon,
    @Deprecated('Use icon') Widget? leading,
    this.disabled = false,
  }) : icon = icon ?? leading;

  /// The [icon].
  @Deprecated('Use icon')
  Widget? get leading => icon;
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
/// chooses one, and choosing, Escape or a press outside closes it. The chips
/// are one stop of the Tab key, and the arrows, Home and End move and choose
/// there.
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

  /// The id of the chip that is chosen at first, [allFilter] unless said
  /// otherwise. An id that no chip has means the same.
  final String initialActiveFilter;

  /// Called with the id of the chip that was chosen. The next time the palette
  /// opens, that one still is.
  final ValueChanged<String>? onActiveFilterChanged;

  /// What was chosen lately, newest first, when you keep it yourself: to
  /// remember it after the app is closed. It is shown while nothing is typed.
  /// Without it, it is remembered here for as long as this widget is there.
  final List<RefractionCommandDialogItem>? recentItems;

  /// What was chosen lately at first, where [recentItems] is not given.
  final List<RefractionCommandDialogItem> initialRecentItems;

  /// Called with the new recent items when one is chosen.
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

  /// The look of the search field, the chips and the size, before the theme's
  /// own. The panel is that of every dialog, in [RefractionDialogStyle].
  final RefractionCommandStyle? style;

  /// The look of the rows, before the theme's own menu style.
  final RefractionMenuStyle? menuStyle;

  /// Creates the palette around [child].
  const RefractionCommandDialog({
    super.key,
    required this.child,
    required this.onSearch,
    required this.onSelected,
    this.filters = const [],
    this.initialActiveFilter = allFilter,
    this.onActiveFilterChanged,
    this.recentItems,
    this.initialRecentItems = const [],
    this.onRecentItemsChanged,
    this.maxRecentItems = 5,
    this.openShortcut = true,
    this.shortcut,
    this.platform,
    this.messages = const RefractionCommandDialogMessages(),
    this.style,
    this.menuStyle,
  }) : assert(maxRecentItems >= 0, 'maxRecentItems must not be < 0');

  /// The id of the chip that shows every scope. A filter of yours with this id
  /// takes its place.
  static const String allFilter = allFilterId;

  /// Opens the palette. [closeShortcut] closes it again from inside.
  static Future<void> show(
    BuildContext context, {
    required RefractionCommandSearch onSearch,
    required ValueChanged<RefractionCommandDialogItem> onSelected,
    List<RefractionCommandDialogFilter> filters = const [],
    String initialActiveFilter = allFilter,
    ValueChanged<String>? onActiveFilterChanged,
    List<RefractionCommandDialogItem> recentItems = const [],
    ValueChanged<List<RefractionCommandDialogItem>>? onRecentItemsChanged,
    int maxRecentItems = 5,
    ShortcutActivator? closeShortcut,
    RefractionCommandDialogMessages messages =
        const RefractionCommandDialogMessages(),
    RefractionCommandStyle? style,
    RefractionMenuStyle? menuStyle,
  }) async {
    final theme = RefractionTheme.of(context).data;
    final look = RefractionComponentStyle.resolve(context, style);
    final panel = RefractionComponentStyle.resolve<RefractionDialogStyle>(
      context,
      null,
    );
    final chosen = await showOverlaySurface<_Chosen>(
      context: context,
      scrimColor: panel?.scrimColor,
      barrierDismissible: true,
      duration: panel?.duration,
      transition: (animation, child) =>
          dialogTransition(theme, animation, child),
      builder: (context) => TopDialogPanel(
        style: panel,
        maxWidth: look?.dialogWidth ?? 576,
        top: look?.dialogTop,
        share: 0.14,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: look?.dialogHeight ?? double.infinity,
          ),
          child: MenuStyleScope(
            style: menuStyle,
            child: _Palette(
              onSearch: onSearch,
              filters: filters,
              initialActiveFilter: initialActiveFilter,
              onActiveFilterChanged: onActiveFilterChanged,
              recentItems: recentItems,
              maxRecentItems: maxRecentItems,
              closeShortcut: closeShortcut,
              messages: messages,
              style: look,
            ),
          ),
        ),
      ),
    );
    if (chosen == null) return;
    onRecentItemsChanged?.call(
      mergeRecent(recentItems, chosen.recent, maxRecentItems),
    );
    onSelected(chosen.item);
  }

  @override
  State<RefractionCommandDialog> createState() =>
      _RefractionCommandDialogState();
}

class _RefractionCommandDialogState extends State<RefractionCommandDialog> {
  // Kept from one opening to the next.
  late String _activeFilter = widget.initialActiveFilter;
  late List<RefractionCommandDialogItem> _recent = widget.initialRecentItems;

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
      initialActiveFilter: _activeFilter,
      onActiveFilterChanged: (filter) {
        _activeFilter = filter;
        widget.onActiveFilterChanged?.call(filter);
      },
      recentItems: widget.recentItems ?? _recent,
      onRecentItemsChanged: (items) {
        _recent = items;
        widget.onRecentItemsChanged?.call(items);
      },
      maxRecentItems: widget.maxRecentItems,
      closeShortcut: activator,
      messages: widget.messages,
      style: widget.style,
      menuStyle: widget.menuStyle,
    );
    return true;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// What the palette closes with: the chosen item, and the same one as it is
/// remembered.
typedef _Chosen = ({
  RefractionCommandDialogItem item,
  RefractionCommandDialogItem recent,
});

/// What is inside the dialog. It pops a [_Chosen].
class _Palette extends StatefulWidget {
  const _Palette({
    required this.onSearch,
    required this.filters,
    required this.initialActiveFilter,
    required this.onActiveFilterChanged,
    required this.recentItems,
    required this.maxRecentItems,
    required this.closeShortcut,
    required this.messages,
    required this.style,
  });

  final RefractionCommandSearch onSearch;
  final List<RefractionCommandDialogFilter> filters;
  final String initialActiveFilter;
  final ValueChanged<String>? onActiveFilterChanged;
  final List<RefractionCommandDialogItem> recentItems;
  final int maxRecentItems;
  final ShortcutActivator? closeShortcut;
  final RefractionCommandDialogMessages messages;

  /// A resolved one.
  final RefractionCommandStyle? style;

  @override
  State<_Palette> createState() => _PaletteState();
}

class _PaletteState extends State<_Palette> {
  final _text = TextEditingController();
  final _field = FocusNode();
  final _scroll = ScrollController();
  final _chipKeys = ChoiceKeys();
  late final List<RefractionCommandDialogFilter> _chips = filterChips(
    widget.filters,
    widget.messages.allFilter,
  );
  late String _filter =
      _chips.any((chip) => chip.id == widget.initialActiveFilter)
      ? widget.initialActiveFilter
      : allFilterId;
  String _query = '';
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
    _field.dispose();
    _scroll.dispose();
    _chipKeys.dispose();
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
      _say(widget.messages.error);
    }
  }

  void _show(List<RefractionCommandDialogGroup> groups) {
    setState(() {
      _groups = groups;
      _loading = false;
    });
    _toTop();
    _sayCount();
  }

  void _sayCount() {
    // As it opens nothing was asked for yet, by text or by chip.
    if (_loading ||
        _failed ||
        _query.trim().isEmpty && _filter == allFilterId) {
      return;
    }
    _say(
      widget.messages.resultCount(
        _sections().fold(0, (sum, section) => sum + section.items.length),
      ),
    );
  }

  void _say(String message) {
    // The first answer may come before the first frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) announce(context, message);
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

  /// The headings, as strings, and the items under them. While the next ones
  /// load, the last ones stay where they are.
  List<Object> _rows() => [
    for (final section in _sections()) ...[section.heading, ...section.items],
  ];

  /// What the keys can go to: nothing while the results are those of an older
  /// search, as Enter would choose what nobody asked for.
  List<RefractionCommandDialogItem> _choosable(List<Object> rows) => [
    if (!_loading)
      for (final row in rows.whereType<RefractionCommandDialogItem>())
        if (!row.disabled) row,
  ];

  TextStyle _caption(MenuLook look) => look.theme.resolvedTypography.caption
      .copyWith(color: look.theme.colors.mutedForeground);

  TextStyle _descriptionStyle(MenuLook look) =>
      _caption(look).merge(widget.style?.descriptionStyle);

  /// The room above every heading but the first, whose list has it.
  static double _gap(MenuLook look, int index) =>
      index == 0 ? 0 : look.padding.vertical;

  /// The height of the row at [index], for a list that knows where each one is
  /// without building them all.
  double _extent(BuildContext context, List<Object> rows, int index) {
    final look = MenuLook.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    double line(TextStyle style) =>
        (scaler.scale(style.fontSize ?? 14) * (style.height ?? 1.2))
            .ceilToDouble();
    final row = rows[index];
    if (row is! RefractionCommandDialogItem) {
      return _gap(look, index) +
          line(look.labelStyle) +
          MenuHeading.room(look).vertical;
    }
    final words =
        line(look.itemTextStyle) +
        (row.description == null ? 0 : line(_descriptionStyle(look)));
    return math.max(
      // Room for a picture as well.
      row.icon == null ? look.itemHeight : math.max(look.itemHeight, 40),
      words + look.itemPadding.vertical,
    );
  }

  void _move(int by) {
    final rows = _rows();
    final items = _choosable(rows);
    if (items.isEmpty) return;
    setState(() => _active = (_active + by) % items.length);
    // The focus stays in the field, so nothing else tells where the keys are.
    announce(
      context,
      [items[_active].label, ?items[_active].description].join(', '),
    );
    if (!_scroll.hasClients) return;
    var top = 0.0;
    var index = 0;
    while (rows[index] != items[_active]) {
      top += _extent(context, rows, index++);
    }
    // With the room above and below the list, so none stands at its edge.
    final bottom =
        top +
        _extent(context, rows, index) +
        MenuLook.of(context).padding.vertical;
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
    if (items.isNotEmpty) _choose(items[_active]);
  }

  void _choose(RefractionCommandDialogItem item) =>
      Navigator.of(context)
          .pop<_Chosen>((item: item, recent: withScope(item, _groups)));

  void _pickFilter(String filter) {
    setState(() {
      _filter = filter;
      _active = 0;
    });
    _toTop();
    _sayCount();
    widget.onActiveFilterChanged?.call(filter);
  }

  @override
  Widget build(BuildContext context) {
    final look = MenuLook.of(context);
    final messages = widget.messages;
    final rows = _rows();
    final items = _choosable(rows);
    final active = items.isEmpty ? null : items[_active];
    final close = widget.closeShortcut;

    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      label: messages.title,
      explicitChildNodes: true,
      child: CallbackShortcuts(
        bindings: {?close: () => Navigator.of(context).pop()},
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Focus(
              canRequestFocus: false,
              skipTraversal: true,
              onKeyEvent: _onKey,
              child: PaletteField(
                controller: _text,
                focusNode: _field,
                label: messages.title,
                placeholder: messages.placeholder,
                style: widget.style,
                autofocus: true,
                onChanged: _search,
                // The keyboard's own action key on a phone.
                onEditingComplete: _chooseActive,
                trailing: _loading ? _status(look) : null,
              ),
            ),
            if (_chips.isNotEmpty) _chipRow(look),
            if (rows.isNotEmpty)
              Flexible(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: paletteListHeight(
                      context,
                      widget.style,
                      whole: widget.style?.dialogHeight,
                    ),
                  ),
                  child: ListView.builder(
                    controller: _scroll,
                    shrinkWrap: true,
                    padding: look.padding,
                    itemCount: rows.length,
                    itemExtentBuilder: (index, _) => index < rows.length
                        ? _extent(context, rows, index)
                        : null,
                    itemBuilder: (context, index) => switch (rows[index]) {
                      final RefractionCommandDialogItem item => _result(
                        look,
                        item,
                        item == active,
                      ),
                      final heading => Padding(
                        padding: EdgeInsets.only(top: _gap(look, index)),
                        child: DefaultTextStyle.merge(
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          child: MenuHeading('$heading'),
                        ),
                      ),
                    },
                  ),
                ),
              )
            else if (!_loading)
              Flexible(
                child: SingleChildScrollView(
                  child: Semantics(
                    // Elsewhere the count or the failure was already said.
                    liveRegion: needsLiveRegion(context),
                    child: MenuEmpty(
                      _failed ? messages.error : messages.empty,
                      color: widget.style?.emptyForeground,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// That results are on their way, at the end of the search field, so that
  /// nothing below it moves.
  Widget _status(MenuLook look) {
    final style = _caption(look).merge(widget.style?.statusStyle);
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: look.itemGap,
      children: [
        if (!MediaQuery.disableAnimationsOf(context))
          ExcludeSemantics(
            child: SizedBox.square(
              dimension: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: style.color,
              ),
            ),
          ),
        Semantics(
          liveRegion: true,
          child: Text(widget.messages.loading, style: style),
        ),
      ],
    );
  }

  Widget _chipRow(MenuLook look) {
    final theme = look.theme;
    final gap = widget.style?.chipGap ?? theme.spacingXs * 1.5;
    _chipKeys.update(
      count: _chips.length,
      chosen: _chips.indexWhere((chip) => chip.id == _filter),
    );
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: look.padding.left + look.itemPadding.left,
        vertical: theme.spacingSm,
      ),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: look.separatorColor)),
      ),
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        label: widget.messages.filtersLabel,
        child: ChoiceKeyListener(
          onKeyEvent: (node, event) => _chipKeys.onKey(
            event,
            direction: Directionality.of(context),
            onMove: (index) => _pickFilter(_chips[index].id),
          ),
          // The chips are small, the places to touch them are not: the room
          // around the row counts as well.
          child: TouchArea(
            reach: theme.spacingSm,
            child: Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final (index, chip) in _chips.indexed)
                  TouchArea(
                    child: MergeSemantics(
                      child: Semantics(
                        inMutuallyExclusiveGroup: true,
                        checked: chip.id == _filter,
                        child: Pressable(
                          focusNode: _chipKeys[index],
                          onPressed: () => _pickFilter(chip.id),
                          builder: (context, hovered, focused) => _chip(
                            theme,
                            chip.label,
                            chosen: chip.id == _filter,
                            hovered: hovered,
                            focused: focused,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _chip(
    RefractionThemeData theme,
    String label, {
    required bool chosen,
    required bool hovered,
    required bool focused,
  }) {
    final colors = theme.colors;
    final style = widget.style;
    final corners =
        style?.chipBorderRadius ?? BorderRadius.circular(theme.radiusPill);
    final fill = chosen
        ? style?.chipSelectedBackground ?? colors.primary
        : hovered
        ? style?.chipHoverBackground ?? colors.accent
        : style?.chipBackground;
    final ink = chosen
        ? style?.chipSelectedForeground ?? colors.primaryForeground
        : hovered
        ? style?.chipHoverForeground ?? colors.accentForeground
        : style?.chipForeground ?? colors.popoverForeground;
    final edge = style?.chipBorderWidth ?? theme.lineWidth;
    return AnimatedContainer(
      duration: motionOf(context),
      curve: theme.motionCurve,
      constraints: BoxConstraints(minHeight: style?.chipHeight ?? 28),
      padding:
          style?.chipPadding ??
          EdgeInsets.symmetric(horizontal: theme.spacingSm * 1.25),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: corners,
        border: edge == 0
            ? null
            : Border.all(
                color: chosen
                    ? style?.chipSelectedBorderColor ?? fill!
                    : style?.chipBorderColor ?? colors.border,
                width: edge,
              ),
      ),
      foregroundDecoration: focusRing(
        shown: focused,
        color: style?.chipRingColor ?? colors.ring,
        width: theme.focusRingWidth,
        borderRadius: corners,
      ),
      // A tick and a heavier text as well as the fill, so colour is not alone.
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: theme.spacingXs,
        children: [
          if (chosen)
            ExcludeSemantics(child: Icon(Icons.check, size: 12, color: ink)),
          Text(
            label,
            style: theme.resolvedTypography.caption
                .copyWith(
                  fontWeight: chosen ? FontWeight.w600 : FontWeight.w500,
                )
                .merge(style?.chipTextStyle)
                .copyWith(color: ink),
          ),
        ],
      ),
    );
  }

  Widget _result(MenuLook look, RefractionCommandDialogItem item, bool active) {
    final terms = RefractionHighlightText.splitQuery(_query);
    final description = item.description;
    Widget line(String text, [TextStyle? style]) => RefractionHighlightText(
      text,
      terms: terms,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: style,
      markStyle: look.matchStyle(active: active),
    );
    final second = _descriptionStyle(look);

    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: active,
        enabled: !item.disabled,
        child: MouseRegion(
          onHover: (_) {
            if (item.disabled || active || _loading) return;
            setState(() => _active = _choosable(_rows()).indexOf(item));
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: item.disabled ? null : () => _choose(item),
            child: MenuRow(
              active: active,
              disabled: item.disabled,
              child: Row(
                spacing: look.itemGap,
                children: [
                  if (item.icon case final icon?) ExcludeSemantics(child: icon),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        line(item.label),
                        if (description != null)
                          line(
                            description,
                            active
                                ? second.copyWith(color: look.activeForeground)
                                : second,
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
    );
  }
}
