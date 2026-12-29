import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../internal/announce.dart';
import '../internal/at_least_wide.dart';
import '../internal/corrected_style.dart';
import '../internal/focus_ring.dart';
import '../internal/keyboard_scroll_region.dart';
import '../internal/natural_order.dart';
import '../internal/press_actions.dart';
import '../internal/pressable.dart' show PressReport;
import '../internal/theme_measures.dart';
import '../internal/touch_area.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'checkbox.dart';
import 'input.dart';
import 'pagination.dart';
import 'skeleton.dart';
import 'table.dart';
import '../internal/line_icons.dart';

/// A column of a [RefractionDataTable].
class DataTableColumn<T> {
  /// The column's name in [RefractionDataTable.sortBy], the filters and the
  /// callbacks.
  final String id;

  /// The column's name in the header.
  final String header;

  /// Draws the header in place of its text, such as an icon with a tooltip.
  /// [header] still names the filter. Like a [cell], it cannot be a
  /// [LayoutBuilder].
  final WidgetBuilder? headerCell;

  /// The text of a cell. A filter looks in it, and the rows are sorted by it:
  /// by amount where every text of the column is a number, and otherwise as
  /// words, without regard to capitals and accents and with "Step 9" before
  /// "Step 10". Cells without text come last in both directions.
  final String Function(T row) accessor;

  /// Whether a press on the header sorts by this column.
  final bool sortable;

  /// Whether the column has a filter under its header.
  final bool filterable;

  /// Draws a cell in place of its text, such as a badge or a button. It cannot
  /// be a [LayoutBuilder], because the columns are sized from their content.
  final Widget Function(BuildContext context, T row)? cell;

  /// For numbers: at the end of the column, unless [align] says otherwise,
  /// with figures of one width, and never wrapped.
  final bool numeric;

  /// Where the header and the cells sit. The start by default.
  final RefractionTableAlign? align;

  /// What the rows are sorted by in place of the text, for a text that is not
  /// in order itself, such as "\$1,200" or "3 May": a number, a [DateTime] or
  /// a [String]. Rows with null come last in both directions.
  final Comparable<Object?>? Function(T row)? sortValue;

  /// Orders two rows, ascending, in place of the order of their values: for a
  /// status, a size or the letters of one language. The table turns it around
  /// for a descending sort, and still puts rows without a value last.
  final int Function(T a, T b)? compare;

  /// Creates a column.
  const DataTableColumn({
    required this.id,
    required this.header,
    this.headerCell,
    required this.accessor,
    this.sortable = false,
    this.filterable = false,
    this.cell,
    this.numeric = false,
    this.align,
    this.sortValue,
    this.compare,
  });

  RefractionTableAlign get _align =>
      align ??
      (numeric ? RefractionTableAlign.end : RefractionTableAlign.start);

  /// What each of [rows] is sorted by; null for one without a value.
  List<Comparable<Object?>?> _sortKeys(List<T> rows) {
    if (sortValue case final sortValue?) {
      return [
        for (final row in rows)
          switch (sortValue(row)) {
            final String text =>
              text.trim().isEmpty ? null : NaturalText(text.trim()),
            final double number when number.isNaN => null,
            final value => value,
          },
      ];
    }
    final texts = [for (final row in rows) accessor(row).trim()];
    final numbers = [for (final text in texts) num.tryParse(text)];
    // The column decides it as a whole: were two cells compared as numbers and
    // two others as words, the order would not add up.
    final numeric = texts.indexed.every(
      (cell) => cell.$2.isEmpty || numbers[cell.$1] != null,
    );
    if (numeric) return numbers;
    return [for (final text in texts) text.isEmpty ? null : NaturalText(text)];
  }

  /// The indexes of [rows] in the order of this column. Rows that are equal stay
  /// as they were.
  List<int> _order(List<T> rows, SortDirection direction) {
    final keys = _sortKeys(rows);
    final sign = direction == SortDirection.asc ? 1 : -1;
    final order = List.generate(rows.length, (index) => index);
    order.sort((a, b) {
      final keyA = keys[a], keyB = keys[b];
      if (keyA == null || keyB == null) {
        if (keyA == null && keyB == null) return a - b;
        return keyA == null ? 1 : -1;
      }
      final byValue = compare?.call(rows[a], rows[b]) ?? keyA.compareTo(keyB);
      return byValue == 0 ? a - b : byValue * sign;
    });
    return order;
  }
}

enum SortDirection { asc, desc }

/// The text size and the room in the cells of a [RefractionDataTable].
enum RefractionDataTableSize {
  /// Text of 12, for many rows at once.
  sm,

  /// Text of 14.
  md,

  /// Text of 16, for a few rows.
  lg,
}

