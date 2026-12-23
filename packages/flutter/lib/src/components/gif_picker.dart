import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import '../internal/announce.dart';
import '../internal/pressable.dart';
import '../internal/roving_grid.dart';
import '../theme/refraction_theme.dart';
import 'button.dart';
import 'input.dart';
import 'segmented_control.dart';
import 'skeleton.dart';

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

  /// The name of the GIF, for a screen reader when there is no [alt].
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

  /// Called with the tab that the reader chooses.
  final ValueChanged<RefractionGifTab>? onTabChanged;

  /// The tabs, in order. The first is shown at first.
  final List<RefractionGifTab> tabs;

  /// The words in the search box at first. [results] are already for them.
  final String initialQuery;

  /// How long the reader stops typing before the search.
  final Duration debounce;

  /// How many GIFs are side by side.
  final int columns;

  /// The words of the picker.
  final RefractionGifPickerLabels labels;

  /// Shown instead of the words for no results.
  final Widget? emptyState;

  /// Where the GIFs come from, such as "Powered by" and a name.
  final Widget? attribution;

  /// How wide the picker is at most.
  final RefractionGifPickerSize size;

  /// The height of the results at most.
  final double maxResultsHeight;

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
    this.onTabChanged,
    this.tabs = RefractionGifTab.values,
    this.initialQuery = '',
    this.debounce = const Duration(milliseconds: 300),
    this.columns = 3,
    this.labels = const RefractionGifPickerLabels(),
    this.emptyState,
    this.attribution,
    this.size = RefractionGifPickerSize.md,
    this.maxResultsHeight = 320,
  }) : assert(tabs.length > 0, 'a picker needs a tab'),
       assert(columns > 0, 'a picker needs a column');

  @override
  State<RefractionGifPicker> createState() => _RefractionGifPickerState();
}

class _RefractionGifPickerState extends State<RefractionGifPicker> {
  static const double _gap = 4;
  static const _skeletonRows = 2;

  late final _query = TextEditingController(text: widget.initialQuery);
  final _scroll = ScrollController();
  final _focus = RovingGridFocus();
  late RefractionGifTab _tab = widget.tabs.first;
  late List<RefractionGifItem> _items = _unique(widget.results);
  Timer? _typing;

  /// The search that the results are for.
  late (String, RefractionGifTab) _searched = _search;

