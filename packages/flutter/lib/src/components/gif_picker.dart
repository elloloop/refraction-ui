import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart';

import '../internal/announce.dart';
import '../internal/field_action.dart';
import '../internal/focus_ring.dart';
import '../internal/label_tooltip.dart';
import '../internal/menu_look.dart';
import '../internal/pressable.dart';
import '../internal/roving_grid.dart';
import '../internal/selectable_words.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'badge.dart';
import 'button.dart';
import 'dropdown_menu.dart';
import 'input.dart';
import 'segmented_control.dart';
import 'skeleton.dart';
import '../internal/line_icons.dart';

/// One GIF in a [RefractionGifPicker].
@immutable
class RefractionGifItem {
  /// What tells this GIF from the others.
  final String id;

  /// A picture of the GIF that does not move, shown to a reader who asked for
  /// less motion.
  final ImageProvider preview;

  /// The GIF that moves. Without it, [preview] is shown to everyone.
  final ImageProvider? animated;

  /// The width of the GIF, for its shape while it loads.
  final double width;

  /// The height of the GIF, for its shape while it loads.
  final double height;

  /// What is seen in it, for a screen reader.
  final String? alt;

  /// The name of the GIF, in a tooltip, and for a screen reader when there is
  /// no [alt].
  final String? title;

  /// A few words on the GIF, such as "In review".
  final String? badge;

  /// Creates a GIF.
  const RefractionGifItem({
    required this.id,
    required this.preview,
    this.animated,
    required this.width,
    required this.height,
    this.alt,
    this.title,
    this.badge,
  });

  double get _aspectRatio {
    final ratio = width / height;
    return ratio.isFinite && ratio > 0 ? ratio : 1;
  }
}

/// The groups of GIFs in a [RefractionGifPicker].
enum RefractionGifTab {
  /// The GIFs that many people send.
  popular,

  /// The GIFs that the reader sent lately.
  recent,

  /// The GIFs that the reader added.
  yours,
}

/// What the loading of the GIFs is doing.
enum RefractionGifStatus {
  /// The GIFs are there.
  ready,

  /// More GIFs are on their way.
  loading,

  /// The GIFs could not be loaded.
  error,
}

/// How wide a [RefractionGifPicker] is at most.
enum RefractionGifPickerSize {
  /// 320 pixels.
  sm(320),

  /// 384 pixels.
  md(384),

  /// 448 pixels.
  lg(448);

  const RefractionGifPickerSize(this.maxWidth);

  /// The width in pixels.
  final double maxWidth;
}

/// The words of a [RefractionGifPicker].
@immutable
class RefractionGifPickerLabels {
  /// The name of the picker for a screen reader.
  final String picker;

  /// The name of the search box for a screen reader.
  final String search;

  /// The words in an empty search box.
  final String searchPlaceholder;

  /// The names of the tabs.
  final String Function(RefractionGifTab tab) tab;

  /// The name of the results for a screen reader.
  final String results;

  /// Said while the first GIFs load.
  final String loading;

  /// Shown while more GIFs load.
  final String loadingMore;

  /// Shown when the GIFs could not be loaded.
  final String error;

  /// The words on the button that tries again.
  final String retry;

  /// The words on the button that asks for more.
  final String loadMore;

  /// Shown when a tab has no GIFs.
  final String Function(RefractionGifTab tab) empty;

  /// Shown when nothing matches the search.
  final String Function(String query) noMatches;

  /// Says how many GIFs there are.
  final String Function(int count) resultCount;

  /// The name of a GIF that has none.
  final String untitled;

  /// Creates the words of a picker, in English unless told otherwise.
  const RefractionGifPickerLabels({
    this.picker = 'GIF picker',
    this.search = 'Search GIFs',
    this.searchPlaceholder = 'Search GIFs…',
    this.tab = _tab,
    this.results = 'GIF results',
    this.loading = 'Loading GIFs…',
    this.loadingMore = 'Loading more GIFs…',
    this.error = 'GIFs could not be loaded.',
    this.retry = 'Try again',
    this.loadMore = 'Load more',
    this.empty = _empty,
    this.noMatches = _noMatches,
    this.resultCount = _resultCount,
    this.untitled = 'GIF',
  });

