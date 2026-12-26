import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/emoji_data.dart';
import '../internal/focus_ring.dart';
import '../internal/label_tooltip.dart';
import '../internal/menu_look.dart';
import '../internal/pressable.dart';
import '../internal/roving_grid.dart';
import '../theme/refraction_component_style.dart';
import 'dropdown_menu.dart';
import 'input.dart';

// The emoji model + dataset are defined once in `lib/src/data/*` and shared
// by the composer's shortcode resolver, so a picker selection and a
// `:shortcode:` always resolve to the same glyph. Re-exported here so
// existing `import '.../emoji_picker.dart'` call sites keep working.
export '../data/emoji_data.dart';

/// A special, non-Unicode tab surfaced alongside the emoji categories.
enum _SpecialTab { recents, stickers }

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

  /// The height of a tab. By default that of a menu row.
  final double? tabHeight;

  /// How large the emoji on a tab is drawn.
  final double? tabEmojiSize;

  /// The fill of a closed tab under the pointer.
  final Color? tabHoverBackground;

  /// What the emoji on a closed tab is drawn through. By default it is grey, so
  /// that the open one stands out.
  final ColorFilter? tabFilter;

  /// The least width and height of the cell of an emoji. As many as fit are
  /// side by side.
  final double? cellSize;

  /// The least width and height of the cell of a sticker.
  final double? stickerCellSize;

  /// The height of the emoji under the tabs, in a picker that does not fill the
  /// height it is given.
  final double? gridHeight;

  /// Creates a style. Everything is optional.
  const RefractionEmojiPickerStyle({
    this.menu,
    this.search,
    this.tabHeight,
    this.tabEmojiSize,
    this.tabHoverBackground,
    this.tabFilter,
    this.cellSize,
    this.stickerCellSize,
    this.gridHeight,
  });

  @override
  RefractionEmojiPickerStyle merge(RefractionEmojiPickerStyle? other) {
    if (other == null) return this;
    return RefractionEmojiPickerStyle(
      menu: menu?.merge(other.menu) ?? other.menu,
      search: search?.merge(other.search) ?? other.search,
      tabHeight: tabHeight ?? other.tabHeight,
      tabEmojiSize: tabEmojiSize ?? other.tabEmojiSize,
      tabHoverBackground: tabHoverBackground ?? other.tabHoverBackground,
      tabFilter: tabFilter ?? other.tabFilter,
      cellSize: cellSize ?? other.cellSize,
      stickerCellSize: stickerCellSize ?? other.stickerCellSize,
      gridHeight: gridHeight ?? other.gridHeight,
    );
  }
}

/// A full-featured emoji picker: the complete Unicode set, category tabs with
/// animated switching, ranked search, recents, and a delightful press/hover
/// feel.
///
/// ## Uniform rendering seam
///
/// Native emoji glyphs are NOT uniform across platforms/OS versions. This
/// picker renders the native glyph by default but every glyph goes through a
/// single [emojiRenderer] seam, so a host can later swap in a uniform set
/// (Noto / Fluent / Twemoji / Lottie) with **zero** changes to the dataset or
/// this widget:
///
/// ```dart
/// RefractionEmojiPicker(
///   emojiRenderer: (context, entry, size) =>
///       Image.asset('assets/twemoji/${entry.emoji.codeUnits.join('-')}.png',
///           width: size, height: size),
/// )
/// ```
///
/// ## Stickers seam
///
/// [stickers] is empty by default (the maintainer decides separately whether
/// to bundle a set). Passing a non-empty list reveals a stickers tab; each
/// sticker paints through its own builder or a glyph fallback.
class RefractionEmojiPicker extends StatefulWidget {
  /// Fired when an emoji is chosen.
  final ValueChanged<EmojiEntry>? onSelect;

  /// Fired when a sticker is chosen.
  final ValueChanged<EmojiSticker>? onStickerSelect;

  /// Externally controlled search query (optional).
  final String search;

