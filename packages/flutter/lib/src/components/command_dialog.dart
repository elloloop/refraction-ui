import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show SemanticsRole;

import 'package:flutter/foundation.dart';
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
import '../internal/selectable_words.dart';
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
import '../internal/line_icons.dart';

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

  /// The name of the list of results.
  final String listLabel;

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
    this.listLabel = paletteListLabel,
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

  /// The chip that is chosen, when you keep it yourself: it stays until you
  /// give another, so take [onActiveFilterChanged].
  final String? activeFilter;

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

  /// Whether the palette is shown, when you keep that yourself: the key, Escape,
  /// a press outside and a chosen item then only ask, in [onOpenChanged].
  final bool? open;

  /// Whether it is shown at first, where [open] is not given.
  final bool defaultOpen;

  /// Called with whether the palette should be shown, when the key of this
  /// widget opens it and when it closes. Not for one that [show] opened.
  final ValueChanged<bool>? onOpenChanged;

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
    this.activeFilter,
    this.onActiveFilterChanged,
    this.recentItems,
    this.initialRecentItems = const [],
    this.onRecentItemsChanged,
    this.maxRecentItems = 5,
    this.open,
    this.defaultOpen = false,
    this.onOpenChanged,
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

  /// Opens the palette. Under a [RefractionCommandDialog] it shares what that
  /// one remembers, the recent items and the chip, and takes its callbacks for
  /// those where none is given here.
  ///
  /// [closeShortcut] closes it again from inside. Without one it is the key of
  /// the [RefractionCommandDialog] around, or ⌘K on an Apple keyboard and
  /// Ctrl+K elsewhere.
  static Future<void> show(
    BuildContext context, {
    required RefractionCommandSearch onSearch,
    required ValueChanged<RefractionCommandDialogItem> onSelected,
    List<RefractionCommandDialogFilter> filters = const [],
    String? initialActiveFilter,
    ValueChanged<String>? onActiveFilterChanged,
    List<RefractionCommandDialogItem>? recentItems,
    ValueChanged<List<RefractionCommandDialogItem>>? onRecentItemsChanged,
    int? maxRecentItems,
    ShortcutActivator? closeShortcut,
    RefractionCommandDialogMessages messages =
        const RefractionCommandDialogMessages(),
    RefractionCommandStyle? style,
    RefractionMenuStyle? menuStyle,
  }) {
    final around = context
        .findAncestorStateOfType<_RefractionCommandDialogState>();
    if (initialActiveFilter != null) around?._startIn(initialActiveFilter);
    final filter =
        around?._filter ?? ValueNotifier(initialActiveFilter ?? allFilter);
    return _push(
      context,
      onSearch: onSearch,
      onSelected: onSelected,
      filters: filters,
      filter: filter,
      onPickFilter: (id) {
        if (around == null) {
          filter.value = id;
          onActiveFilterChanged?.call(id);
        } else {
          around._pickFilter(id, onActiveFilterChanged);
        }
      },
      recentItems: () => recentItems ?? around?._recentItems ?? const [],
      onRecent: (items) {
        if (around != null && recentItems == null) {
          around._remember(items, onRecentItemsChanged);
        } else {
          onRecentItemsChanged?.call(items);
        }
      },
      maxRecentItems: maxRecentItems ?? around?.widget.maxRecentItems ?? 5,
      closeShortcut:
          closeShortcut ??
          (around == null
              ? _shortcutOf(null)
              : around.widget.openShortcut
              ? around._activator
              : null),
      messages: messages,
      style: style,
      menuStyle: menuStyle,
    );
  }

  static ShortcutActivator _shortcutOf(RefractionKeyPlatform? platform) {
    final apple =
        (platform ?? RefractionKeyPlatform.current) ==
        RefractionKeyPlatform.apple;
    return SingleActivator(
      LogicalKeyboardKey.keyK,
      meta: apple,
      control: !apple,
    );
  }

  /// Puts the palette on the screen. With [onCloseRequest] it only asks to be
  /// closed, and stays until the app takes it away.
  static Future<void> _push(
    BuildContext context, {
    required RefractionCommandSearch onSearch,
    required ValueChanged<RefractionCommandDialogItem> onSelected,
    required List<RefractionCommandDialogFilter> filters,
    required ValueListenable<String> filter,
    required ValueChanged<String> onPickFilter,
    required ValueGetter<List<RefractionCommandDialogItem>> recentItems,
    required ValueChanged<List<RefractionCommandDialogItem>> onRecent,
    required int maxRecentItems,
    required ShortcutActivator? closeShortcut,
    required RefractionCommandDialogMessages messages,
    required RefractionCommandStyle? style,
    required RefractionMenuStyle? menuStyle,
    ValueChanged<Route<dynamic>>? onRoute,
    VoidCallback? onCloseRequest,
  }) async {
    final theme = RefractionTheme.of(context).data;
    final look = RefractionComponentStyle.resolve(context, style);
    final panel = RefractionComponentStyle.resolve<RefractionDialogStyle>(
      context,
      null,
    );
    void deliver(_Chosen chosen) {
      onRecent(mergeRecent(recentItems(), chosen.recent, maxRecentItems));
      onSelected(chosen.item);
    }

    final chosen = await showOverlaySurface<_Chosen>(
      context: context,
      scrimColor: panel?.scrimColor,
      barrierDismissible: true,
      duration: panel?.duration,
      transition: (animation, child) =>
          dialogTransition(theme, animation, child),
      builder: (context) {
        onRoute?.call(ModalRoute.of(context)!);
        final box = TopDialogPanel(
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
                filter: filter,
                onPickFilter: onPickFilter,
                recentItems: recentItems(),
                maxRecentItems: maxRecentItems,
                closeShortcut: closeShortcut,
                onChoose: (context, chosen) {
                  if (onCloseRequest == null) {
                    Navigator.of(context).pop<_Chosen>(chosen);
                  } else {
                    deliver(chosen);
                    onCloseRequest();
                  }
                },
                messages: messages,
                style: look,
              ),
            ),
          ),
        );
        if (onCloseRequest == null) return box;
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (popped, _) {
            if (!popped) onCloseRequest();
          },
          child: box,
        );
      },
    );
    if (chosen != null) deliver(chosen);
  }

  @override
  State<RefractionCommandDialog> createState() =>
      _RefractionCommandDialogState();
}