  RefractionGifTab get _shownTab => widget.tab ?? _tab;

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
    _typing?.cancel();
    _typing = Timer(widget.debounce, () => _searchNow(_shownTab));
  }

  void _onTab(RefractionGifTab tab) {
    if (tab == _shownTab) return;
    _focus.current = 0;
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
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final labels = widget.labels;

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: labels.picker,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: widget.size.maxWidth),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: colors.popover,
            borderRadius: BorderRadius.circular(theme.radiusLg),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              MergeSemantics(
                child: Semantics(
                  label: labels.search,
                  child: RefractionInput(
                    controller: _query,
                    placeholder: labels.searchPlaceholder,
                    leadingIcon: const Icon(Icons.search),
                    onChanged: _onTyped,
                    onSubmitted: (_) => _searchNow(_shownTab),
                  ),
                ),
              ),
              if (widget.tabs.length > 1)
                RefractionSegmentedControl<RefractionGifTab>(
                  value: _shownTab,
                  onValueChange: _onTab,
                  size: RefractionSegmentedControlSize.sm,
                  items: [
                    for (final tab in widget.tabs)
                      RefractionSegmentedControlItem(
                        value: tab,
                        label: labels.tab(tab),
                      ),
                  ],
                ),
              Semantics(
                container: true,
                explicitChildNodes: true,
                liveRegion: needsLiveRegion(context),
                label: labels.results,
                value: _statusText(widget),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: widget.maxResultsHeight,
                  ),
                  child: _body(),
                ),
              ),
              if (widget.attribution != null)
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: DefaultTextStyle(
                    style: _small,
                    child: widget.attribution!,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  TextStyle get _small {
    final theme = context.refractionTheme;
    return theme.textStyle.copyWith(
      color: theme.colors.mutedForeground,
      fontSize: 12,
    );
  }

  Widget _body() {
    if (_items.isNotEmpty) return _results();
    return switch (widget.status) {
      RefractionGifStatus.loading => ExcludeSemantics(
        child: ListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.all(2),
          children: [
            for (var row = 0; row < _skeletonRows; row++)
              _row([
                for (var i = 0; i < widget.columns; i++)
                  AspectRatio(
                    aspectRatio: 1,
                    child: RefractionSkeleton(
                      animate: !MediaQuery.disableAnimationsOf(context),
                      // Shows on the picker in every theme.
                      color: context.refractionColors.foreground.withValues(
                        alpha: 0.12,
                      ),
                    ),
                  ),
              ]),
          ],
        ),
      ),
      RefractionGifStatus.error => _message(
        _line(widget.labels.error, context.refractionColors.foreground),
        action: _retry(),
      ),
      RefractionGifStatus.ready => _message(
        widget.emptyState ??
            _line(_emptyText, context.refractionColors.mutedForeground),
      ),
    };
  }

  Widget _line(String text, Color color) => ExcludeSemantics(
    // The results already say it.
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: context.refractionTheme.textStyle.copyWith(
        color: color,
        fontSize: 14,
      ),
    ),
  );

  Widget _message(Widget message, {Widget? action}) => SingleChildScrollView(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 32),
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [message, ?action],
      ),
    ),
  );

  Widget _button(String label, VoidCallback? onPressed) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 44),
    child: IntrinsicWidth(
      child: RefractionButton(
        variant: RefractionButtonVariant.outline,
        size: RefractionButtonSize.sm,
        onPressed: onPressed,
        child: Text(label),
      ),
    ),
  );

  Widget? _retry() => widget.onRetry == null
      ? null
      : _button(widget.labels.retry, widget.onRetry);

  Widget _row(List<Widget> cells) => Padding(
    padding: const EdgeInsets.only(bottom: _gap),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: _gap,
      children: [
        for (var i = 0; i < widget.columns; i++)
          Expanded(child: i < cells.length ? cells[i] : const SizedBox()),
      ],
    ),
  );

  Widget _results() {
    final labels = widget.labels;
    final status = widget.status;
    final direction = Directionality.of(context);
    final rows = (_items.length / widget.columns).ceil();
    final footer = [
      if (status == RefractionGifStatus.loading)
        Text(labels.loadingMore, style: _small),
      if (status == RefractionGifStatus.error) ...[
        Text(labels.error, style: _small),
        ?_retry(),
      ] else if (widget.hasMore && widget.onLoadMore != null)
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
      child: ListView.builder(
        controller: _scroll,
        shrinkWrap: true,
        padding: const EdgeInsets.all(2),
        // The next row is always built, however tall this one is.
        scrollCacheExtent: ScrollCacheExtent.pixels(
          math.max(widget.maxResultsHeight * 2, 640),
        ),
        itemCount: rows + (footer.isEmpty ? 0 : 1),
        itemBuilder: (context, row) {
          if (row == rows) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: footer,
              ),
            );
          }
          final start = row * widget.columns;
          final end = math.min(start + widget.columns, _items.length);
          return _row([for (var i = start; i < end; i++) _cell(i)]);
        },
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

  Widget _cell(int index) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final item = _items[index];
    final badge = item.badge?.trim() ?? '';
    final radius = BorderRadius.circular(theme.radiusMd);
    final image = MediaQuery.disableAnimationsOf(context)
        ? item.preview
        : item.animated ?? item.preview;

    return LayoutBuilder(
      key: ValueKey(item.id),
      builder: (context, constraints) => Pressable(
        focusNode: _focus[index],
        onPressed: () => widget.onSelected(item),
        builder: (context, hovered, focused) => Semantics(
          label: _name(item),
          image: true,
          child: Container(
            // A finger needs 44 pixels, however wide the GIF is.
            height: math.max(44, constraints.maxWidth / item._aspectRatio),
            width: constraints.maxWidth,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: colors.muted,
              borderRadius: radius,
            ),
            foregroundDecoration: BoxDecoration(
              borderRadius: radius,
              border: hovered || focused
                  ? Border.all(
                      color: focused ? colors.ring : colors.primary,
                      width: 2,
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
                    errorBuilder: (_, _, _) => Icon(
                      Icons.broken_image_outlined,
                      size: 20,
                      color: colors.mutedForeground,
                    ),
                  ),
                  if (badge.isNotEmpty)
                    PositionedDirectional(
                      start: 4,
                      bottom: 4,
                      end: 4,
                      child: Align(
                        alignment: AlignmentDirectional.bottomStart,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: colors.background.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(theme.radiusSm),
                            border: Border.all(color: colors.border),
                          ),
                          child: Text(
                            badge,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textStyle.copyWith(
                              color: colors.foreground,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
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
      ),
    );
  }
}