  /// Seed recents (most-recent first).
  final List<EmojiEntry> recentEmojis;

  /// How many recents to retain.
  final int maxRecent;

  /// Host- or future-bundled stickers. Empty by default.
  final List<EmojiSticker> stickers;

  /// The seam for uniform glyph rendering. Defaults to the bundled uniform
  /// Twemoji set ([twemojiEmojiRenderer]); pass [defaultEmojiRenderer] for
  /// native OS glyphs, or your own for Noto/Fluent/etc.
  final EmojiRenderer emojiRenderer;

  /// Glyph size inside a cell.
  final double emojiSize;

  /// Overall picker width.
  final double width;

  /// When true, the grid fills the available vertical space (use inside a
  /// bounded box such as the composer's accessory panel). When false (the
  /// default) the picker sizes to a fixed 256dp grid so it works as a
  /// free-floating popover with unbounded height.
  final bool fillHeight;

  /// The look of this one picker, before the theme's own.
  final RefractionEmojiPickerStyle? style;

  const RefractionEmojiPicker({
    super.key,
    this.onSelect,
    this.onStickerSelect,
    this.search = '',
    this.recentEmojis = const [],
    this.maxRecent = 24,
    this.stickers = const [],
    this.emojiRenderer = twemojiEmojiRenderer,
    this.emojiSize = 22,
    this.width = 320,
    this.fillHeight = false,
    this.style,
  });

  @override
  State<RefractionEmojiPicker> createState() => _RefractionEmojiPickerState();
}

class _RefractionEmojiPickerState extends State<RefractionEmojiPicker> {
  static const _recentsIcon = EmojiEntry(
    emoji: '🕘',
    name: 'Recently used',
    category: EmojiCategory.objects,
  );
  static const _stickersIcon = EmojiEntry(
    emoji: '🎟️',
    name: 'Stickers',
    category: EmojiCategory.activities,
  );