  static String _tab(RefractionGifTab tab) => switch (tab) {
    RefractionGifTab.popular => 'Popular',
    RefractionGifTab.recent => 'Recent',
    RefractionGifTab.yours => 'Yours',
  };

  static String _empty(RefractionGifTab tab) => switch (tab) {
    RefractionGifTab.popular => 'No GIFs to show right now.',
    RefractionGifTab.recent => 'GIFs you send will appear here.',
    RefractionGifTab.yours => 'GIFs you add will appear here.',
  };

  static String _noMatches(String query) => 'No GIFs match “$query”.';

  static String _resultCount(int count) => count == 1 ? '1 GIF' : '$count GIFs';
}

/// The look of a [RefractionGifPicker]. The picker is a menu with a search
/// field: what [menu] leaves out comes from the theme's [RefractionMenuStyle],
/// what [search] leaves out from its [RefractionInputStyle], and the rest from
/// its tokens.
///
/// ```dart
/// RefractionGifPickerStyle(
///   itemGap: 8,
///   itemBorderRadius: BorderRadius.circular(12),
/// )
/// ```
class RefractionGifPickerStyle
    extends RefractionComponentStyle<RefractionGifPickerStyle> {
  /// The surface, and the words shown when there are no GIFs.
  final RefractionMenuStyle? menu;

  /// The search field.
  final RefractionInputStyle? search;

  /// The note on a GIF, such as "In review".
  final RefractionBadgeStyle? badge;

  /// The room between the edge and the content, and between the parts.
  final double? padding;

  /// The most height the results take before they scroll.
  final double? maxHeight;

  /// The least height of the results, so that little moves when there are none.
  final double? minHeight;

  /// The room between two GIFs.
  final double? itemGap;

  /// The corners of a GIF.
  final BorderRadius? itemBorderRadius;

  /// The veil over the GIF under the pointer.
  final Color? hoverColor;

  /// The fill of a GIF that is still loading.
  final Color? placeholderColor;

  /// Creates a style. Everything is optional.
  const RefractionGifPickerStyle({
    this.menu,
    this.search,
    this.badge,
    this.padding,
    this.maxHeight,
    this.minHeight,
    this.itemGap,
    this.itemBorderRadius,
    this.hoverColor,
    this.placeholderColor,
  });

  @override
  RefractionGifPickerStyle merge(RefractionGifPickerStyle? other) {
    if (other == null) return this;
    return RefractionGifPickerStyle(
      menu: menu?.merge(other.menu) ?? other.menu,
      search: search?.merge(other.search) ?? other.search,
      badge: badge?.merge(other.badge) ?? other.badge,
      padding: padding ?? other.padding,
      maxHeight: maxHeight ?? other.maxHeight,
      minHeight: minHeight ?? other.minHeight,
      itemGap: itemGap ?? other.itemGap,
      itemBorderRadius: itemBorderRadius ?? other.itemBorderRadius,
      hoverColor: hoverColor ?? other.hoverColor,
      placeholderColor: placeholderColor ?? other.placeholderColor,
    );
  }
}

/// A search for GIFs, with the results in a grid.
///
/// It loads nothing itself. [onSearch] tells what to look for, and the app
/// gives back [results] and a [status]; so it works with any source of GIFs.
///
/// The grid is one stop for the Tab key, and the arrow keys move inside it. A
/// reader who asked for less motion sees pictures that do not move.
///
/// ```dart
/// RefractionGifPicker(
///   results: [
///     for (final gif in gifs)
///       RefractionGifItem(
///         id: gif.id,
///         preview: NetworkImage(gif.stillUrl),
///         animated: NetworkImage(gif.url),
///         width: gif.width,
///         height: gif.height,
///         alt: gif.description,
///       ),
///   ],
///   status: status,
///   onSearch: (query, tab) => load(query, tab),
///   onSelected: send,
/// )
/// ```
class RefractionGifPicker extends StatefulWidget {
  /// The GIFs for the tab and the words in the search box.
  final List<RefractionGifItem> results;