/// The look of a [RefractionDataTable], down to the pixel. What a field leaves
/// out comes from the theme's tokens. [sizes] corrects single sizes, and wins
/// over the fields beside it.
class RefractionDataTableStyle
    extends RefractionComponentStyle<RefractionDataTableStyle> {
  /// The text of the cells, on top of the theme's.
  final TextStyle? textStyle;

  /// The room around the content of a cell. The header, the filters, the
  /// caption and the pages take its left and right.
  final EdgeInsets? cellPadding;

  /// The lines between the rows.
  final Color? borderColor;

  /// The width of the lines.
  final double? borderWidth;

  /// The fill of the row under the pointer.
  final Color? hoverBackground;

  /// The fill of a row with an action while it is held down.
  final Color? pressedBackground;

  /// The fill of a selected row.
  final Color? selectedBackground;

  /// How much is seen of rows that are about to be replaced, from 0 to 1.
  final double? busyOpacity;

  /// The fill of the header and the filters.
  final Color? headBackground;

  /// The line under the header.
  final Color? headBorderColor;

  /// The text of the header, on top of the theme's.
  final TextStyle? headTextStyle;

  /// The text of a header that sorts, under the pointer and while it does.
  final Color? sortedForeground;

  /// The least height of the header.
  final double? headHeight;

  /// The ring around the header or the row that has the keyboard's focus, and
  /// around a table that has it to be scrolled.
  final Color? focusRingColor;

  /// The look of the filters, before the theme's own input style.
  final RefractionInputStyle? filterStyle;

  /// The text shown when there are no rows, on top of the theme's.
  final TextStyle? emptyTextStyle;

  /// The room around the text shown when there are no rows.
  final EdgeInsetsGeometry? emptyPadding;

  /// The text of the caption, on top of the theme's.
  final TextStyle? captionTextStyle;

  /// The room around the caption.
  final EdgeInsetsGeometry? captionPadding;

  /// Where the caption sits. Defaults to [RefractionTableAlign.center].
  final RefractionTableAlign? captionAlign;

  /// Corrections for single sizes.
  final Map<RefractionDataTableSize, RefractionDataTableStyle> sizes;

  /// Creates a style. Everything is optional.
  const RefractionDataTableStyle({
    this.textStyle,
    this.cellPadding,
    this.borderColor,
    this.borderWidth,
    this.hoverBackground,
    this.pressedBackground,
    this.selectedBackground,
    this.busyOpacity,
    this.headBackground,
    this.headBorderColor,
    this.headTextStyle,
    this.sortedForeground,
    this.headHeight,
    this.focusRingColor,
    this.filterStyle,
    this.emptyTextStyle,
    this.emptyPadding,
    this.captionTextStyle,
    this.captionPadding,
    this.captionAlign,
    this.sizes = const {},
  });

  @override
  RefractionDataTableStyle merge(RefractionDataTableStyle? other) {
    if (other == null) return this;
    return RefractionDataTableStyle(
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      cellPadding: cellPadding ?? other.cellPadding,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      hoverBackground: hoverBackground ?? other.hoverBackground,
      pressedBackground: pressedBackground ?? other.pressedBackground,
      selectedBackground: selectedBackground ?? other.selectedBackground,
      busyOpacity: busyOpacity ?? other.busyOpacity,
      headBackground: headBackground ?? other.headBackground,
      headBorderColor: headBorderColor ?? other.headBorderColor,
      headTextStyle: other.headTextStyle?.merge(headTextStyle) ?? headTextStyle,
      sortedForeground: sortedForeground ?? other.sortedForeground,
      headHeight: headHeight ?? other.headHeight,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      filterStyle: filterStyle?.merge(other.filterStyle) ?? other.filterStyle,
      emptyTextStyle:
          other.emptyTextStyle?.merge(emptyTextStyle) ?? emptyTextStyle,
      emptyPadding: emptyPadding ?? other.emptyPadding,
      captionTextStyle:
          other.captionTextStyle?.merge(captionTextStyle) ?? captionTextStyle,
      captionPadding: captionPadding ?? other.captionPadding,
      captionAlign: captionAlign ?? other.captionAlign,
      sizes: sizes.isEmpty ? other.sizes : sizes,
    );
  }

  /// The style of one table: its size's corrections, then the fields that hold
  /// for every size.
  RefractionDataTableStyle of(RefractionDataTableSize size) =>
      sizes[size]?.merge(this) ?? this;
}

/// A table that sorts and filters its rows, lets a person select some of them,
/// and shows them page by page.
///
/// ```dart
/// RefractionDataTable<Invoice>(
///   columns: [
///     DataTableColumn(
///       id: 'client',
///       header: 'Client',
///       accessor: (invoice) => invoice.client,
///       sortable: true,
///     ),
///     DataTableColumn(
///       id: 'amount',
///       header: 'Amount',
///       accessor: (invoice) => money.format(invoice.amount),
///       sortValue: (invoice) => invoice.amount,
///       sortable: true,
///       numeric: true,
///     ),
///     DataTableColumn(
///       id: 'status',
///       header: 'Status',
///       accessor: (invoice) => invoice.status,
///       cell: (context, invoice) => RefractionBadge(
///         child: Text(invoice.status),
///       ),
///     ),
///   ],
///   data: invoices,
///   onRowTap: open,
/// )
/// ```
///
/// With [selectable] there is a box before each row, and one in the header for
/// all rows that are shown. With a [pageSize] the pages are under the table.
///
/// ```dart
/// RefractionDataTable<Invoice>(
///   columns: columns,
///   data: invoices,
///   getRowKey: (invoice) => invoice.id,
///   selectable: true,
///   selectedIds: selected,
///   onSelectedIdsChanged: (ids) => setState(() => selected = ids),
///   pageSize: 20,
/// )
/// ```
///
/// See also:
///
///  * [RefractionTable], a table of widgets that neither sorts nor filters.
class RefractionDataTable<T> extends StatefulWidget {
  /// The columns.
  final List<DataTableColumn<T>> columns;

  /// The rows, in the order they have while no column is sorted.
  final List<T> data;

  /// The text size and the room in the cells.
  final RefractionDataTableSize size;

  /// The [DataTableColumn.id] of the column the rows are sorted by. The table
  /// starts with it, sorts by itself when a header is pressed, and follows it
  /// whenever it changes.
  final String? sortBy;

  /// Which way the rows are sorted. Followed like [sortBy].
  final SortDirection sortDir;

  /// Called when a header is pressed.
  final void Function(String columnId, SortDirection direction)? onSort;

  /// The text in the filters, by [DataTableColumn.id]. Followed like [sortBy].
  final Map<String, String>? filters;

  /// Called when the text of a filter changes.
  final void Function(String columnId, String value)? onFilter;

