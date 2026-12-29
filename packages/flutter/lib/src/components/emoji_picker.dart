import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import '../data/emoji_data.dart';
import '../data/emoji_entry_lookup.dart';
import '../internal/choice_area.dart';
import '../internal/choice_keys.dart';
import '../internal/field_action.dart';
import '../internal/focus_ring.dart';
import '../internal/label_tooltip.dart';
import '../internal/menu_look.dart';
import '../internal/pointer_focus.dart';
import '../internal/pressable.dart';
import '../internal/roving_grid.dart';
import '../theme/refraction_component_style.dart';
import 'dropdown_menu.dart';
import 'input.dart';
import '../internal/line_icons.dart';

// The emoji model + dataset are defined once in `lib/src/data/*` and shared
// by the composer's shortcode resolver, so a picker selection and a
// `:shortcode:` always resolve to the same glyph. Re-exported here so
// existing `import '.../emoji_picker.dart'` call sites keep working.
export '../data/emoji_data.dart';

/// The look of a [RefractionEmojiPicker]. The picker is a menu with a search
/// field: what [menu] leaves out comes from the theme's [RefractionMenuStyle],
/// what [search] leaves out from its [RefractionInputStyle], and the rest from
/// its tokens.
///
/// ```dart
/// RefractionEmojiPickerStyle(
///   menu: RefractionMenuStyle(borderRadius: BorderRadius.circular(20)),
///   cellSize: 44,
/// )
/// ```
class RefractionEmojiPickerStyle
    extends RefractionComponentStyle<RefractionEmojiPickerStyle> {
  /// The surface, the headings, and the fill of the open tab and of the emoji
  /// under the pointer.
  final RefractionMenuStyle? menu;

  /// The search field.
  final RefractionInputStyle? search;

  /// The width: 320 by default. As many emoji as fit stand in a row.
  final double? width;

  /// The height, the same for every category and search: 360 by default. A
  /// picker with [RefractionEmojiPicker.fillHeight] has that of its parent.
  final double? height;

  /// The height of a tab. By default that of a menu row.
  final double? tabHeight;

  /// How large the emoji on a tab is drawn: 18 by default.
  final double? tabEmojiSize;

  /// The fill of a closed tab under the pointer.
  final Color? tabHoverBackground;

  /// What the emoji on a closed tab is drawn through. By default it is grey, so
  /// that the open one stands out.
  final ColorFilter? tabFilter;

  /// The width and height of what is pressed around an emoji: 36 by default.
  final double? cellSize;

  /// How large an emoji is drawn: 22 by default.
  final double? emojiSize;

  /// The least width and height of the cell of a sticker: 64 by default. As
  /// many as fit share a row.
  final double? stickerCellSize;

  /// How long it takes to change the category, and an emoji to grow under the
  /// pointer. The theme's `motionDuration` by default.
  final Duration? duration;

  /// The height of what is below the tabs.
  @Deprecated('Use height, which is that of the whole picker')
  final double? gridHeight;

  /// Creates a style. Everything is optional.
  const RefractionEmojiPickerStyle({
    this.menu,
    this.search,
    this.width,
    this.height,
    this.tabHeight,
    this.tabEmojiSize,
    this.tabHoverBackground,
    this.tabFilter,
    this.cellSize,
    this.emojiSize,
    this.stickerCellSize,
    this.duration,
    @Deprecated('Use height, which is that of the whole picker')
    this.gridHeight,
  });

  @override
  RefractionEmojiPickerStyle merge(RefractionEmojiPickerStyle? other) {
    if (other == null) return this;
    return RefractionEmojiPickerStyle(
      menu: menu?.merge(other.menu) ?? other.menu,
      search: search?.merge(other.search) ?? other.search,
      width: width ?? other.width,
      height: height ?? other.height,
      tabHeight: tabHeight ?? other.tabHeight,
      tabEmojiSize: tabEmojiSize ?? other.tabEmojiSize,
      tabHoverBackground: tabHoverBackground ?? other.tabHoverBackground,
      tabFilter: tabFilter ?? other.tabFilter,
      cellSize: cellSize ?? other.cellSize,
      emojiSize: emojiSize ?? other.emojiSize,
      stickerCellSize: stickerCellSize ?? other.stickerCellSize,
      duration: duration ?? other.duration,
      // ignore: deprecated_member_use_from_same_package
      gridHeight: gridHeight ?? other.gridHeight,
    );
  }
}

