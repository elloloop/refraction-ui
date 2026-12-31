import 'dart:math' as math;
import 'dart:ui' show SemanticsInputType, SemanticsRole;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../internal/announce.dart';
import '../internal/field_frame.dart';
import '../internal/field_text.dart';
import '../internal/overlay_surface.dart';
import '../internal/shortcut_rows.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import 'button.dart';
import 'dialog.dart';
import 'icon_button.dart';
import 'input.dart';
import 'keycap.dart';
import 'shortcut_listener.dart';
import '../internal/line_icons.dart';

/// One shortcut that a [RefractionShortcutsDialog] lists.
class RefractionShortcutEntry {
  /// The keys pressed together: `['Mod', 'K']`, `['?']`. `Mod` is Command on
  /// an Apple keyboard and Ctrl on any other.
  final List<String> keys;

  /// What the shortcut does. Two entries with the same words and [group] are
  /// one row with two combinations.
  final String description;

  /// The heading that it is listed under.
  final String? group;

  /// Creates an entry.
  const RefractionShortcutEntry({
    required this.keys,
    required this.description,
    this.group,
  });
}

/// The words that a [RefractionShortcutsDialog] shows and says.
class RefractionShortcutsDialogMessages {
  /// The heading of the dialog.
  final String title;

  /// The line under it.
  final String description;

  /// The name of the search field.
  final String searchLabel;

  /// The hint in the search field.
  final String searchPlaceholder;

  /// Shown when the search finds nothing.
  final String empty;

  /// The button that closes the dialog.
  final String close;

  /// The button that empties the search field.
  final String clearSearch;

  /// What the dialog's own shortcuts are listed as.
  final String openShortcut;

  /// The word between two combinations of one row.
  final String alternative;

  /// The heading of entries that name no group.
  final String generalGroup;

  /// Said after a search, with the number of rows left.
  final String Function(int count) resultCount;

  /// Creates a set of words, English unless said otherwise.
  const RefractionShortcutsDialogMessages({
    this.title = 'Keyboard shortcuts',
    this.description = 'Press a combination anywhere outside a text field.',
    this.searchLabel = 'Search shortcuts',
    this.searchPlaceholder = 'Search by action or key…',
    this.empty = 'No shortcuts match your search.',
    this.close = 'Close',
    this.clearSearch = 'Clear search',
    this.openShortcut = 'Show keyboard shortcuts',
    this.alternative = 'or',
    this.generalGroup = 'General',
    this.resultCount = _count,
  });

  static String _count(int count) =>
      count == 1 ? '1 shortcut' : '$count shortcuts';
}

/// The look of a [RefractionShortcutsDialog], down to the pixel.
///
/// What [dialog] leaves out comes from the theme's own [RefractionDialogStyle],
/// what [search] leaves out from its [RefractionInputStyle], and the rest from
/// its tokens. The keys have the look of every [RefractionKeycap].
class RefractionShortcutsDialogStyle
    extends RefractionComponentStyle<RefractionShortcutsDialogStyle> {
  /// The dialog itself: its fill, corners, title and so on.
  final RefractionDialogStyle? dialog;

  /// The search field. Its height is 44 pixels, whatever the one of every
  /// [RefractionInput] is.
  final RefractionInputStyle? search;

  /// The room above the dialog, and the least below it. By default it is a
  /// small part of the window.
  final double? top;

  /// How high everything in it is, on a screen with room for it. By default it
  /// is as high as its list, up to the room there is.
  final double? height;

  /// The room between two groups.
  final double? sectionGap;

  /// The heading of a group, on top of the theme's caption text.
  final TextStyle? headingStyle;

  /// What a shortcut does, on top of the theme's body text.
  final TextStyle? rowStyle;

  /// The line between two rows.
  final Color? dividerColor;

  /// The room around a row.
  final EdgeInsetsGeometry? rowPadding;

  /// The word between two ways to press it, on top of the theme's caption text.
  final TextStyle? alternativeStyle;

  /// The line shown when nothing matches, on top of the theme's body text.
  final TextStyle? emptyStyle;

  /// The button that closes it.
  final RefractionIconButtonStyle? close;

  /// Creates a style. Everything is optional.
  const RefractionShortcutsDialogStyle({
    this.dialog,
    this.search,
    this.top,
    this.height,
    this.sectionGap,
    this.headingStyle,
    this.rowStyle,
    this.dividerColor,
    this.rowPadding,
    this.alternativeStyle,
    this.emptyStyle,
    this.close,
  });

  @override
  RefractionShortcutsDialogStyle merge(RefractionShortcutsDialogStyle? other) {
    if (other == null) return this;
    return RefractionShortcutsDialogStyle(
      dialog: dialog?.merge(other.dialog) ?? other.dialog,
      search: search?.merge(other.search) ?? other.search,
      top: top ?? other.top,
      height: height ?? other.height,
      sectionGap: sectionGap ?? other.sectionGap,
      headingStyle: other.headingStyle?.merge(headingStyle) ?? headingStyle,
      rowStyle: other.rowStyle?.merge(rowStyle) ?? rowStyle,
      dividerColor: dividerColor ?? other.dividerColor,
      rowPadding: rowPadding ?? other.rowPadding,
      alternativeStyle:
          other.alternativeStyle?.merge(alternativeStyle) ?? alternativeStyle,
      emptyStyle: other.emptyStyle?.merge(emptyStyle) ?? emptyStyle,
      close: close?.merge(other.close) ?? other.close,
    );
  }
}