  /// What a screen reader calls the filter of a column. "Filter" and its header
  /// by default.
  final String Function(DataTableColumn<T> column)? filterLabel;

  /// The text in a filter that is empty.
  final String filterPlaceholder;

  /// What a screen reader says of the header that the rows are sorted by.
  /// "sorted ascending" or "sorted descending" by default.
  final String Function(SortDirection direction)? sortLabel;

  /// What a row is known by, such as the ID of an invoice: a value of its own
  /// that stays the same. It is what [selectedIds] holds, and what is typed or
  /// opened in a cell stays with its row when the rows are sorted. Without it a
  /// row is known by its place in [data].
  final Object Function(T row)? getRowKey;

  /// Puts a box before each row to select it, and one in the header for all
  /// rows that are shown.
  final bool selectable;

  /// The selected rows, each by its [getRowKey], or by its place in [data]
  /// without one. The table does not change it by itself: do so in
  /// [onSelectedIdsChanged]. Rows on other pages, or that a filter hides, stay in
  /// it. Left out, the table keeps the selection.
  final Set<Object>? selectedIds;

  /// The rows that are selected at first, when the table keeps the selection.
  final Set<Object> initialSelectedIds;

  /// Called with all selected rows when a box is ticked or unticked.
  final ValueChanged<Set<Object>>? onSelectedIdsChanged;

  /// What a screen reader calls the box of a row. "Select" and the first text of
  /// the row by default.
  final String Function(T row)? selectRowLabel;

  /// What a screen reader calls the box in the header. "Select all rows" by
  /// default, and "Select all rows on this page" with a [pageSize].
  final String selectAllLabel;

  /// How many rows a page has. The pages are then under the table, once there is
  /// more than one.
  final int? pageSize;

  /// The page that is shown, from 1. The table does not change it by itself: do
  /// so in [onPageChanged]. One that is not there shows the closest. Left out,
  /// the table keeps the page.
  final int? page;

  /// The page to start on, when the table keeps the page.
  final int initialPage;

  /// Called with the page to show: when one is chosen, and with 1 when the rows
  /// are sorted or filtered.
  final ValueChanged<int>? onPageChanged;

  /// A line of text under the rows that says what they are. A screen reader
  /// calls the table by it too, unless there is a [semanticLabel].
  final String? caption;

  /// What a press on a row does, or Enter or Space while it has the focus.
  /// Each row is then one tab stop, which a screen reader calls by its first
  /// cell. A button in a cell keeps its own press.
  final void Function(T row)? onRowTap;

  /// Shown when there are no rows.
  final String emptyMessage;

  /// Stands in place of [emptyMessage], such as a [RefractionEmptyState].
  final Widget? emptyChild;

  /// Whether rows are on their way. The header and the filters stay. Rows that
  /// are there already stay too, faded; without any, [loadingRows] rows of bars
  /// take their place.
  final bool loading;

  /// How many rows of bars stand in while there is no row yet.
  final int loadingRows;

  /// What a screen reader says while rows load.
  final String loadingLabel;

  /// What a screen reader calls the table. The [caption] by default; without
  /// either, the table has no name, as a table on a web page has none.
  final String? semanticLabel;

  /// The look of this one table, before the theme's own data table style.
  final RefractionDataTableStyle? style;

  /// Creates a table.
  const RefractionDataTable({
    super.key,
    required this.columns,
    required this.data,
    this.size = RefractionDataTableSize.md,
    this.sortBy,
    this.sortDir = SortDirection.asc,
    this.onSort,
    this.filters,
    this.onFilter,
    this.filterLabel,
    this.filterPlaceholder = 'Filter...',
    this.sortLabel,
    this.getRowKey,
    this.selectable = false,
    this.selectedIds,
    this.initialSelectedIds = const {},
    this.onSelectedIdsChanged,
    this.selectRowLabel,
    String? selectAllLabel,
    this.pageSize,
    this.page,
    this.initialPage = 1,
    this.onPageChanged,
    this.caption,
    this.onRowTap,
    this.emptyMessage = 'No data available',
    this.emptyChild,
    this.loading = false,
    this.loadingRows = 5,
    this.loadingLabel = 'Loading…',
    String? semanticLabel,
    this.style,
  }) : assert(pageSize == null || pageSize > 0, 'a page has rows'),
       selectAllLabel =
           selectAllLabel ??
           (pageSize == null
               ? 'Select all rows'
               : 'Select all rows on this page'),
       semanticLabel = semanticLabel ?? caption;

  @override
  State<RefractionDataTable<T>> createState() => _RefractionDataTableState<T>();
}