/// Every Unicode emoji by category, with a search, the ones used last, and a tab
/// for stickers.
///
/// ```dart
/// RefractionEmojiPicker(
///   recentEmojis: lastUsed,
///   onSelect: (entry) => insert(entry.emoji),
/// )
/// ```
///
/// ## How an emoji is drawn
///
/// Every emoji goes through [emojiRenderer], so that another set of pictures
/// needs no other change:
///
/// ```dart
/// RefractionEmojiPicker(
///   emojiRenderer: (context, entry, size) =>
///       Image.asset('assets/noto/${twemojiCodepoint(entry.emoji)}.png',
///           width: size, height: size),
/// )
/// ```
///
/// ## Stickers
///
/// With [onStickerSelect] there is a sticker tab, with the starter set of the
/// package unless [stickerSets] says otherwise.
class RefractionEmojiPicker extends StatefulWidget {
  /// Called with the emoji that is picked.
  final ValueChanged<EmojiEntry>? onSelect;

  /// Called with the sticker that is picked.
  final ValueChanged<EmojiSticker>? onStickerSelect;

  /// What it searches for to start with. A new value takes the place of what is
  /// typed.
  final String search;

  /// The ones used last, the latest first, to start with. What is picked is
  /// added, and shows on the next change of category or search, so that nothing
  /// moves under the pointer.
  final List<EmojiEntry> recentEmojis;

  /// How many of the ones used last are kept.
  final int maxRecent;

  /// The sticker sets of the sticker tab. By default
  /// [refractionStarterStickerSet] where [onStickerSelect] is given, and no
  /// sticker tab without it; an empty list hides the tab.
  final List<EmojiStickerSet>? stickerSets;

  /// The stickers of the sticker tab, as one set.
  @Deprecated('Use stickerSets')
  final List<EmojiSticker> stickers;

  /// Draws every emoji. By default the Twemoji pictures that come with the
  /// package ([twemojiEmojiRenderer]), which look the same everywhere;
  /// [defaultEmojiRenderer] draws those of the platform.
  final EmojiRenderer emojiRenderer;

  /// Draws every sticker. By default [defaultEmojiStickerRenderer].
  final EmojiStickerRenderer stickerRenderer;

  /// How large an emoji is drawn, before the style's.
  final double? emojiSize;

  /// The width, before the style's. `double.infinity` fills the parent.
  final double? width;

  /// Whether it is as high as its parent, which then needs a height of its own,
  /// as the panel of a composer has one.
  final bool fillHeight;

  /// The look of this one picker, before the theme's own.
  final RefractionEmojiPickerStyle? style;

  /// Creates a picker.
  const RefractionEmojiPicker({
    super.key,
    this.onSelect,
    this.onStickerSelect,
    this.search = '',
    this.recentEmojis = const [],
    this.maxRecent = 24,
    this.stickerSets,
    @Deprecated('Use stickerSets') this.stickers = const [],
    this.emojiRenderer = twemojiEmojiRenderer,
    this.stickerRenderer = defaultEmojiStickerRenderer,
    this.emojiSize,
    this.width,
    this.fillHeight = false,
    this.style,
  });

  @override
  State<RefractionEmojiPicker> createState() => _RefractionEmojiPickerState();
}

/// What a tab shows, and what it opens.
typedef _TabItem = ({
  String icon,
  String label,
  bool open,
  VoidCallback onOpen,
});

class _RefractionEmojiPickerState extends State<RefractionEmojiPicker> {
  static final _starterSets = [refractionStarterStickerSet()];

  late final _search = TextEditingController(text: widget.search);
  final _tabKeys = ChoiceKeys();
  EmojiCategory _category = EmojiCategory.smileys;
  bool _stickersChosen = false;
  late List<EmojiEntry> _recent = widget.recentEmojis
      .take(widget.maxRecent)
      .toList();

  /// What is drawn of them: how they were at the last change of category or
  /// search.
  late List<EmojiEntry> _shownRecent = _recent;