/// Keyboard shortcut help: every shortcut, grouped, with a search.
///
/// Around a screen, it opens on ⌘/ (Ctrl+/ on other keyboards) and on `?`,
/// unless the keys are being typed into a text field or another route is on
/// top. [show] opens it from a button.
///
/// With [open], the app says whether it is shown: a button sets it to true,
/// and what would open or close the list only asks, through [onOpenChanged].
///
/// ```dart
/// RefractionShortcutsDialog(
///   shortcuts: const [
///     RefractionShortcutEntry(keys: ['Mod', 'K'], description: 'Search'),
///   ],
///   child: const Editor(),
/// )
/// ```
class RefractionShortcutsDialog extends StatefulWidget {
  /// What it lists.
  final List<RefractionShortcutEntry> shortcuts;

  /// Whether it also lists what the [RefractionShortcutRegistry] holds: the
  /// shortcuts of every [RefractionShortcutListener] that says what it does.
  /// Of two for the same keys, the registered one is listed.
  final bool includeRegistered;

  /// Whether the list is shown, when the app says so itself. Leave it out, and
  /// the widget keeps count.
  final bool? open;

  /// Whether the list is shown from the start, when [open] is left out.
  final bool defaultOpen;

  /// The screen that its keys work on.
  final Widget child;

  /// Whether ⌘/ and `?` open it; it then lists them too.
  final bool openShortcut;

  /// Whose keyboard, by default the one the app runs on.
  final RefractionKeyPlatform? platform;

  /// Headings listed first, in this order; by default the general one.
  final List<String>? groupOrder;

  /// Called when it opens and when it closes, or, with [open], when it is
  /// asked to.
  final ValueChanged<bool>? onOpenChanged;

  /// The words that it shows.
  final RefractionShortcutsDialogMessages messages;

  /// The look of this one dialog, before the theme's own.
  final RefractionShortcutsDialogStyle? style;

  /// Creates the help around [child].
  const RefractionShortcutsDialog({
    super.key,
    this.shortcuts = const [],
    this.includeRegistered = true,
    this.open,
    this.defaultOpen = false,
    required this.child,
    this.openShortcut = true,
    this.platform,
    this.groupOrder,
    this.onOpenChanged,
    this.messages = const RefractionShortcutsDialogMessages(),
    this.style,
  });

  /// Opens the list. It closes on Escape, on a press outside and on its close
  /// button, and the focus goes back to where it was.
  static Future<void> show(
    BuildContext context, {
    List<RefractionShortcutEntry> shortcuts = const [],
    bool includeRegistered = true,
    bool listOpenShortcut = false,
    RefractionKeyPlatform? platform,
    List<String>? groupOrder,
    RefractionShortcutsDialogMessages messages =
        const RefractionShortcutsDialogMessages(),
    RefractionShortcutsDialogStyle? style,
  }) => _push(
    context,
    shortcuts: shortcuts,
    includeRegistered: includeRegistered,
    listOpenShortcut: listOpenShortcut,
    platform: platform,
    groupOrder: groupOrder,
    messages: messages,
    style: style,
  );