  late String _searchQuery;
  EmojiCategory _activeCategory = EmojiCategory.smileys;
  _SpecialTab? _activeSpecial;
  late List<EmojiEntry> _recentEmojis;
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _tabScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _searchQuery = widget.search;
    _recentEmojis = _clampRecents(widget.recentEmojis);
    if (_recentEmojis.isNotEmpty) _activeSpecial = _SpecialTab.recents;
    _searchController.text = _searchQuery;
  }

  @override
  void didUpdateWidget(covariant RefractionEmojiPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.search != oldWidget.search && widget.search != _searchQuery) {
      _searchQuery = widget.search;
      _searchController.text = _searchQuery;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabScrollController.dispose();
    super.dispose();
  }

  List<EmojiEntry> _clampRecents(List<EmojiEntry> source) {
    final list = List<EmojiEntry>.from(source);
    return list.length > widget.maxRecent
        ? list.sublist(0, widget.maxRecent)
        : list;
  }

  bool get _searching => _searchQuery.trim().isNotEmpty;

  List<EmojiEntry> _visibleEmojis() {
    if (_searching) return EmojiData.search(_searchQuery);
    if (_activeSpecial == _SpecialTab.recents) return _recentEmojis;
    if (_activeSpecial == _SpecialTab.stickers) return const [];
    return EmojiData.data[_activeCategory]!;
  }

  void _setSearch(String query) => setState(() => _searchQuery = query);

  void _select(EmojiEntry emoji) {
    setState(() {
      _recentEmojis = _clampRecents([
        emoji,
        ..._recentEmojis.where((e) => e.emoji != emoji.emoji),
      ]);
    });
    widget.onSelect?.call(emoji);
  }

  void _setCategory(EmojiCategory category) {
    setState(() {
      _activeCategory = category;
      _activeSpecial = null;
      _searchQuery = '';
      _searchController.clear();
    });
  }

  void _setSpecial(_SpecialTab tab) {
    setState(() {
      _activeSpecial = tab;
      _searchQuery = '';
      _searchController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final style = RefractionComponentStyle.resolve(context, widget.style);
    return MenuStyleScope(
      style: style?.menu,
      child: Builder(
        builder: (context) {
          final look = MenuLook.of(context);
          return Container(
            width: widget.width,
            decoration: look.surface(),
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: widget.fillHeight
                  ? MainAxisSize.max
                  : MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSearch(look, style),
                _buildTabs(look, style),
                _wrapBody(
                  style,
                  AnimatedSwitcher(
                    duration: motionOf(context),
                    switchInCurve: look.theme.motionCurve,
                    switchOutCurve: look.theme.motionCurve,
                    // Only the opacity changes; nothing slides.
                    transitionBuilder: (child, animation) =>
                        FadeTransition(opacity: animation, child: child),
                    layoutBuilder: (currentChild, previousChildren) => Stack(
                      alignment: Alignment.topCenter,
                      children: [...previousChildren, ?currentChild],
                    ),
                    child: KeyedSubtree(
                      key: ValueKey(_switcherKey()),
                      child: _buildBody(look, style),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Fills the remaining height inside a bounded parent, or clamps to a fixed
  /// grid height when free-floating.
  Widget _wrapBody(RefractionEmojiPickerStyle? style, Widget body) =>
      widget.fillHeight
      ? Expanded(child: body)
      : SizedBox(height: style?.gridHeight ?? 256, child: body);

  /// Typing changes the results in place; only another tab fades.
  String _switcherKey() {
    if (_searching) return 'search';
    if (_activeSpecial != null) return 'special:${_activeSpecial!.name}';
    return 'cat:${_activeCategory.name}';
  }

  Widget _buildSearch(MenuLook look, RefractionEmojiPickerStyle? style) {
    return Padding(
      padding: EdgeInsets.all(look.theme.spacingSm),
      child: RefractionInput(
        controller: _searchController,
        onChanged: _setSearch,
        placeholder: 'Search emoji',
        leadingIcon: const Icon(Icons.search),
        style: style?.search,
        suffix: _searching
            ? Pressable(
                onPressed: () {
                  _searchController.clear();
                  _setSearch('');
                },
                builder: (context, hovered, focused) => Container(
                  foregroundDecoration: focusRing(
                    shown: focused,
                    color: look.ringColor,
                    width: look.theme.focusRingWidth,
                    borderRadius: BorderRadius.circular(look.theme.radiusSm),
                  ),
                  child: Icon(
                    Icons.close,
                    semanticLabel: 'Clear search',
                    color: hovered ? look.foreground : null,
                  ),
                ),
              )
            : null,
      ),
    );
  }

  Widget _buildTabs(MenuLook look, RefractionEmojiPickerStyle? style) {
    final tabs = [
      if (_recentEmojis.isNotEmpty)
        (
          entry: _recentsIcon,
          active: _activeSpecial == _SpecialTab.recents,
          open: () => _setSpecial(_SpecialTab.recents),
        ),
      for (final category in EmojiCategory.values)
        (
          entry: EmojiEntry(
            emoji: EmojiData.categoryIcons[category]!,
            name: EmojiData.categoryLabels[category]!,
            category: category,
          ),
          active: _activeSpecial == null && _activeCategory == category,
          open: () => _setCategory(category),
        ),
      if (widget.stickers.isNotEmpty)
        (
          entry: _stickersIcon,
          active: _activeSpecial == _SpecialTab.stickers,
          open: () => _setSpecial(_SpecialTab.stickers),
        ),
    ];
    final height = style?.tabHeight ?? look.itemHeight;
    final size = style?.tabEmojiSize ?? 18;

    Widget tab(EmojiEntry entry, bool active, VoidCallback open) => _Cell(
      label: entry.name,
      tooltip: entry.name,
      selected: active,
      onPressed: open,
      look: look,
      fill: active ? look.activeBackground : null,
      hoverFill: active
          ? look.activeBackground
          : style?.tabHoverBackground ?? look.theme.colors.muted,
      hoverScale: 1,
      child: active
          ? widget.emojiRenderer(context, entry, size)
          : ColorFiltered(
              colorFilter: style?.tabFilter ?? _grey,
              child: widget.emojiRenderer(context, entry, size),
            ),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: look.separatorColor)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          look.theme.spacingSm,
          0,
          look.theme.spacingSm,
          look.theme.spacingSm,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            controller: _tabScrollController,
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final (:entry, :active, :open) in tabs)
                  SizedBox(
                    // They share the width, and scroll once that is too little.
                    width: math.max(
                      size + look.theme.spacingSm,
                      constraints.maxWidth / tabs.length,
                    ),
                    height: height,
                    child: tab(entry, active && !_searching, open),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(MenuLook look, RefractionEmojiPickerStyle? style) {
    if (!_searching && _activeSpecial == _SpecialTab.stickers) {
      return _buildStickers(look, style);
    }
    final emojis = _visibleEmojis();
    if (emojis.isEmpty) {
      return MenuEmpty(
        _searching ? 'No emoji match "$_searchQuery"' : 'Nothing here yet',
      );
    }
    final grid = _Grid(
      // Other results start at the top.
      key: ValueKey(_searching ? _searchQuery : null),
      count: emojis.length,
      cellSize: style?.cellSize ?? 36,
      gap: 2,
      padding: EdgeInsets.fromLTRB(
        look.theme.spacingSm,
        _searching ? look.theme.spacingSm : 0,
        look.theme.spacingSm,
        look.theme.spacingSm,
      ),
      cell: (context, index, focusNode) {
        final entry = emojis[index];
        return _Cell(
          key: ValueKey(entry.emoji),
          label: entry.name,
          tooltip: ':${entry.shortcode}:',
          focusNode: focusNode,
          onPressed: () => _select(entry),
          look: look,
          hoverFill: look.activeBackground,
          child: widget.emojiRenderer(context, entry, widget.emojiSize),
        );
      },
    );
    if (_searching) return grid;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MenuHeading(
          _activeSpecial == _SpecialTab.recents
              ? 'Recently used'
              : EmojiData.categoryLabels[_activeCategory]!,
          inset: look.padding.left,
        ),
        Expanded(child: grid),
      ],
    );
  }

  Widget _buildStickers(MenuLook look, RefractionEmojiPickerStyle? style) {
    final stickers = widget.stickers;
    if (stickers.isEmpty) return const MenuEmpty('No stickers yet');
    return _Grid(
      count: stickers.length,
      cellSize: style?.stickerCellSize ?? 64,
      gap: look.theme.spacingXs,
      padding: EdgeInsets.all(look.theme.spacingSm),
      cell: (context, index, focusNode) {
        final sticker = stickers[index];
        return _Cell(
          label: sticker.label,
          focusNode: focusNode,
          onPressed: () => widget.onStickerSelect?.call(sticker),
          look: look,
          hoverFill: look.activeBackground,
          hoverScale: 1.05,
          child:
              sticker.builder?.call(context, 48) ??
              Text(
                sticker.glyph ?? '🎟️',
                // token-check: allow a sticker is a picture, not text
                style: const TextStyle(fontSize: 40, height: 1),
                textScaler: TextScaler.noScaling,
              ),
        );
      },
    );
  }
}

/// Greyscale at half the contrast, so that a black emoji is grey as well and
/// can be seen on a dark surface.
const _grey = ColorFilter.matrix([
  0.1063, 0.3576, 0.0361, 0, 63.75, //
  0.1063, 0.3576, 0.0361, 0, 63.75, //
  0.1063, 0.3576, 0.0361, 0, 63.75, //
  0, 0, 0, 1, 0, //
]);

/// A grid of buttons that scrolls and is one stop for the Tab key. It keeps the
/// focus of its own cells, so that it can fade out while another one fades in.
class _Grid extends StatefulWidget {
  final int count;
  final double cellSize;
  final double gap;
  final EdgeInsets padding;
  final Widget Function(BuildContext context, int index, FocusNode focusNode)
  cell;

  const _Grid({
    super.key,
    required this.count,
    required this.cellSize,
    required this.gap,
    required this.padding,
    required this.cell,
  });

  @override
  State<_Grid> createState() => _GridState();
}

class _GridState extends State<_Grid> {
  final _focus = RovingGridFocus();
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _focus.resize(widget.count);
  }

  @override
  void didUpdateWidget(_Grid oldWidget) {
    super.didUpdateWidget(oldWidget);
    _focus.resize(widget.count);
  }

  @override
  void dispose() {
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// Brings the first or the last cell near, which is not built while it is far
  /// away. The others are at most one row from the one with the focus.
  void _reveal(int index) {
    final position = _scroll.position;
    if (index == 0) position.jumpTo(position.minScrollExtent);
    if (index == widget.count - 1) position.jumpTo(position.maxScrollExtent);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final room = constraints.maxWidth - widget.padding.horizontal;
      final columns = math.max(
        1,
        (room + widget.gap) ~/ (widget.cellSize + widget.gap),
      );
      return Focus(
        canRequestFocus: false,
        skipTraversal: true,
        includeSemantics: false,
        onKeyEvent: (_, event) => _focus.onKey(
          event,
          columns: columns,
          direction: Directionality.of(context),
          reveal: _reveal,
        ),
        child: GridView.builder(
          controller: _scroll,
          padding: widget.padding,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: widget.gap,
            crossAxisSpacing: widget.gap,
          ),
          itemCount: widget.count,
          itemBuilder: (context, index) =>
              widget.cell(context, index, _focus[index]),
        ),
      );
    },
  );
}

/// A tab, an emoji or a sticker: a picture to press. The fill stays where it
/// is; the picture grows under the pointer and gives way to a press, unless the
/// person asked for less motion.
class _Cell extends StatefulWidget {
  final String label;
  final String? tooltip;
  final bool? selected;
  final FocusNode? focusNode;
  final VoidCallback onPressed;
  final MenuLook look;
  final Color? fill;
  final Color hoverFill;
  final double hoverScale;
  final Widget child;

  const _Cell({
    super.key,
    required this.label,
    this.tooltip,
    this.selected,
    this.focusNode,
    required this.onPressed,
    required this.look,
    this.fill,
    required this.hoverFill,
    this.hoverScale = 1.15,
    required this.child,
  });

  @override
  State<_Cell> createState() => _CellState();
}

class _CellState extends State<_Cell> {
  bool _pressed = false;

  void _press(bool pressed) => setState(() => _pressed = pressed);

  @override
  Widget build(BuildContext context) {
    final look = widget.look;
    final motion = motionOf(context);
    final still = MediaQuery.disableAnimationsOf(context);
    return LabelTooltip(
      label: widget.tooltip ?? widget.label,
      child: Listener(
        onPointerDown: (_) => _press(true),
        onPointerUp: (_) => _press(false),
        onPointerCancel: (_) => _press(false),
        child: Pressable(
          focusNode: widget.focusNode,
          onPressed: widget.onPressed,
          builder: (context, hovered, focused) => Semantics(
            label: widget.label,
            selected: widget.selected,
            child: AnimatedContainer(
              duration: motion,
              curve: look.theme.motionCurve,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: hovered
                    ? widget.hoverFill
                    : widget.fill ?? widget.hoverFill.withValues(alpha: 0),
                borderRadius: look.itemBorderRadius,
              ),
              foregroundDecoration: focusRing(
                shown: focused,
                color: look.ringColor,
                width: look.theme.focusRingWidth,
                borderRadius: look.itemBorderRadius,
                gap: -look.theme.focusRingWidth,
              ),
              child: ExcludeSemantics(
                child: AnimatedScale(
                  scale: still
                      ? 1
                      : _pressed
                      ? 0.85
                      : hovered
                      ? widget.hoverScale
                      : 1,
                  duration: motion,
                  curve: look.theme.motionCurve,
                  child: widget.child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