class _RefractionDataTableState<T> extends State<RefractionDataTable<T>> {
  String? _sortBy;
  SortDirection _sortDir = SortDirection.asc;
  Map<String, String> _filters = {};
  late Map<String, TextEditingController> _filterControllers;
  // Rows by [_markOf].
  Object? _hoveredRow;
  Object? _pressedRow;
  Object? _focusedRow;
  late Set<Object> _keptSelectedIds = widget.initialSelectedIds;
  late int _keptPage = widget.initialPage;
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _sortBy = widget.sortBy;
    _sortDir = widget.sortDir;
    if (widget.filters != null) {
      _filters = Map.from(widget.filters!);
    }
    _filterControllers = {};
    for (var col in widget.columns) {
      if (col.filterable) {
        _filterControllers[col.id] = TextEditingController(
          text: _filters[col.id] ?? '',
        );
      }
    }
  }

  @override
  void didUpdateWidget(RefractionDataTable<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final before = (_sortBy, _sortDir, _filters);
    final newSortBy = widget.sortBy != oldWidget.sortBy;
    // A column that is sorted already keeps the direction the reader gave it.
    if (widget.sortDir != oldWidget.sortDir ||
        (newSortBy && widget.sortBy != _sortBy)) {
      _sortDir = widget.sortDir;
    }
    if (newSortBy) _sortBy = widget.sortBy;
    if (widget.loading && !oldWidget.loading) {
      announce(context, widget.loadingLabel);
    }
    if (!mapEquals(widget.filters, oldWidget.filters)) {
      _filters = Map.from(widget.filters ?? {});
      for (var col in widget.columns) {
        if (col.filterable) {
          if (_filterControllers[col.id]?.text != _filters[col.id]) {
            _filterControllers[col.id]?.text = _filters[col.id] ?? '';
          }
        }
      }
    }

    // Other rows come first now, unless the owner only repeats what it was told.
    if (before.$1 != _sortBy ||
        before.$2 != _sortDir ||
        !_sameFilters(before.$3, _filters)) {
      _keptPage = 1;
    }

    final newFilterableIds = widget.columns
        .where((c) => c.filterable)
        .map((c) => c.id)
        .toSet();
    final oldFilterableIds = oldWidget.columns
        .where((c) => c.filterable)
        .map((c) => c.id)
        .toSet();

    for (var id in oldFilterableIds.difference(newFilterableIds)) {
      _filterControllers[id]?.dispose();
      _filterControllers.remove(id);
    }
    for (var id in newFilterableIds.difference(oldFilterableIds)) {
      _filterControllers[id] = TextEditingController(text: _filters[id] ?? '');
    }
  }

  @override
  void dispose() {
    for (var controller in _filterControllers.values) {
      controller.dispose();
    }
    _scroll.dispose();
    super.dispose();
  }

  void _handleSort(String columnId) {
    final col = widget.columns.firstWhere(
      (c) => c.id == columnId,
      orElse: () => widget.columns.first,
    );
    if (!col.sortable) return;

    SortDirection newDir = SortDirection.asc;
    if (_sortBy == columnId) {
      newDir = _sortDir == SortDirection.asc
          ? SortDirection.desc
          : SortDirection.asc;
    }

    setState(() {
      _sortBy = columnId;
      _sortDir = newDir;
    });

    widget.onSort?.call(columnId, newDir);
    _goToPage(1);
  }

  void _handleFilter(String columnId, String value) {
    setState(() {
      _filters[columnId] = value;
    });
    widget.onFilter?.call(columnId, value);
    _goToPage(1);
  }

  static bool _sameFilters(Map<String, String> a, Map<String, String> b) =>
      {...a.keys, ...b.keys}.every((id) => (a[id] ?? '') == (b[id] ?? ''));

  void _goToPage(int page) {
    final shown = widget.page ?? _keptPage;
    if (page != _keptPage) setState(() => _keptPage = page);
    if (page != shown) widget.onPageChanged?.call(page);
  }

  /// The page to show of this many rows, how many pages there are, and which
  /// rows are on it.
  ({int page, int total, int start, int end}) _pageOf(int rows) {
    final size = widget.pageSize;
    if (size == null || size >= rows) {
      return (page: 1, total: 1, start: 0, end: rows);
    }
    final total = (rows / size).ceil();
    final page = (widget.page ?? _keptPage).clamp(1, total);
    return (
      page: page,
      total: total,
      start: (page - 1) * size,
      end: math.min(page * size, rows),
    );
  }

  Set<Object> get _selectedIds => widget.selectedIds ?? _keptSelectedIds;

  /// What the row at [place] in the data is known by.
  Object _idOf(int place) =>
      widget.getRowKey?.call(widget.data[place]) ?? place;

  /// By what a row is known for the pointer and the focus. Without a key the
  /// widgets of a row stay where they are when the rows are sorted.
  Object _markOf(int index, int place) =>
      widget.getRowKey?.call(widget.data[place]) ?? index;

  void _select(Iterable<Object> ids, bool selected) {
    final next = selected
        ? {..._selectedIds, ...ids}
        : _selectedIds.difference(ids.toSet());
    if (widget.selectedIds == null) setState(() => _keptSelectedIds = next);
    widget.onSelectedIdsChanged?.call(next);
  }

  String _selectLabel(T row) {
    if (widget.selectRowLabel case final label?) return label(row);
    for (final column in widget.columns) {
      final text = column.accessor(row).trim();
      if (text.isNotEmpty) return 'Select $text';
    }
    return 'Select row';
  }

  /// The places in the data of the rows that the filters leave, as they are
  /// sorted.
  List<int> _filteredAndSortedPlaces() {
    final data = widget.data;
    var places = List.generate(data.length, (place) => place);

    for (final entry in _filters.entries) {
      final filterValue = entry.value;
      if (filterValue.isEmpty) continue;

      final col = widget.columns.firstWhere(
        (c) => c.id == entry.key,
        orElse: () => widget.columns.first,
      );
      if (col.id != entry.key) continue;

      final lowerFilter = filterValue.toLowerCase();
      places = [
        for (final place in places)
          if (col.accessor(data[place]).toLowerCase().contains(lowerFilter))
            place,
      ];
    }

    if (_sortBy != null) {
      final col = widget.columns.firstWhere(
        (c) => c.id == _sortBy,
        orElse: () => widget.columns.first,
      );
      if (col.id == _sortBy) {
        final rows = [for (final place in places) data[place]];
        places = [
          for (final index in col._order(rows, _sortDir)) places[index],
        ];
      }
    }

    return places;
  }

  @override
  Widget build(BuildContext context) {
    final theme = RefractionTheme.of(context).data;
    final style = correctedStyle(
      context,
      widget.style,
      (style) => style.of(widget.size),
    );
    final places = _filteredAndSortedPlaces();
    final shown = _pageOf(places.length);
    final rows = places.sublist(shown.start, shown.end);
    final ids = [for (final place in rows) _idOf(place)];
    final marks = [
      for (final (index, place) in rows.indexed) _markOf(index, place),
    ];
    final standIns = widget.loading && rows.isEmpty ? widget.loadingRows : 0;
    // A row that is gone does not say that the pointer or the focus left it.
    Object? stillThere(Object? mark) => marks.contains(mark) ? mark : null;
    _hoveredRow = stillThere(_hoveredRow);
    _pressedRow = stillThere(_pressedRow);
    _focusedRow = stillThere(_focusedRow);
    final selectedIds = _selectedIds;
    final hasFilterable = widget.columns.any((c) => c.filterable);
    final lineWidth = style?.borderWidth ?? theme.lineWidth;
    final headLine = Border(
      bottom: BorderSide(
        color: style?.headBorderColor ?? theme.colors.border,
        width: lineWidth,
      ),
    );
    final rowLine = Border(
      bottom: BorderSide(
        color: style?.borderColor ?? theme.colors.borderSubtle,
        width: lineWidth,
      ),
    );
    // With rows, the first one draws the line under the head at its top.
    final bare = rows.isEmpty && standIns == 0;
    Widget headRoom(Widget cell) => Padding(
      padding: EdgeInsets.only(bottom: bare ? lineWidth : 0),
      child: cell,
    );
    Border? body(int index, int length) {
      final below = index == length - 1 ? null : rowLine.bottom;
      if (index != 0) return below == null ? null : rowLine;
      return Border(top: headLine.bottom, bottom: below ?? BorderSide.none);
    }

    final hovered =
        style?.hoverBackground ?? theme.colors.muted.withValues(alpha: 0.5);
    final pressed = style?.pressedBackground ?? theme.colors.muted;
    final selected = style?.selectedBackground ?? theme.colors.muted;
    final ring = Border.all(
      color: style?.focusRingColor ?? theme.colors.ring,
      width: theme.focusRingWidth,
    );

    // The column of the boxes asks for no width, so it stays as narrow as them.
    final asked = widget.selectable ? const {0: 0.0} : const <int, double>{};
    final count = widget.columns.length + (widget.selectable ? 1 : 0);

    final table = NamedTable(
      label: widget.semanticLabel,
      columnWidths: {
        for (var i = 0; i < count; i++) i: BrowserColumnWidth(i, asked: asked),
      },
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        TableRow(
          decoration: BoxDecoration(
            color: style?.headBackground,
            border: hasFilterable || !bare ? null : headLine,
          ),
          children: [
            if (widget.selectable)
              hasFilterable
                  ? _buildSelectAllCell(theme, style, ids)
                  : headRoom(_buildSelectAllCell(theme, style, ids)),
            for (final col in widget.columns)
              if (hasFilterable)
                Semantics(
                  role: SemanticsRole.columnHeader,
                  child: _buildHeaderCell(theme, style, col),
                )
              else
                headRoom(
                  Semantics(
                    role: SemanticsRole.columnHeader,
                    child: _buildHeaderCell(theme, style, col),
                  ),
                ),
          ],
        ),
        if (hasFilterable)
          TableRow(
            decoration: BoxDecoration(
              color: style?.headBackground,
              border: bare ? headLine : null,
            ),
            children: [
              if (widget.selectable) const SizedBox.shrink(),
              for (final col in widget.columns)
                headRoom(_buildFilterCell(theme, style, col)),
            ],
          ),
        for (final (index, place) in rows.indexed)
          TableRow(
            key: widget.getRowKey == null ? null : ValueKey(ids[index]),
            decoration: BoxDecoration(
              color: _pressedRow == marks[index]
                  ? pressed
                  : widget.selectable && selectedIds.contains(ids[index])
                  ? selected
                  : _hoveredRow == marks[index]
                  ? hovered
                  : Colors.transparent,
              border: _focusedRow == marks[index] && theme.focusRingWidth > 0
                  ? ring
                  : body(index, rows.length),
            ),
            children: [
              if (widget.selectable)
                _hoverCell(
                  marks[index],
                  betweenLines(
                    lineWidth,
                    first: index == 0,
                    last: index == rows.length - 1,
                    _faded(
                      style,
                      _buildSelectCell(
                        theme,
                        style,
                        label: _selectLabel(widget.data[place]),
                        selected: selectedIds.contains(ids[index]),
                        onChanged: (value) => _select([ids[index]], value),
                      ),
                    ),
                  ),
                ),
              for (final (column, col) in widget.columns.indexed)
                _hoverCell(
                  marks[index],
                  _rowAction(
                    marks[index],
                    widget.data[place],
                    first: column == 0,
                    selected: widget.selectable
                        ? selectedIds.contains(ids[index])
                        : null,
                    child: betweenLines(
                      lineWidth,
                      first: index == 0,
                      last: index == rows.length - 1,
                      _buildDataCell(theme, style, col, widget.data[place]),
                    ),
                  ),
                ),
            ],
          ),
        for (var index = 0; index < standIns; index++)
          TableRow(
            decoration: BoxDecoration(border: body(index, standIns)),
            children: [
              if (widget.selectable)
                betweenLines(
                  lineWidth,
                  first: index == 0,
                  last: index == standIns - 1,
                  _boxSpace(theme, style, const SizedBox.shrink()),
                ),
              for (final col in widget.columns)
                betweenLines(
                  lineWidth,
                  first: index == 0,
                  last: index == standIns - 1,
                  _buildStandInCell(theme, style, col),
                ),
            ],
          ),
      ],
    );

    final cellPadding = _cellPadding(theme, style);
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        KeyboardScrollRegion(
          horizontal: _scroll,
          ringColor: style?.focusRingColor,
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              controller: _scroll,
              scrollDirection: Axis.horizontal,
              child: AtLeastWide(width: constraints.maxWidth, child: table),
            ),
          ),
        ),
        if (rows.isEmpty && !widget.loading)
          Padding(
            padding:
                style?.emptyPadding ??
                cellPadding.copyWith(
                  top: theme.spacingXl + theme.spacingLg,
                  bottom: theme.spacingXl + theme.spacingLg,
                ),
            child: DefaultTextStyle(
              style: _bodyText(theme)
                  .copyWith(color: theme.colors.mutedForeground)
                  .merge(style?.emptyTextStyle),
              textAlign: TextAlign.center,
              child:
                  widget.emptyChild ??
                  Text(widget.emptyMessage, textAlign: TextAlign.center),
            ),
          ),
        if (widget.caption case final caption?)
          Padding(
            padding:
                style?.captionPadding ??
                cellPadding.copyWith(top: theme.spacingMd, bottom: 0),
            child: Text(
              caption,
              textAlign: (style?.captionAlign ?? RefractionTableAlign.center)
                  .textAlign,
              style: theme.resolvedTypography.caption
                  .copyWith(
                    color: theme.colors.mutedForeground,
                    height: tableSmallLeading,
                  )
                  .merge(style?.captionTextStyle),
            ),
          ),
        if (shown.total > 1)
          Container(
            decoration: BoxDecoration(border: Border(top: rowLine.bottom)),
            padding: cellPadding.copyWith(
              top: theme.spacingMd,
              bottom: theme.spacingMd,
            ),
            child: RefractionPagination(
              page: shown.page,
              totalPages: shown.total,
              onPageChanged: _goToPage,
            ),
          ),
      ],
    );
    return Semantics(
      container: widget.loading,
      explicitChildNodes: widget.loading,
      liveRegion: widget.loading ? needsLiveRegion(context) : null,
      label: widget.loading ? widget.loadingLabel : null,
      child: content,
    );
  }

  /// A cell that is as high as the row, so that the row has no gaps between its
  /// cells for the pointer.
  Widget _hoverCell(Object mark, Widget child) => TableCell(
    verticalAlignment: TableCellVerticalAlignment.intrinsicHeight,
    child: MouseRegion(
      onEnter: (_) => setState(() => _hoveredRow = mark),
      onExit: (_) {
        if (_hoveredRow == mark) setState(() => _hoveredRow = null);
      },
      child: child,
    ),
  );

  /// Makes a cell of a row do what a press on the row does.
  Widget _rowAction(
    Object mark,
    T row, {
    required bool first,
    required bool? selected,
    required Widget child,
  }) {
    final onRowTap = widget.onRowTap;
    if (onRowTap == null) return child;
    return _ActionCell(
      onTap: () => onRowTap(row),
      carriesFocus: first,
      selected: selected,
      onPressedChanged: (pressed) => setState(
        () => _pressedRow = pressed
            ? mark
            : _pressedRow == mark
            ? null
            : _pressedRow,
      ),
      onFocusShown: (shown) => setState(
        () => _focusedRow = shown
            ? mark
            : _focusedRow == mark
            ? null
            : _focusedRow,
      ),
      child: child,
    );
  }

  /// The room of a box that selects, which is as wide as the box, and more under
  /// a finger.
  Widget _boxSpace(
    RefractionThemeData theme,
    RefractionDataTableStyle? style,
    Widget child,
  ) {
    final least = TouchArea.byFinger(context) ? 44.0 : 0.0;
    return ConstrainedBox(
      constraints: BoxConstraints(minWidth: least, minHeight: least),
      child: Padding(
        padding: _cellPadding(theme, style),
        child: Center(widthFactor: 1, heightFactor: 1, child: child),
      ),
    );
  }

  /// A cell with a box, which takes a press anywhere in it. [selected] is null
  /// for a box that stands for rows of which only some are selected.
  Widget _buildSelectCell(
    RefractionThemeData theme,
    RefractionDataTableStyle? style, {
    required String label,
    required bool? selected,
    required ValueChanged<bool>? onChanged,
  }) => MouseRegion(
    cursor: onChanged == null ? MouseCursor.defer : SystemMouseCursors.click,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: onChanged == null ? null : () => onChanged(!(selected ?? false)),
      child: _boxSpace(
        theme,
        style,
        MergeSemantics(
          child: Semantics(
            label: label,
            child: RefractionCheckbox(
              value: selected ?? false,
              indeterminate: selected == null,
              disabled: onChanged == null,
              onChanged: onChanged == null
                  ? null
                  : (value) => onChanged(value ?? false),
            ),
          ),
        ),
      ),
    ),
  );

  /// The box in the header, for the rows that are shown.
  Widget _buildSelectAllCell(
    RefractionThemeData theme,
    RefractionDataTableStyle? style,
    List<Object> ids,
  ) {
    final count = ids.where(_selectedIds.contains).length;
    return Semantics(
      role: SemanticsRole.columnHeader,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: _headRoom(theme, style)),
        child: _buildSelectCell(
          theme,
          style,
          label: widget.selectAllLabel,
          selected: count == 0
              ? false
              : count == ids.length
              ? true
              : null,
          onChanged: ids.isEmpty ? null : (value) => _select(ids, value),
        ),
      ),
    );
  }

  double _headHeight(
    RefractionThemeData theme,
    RefractionDataTableStyle? style,
  ) =>
      style?.headHeight ??
      switch (widget.size) {
        RefractionDataTableSize.sm => theme.controlHeightSm,
        _ => theme.controlHeightMd,
      };

  /// The height of the header cells without the line under them. With a row
  /// of filters the line is under that row.
  double _headRoom(
    RefractionThemeData theme,
    RefractionDataTableStyle? style,
  ) =>
      _headHeight(theme, style) -
      (widget.columns.any((c) => c.filterable)
          ? 0
          : style?.borderWidth ?? theme.lineWidth);

  EdgeInsets _cellPadding(
    RefractionThemeData theme,
    RefractionDataTableStyle? style,
  ) =>
      style?.cellPadding ??
      switch (widget.size) {
        RefractionDataTableSize.sm => EdgeInsets.symmetric(
          horizontal: theme.spacingSm,
          vertical: theme.spacingXs,
        ),
        RefractionDataTableSize.md => EdgeInsets.symmetric(
          horizontal: theme.spacingMd,
          vertical: theme.spacingSm,
        ),
        RefractionDataTableSize.lg => EdgeInsets.symmetric(
          horizontal: theme.spacingLg,
          vertical: theme.spacingMd,
        ),
      };

  Widget _buildHeaderCell(
    RefractionThemeData theme,
    RefractionDataTableStyle? style,
    DataTableColumn<T> col,
  ) {
    final type = theme.resolvedTypography;
    final text = type.caption
        .copyWith(
          fontWeight: type.label.fontWeight,
          color: theme.colors.mutedForeground,
          height: tableSmallLeading,
        )
        .merge(style?.headTextStyle);
    final box = BoxConstraints(minHeight: _headRoom(theme, style));
    final padding = _cellPadding(
      theme,
      style,
    ).copyWith(top: theme.spacingXs, bottom: theme.spacingXs);

    Widget cell(Widget child) => ConstrainedBox(
      constraints: box,
      child: Padding(
        padding: padding,
        child: Align(
          alignment: col._align.alignment,
          heightFactor: 1,
          child: child,
        ),
      ),
    );

    Widget name(Color? color) => DefaultTextStyle(
      style: text.copyWith(color: color),
      textAlign: col._align.textAlign,
      child:
          col.headerCell?.call(context) ??
          Text(
            col.header,
            style: text.copyWith(color: color),
            textAlign: col._align.textAlign,
          ),
    );

    if (!col.sortable) return cell(name(text.color));
    final direction = _sortBy == col.id ? _sortDir : null;
    return _SortHeader(
      direction: direction,
      semanticValue: switch (direction) {
        null => null,
        final direction =>
          widget.sortLabel?.call(direction) ??
              switch (direction) {
                SortDirection.asc => 'sorted ascending',
                SortDirection.desc => 'sorted descending',
              },
      },
      alwaysShowsArrow: TouchArea.byFinger(context),
      onTap: () => _handleSort(col.id),
      ringColor: style?.focusRingColor ?? theme.colors.ring,
      builder: (active, arrow, ring) {
        final color = active
            ? style?.sortedForeground ?? theme.colors.foreground
            : text.color;
        final parts = [
          Flexible(child: name(color)),
          SizedBox(width: theme.spacingXs),
          arrow(color, (text.fontSize ?? type.caption.fontSize!) * 7 / 6),
        ];
        return cell(
          // Round the words and the arrow, not the whole cell.
          DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: ring ?? const BoxDecoration(),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              // The words of a column at the end stand over its figures, and
              // the arrow before them.
              children: col._align == RefractionTableAlign.end
                  ? parts.reversed.toList()
                  : parts,
            ),
          ),
        );
      },
    );
  }

  Widget _buildFilterCell(
    RefractionThemeData theme,
    RefractionDataTableStyle? style,
    DataTableColumn<T> col,
  ) {
    if (!col.filterable) return const SizedBox.shrink();

    final compact = RefractionInputStyle(
      height: theme.controlHeightSm,
      padding: EdgeInsets.symmetric(
        horizontal: theme.spacingSm,
        vertical: theme.spacingXs,
      ),
      textStyle: theme.resolvedTypography.caption,
    );
    return Padding(
      padding: _cellPadding(
        theme,
        style,
      ).copyWith(top: 0, bottom: theme.spacingSm),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 96),
        child: Semantics(
          label: widget.filterLabel?.call(col) ?? 'Filter ${col.header}',
          child: RefractionInput(
            controller: _filterControllers[col.id],
            placeholder: widget.filterPlaceholder,
            style: style?.filterStyle?.merge(compact) ?? compact,
            onChanged: (value) => _handleFilter(col.id, value),
          ),
        ),
      ),
    );
  }

  TextStyle _bodyText(RefractionThemeData theme) {
    final type = theme.resolvedTypography;
    return switch (widget.size) {
      RefractionDataTableSize.sm => type.caption.copyWith(
        height: tableSmallLeading,
      ),
      // The line of a label: 20 high at the size of the text.
      RefractionDataTableSize.md => type.body.copyWith(
        height: type.label.height,
      ),
      RefractionDataTableSize.lg => type.body.apply(fontSizeFactor: 8 / 7),
    };
  }

  TextStyle _cellText(
    RefractionThemeData theme,
    RefractionDataTableStyle? style,
    DataTableColumn<T> col,
  ) => _bodyText(theme)
      .copyWith(
        color: theme.colors.foreground,
        fontFeatures: col.numeric ? const [FontFeature.tabularFigures()] : null,
      )
      .merge(style?.textStyle);

  /// The room and the place of what a cell holds.
  Widget _cellBox(
    RefractionThemeData theme,
    RefractionDataTableStyle? style,
    DataTableColumn<T> col,
    Widget child,
  ) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: widget.onRowTap != null && TouchArea.byFinger(context)
            ? 44
            : 0,
      ),
      child: Padding(
        padding: _cellPadding(theme, style),
        child: Align(
          alignment: col._align.alignment,
          heightFactor: 1,
          child: child,
        ),
      ),
    );
  }

  /// Fades a cell that is about to be replaced.
  Widget _faded(RefractionDataTableStyle? style, Widget child) =>
      AnimatedOpacity(
        opacity: widget.loading ? style?.busyOpacity ?? 0.7 : 1,
        duration: motionOf(context),
        child: child,
      );

  Widget _buildDataCell(
    RefractionThemeData theme,
    RefractionDataTableStyle? style,
    DataTableColumn<T> col,
    T row,
  ) {
    final text = _cellText(theme, style, col);
    final cell = col.cell;
    return _faded(
      style,
      _cellBox(
        theme,
        style,
        col,
        cell == null
            ? Text(
                col.accessor(row),
                style: text,
                textAlign: col._align.textAlign,
                softWrap: !col.numeric,
              )
            : DefaultTextStyle(
                style: text,
                textAlign: col._align.textAlign,
                softWrap: !col.numeric,
                child: cell(context, row),
              ),
      ),
    );
  }

  /// A cell of a row that stands for one that is still loading.
  Widget _buildStandInCell(
    RefractionThemeData theme,
    RefractionDataTableStyle? style,
    DataTableColumn<T> col,
  ) {
    final text = _cellText(theme, style, col);
    final bar = MediaQuery.textScalerOf(
      context,
    ).scale((text.fontSize ?? theme.resolvedTypography.body.fontSize!) * 0.75);
    return ExcludeSemantics(
      child: _cellBox(
        theme,
        style,
        col,
        Stack(
          alignment: col._align.alignment,
          children: [
            // Makes the row as high as one with text.
            Text('\u00a0', style: text),
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 24, maxWidth: 160),
              child: FractionallySizedBox(
                widthFactor: 2 / 3,
                child: RefractionSkeleton(
                  shape: SkeletonShape.text,
                  height: bar,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A cell of a row that acts as one button. One cell of the row carries its
/// focus and its name for a screen reader; the others only take the pointer.
class _ActionCell extends StatefulWidget {
  final VoidCallback onTap;
  final bool carriesFocus;

  /// Whether the row is selected; null in a table where none can be.
  final bool? selected;
  final ValueChanged<bool> onPressedChanged;

  /// Told when the keyboard's focus ring is to be shown and hidden.
  final ValueChanged<bool> onFocusShown;
  final Widget child;

  const _ActionCell({
    required this.onTap,
    required this.carriesFocus,
    required this.selected,
    required this.onPressedChanged,
    required this.onFocusShown,
    required this.child,
  });

  @override
  State<_ActionCell> createState() => _ActionCellState();
}

class _ActionCellState extends State<_ActionCell> with PressReport {
  @override
  ValueChanged<bool> get onPressedChanged => widget.onPressedChanged;

  @override
  Widget build(BuildContext context) {
    final area = MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: !widget.carriesFocus,
        onTap: widget.onTap,
        onTapDown: (_) => reportPress(true),
        onTapUp: (_) => reportPress(false),
        onTapCancel: () => reportPress(false),
        child: widget.child,
      ),
    );
    if (!widget.carriesFocus) return area;
    return Semantics(
      container: true,
      button: true,
      enabled: true,
      selected: widget.selected,
      child: FocusableActionDetector(
        mouseCursor: MouseCursor.defer,
        onShowFocusHighlight: widget.onFocusShown,
        actions: pressActions(widget.onTap),
        child: area,
      ),
    );
  }
}

/// Draws the arrow in a color and a size.
typedef _Arrow = Widget Function(Color? color, double size);

/// A header that sorts. Its arrow keeps its room while another column is
/// sorted, so that sorting does not move the header.
class _SortHeader extends StatefulWidget {
  /// Which way the column is sorted, if it is.
  final SortDirection? direction;

  /// What a screen reader says of the [direction].
  final String? semanticValue;

  /// Whether the arrow is always there, faint, to say that the header sorts:
  /// where there is no pointer to bring it out.
  final bool alwaysShowsArrow;
  final VoidCallback onTap;
  final Color ringColor;

  /// Draws the header. `active` is true while the column is sorted, and under
  /// the pointer; `ring` is that of the keyboard's focus.
  final Widget Function(bool active, _Arrow arrow, BoxDecoration? ring) builder;

  const _SortHeader({
    required this.direction,
    required this.semanticValue,
    required this.alwaysShowsArrow,
    required this.onTap,
    required this.ringColor,
    required this.builder,
  });

  @override
  State<_SortHeader> createState() => _SortHeaderState();
}

class _SortHeaderState extends State<_SortHeader> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final theme = RefractionTheme.of(context).data;
    final duration = motionOf(context);
    final sorted = widget.direction != null;
    final ring =
        _focused &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    return Semantics(
      // A node of its own, a button inside the column header.
      container: true,
      button: true,
      value: widget.semanticValue,
      child: InkWell(
        onTap: widget.onTap,
        onHover: (value) => setState(() => _hovered = value),
        onFocusChange: (value) => setState(() => _focused = value),
        splashFactory: NoSplash.splashFactory,
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        child: widget.builder(
          sorted || _hovered,
          (color, size) => AnimatedOpacity(
            opacity: sorted
                ? 1
                : _hovered || ring || widget.alwaysShowsArrow
                ? 0.6
                : 0,
            duration: duration,
            child: AnimatedRotation(
              turns: widget.direction == SortDirection.desc ? 0.5 : 0,
              duration: duration,
              curve: theme.motionCurve,
              child: RefractionIcon(
                RefractionIcons.sortAscending,
                size: size,
                color: color,
              ),
            ),
          ),
          focusRing(
            shown: ring,
            color: widget.ringColor,
            width: theme.focusRingWidth,
            borderRadius: BorderRadius.circular(
              math.max(0, theme.radiusSm - 2),
            ),
          ),
        ),
      ),
    );
  }
}