  /// Called with the GIF that the reader chooses.
  final ValueChanged<RefractionGifItem> onSelected;

  /// Asks for GIFs: when the reader stops typing for [debounce] or presses
  /// Enter, and at once for another tab. It is not called twice in a row for
  /// the same search.
  final void Function(String query, RefractionGifTab tab)? onSearch;

  /// Asks for more GIFs. Without it there is no button for that.
  final VoidCallback? onLoadMore;

  /// Whether there are more GIFs to ask for.
  final bool hasMore;

  /// What the loading is doing.
  final RefractionGifStatus status;

  /// Asks again after an error. Without it there is no button for that.
  final VoidCallback? onRetry;

  /// The tab shown. Give it to control the tabs; otherwise the picker keeps it.
  final RefractionGifTab? tab;

  /// The tab shown at first, where [tab] is left out. By default the first of
  /// [tabs].
  final RefractionGifTab? initialTab;

  /// Called with the tab that the reader chooses.
  final ValueChanged<RefractionGifTab>? onTabChanged;

  /// The tabs, in order. One alone is not shown as a tab.
  final List<RefractionGifTab> tabs;

  /// The words in the search box at first. [results] are already for them.
  final String initialQuery;

  /// How long the reader stops typing before the search.
  final Duration debounce;

  /// How many GIFs are side by side.
  final int columns;

  /// Whether everyone sees pictures that do not move. By default those who
  /// asked for less motion do.
  final bool? reducedMotion;

  /// The words of the picker.
  final RefractionGifPickerLabels labels;

  /// Shown instead of the words for no results.
  final Widget? emptyState;

  /// Where the GIFs come from, such as "Powered by" and a name.
  final Widget? attribution;

  /// How wide the picker is at most.
  final RefractionGifPickerSize size;

  /// The height of the results at most.
  @Deprecated('Use RefractionGifPickerStyle.maxHeight')
  final double? maxResultsHeight;

  /// The look of this one picker. What it leaves out comes from the
  /// [RefractionGifPickerStyle] of the theme, and then from its tokens.
  final RefractionGifPickerStyle? style;

  /// Creates a search for GIFs.
  const RefractionGifPicker({
    super.key,
    required this.results,
    required this.onSelected,
    this.onSearch,
    this.onLoadMore,
    this.hasMore = false,
    this.status = RefractionGifStatus.ready,
    this.onRetry,
    this.tab,
    this.initialTab,
    this.onTabChanged,
    this.tabs = RefractionGifTab.values,
    this.initialQuery = '',
    this.debounce = const Duration(milliseconds: 300),
    this.columns = 3,
    this.reducedMotion,
    this.labels = const RefractionGifPickerLabels(),
    this.emptyState,
    this.attribution,
    this.size = RefractionGifPickerSize.md,
    @Deprecated('Use RefractionGifPickerStyle.maxHeight') this.maxResultsHeight,
    this.style,
  }) : assert(tabs.length > 0, 'a picker needs a tab'),
       assert(columns > 0, 'a picker needs a column');

  @override
  State<RefractionGifPicker> createState() => _RefractionGifPickerState();
}

class _RefractionGifPickerState extends State<RefractionGifPicker> {
  static const _skeletonRows = 2;

  /// The room around the GIFs, so that a focus ring is not cut off.
  static const double _ringRoom = 2;

  late final _query = TextEditingController(text: widget.initialQuery);
  final _scroll = ScrollController();
  final _focus = RovingGridFocus();
  late RefractionGifTab _tab = widget.initialTab ?? widget.tabs.first;
  late List<RefractionGifItem> _items = _unique(widget.results);
  Timer? _typing;

  /// The search that the results are for.
  late (String, RefractionGifTab) _searched = _search;

  RefractionGifTab get _shownTab {
    final tab = widget.tab ?? _tab;
    return widget.tabs.contains(tab) ? tab : widget.tabs.first;
  }

  String get _words => _query.text.trim().replaceAll(RegExp(r'\s+'), ' ');