class _RefractionCommandDialogState extends State<RefractionCommandDialog> {
  // Kept from one opening to the next.
  late final _filter = ValueNotifier(
    widget.activeFilter ?? widget.initialActiveFilter,
  );
  late List<RefractionCommandDialogItem> _recent = widget.initialRecentItems;

  /// Whether the palette that this widget opened is on the screen, or about to
  /// be.
  bool _shown = false;
  Route<dynamic>? _route;

  List<RefractionCommandDialogItem> get _recentItems =>
      widget.recentItems ?? _recent;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
    if (widget.open ?? widget.defaultOpen) _afterFrame(_present);
  }

  @override
  void didUpdateWidget(RefractionCommandDialog old) {
    super.didUpdateWidget(old);
    if (widget.open != old.open) _afterFrame(_follow);
    final filter = widget.activeFilter;
    // The palette is not below this widget, so it cannot be rebuilt from here.
    if (filter != null && filter != old.activeFilter) {
      _afterFrame(() => _filter.value = filter);
    }
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    final route = _route;
    if (route != null) {
      // The tree is locked while its widgets go.
      WidgetsBinding.instance.addPostFrameCallback((_) => _remove(route));
    }
    super.dispose();
  }

  /// A route cannot be pushed or taken away while the tree is being built.
  void _afterFrame(VoidCallback act) {
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (mounted) act();
      })
      ..scheduleFrame();
  }

  /// Does what [RefractionCommandDialog.open] says.
  void _follow() {
    final open = widget.open;
    if (open == true && !_shown) _present();
    final route = _route;
    if (open == false && route != null) _remove(route);
  }

  static void _remove(Route<dynamic> route) {
    if (route.isActive) route.navigator?.removeRoute(route);
  }

  /// The chip an opening asks for, unless the app says which one it is.
  void _startIn(String filter) {
    if (widget.activeFilter == null) _filter.value = filter;
  }

  void _pickFilter(String filter, ValueChanged<String>? onChanged) {
    if (widget.activeFilter == null) _filter.value = filter;
    (onChanged ?? widget.onActiveFilterChanged)?.call(filter);
  }

  void _remember(
    List<RefractionCommandDialogItem> items,
    ValueChanged<List<RefractionCommandDialogItem>>? onChanged,
  ) {
    _recent = items;
    (onChanged ?? widget.onRecentItemsChanged)?.call(items);
  }

  void _present() {
    if (_shown) return;
    _shown = true;
    RefractionCommandDialog._push(
      context,
      onSearch: widget.onSearch,
      onSelected: widget.onSelected,
      filters: widget.filters,
      filter: _filter,
      onPickFilter: (filter) => _pickFilter(filter, null),
      recentItems: () => _recentItems,
      onRecent: (items) => _remember(items, null),
      maxRecentItems: widget.maxRecentItems,
      closeShortcut: widget.openShortcut ? _activator : null,
      messages: widget.messages,
      style: widget.style,
      menuStyle: widget.menuStyle,
      onRoute: (route) => _route = route,
      onCloseRequest: widget.open == null
          ? null
          : () => widget.onOpenChanged?.call(false),
    ).whenComplete(() {
      _shown = false;
      _route = null;
      // Where the app says what is shown and took it away itself, there is
      // nothing to tell. Where something else closed it, such as a
      // `Navigator.popUntil`, the app still has it as open.
      if (mounted && widget.open != false) widget.onOpenChanged?.call(false);
    });
  }

  ShortcutActivator get _activator =>
      widget.shortcut ?? RefractionCommandDialog._shortcutOf(widget.platform);

  bool _onKey(KeyEvent event) {
    // Not over a dialog, its own included: that one closes itself.
    if (!widget.openShortcut ||
        !_activator.accepts(event, HardwareKeyboard.instance) ||
        !(ModalRoute.of(context)?.isCurrent ?? true)) {
      return false;
    }
    if (widget.open == null) _present();
    widget.onOpenChanged?.call(true);
    return true;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// The lines of the small texts: 16 pixels for their 12.
const _smallLine = 16 / 12;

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
    required this.filter,
    required this.onPickFilter,
    required this.recentItems,
    required this.maxRecentItems,
    required this.closeShortcut,
    required this.onChoose,
    required this.messages,
    required this.style,
  });

  final RefractionCommandSearch onSearch;
  final List<RefractionCommandDialogFilter> filters;

  /// The chip that is chosen.
  final ValueListenable<String> filter;
  final ValueChanged<String> onPickFilter;
  final List<RefractionCommandDialogItem> recentItems;
  final int maxRecentItems;
  final ShortcutActivator? closeShortcut;
  final void Function(BuildContext context, _Chosen chosen) onChoose;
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

  /// The chip that shows, "All" for one that is not there.
  String get _filter => _chips.any((chip) => chip.id == widget.filter.value)
      ? widget.filter.value
      : allFilterId;

  /// On the marked row, to scroll to it.
  final _activeRow = GlobalKey();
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
    widget.filter.addListener(_onFilter);
    _search('');
  }

  @override
  void dispose() {
    widget.filter.removeListener(_onFilter);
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

  /// What the keys and the pointer can go to. While the next ones load, the
  /// last ones stay where they are.
  List<RefractionCommandDialogItem> _choosable(List<CommandSection> sections) =>
      [
        for (final section in sections)
          for (final item in section.items)
            if (!item.disabled) item,
      ];

  TextStyle _caption(MenuLook look) => look.theme.resolvedTypography.caption
      .copyWith(color: look.theme.colors.mutedForeground, height: _smallLine);

  TextStyle _descriptionStyle(MenuLook look) =>
      _caption(look).merge(widget.style?.descriptionStyle);

  void _move(int by) {
    final items = _choosable(_sections());
    if (items.isEmpty) return;
    setState(() => _active = (_active + by) % items.length);
    // The focus stays in the field, so nothing else tells where the keys are.
    announce(
      context,
      [items[_active].label, ?items[_active].description].join(', '),
    );
    final first = _active == 0;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      revealPaletteRow(
        _scroll,
        _activeRow,
        first: first,
        room: MenuLook.of(context).padding,
      );
    });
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
    // While it searches, the results are those of an older text: Enter would
    // choose what nobody asked for.
    if (_loading) return;
    final items = _choosable(_sections());
    if (items.isNotEmpty) _choose(items[_active]);
  }

  void _choose(RefractionCommandDialogItem item) =>
      widget.onChoose(context, (item: item, recent: withScope(item, _groups)));

  void _onFilter() {
    setState(() => _active = 0);
    _toTop();
    _sayCount();
  }

  @override
  Widget build(BuildContext context) {
    final look = MenuLook.of(context);
    final messages = widget.messages;
    final sections = _sections();
    final items = _choosable(sections);
    final active = items.isEmpty ? null : items[_active];
    final close = widget.closeShortcut;

    return Semantics(
      explicitChildNodes: true,
      child: CallbackShortcuts(
        bindings: {?close: () => Navigator.of(context).maybePop()},
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Not shown: a dialog is named by the title of its heading.
            Offstage(child: SurfaceHeading(title: Text(messages.title))),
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
                lineAddsHeight: true,
                onChanged: _search,
                // The keyboard's own action key on a phone.
                onEditingComplete: _chooseActive,
                trailing: _loading ? _status(look) : null,
              ),
            ),
            if (_chips.isNotEmpty) _chipRow(look),
            if (sections.isNotEmpty)
              Flexible(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: paletteListHeight(
                      context,
                      widget.style,
                      whole: widget.style?.dialogHeight,
                    ),
                  ),
                  child: PaletteList(
                    label: messages.listLabel,
                    child: SingleChildScrollView(
                      controller: _scroll,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final section in sections)
                            PaletteGroup(
                              heading: section.heading,
                              padding: look.padding,
                              children: [
                                for (final item in section.items)
                                  _result(look, item, item == active),
                              ],
                            ),
                        ],
                      ),
                    ),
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
    return Semantics(
      liveRegion: true,
      container: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: look.itemGap,
        children: [
          _StatusRing(color: style.color!),
          Text(widget.messages.loading, style: style),
        ],
      ),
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
        role: SemanticsRole.radioGroup,
        container: true,
        explicitChildNodes: true,
        label: widget.messages.filtersLabel,
        child: ChoiceKeyListener(
          onKeyEvent: (node, event) => _chipKeys.onKey(
            event,
            direction: Directionality.of(context),
            onMove: (index) => widget.onPickFilter(_chips[index].id),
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
                          onPressed: () => widget.onPickFilter(chip.id),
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
            ExcludeSemantics(
              child: RefractionIcon(
                RefractionIcons.pillCheck,
                size: 12,
                color: ink,
              ),
            ),
          Text(
            label,
            style: theme.resolvedTypography.caption
                .copyWith(
                  height: _smallLine,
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
    // The row is pressed, so its words must not take the press to select them.
    Widget line(String text, {TextStyle? style, int? maxLines}) =>
        UnselectableWords(
          child: RefractionHighlightText(
            text,
            terms: terms,
            maxLines: maxLines,
            overflow: maxLines == null ? null : TextOverflow.ellipsis,
            style: style,
            markStyle: look.matchStyle(active: active),
          ),
        );
    final second = _descriptionStyle(look);

    return PaletteOption(
      key: active ? _activeRow : null,
      selected: active,
      enabled: !item.disabled,
      child: MouseRegion(
        onHover: (_) {
          if (item.disabled || active) return;
          setState(() => _active = _choosable(_sections()).indexOf(item));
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
                          style: active
                              ? second.copyWith(color: look.activeForeground)
                              : second,
                          maxLines: 1,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The ring beside the status: three quarters of a circle that goes round, and
/// stands still for a person who asked for less motion.
class _StatusRing extends StatefulWidget {
  const _StatusRing({required this.color});

  final Color color;

  @override
  State<_StatusRing> createState() => _StatusRingState();
}

class _StatusRingState extends State<_StatusRing>
    with SingleTickerProviderStateMixin {
  static const _size = 14.0;
  static const _stroke = 2.0;
  static const _part = 0.75;

  late final _turn = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _turn.stop();
      _turn.value = 0;
    } else if (!_turn.isAnimating) {
      _turn.repeat();
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: _size,
      child: RotationTransition(
        turns: _turn,
        // The gap is in the middle of the top.
        child: Transform.rotate(
          angle: math.pi * (1 - _part),
          child: CircularProgressIndicator(
            value: _part,
            strokeWidth: _stroke,
            strokeAlign: CircularProgressIndicator.strokeAlignInside,
            color: widget.color,
          ),
        ),
      ),
    ),
  );
}