  /// [show], for the widget: it hears of the route, and where the app says
  /// whether the list is shown, [onCloseRequest] takes the place of closing.
  static Future<void> _push(
    BuildContext context, {
    required List<RefractionShortcutEntry> shortcuts,
    required bool includeRegistered,
    required bool listOpenShortcut,
    required RefractionKeyPlatform? platform,
    required List<String>? groupOrder,
    required RefractionShortcutsDialogMessages messages,
    required RefractionShortcutsDialogStyle? style,
    ValueChanged<Route<dynamic>>? onRoute,
    VoidCallback? onCloseRequest,
  }) {
    final data = RefractionTheme.of(context).data;
    final look = RefractionComponentStyle.resolve(context, style);
    final dialog = RefractionComponentStyle.resolve<RefractionDialogStyle>(
      context,
      look?.dialog,
    );
    return showOverlaySurface<void>(
      context: context,
      scrimColor: dialog?.scrimColor,
      barrierDismissible: true,
      duration: dialog?.duration,
      transition: (animation, child) =>
          dialogTransition(data, animation, child),
      builder: (context) {
        onRoute?.call(ModalRoute.of(context)!);
        final panel = TopDialogPanel(
          style: dialog,
          maxWidth: look?.dialog?.maxWidth ?? 672,
          top: look?.top,
          share: 0.075,
          sameBelow: true,
          child: SizedBox(
            height: look?.height,
            child: ListenableBuilder(
              listenable: RefractionShortcutRegistry.instance,
              builder: (context, _) => _ShortcutList(
                shortcuts: [
                  if (includeRegistered)
                    ...RefractionShortcutRegistry.instance.shortcuts,
                  ...shortcuts,
                  if (listOpenShortcut)
                    for (final keys in const [
                      ['Mod', '/'],
                      ['?'],
                    ])
                      RefractionShortcutEntry(
                        keys: keys,
                        description: messages.openShortcut,
                      ),
                ],
                platform: platform ?? RefractionKeyPlatform.current,
                groupOrder: groupOrder ?? [messages.generalGroup],
                messages: messages,
                style: look,
                dialog: dialog,
              ),
            ),
          ),
        );
        if (onCloseRequest == null) return panel;
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (popped, _) {
            if (!popped) onCloseRequest();
          },
          child: panel,
        );
      },
    );
  }

  @override
  State<RefractionShortcutsDialog> createState() =>
      _RefractionShortcutsDialogState();
}