  (String, RefractionGifTab) get _search => (_words, _shownTab);

  static List<RefractionGifItem> _unique(List<RefractionGifItem> items) {
    final seen = <String>{};
    return [
      for (final item in items)
        if (seen.add(item.id)) item,
    ];
  }

  @override
  void initState() {
    super.initState();
    _searched = _search;
    _focus.resize(_items.length);
  }

  @override
  void didUpdateWidget(RefractionGifPicker old) {
    super.didUpdateWidget(old);
    final before = _statusText(old);
    if (old.tab != widget.tab) _toTop();
    _items = _unique(widget.results);
    _focus.resize(_items.length);
    final now = _statusText(widget);
    if (now != before) announce(context, now);
  }

  @override
  void dispose() {
    _typing?.cancel();
    _query.dispose();
    _scroll.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _searchNow(RefractionGifTab tab) {
    _typing?.cancel();
    final search = (_words, tab);
    if (search == _searched) return;
    _searched = search;
    widget.onSearch?.call(search.$1, tab);
  }

  void _onTyped(String _) {
    _focus.current = 0;
    // The message for no GIFs names the words, and the field its clear button.
    setState(() {});
    if (widget.status == RefractionGifStatus.ready && _items.isEmpty) {
      announce(context, _emptyText);
    }
    _typing?.cancel();
    _typing = Timer(widget.debounce, () => _searchNow(_shownTab));
  }

  void _clearSearch() {
    _query.clear();
    _onTyped('');
  }

  /// Another tab is another list, which starts at its top.
  void _toTop() {
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _onTab(RefractionGifTab tab) {
    if (tab == _shownTab) return;
    _focus.current = 0;
    _toTop();
    if (widget.tab == null) setState(() => _tab = tab);
    widget.onTabChanged?.call(tab);
    _searchNow(tab);
  }

  String get _emptyText => _words.isEmpty
      ? widget.labels.empty(_shownTab)
      : widget.labels.noMatches(_words);

  /// What a screen reader is told of [picker], whose GIFs are [_items].
  String _statusText(RefractionGifPicker picker) {
    final labels = picker.labels;
    final count = labels.resultCount(_items.length);
    return switch (picker.status) {
      RefractionGifStatus.loading when _items.isEmpty => labels.loading,
      RefractionGifStatus.error when _items.isEmpty => labels.error,
      RefractionGifStatus.ready when _items.isEmpty => _emptyText,
      RefractionGifStatus.loading => '$count. ${labels.loadingMore}',
      RefractionGifStatus.error => '$count. ${labels.error}',
      RefractionGifStatus.ready => count,
    };
  }

  /// Brings the first or the last GIF near, which is not built while it is far
  /// away. The others are at most one row from the one with the focus.
  void _reveal(int index) {
    final position = _scroll.position;
    if (index == 0) position.jumpTo(position.minScrollExtent);
    if (index == _items.length - 1) position.jumpTo(position.maxScrollExtent);
  }

  @override
  Widget build(BuildContext context) {
    final style = RefractionComponentStyle.resolve(context, widget.style);
    return MenuStyleScope(
      style: style?.menu,
      child: Builder(
        builder: (context) => _picker(
          _Look(
            MenuLook.of(context),
            style,
            // ignore: deprecated_member_use_from_same_package
            maxHeight: widget.maxResultsHeight,
          ),
        ),
      ),
    );
  }

  Widget _picker(_Look look) {
    final labels = widget.labels;

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: labels.picker,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: widget.size.maxWidth),
        child: Container(
          // The results reach into the edge by the room of a focus ring, so
          // that their GIFs stand in line with the rest.
          padding: EdgeInsets.symmetric(
            vertical: look.padding,
            horizontal: math.max(0, look.padding - _ringRoom),
          ),
          decoration: look.menu.surface(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: look.padding,
            children: [
              _inLine(
                MergeSemantics(
                  child: Semantics(
                    label: labels.search,
                    // Escape empties the field, as it does a search field of
                    // a web page.
                    child: CallbackShortcuts(
                      bindings: {
                        if (_query.text.isNotEmpty)
                          const SingleActivator(LogicalKeyboardKey.escape):
                              _clearSearch,
                      },
                      child: RefractionInput(
                        controller: _query,
                        placeholder: labels.searchPlaceholder,
                        leadingIcon: const RefractionIcon(
                          RefractionIcons.pickerSearch,
                        ),
                        suffix: _query.text.isEmpty
                            ? null
                            : FieldAction(
                                icon: RefractionIcons.close,
                                label: 'Clear search',
                                onPressed: _clearSearch,
                                hoverColor: look.menu.foreground,
                                focusRingColor: look.menu.ringColor,
                              ),
                        style: look.style?.search,
                        onChanged: _onTyped,
                        onSubmitted: (_) => _searchNow(_shownTab),
                      ),
                    ),
                  ),
                ),
              ),
              if (widget.tabs.length > 1)
                _inLine(
                  SizedBox(
                    width: double.infinity,
                    child: RefractionSegmentedControl<RefractionGifTab>(
                      value: _shownTab,
                      tabs: true,
                      // The room between two tabs of the web's list.
                      style: RefractionSegmentedControlStyle(
                        segmentGap: look.theme.spacingXs,
                      ),
                      onChanged: _onTab,
                      items: [
                        for (final tab in widget.tabs)
                          RefractionSegmentedControlItem(
                            value: tab,
                            label: labels.tab(tab),
                          ),
                      ],
                    ),
                  ),
                ),
              Semantics(
                container: true,
                explicitChildNodes: true,
                liveRegion: needsLiveRegion(context),
                label: labels.results,
                value: _statusText(widget),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: look.minHeight,
                    maxHeight: look.maxHeight,
                  ),
                  child: _body(look),
                ),
              ),
              if (widget.attribution != null)
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: _ringRoom + look.theme.spacingXs,
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: DefaultTextStyle(
                      style: look.quiet,
                      child: widget.attribution!,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Lines a part up with the GIFs.
  Widget _inLine(Widget child) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: _ringRoom),
    child: child,
  );

  Widget _body(_Look look) {
    if (_items.isNotEmpty) return _results(look);
    return switch (widget.status) {
      RefractionGifStatus.loading => ExcludeSemantics(
        child: GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.all(_ringRoom),
          crossAxisCount: widget.columns,
          mainAxisSpacing: look.itemGap,
          crossAxisSpacing: look.itemGap,
          children: [
            for (var i = 0; i < _skeletonRows * widget.columns; i++)
              RefractionSkeleton(
                shape: SkeletonShape.rounded,
                animate: !MediaQuery.disableAnimationsOf(context),
                color: look.placeholderColor,
                style: RefractionSkeletonStyle(
                  borderRadius: look.itemBorderRadius,
                ),
              ),
          ],
        ),
      ),
      RefractionGifStatus.error => _message(
        _line(widget.labels.error, look.menu.itemTextStyle),
        action: _retry(),
      ),
      RefractionGifStatus.ready => _message(
        widget.emptyState ??
            _line(
              _emptyText,
              look.menu.itemTextStyle.copyWith(
                color: look.theme.colors.mutedForeground,
              ),
            ),
      ),
    };
  }

  Widget _line(String text, TextStyle style) => ExcludeSemantics(
    // The results already say it.
    child: Text(text, textAlign: TextAlign.center, style: style),
  );

  Widget _message(Widget message, {Widget? action}) {
    final theme = context.refractionTheme;
    return Center(
      heightFactor: 1,
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: theme.spacingLg,
          vertical: theme.spacingXl,
        ),
        child: SelectableWords(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: theme.spacingMd,
            children: [message, ?action],
          ),
        ),
      ),
    );
  }

  /// A small button that a finger can press as if it were 44 pixels high.
  Widget _button(String label, VoidCallback? onPressed) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    excludeFromSemantics: true,
    onTap: onPressed,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: RefractionButton(
          variant: RefractionButtonVariant.outline,
          size: RefractionButtonSize.sm,
          onPressed: onPressed,
          child: Text(label),
        ),
      ),
    ),
  );

  Widget? _retry() => widget.onRetry == null
      ? null
      : _button(widget.labels.retry, widget.onRetry);

  Widget _results(_Look look) {
    final labels = widget.labels;
    final status = widget.status;
    final direction = Directionality.of(context);
    final spacing = look.theme.spacingSm;
    final footer = [
      if (status == RefractionGifStatus.loading)
        Text(labels.loadingMore, style: look.quiet),
      if (status == RefractionGifStatus.error)
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: spacing,
          runSpacing: spacing,
          children: [
            Text(labels.error, style: look.quiet),
            ?_retry(),
          ],
        )
      else if (widget.hasMore && widget.onLoadMore != null)
        _button(
          labels.loadMore,
          status == RefractionGifStatus.loading ? null : widget.onLoadMore,
        ),
    ];

    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: (_, event) =>
          // The buttons under the GIFs have no arrow keys.
          !_focus[_focus.current].hasFocus
          ? KeyEventResult.ignored
          : _focus.onKey(
              event,
              columns: widget.columns,
              direction: direction,
              reveal: _reveal,
            ),
      child: CustomScrollView(
        controller: _scroll,
        shrinkWrap: true,
        // The GIF below is always built, however tall this one is.
        scrollCacheExtent: ScrollCacheExtent.pixels(
          math.max(look.maxHeight * 2, 640),
        ),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.all(_ringRoom),
            sliver: SliverGrid(
              gridDelegate: _GifColumns(
                columns: widget.columns,
                gap: look.itemGap,
                ratios: [for (final item in _items) item._aspectRatio],
              ),
              delegate: SliverChildBuilderDelegate(
                childCount: _items.length,
                (context, index) => Padding(
                  key: ValueKey(_items[index].id),
                  padding: EdgeInsets.only(bottom: look.itemGap),
                  child: _cell(look, index),
                ),
              ),
            ),
          ),
          if (footer.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: look.theme.spacingXs),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: spacing,
                  children: footer,
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _name(RefractionGifItem item) {
    var name = widget.labels.untitled;
    for (final words in [item.title, item.alt]) {
      if (words != null && words.trim().isNotEmpty) name = words.trim();
    }
    final badge = item.badge?.trim() ?? '';
    return badge.isEmpty ? name : '$name ($badge)';
  }

  Widget _cell(_Look look, int index) {
    final item = _items[index];
    final badge = item.badge?.trim() ?? '';
    final room = look.theme.spacingXs;
    final still =
        widget.reducedMotion ?? MediaQuery.disableAnimationsOf(context);
    final image = still ? item.preview : item.animated ?? item.preview;
    final title = item.title?.trim() ?? '';

    final cell = Pressable(
      focusNode: _focus[index],
      onPressed: () => widget.onSelected(item),
      builder: (context, hovered, focused) => Semantics(
        label: _name(item),
        image: true,
        child: AnimatedContainer(
          duration: motionOf(context),
          curve: look.theme.motionCurve,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: look.placeholderColor,
            borderRadius: look.itemBorderRadius,
          ),
          foregroundDecoration: BoxDecoration(
            color: hovered ? look.hoverColor : null,
            borderRadius: look.itemBorderRadius,
            border: focused
                ? Border.all(
                    color: look.menu.ringColor,
                    width: look.theme.focusRingWidth,
                    strokeAlign: BorderSide.strokeAlignOutside,
                  )
                : null,
          ),
          child: ExcludeSemantics(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image(
                  image: image,
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                  errorBuilder: (_, _, _) => RefractionIcon(
                    RefractionIcons.brokenPicture,
                    size: 20,
                    color: look.theme.colors.mutedForeground,
                  ),
                ),
                if (badge.isNotEmpty)
                  PositionedDirectional(
                    start: room,
                    bottom: room,
                    end: room,
                    child: Align(
                      alignment: AlignmentDirectional.bottomStart,
                      child: RefractionBadge(
                        variant: RefractionBadgeVariant.outline,
                        style: look.badge,
                        child: Text(
                          badge,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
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
    return title.isEmpty ? cell : LabelTooltip(label: title, child: cell);
  }
}

/// What a picker is drawn with.
class _Look {
  _Look(this.menu, this.style, {double? maxHeight})
    : maxHeight = maxHeight ?? style?.maxHeight ?? 320;

  final MenuLook menu;
  final RefractionGifPickerStyle? style;
  final double maxHeight;

  double get minHeight => math.min(style?.minHeight ?? 160, maxHeight);
  RefractionThemeData get theme => menu.theme;
  double get padding => style?.padding ?? theme.spacingSm;
  double get itemGap => style?.itemGap ?? theme.spacingXs;
  BorderRadius get itemBorderRadius =>
      style?.itemBorderRadius ?? BorderRadius.circular(theme.radiusSm);
  Color get hoverColor =>
      style?.hoverColor ?? theme.colors.foreground.withValues(alpha: 0.09);

  /// It shows on the picker in every theme.
  Color get placeholderColor =>
      style?.placeholderColor ??
      theme.componentStyle<RefractionSkeletonStyle>()?.color ??
      theme.colors.mutedForeground.withValues(alpha: 0.14);

  /// Small words around the GIFs.
  TextStyle get quiet => theme.resolvedTypography.caption.copyWith(
    color: theme.colors.mutedForeground,
  );

  /// A note must be read on any picture, so it has a fill of its own.
  RefractionBadgeStyle get badge {
    final own = RefractionBadgeStyle(
      background: theme.colors.background,
      foreground: theme.colors.foreground,
      shadow: theme.elevationSm,
      // No edge: the fill and the shadow set it off.
      borderColor: Colors.transparent,
      borderWidth: 0,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    );
    return style?.badge?.merge(own) ?? own;
  }
}

/// Lays each column out as a stack of its own, so that GIFs of different shapes
/// leave no holes. The order stays row by row: the GIF above or below another
/// is the one an arrow key goes to.
class _GifColumns extends SliverGridDelegate {
  const _GifColumns({
    required this.columns,
    required this.gap,
    required this.ratios,
  });

  final int columns;
  final double gap;

  /// The width of each GIF, for a height of one.
  final List<double> ratios;

  @override
  SliverGridLayout getLayout(SliverConstraints constraints) {
    final width = math.max<double>(
      0,
      (constraints.crossAxisExtent - gap * (columns - 1)) / columns,
    );
    final ends = List<double>.filled(columns, 0);
    final reversed = axisDirectionIsReversed(constraints.crossAxisDirection);
    return _GifLayout([
      for (final (index, ratio) in ratios.indexed)
        () {
          final column = index % columns;
          final start = ends[column];
          // A finger needs 44 pixels, however wide the GIF is.
          final height = math.max<double>(44, width / ratio) + gap;
          ends[column] = start + height;
          return SliverGridGeometry(
            scrollOffset: start,
            crossAxisOffset:
                (reversed ? columns - 1 - column : column) * (width + gap),
            // With the gap in it, a column has no place without a GIF.
            mainAxisExtent: height,
            crossAxisExtent: width,
          );
        }(),
    ]);
  }

  @override
  bool shouldRelayout(_GifColumns old) =>
      columns != old.columns ||
      gap != old.gap ||
      !listEquals(ratios, old.ratios);
}

class _GifLayout extends SliverGridLayout {
  const _GifLayout(this.places);

  final List<SliverGridGeometry> places;

  @override
  int getMinChildIndexForScrollOffset(double scrollOffset) => math.max(
    0,
    places.indexWhere((place) => place.trailingScrollOffset > scrollOffset),
  );

  @override
  int getMaxChildIndexForScrollOffset(double scrollOffset) => math.max(
    0,
    places.lastIndexWhere((place) => place.scrollOffset < scrollOffset),
  );

  @override
  SliverGridGeometry getGeometryForChildIndex(int index) => places[index];

  @override
  double computeMaxScrollOffset(int childCount) => places
      .take(childCount)
      .fold(0, (end, place) => math.max(end, place.trailingScrollOffset));
}