  @override
  void didUpdateWidget(covariant RefractionEmojiPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.search != oldWidget.search && widget.search != _search.text) {
      _search.text = widget.search;
      _onSearch();
    }
  }

  @override
  void dispose() {
    _search.dispose();
    _tabKeys.dispose();
    super.dispose();
  }

  /// Spaces ask for nothing, nor does the colon that begins a `:shortcode:`.
  bool get _searching => _search.text.replaceAll(':', '').trim().isNotEmpty;

  List<EmojiStickerSet> get _stickerSets {
    if (widget.stickerSets case final sets?) return sets;
    // ignore: deprecated_member_use_from_same_package
    final stickers = widget.stickers;
    if (stickers.isNotEmpty) {
      return [
        EmojiStickerSet(id: 'stickers', label: 'Stickers', stickers: stickers),
      ];
    }
    return widget.onStickerSelect == null ? const [] : _starterSets;
  }

  /// Draws what the field now searches for.
  void _onSearch() {
    _shownRecent = _recent;
    // A search looks through the emoji, and ends on them.
    if (_searching) _stickersChosen = false;
  }

  void _clearSearch() => setState(() {
    _search.clear();
    _onSearch();
  });

  void _select(EmojiEntry emoji) {
    _recent = [
      emoji,
      ..._recent.where((other) => other.emoji != emoji.emoji),
    ].take(widget.maxRecent).toList();
    widget.onSelect?.call(emoji);
  }

  void _open({EmojiCategory? category}) => setState(() {
    _stickersChosen = category == null;
    _category = category ?? _category;
    _shownRecent = _recent;
  });

  @override
  Widget build(BuildContext context) {
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final sets = _stickerSets;
    final stickersOpen = _stickersChosen && sets.isNotEmpty;
    return MenuStyleScope(
      style: style?.menu,
      child: Builder(
        builder: (context) {
          final look = MenuLook.of(context);
          final tabHeight = style?.tabHeight ?? look.itemHeight;
          final panel = AnimatedSwitcher(
            duration: motionOf(context, style?.duration),
            // The old panel goes at once, so that two never show over each
            // other; the new one fades in.
            reverseDuration: Duration.zero,
            switchInCurve: look.theme.motionCurve,
            // Only the opacity changes; nothing slides.
            transitionBuilder: (child, animation) =>
                FadeTransition(opacity: animation, child: child),
            layoutBuilder: (currentChild, previousChildren) => Stack(
              alignment: Alignment.topCenter,
              children: [...previousChildren, ?currentChild],
            ),
            child: KeyedSubtree(
              // Typing changes the results in place; only another tab fades.
              key: ValueKey(
                _searching
                    ? 'search'
                    : stickersOpen
                    ? 'stickers'
                    : _category,
              ),
              child: stickersOpen && !_searching
                  ? _buildStickers(look, style, sets)
                  : _buildEmojis(look, style),
            ),
          );
          // ignore: deprecated_member_use_from_same_package
          final gridHeight = style?.height == null ? style?.gridHeight : null;
          final fromGrid = gridHeight != null && !widget.fillHeight;
          final surface = Semantics(
            container: true,
            explicitChildNodes: true,
            role: SemanticsRole.dialog,
            // Flutter web names a dialog only by a label that names the route.
            namesRoute: true,
            label: 'Emoji picker',
            child: Container(
              width: widget.width ?? style?.width ?? 320,
              height: widget.fillHeight || fromGrid
                  ? null
                  : style?.height ?? 360,
              decoration: look.surface(),
              clipBehavior: Clip.antiAlias,
              child: Column(
                mainAxisSize: fromGrid ? MainAxisSize.min : MainAxisSize.max,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildSearch(look, style),
                  if (!_searching)
                    _buildTabs(look, style, tabHeight, [
                      for (final category in EmojiCategory.values)
                        (
                          icon: EmojiData.categoryIcons[category]!,
                          label: EmojiData.categoryLabels[category]!,
                          open: !stickersOpen && category == _category,
                          onOpen: () => _open(category: category),
                        ),
                      if (sets.isNotEmpty)
                        (
                          icon: sets.first.icon ?? '⭐',
                          label: 'Stickers',
                          open: stickersOpen,
                          onOpen: _open,
                        ),
                    ]),
                  if (fromGrid)
                    SizedBox(
                      // The room of the tabs stays while they are away.
                      height:
                          gridHeight +
                          (_searching
                              ? tabHeight + look.padding.bottom + _lineWidth
                              : 0),
                      child: panel,
                    )
                  else
                    Expanded(child: panel),
                ],
              ),
            ),
          );
          // It fades and grows in as it appears, as a menu does.
          return TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: motionOf(context, style?.duration),
            curve: Curves.easeOut,
            builder: (context, shown, child) => Opacity(
              opacity: shown,
              // It is there for a screen reader from the start.
              alwaysIncludeSemantics: true,
              child: Transform.scale(
                scale: _entranceScale + (1 - _entranceScale) * shown,
                alignment: Alignment.topCenter,
                child: child,
              ),
            ),
            child: surface,
          );
        },
      ),
    );
  }

  Widget _buildSearch(MenuLook look, RefractionEmojiPickerStyle? style) {
    return Padding(
      padding: EdgeInsets.all(look.padding.left * 2),
      // Escape empties the field, as it does a search field of a web page.
      child: CallbackShortcuts(
        bindings: {
          if (_search.text.isNotEmpty)
            const SingleActivator(LogicalKeyboardKey.escape): _clearSearch,
        },
        child: RefractionInput(
          controller: _search,
          onChanged: (_) => setState(_onSearch),
          placeholder: 'Search emojis...',
          leadingIcon: const RefractionIcon(RefractionIcons.pickerSearch),
          style: style?.search,
          suffix: _search.text.isEmpty
              ? null
              : FieldAction(
                  icon: RefractionIcons.close,
                  label: 'Clear search',
                  onPressed: _clearSearch,
                  hoverColor: look.foreground,
                  focusRingColor: look.ringColor,
                ),
        ),
      ),
    );
  }

  Widget _buildTabs(
    MenuLook look,
    RefractionEmojiPickerStyle? style,
    double height,
    List<_TabItem> tabs,
  ) {
    final size = style?.tabEmojiSize ?? 18;
    _tabKeys.update(
      count: tabs.length,
      chosen: tabs.indexWhere((tab) => tab.open),
    );

    Widget tab(int index, {required bool pressed}) {
      final (:icon, :label, :open, :onOpen) = tabs[index];
      return MergeSemantics(
        child: Semantics(
          role: SemanticsRole.tab,
          selected: open,
          label: label,
          // Inside: a tooltip is a place of its own for a screen reader, and only
          // tabs may stand in a tab bar.
          child: LabelTooltip(
            label: label,
            child: ChoiceArea(
              focusNode: _tabKeys[index],
              onPressed: onOpen,
              builder: (context, hovered, focused) {
                final emoji = widget.emojiRenderer(
                  context,
                  emojiEntryForGrapheme(icon),
                  size,
                );
                final ringed = focused && !pressed;
                return _Plate(
                  look: look,
                  duration: style?.duration,
                  fill: open
                      ? look.activeBackground
                      : hovered
                      ? style?.tabHoverBackground ?? look.theme.colors.muted
                      : null,
                  focused: ringed,
                  child: ExcludeSemantics(
                    child: open || hovered || ringed
                        ? emoji
                        : ColorFiltered(
                            colorFilter: style?.tabFilter ?? _grey,
                            child: emoji,
                          ),
                  ),
                );
              },
            ),
          ),
        ),
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: look.separatorColor, width: _lineWidth),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          look.padding.left,
          0,
          look.padding.right,
          look.padding.bottom + _lineWidth,
        ),
        child: ChoiceKeyListener(
          onKeyEvent: (_, event) => switch (event.logicalKey) {
            // They do not go along the tabs, so they still scroll the page.
            LogicalKeyboardKey.arrowUp ||
            LogicalKeyboardKey.arrowDown => KeyEventResult.ignored,
            _ => _tabKeys.onKey(
              event,
              direction: Directionality.of(context),
              onMove: (index) => tabs[index].onOpen(),
            ),
          },
          child: PointerFocus(
            builder: (context, pressed) => LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Semantics(
                  container: true,
                  explicitChildNodes: true,
                  role: SemanticsRole.tabBar,
                  label: 'Emoji categories',
                  child: Row(
                    children: [
                      for (var index = 0; index < tabs.length; index++)
                        SizedBox(
                          // They share the width, and scroll once that is too
                          // little.
                          width: math.max(
                            size + look.theme.spacingSm,
                            constraints.maxWidth / tabs.length,
                          ),
                          height: height,
                          child: tab(index, pressed: pressed),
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

  Widget _buildEmojis(MenuLook look, RefractionEmojiPickerStyle? style) {
    final query = _search.text;
    final found = _searching
        ? EmojiData.search(query)
        : EmojiData.data[_category]!;
    final recent = _searching ? const <EmojiEntry>[] : _shownRecent;
    final emojis = [...recent, ...found];
    final size = widget.emojiSize ?? style?.emojiSize ?? 22;
    return _Grid(
      // Other results start at the top.
      key: ValueKey(_searching ? query : null),
      look: look,
      groups: [
        if (recent.isNotEmpty) (heading: 'Recent', count: recent.length),
        (
          heading: _searching ? null : EmojiData.categoryLabels[_category],
          count: found.length,
        ),
      ],
      empty: 'No emojis found',
      cellSize: style?.cellSize ?? 36,
      cell: (context, index, focusNode, _) {
        final entry = emojis[index];
        return _Cell(
          key: ValueKey((index < recent.length, entry.emoji)),
          label: entry.name,
          focusNode: focusNode,
          onPressed: () => _select(entry),
          look: look,
          duration: style?.duration,
          hoverScale: 1.15,
          child: widget.emojiRenderer(context, entry, size),
        );
      },
    );
  }

  Widget _buildStickers(
    MenuLook look,
    RefractionEmojiPickerStyle? style,
    List<EmojiStickerSet> sets,
  ) {
    final stickers = [for (final set in sets) ...set.stickers];
    return _Grid(
      look: look,
      groups: [
        for (final set in sets)
          (heading: set.label, count: set.stickers.length),
      ],
      empty: 'No stickers yet',
      cellSize: style?.stickerCellSize ?? 64,
      gap: 4,
      stretch: true,
      cell: (context, index, focusNode, size) {
        final sticker = stickers[index];
        return _Cell(
          label: sticker.label,
          focusNode: focusNode,
          onPressed: () => widget.onStickerSelect?.call(sticker),
          look: look,
          duration: style?.duration,
          hoverScale: 1.05,
          child: DefaultTextStyle.merge(
            style: TextStyle(color: look.foreground),
            child: widget.stickerRenderer(
              context,
              sticker,
              math.max(0, size - 2 * look.theme.spacingSm),
            ),
          ),
        );
      },
    );
  }
}

/// The line below the tabs.
const double _lineWidth = 1;

/// The size the picker grows from as it appears.
const double _entranceScale = 0.95;

/// Greyscale at half the contrast, so that a black emoji is grey as well and
/// can be seen on a dark surface.
const _grey = ColorFilter.matrix([
  0.1063, 0.3576, 0.0361, 0, 63.75, //
  0.1063, 0.3576, 0.0361, 0, 63.75, //
  0.1063, 0.3576, 0.0361, 0, 63.75, //
  0, 0, 0, 1, 0, //
]);

/// The emoji or the stickers below one heading.
typedef _Group = ({String? heading, int count});

/// Groups of buttons that scroll below their headings and are one stop for the
/// Tab key. It keeps the focus of its own cells, so that it can fade out while
/// another one fades in.
class _Grid extends StatefulWidget {
  final MenuLook look;
  final List<_Group> groups;

  /// Said in place of a group without cells.
  final String empty;
  final double cellSize;
  final double gap;

  /// Whether the cells share the spare width of a row, and not the gaps.
  final bool stretch;

  /// Builds a cell, counted through all groups, that is `size` wide and high.
  final Widget Function(
    BuildContext context,
    int index,
    FocusNode focusNode,
    double size,
  )
  cell;

  const _Grid({
    super.key,
    required this.look,
    required this.groups,
    required this.empty,
    required this.cellSize,
    this.gap = 0,
    this.stretch = false,
    required this.cell,
  });

  @override
  State<_Grid> createState() => _GridState();
}

class _GridState extends State<_Grid> {
  final _focus = RovingGridFocus();
  final _scroll = ScrollController();
  late List<int> _counts;

  int get _count => _counts.fold(0, (sum, count) => sum + count);

  @override
  void initState() {
    super.initState();
    _follow();
  }

  @override
  void didUpdateWidget(_Grid oldWidget) {
    super.didUpdateWidget(oldWidget);
    _follow();
  }

  void _follow() {
    _counts = [for (final group in widget.groups) group.count];
    _focus.resize(_count);
  }

  @override
  void dispose() {
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// Brings the cell at [index] into view, before it takes the focus.
  void _reveal(int index) {
    final position = _scroll.position;
    // The first and the last are not built while they are far away. The others
    // are at most one row from the one with the focus.
    if (index == 0) position.jumpTo(position.minScrollExtent);
    if (index == _count - 1) position.jumpTo(position.maxScrollExtent);
    // The focus brings a cell out from below the heading that stays in view, but
    // reckons that heading in at the end as well, and would stop short there.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || index >= _count) return;
      final cell = _focus[index].context?.findRenderObject();
      final view = context.findRenderObject();
      if (cell is! RenderBox || view is! RenderBox || !cell.attached) return;
      final bottom = cell.localToGlobal(
        Offset(0, cell.size.height),
        ancestor: view,
      );
      final below = bottom.dy - view.size.height;
      if (below > 0) position.jumpTo(position.pixels + below);
    });
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final padding = widget.look.padding;
      final room = constraints.maxWidth - padding.horizontal;
      final columns = math.max(
        1,
        (room + widget.gap) ~/ (widget.cellSize + widget.gap),
      );
      final size = widget.stretch
          ? (room - widget.gap * (columns - 1)) / columns
          : widget.cellSize;
      final layout = SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        mainAxisExtent: size,
        mainAxisSpacing: widget.gap,
        // What no further cell has room for goes between them.
        crossAxisSpacing: columns == 1
            ? 0
            : math.max(0, (room - size * columns) / (columns - 1)),
      );
      final slivers = <Widget>[];
      var start = 0;
      for (final (:heading, :count) in widget.groups) {
        final first = start;
        start += count;
        slivers.add(
          SliverMainAxisGroup(
            slivers: [
              // It stays in view while its emoji scroll below it.
              if (heading != null)
                PinnedHeaderSliver(
                  child: ColoredBox(
                    color: widget.look.background,
                    child: MenuHeading(heading, inset: padding.left),
                  ),
                ),
              if (count == 0)
                SliverToBoxAdapter(child: MenuEmpty(widget.empty))
              else
                SliverPadding(
                  padding: EdgeInsets.only(
                    left: padding.left,
                    right: padding.right,
                  ),
                  sliver: SliverGrid.builder(
                    gridDelegate: layout,
                    itemCount: count,
                    itemBuilder: (context, index) => widget.cell(
                      context,
                      first + index,
                      _focus[first + index],
                      size,
                    ),
                  ),
                ),
            ],
          ),
        );
      }
      return Focus(
        canRequestFocus: false,
        skipTraversal: true,
        includeSemantics: false,
        onKeyEvent: (_, event) => _focus.onKey(
          event,
          columns: columns,
          groups: _counts,
          direction: Directionality.of(context),
          reveal: _reveal,
        ),
        child: CustomScrollView(
          controller: _scroll,
          slivers: [
            ...slivers,
            SliverToBoxAdapter(child: SizedBox(height: padding.bottom)),
          ],
        ),
      );
    },
  );
}

/// The fill and the focus ring of what is pressed, around a picture.
class _Plate extends StatelessWidget {
  final MenuLook look;
  final Duration? duration;
  final Color? fill;
  final bool focused;
  final Widget child;

  const _Plate({
    required this.look,
    required this.duration,
    required this.fill,
    required this.focused,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: motionOf(context, duration),
    curve: look.theme.motionCurve,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: fill ?? look.activeBackground.withValues(alpha: 0),
      borderRadius: look.itemBorderRadius,
    ),
    foregroundDecoration: focusRing(
      shown: focused,
      color: look.ringColor,
      width: look.theme.focusRingWidth,
      borderRadius: look.itemBorderRadius,
      gap: -look.theme.focusRingWidth,
    ),
    child: child,
  );
}

/// An emoji or a sticker: a picture to press. The fill stays where it is; the
/// picture grows under the pointer and gives way to a press, unless the person
/// asked for less motion.
class _Cell extends StatefulWidget {
  final String label;
  final FocusNode focusNode;
  final VoidCallback onPressed;
  final MenuLook look;
  final Duration? duration;
  final double hoverScale;
  final Widget child;

  const _Cell({
    super.key,
    required this.label,
    required this.focusNode,
    required this.onPressed,
    required this.look,
    required this.duration,
    required this.hoverScale,
    required this.child,
  });

  @override
  State<_Cell> createState() => _CellState();
}

class _CellState extends State<_Cell> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final look = widget.look;
    final still = MediaQuery.disableAnimationsOf(context);
    return LabelTooltip(
      label: widget.label,
      child: Pressable(
        focusNode: widget.focusNode,
        onPressed: widget.onPressed,
        onPressedChanged: (pressed) => setState(() => _pressed = pressed),
        builder: (context, hovered, focused) => Semantics(
          label: widget.label,
          child: _Plate(
            look: look,
            duration: widget.duration,
            fill: hovered ? look.activeBackground : null,
            focused: focused,
            child: ExcludeSemantics(
              child: AnimatedScale(
                scale: still
                    ? 1
                    : _pressed
                    ? 0.95
                    : hovered
                    ? widget.hoverScale
                    : 1,
                duration: motionOf(context, widget.duration),
                curve: look.theme.motionCurve,
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