class _RefractionShortcutsDialogState extends State<RefractionShortcutsDialog> {
  /// Whether the list that this widget opened is on the screen, or about to be.
  bool _shown = false;
  Route<dynamic>? _route;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
    if (widget.open ?? widget.defaultOpen) _afterFrame(_present);
  }

  @override
  void didUpdateWidget(RefractionShortcutsDialog old) {
    super.didUpdateWidget(old);
    if (widget.open != old.open) _afterFrame(_follow);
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

  /// Does what [RefractionShortcutsDialog.open] says.
  void _follow() {
    final open = widget.open;
    if (open == true && !_shown) _present();
    final route = _route;
    if (open == false && route != null) _remove(route);
  }

  static void _remove(Route<dynamic> route) {
    if (route.isActive) route.navigator?.removeRoute(route);
  }

  void _present() {
    if (_shown) return;
    _shown = true;
    RefractionShortcutsDialog._push(
      context,
      shortcuts: widget.shortcuts,
      includeRegistered: widget.includeRegistered,
      listOpenShortcut: widget.openShortcut,
      platform: widget.platform,
      groupOrder: widget.groupOrder,
      messages: widget.messages,
      style: widget.style,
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

  bool _isOpenEvent(KeyEvent event) {
    if (event is! KeyDownEvent) return false;
    final keyboard = HardwareKeyboard.instance;
    final control = keyboard.isControlPressed;
    final meta = keyboard.isMetaPressed;
    if (keyboard.isAltPressed) return false;
    // "?" takes Shift on most layouts, so Shift does not count for it.
    if (event.character == '?') return !control && !meta;
    final apple =
        (widget.platform ?? RefractionKeyPlatform.current) ==
        RefractionKeyPlatform.apple;
    return event.logicalKey == LogicalKeyboardKey.slash &&
        !keyboard.isShiftPressed &&
        (apple ? meta && !control : control && !meta);
  }

  bool _onKey(KeyEvent event) {
    if (!widget.openShortcut || !_isOpenEvent(event)) return false;
    final typing =
        FocusManager.instance.primaryFocus?.context
            ?.findAncestorStateOfType<EditableTextState>() !=
        null;
    // Not while typing, nor over a dialog, its own included.
    if (typing || !(ModalRoute.of(context)?.isCurrent ?? true)) return false;
    if (widget.open == null) _present();
    widget.onOpenChanged?.call(true);
    return true;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// The search field and the rows under it.
class _ShortcutList extends StatefulWidget {
  const _ShortcutList({
    required this.shortcuts,
    required this.platform,
    required this.groupOrder,
    required this.messages,
    required this.style,
    required this.dialog,
  });

  final List<RefractionShortcutEntry> shortcuts;
  final RefractionKeyPlatform platform;
  final List<String> groupOrder;
  final RefractionShortcutsDialogMessages messages;

  /// Resolved ones.
  final RefractionShortcutsDialogStyle? style;
  final RefractionDialogStyle? dialog;

  @override
  State<_ShortcutList> createState() => _ShortcutListState();
}

class _ShortcutListState extends State<_ShortcutList> {
  /// The line of a row's words and of a heading, in logical pixels.
  static const double _rowLine = 20, _captionLine = 16;

  /// How far an arrow key scrolls the rows, and a page key of what shows.
  static const double _arrowStep = 40, _pageShare = 0.875;

  /// The least height at which the title stays over the rows, at text of the
  /// usual size.
  static const double _pinnedHeadingHeight = 400;

  final _search = TextEditingController();
  final _searchFocus = FocusNode();
  final _scroll = ScrollController();
  bool _scrolls = false;
  bool _listRing = false;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _searchFocus.addListener(_onSearchFocus);
  }

  @override
  void dispose() {
    _searchFocus.dispose();
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onSearchFocus() => setState(() {});

  bool get _apple => widget.platform == RefractionKeyPlatform.apple;

  List<(String, List<ShortcutRow>)> _sections() => shortcutSections(
    [
      for (final entry in widget.shortcuts)
        (keys: entry.keys, description: entry.description, group: entry.group),
    ],
    apple: _apple,
    defaultGroup: widget.messages.generalGroup,
    groupOrder: widget.groupOrder,
    query: _query,
  );

  void _find(String query) {
    setState(() => _query = query);
    final count = _sections().fold(
      0,
      (sum, section) => sum + section.$2.length,
    );
    announce(context, widget.messages.resultCount(count));
  }

  void _clear() {
    _search.clear();
    _find('');
    _searchFocus.requestFocus();
  }

  KeyEventResult _onListKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent || !_scroll.hasClients) {
      return KeyEventResult.ignored;
    }
    final position = _scroll.position;
    final page = position.viewportDimension * _pageShare;
    final to = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowUp => position.pixels - _arrowStep,
      LogicalKeyboardKey.arrowDown => position.pixels + _arrowStep,
      LogicalKeyboardKey.pageUp => position.pixels - page,
      LogicalKeyboardKey.pageDown => position.pixels + page,
      LogicalKeyboardKey.home => position.minScrollExtent,
      LogicalKeyboardKey.end => position.maxScrollExtent,
      _ => null,
    };
    if (to == null) return KeyEventResult.ignored;
    _scroll.jumpTo(
      to.clamp(position.minScrollExtent, position.maxScrollExtent),
    );
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final style = widget.style;
    final dialog = widget.dialog;
    // The rows scroll away under the search, so it has the dialog's fill.
    final fill = dialog?.background ?? theme.colors.popover;
    final room = (dialog?.padding ?? EdgeInsets.all(theme.cardPadding)).resolve(
      Directionality.of(context),
    );
    final gap = dialog?.gap ?? 20;
    final sections = _sections();
    final heading = _heading(context, room, gap);
    final search = ColoredBox(
      color: fill,
      child: Padding(
        padding: EdgeInsets.fromLTRB(room.left, 4, room.right, gap),
        child: _searchField(context),
      ),
    );
    final padding = room.copyWith(top: 0);
    final count = math.max(1, sections.length);
    Widget item(BuildContext context, int index) => sections.isEmpty
        ? _empty(context)
        : Padding(
            padding: EdgeInsets.only(
              top: index == 0 ? 0 : style?.sectionGap ?? theme.spacingXl,
            ),
            child: _section(context, sections[index]),
          );
    return LayoutBuilder(
      builder: (context, constraints) {
        // The title stays over the rows, but where it and the search would
        // leave them no room.
        final pinned =
            constraints.maxHeight >=
            MediaQuery.textScalerOf(context).scale(14) /
                14 *
                _pinnedHeadingHeight;
        if (!pinned) {
          return CustomScrollView(
            shrinkWrap: true,
            slivers: [
              SliverToBoxAdapter(child: heading),
              PinnedHeaderSliver(child: search),
              SliverPadding(
                padding: padding,
                sliver: SliverList.builder(itemCount: count, itemBuilder: item),
              ),
            ],
          );
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            heading,
            search,
            Flexible(child: _rows(context, padding, count, item)),
          ],
        );
      },
    );
  }

  /// The rows, which the keyboard can stop at and scroll where they do not all
  /// show.
  Widget _rows(
    BuildContext context,
    EdgeInsets padding,
    int count,
    IndexedWidgetBuilder item,
  ) {
    final theme = context.refractionTheme;
    return Focus(
      canRequestFocus: _scrolls,
      skipTraversal: !_scrolls,
      onKeyEvent: _onListKey,
      onFocusChange: (focused) => setState(
        () => _listRing =
            focused &&
            FocusManager.instance.highlightMode ==
                FocusHighlightMode.traditional,
      ),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border: _listRing
              ? Border.all(
                  color: theme.colors.ring,
                  width: theme.focusRingWidth,
                )
              : null,
        ),
        child: NotificationListener<ScrollMetricsNotification>(
          onNotification: (notification) {
            final scrolls = notification.metrics.maxScrollExtent > 0;
            if (scrolls != _scrolls) setState(() => _scrolls = scrolls);
            return false;
          },
          child: ListView.builder(
            controller: _scroll,
            shrinkWrap: true,
            padding: padding,
            itemCount: count,
            itemBuilder: item,
          ),
        ),
      ),
    );
  }

  /// A heading and the list of rows under it.
  Widget _section(BuildContext context, (String, List<ShortcutRow>) section) {
    final theme = context.refractionTheme;
    final caption = theme.resolvedTypography.caption;
    final (group, rows) = section;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          headingLevel: 3,
          child: Padding(
            padding: EdgeInsets.only(bottom: theme.spacingXs),
            child: Text(
              group,
              style: caption
                  .copyWith(
                    color: theme.colors.mutedForeground,
                    fontWeight: FontWeight.w600,
                    height: _captionLine / caption.fontSize!,
                  )
                  .merge(widget.style?.headingStyle),
            ),
          ),
        ),
        Semantics(
          role: SemanticsRole.list,
          explicitChildNodes: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, row) in rows.indexed)
                Semantics(
                  role: SemanticsRole.listItem,
                  container: true,
                  child: _row(context, row, last: index == rows.length - 1),
                ),
            ],
          ),
        ),
      ],
    );
  }

  /// The title, the line under it, and the button that closes the dialog at
  /// their end.
  Widget _heading(BuildContext context, EdgeInsets room, double gap) {
    final dialog = widget.dialog;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final look = _quietButton(context, 36);
    return Stack(
      children: [
        Padding(
          // The search has 4 of the gap above it, for its focus ring.
          padding: room.copyWith(bottom: math.max(0, gap - 4)),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(end: 40),
            child: SurfaceHeading(
              centered: false,
              title: Text(widget.messages.title),
              description: Text(widget.messages.description),
              foreground: dialog?.foreground,
              titleStyle: dialog?.titleStyle,
              descriptionStyle:
                  dialog?.contentStyle?.merge(dialog.descriptionStyle) ??
                  dialog?.descriptionStyle,
              gap: dialog?.titleGap,
            ),
          ),
        ),
        PositionedDirectional(
          // The cross ends where the rows end, on the line of the title.
          top: math.max(0, room.top - 7),
          end: math.max(0, (rtl ? room.left : room.right) - 12),
          child: RefractionIconButton(
            icon: const RefractionIcon(RefractionIcons.close),
            iconSize: 20,
            label: widget.messages.close,
            showTooltip: false,
            onPressed: () => Navigator.of(context).maybePop(),
            style: widget.style?.close?.merge(look) ?? look,
          ),
        ),
      ],
    );
  }

  /// A square button with a quiet icon, which takes the accent's colours under
  /// the pointer.
  RefractionIconButtonStyle _quietButton(BuildContext context, double size) {
    final colors = context.refractionTheme.colors;
    return RefractionIconButtonStyle(
      dimension: size,
      button: RefractionButtonStyle(
        foreground: colors.mutedForeground,
        hoverForeground: colors.accentForeground,
      ),
    );
  }

  Widget _empty(BuildContext context) {
    final theme = context.refractionTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Semantics(
        liveRegion: needsLiveRegion(context),
        child: Text(
          widget.messages.empty,
          style: theme.resolvedTypography.body
              .copyWith(
                color: theme.colors.mutedForeground,
                height: _rowLine / theme.resolvedTypography.body.fontSize!,
              )
              .merge(widget.style?.emptyStyle),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _searchField(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final style = RefractionComponentStyle.resolve(
      context,
      widget.style?.search,
    );
    final text = fieldText(
      theme.resolvedTypography.body.merge(style?.textStyle),
    );
    return FieldFrame(
      focused: _searchFocus.hasFocus,
      disabled: false,
      onTap: _searchFocus.requestFocus,
      background: style?.background,
      borderColor: style?.borderColor,
      hoverBorderColor: style?.hoverBorderColor,
      focusRingColor: style?.focusRingColor,
      borderWidth: style?.borderWidth,
      borderRadius: style?.borderRadius,
      minHeight: widget.style?.search?.height ?? 44,
      padding:
          style?.padding ??
          EdgeInsets.symmetric(
            horizontal: theme.spacingMd,
            vertical: theme.spacingXs,
          ),
      shadow: style?.shadow,
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              label: widget.messages.searchLabel,
              inputType: SemanticsInputType.search,
              child: TextField(
                controller: _search,
                focusNode: _searchFocus,
                autofocus: true,
                autocorrect: false,
                onChanged: _find,
                style: text.copyWith(
                  color: style?.foreground ?? colors.foreground,
                ),
                cursorColor: colors.primary,
                decoration: InputDecoration.collapsed(
                  hintText: widget.messages.searchPlaceholder,
                  hintStyle: text.copyWith(
                    color: style?.placeholderColor ?? colors.placeholder,
                  ),
                ),
              ),
            ),
          ),
          if (_query.isNotEmpty)
            RefractionIconButton(
              icon: const RefractionIcon(RefractionIcons.close),
              iconSize: 16,
              label: widget.messages.clearSearch,
              showTooltip: false,
              onPressed: _clear,
              style: _quietButton(context, 24),
            ),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, ShortcutRow row, {required bool last}) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final type = theme.resolvedTypography;
    final alternative = widget.messages.alternative;
    return MergeSemantics(
      child: Semantics(
        label:
            '${row.description}, '
            '${row.keysLabel(alternative, apple: _apple)}',
        excludeSemantics: true,
        child: Container(
          width: double.infinity,
          padding:
              widget.style?.rowPadding ??
              EdgeInsets.symmetric(vertical: theme.spacingSm),
          decoration: BoxDecoration(
            border: last
                ? null
                : Border(
                    bottom: BorderSide(
                      color: widget.style?.dividerColor ?? colors.border,
                      width: theme.lineWidth,
                    ),
                  ),
          ),
          // The keys drop under the words when both do not fit on a line.
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: theme.spacingXl,
            runSpacing: 6,
            children: [
              Text(
                row.description,
                style: type.body
                    .copyWith(
                      color:
                          widget.dialog?.foreground ?? colors.popoverForeground,
                      height: _rowLine / type.body.fontSize!,
                    )
                    .merge(widget.style?.rowStyle),
              ),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: theme.spacingSm,
                runSpacing: theme.spacingXs,
                children: [
                  for (final (index, combo) in row.combos.indexed) ...[
                    if (index > 0)
                      Text(
                        alternative,
                        style: type.caption
                            .copyWith(
                              color: colors.mutedForeground,
                              height: _captionLine / type.caption.fontSize!,
                            )
                            .merge(widget.style?.alternativeStyle),
                      ),
                    Wrap(
                      // A combination reads left to right in any language.
                      textDirection: TextDirection.ltr,
                      spacing: theme.spacingXs,
                      runSpacing: theme.spacingXs,
                      children: [
                        for (final key in combo)
                          RefractionKeycap(
                            size: RefractionKeycapSize.sm,
                            legend: RefractionKeyLegend(
                              key,
                              platform: widget.platform,
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
