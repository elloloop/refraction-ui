import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../internal/announce.dart';
import '../internal/at_least_wide.dart';
import '../internal/focus_ring.dart';
import '../internal/keyboard_scroll_region.dart';
import '../internal/natural_order.dart';
import '../internal/press_actions.dart';
import '../internal/press_look.dart';
import '../internal/pressable.dart' show PressReport;
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';
import 'input.dart';
import 'skeleton.dart';
import 'table.dart';

/// A column of a [RefractionDataTable].
class DataTableColumn<T> {
  /// The column's name in [RefractionDataTable.sortBy], the filters and the
  /// callbacks.
  final String id;

  /// The column's name in the header.
  final String header;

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

  /// [rows] in the order of this column. Rows that are equal stay as they were.
  List<T> _sorted(List<T> rows, SortDirection direction) {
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
    return [for (final index in order) rows[index]];
  }
}

enum SortDirection { asc, desc }

/// The look of a [RefractionDataTable], down to the pixel. What a field leaves
/// out comes from the theme's tokens.
class RefractionDataTableStyle
    extends RefractionComponentStyle<RefractionDataTableStyle> {
  /// The text of the cells, on top of the theme's.
  final TextStyle? textStyle;

  /// The room around the content of a cell. The header and the filters take
  /// its left and right.
  final EdgeInsets? cellPadding;

  /// The lines between the rows.
  final Color? borderColor;

  /// The width of the lines.
  final double? borderWidth;

  /// The fill of the row under the pointer.
  final Color? hoverBackground;

  /// The fill of a row with an action while it is held down.
  final Color? pressedBackground;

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

  /// The ring around the header or the row that has the keyboard's focus.
  final Color? focusRingColor;

  /// The look of the filters, before the theme's own input style.
  final RefractionInputStyle? filterStyle;

  /// The text shown when there are no rows, on top of the theme's.
  final TextStyle? emptyTextStyle;

  /// The room around the text shown when there are no rows.
  final EdgeInsetsGeometry? emptyPadding;

  /// Creates a style. Everything is optional.
  const RefractionDataTableStyle({
    this.textStyle,
    this.cellPadding,
    this.borderColor,
    this.borderWidth,
    this.hoverBackground,
    this.pressedBackground,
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
    );
  }
}

/// A table that sorts and filters its rows.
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
/// See also:
///
///  * [RefractionTable], a table of widgets that neither sorts nor filters.
class RefractionDataTable<T> extends StatefulWidget {
  /// The columns.
  final List<DataTableColumn<T>> columns;

  /// The rows, in the order they have while no column is sorted.
  final List<T> data;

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

  /// What a press on a row does, or Enter or Space while it has the focus.
  /// Each row is then one tab stop, which a screen reader calls by its first
  /// cell. A button in a cell keeps its own press.
  final void Function(T row)? onRowTap;

  /// Shown when there are no rows.
  final String emptyMessage;

  /// Whether rows are on their way. The header and the filters stay. Rows that
  /// are there already stay too, faded; without any, [loadingRows] rows of bars
  /// take their place.
  final bool loading;

  /// How many rows of bars stand in while there is no row yet.
  final int loadingRows;

  /// What a screen reader says while rows load.
  final String loadingLabel;

  /// What a screen reader calls the table, said when it takes the focus to be
  /// scrolled with the arrow keys. "Table" by default.
  final String semanticLabel;

  /// The look of this one table, before the theme's own data table style.
  final RefractionDataTableStyle? style;

  /// Creates a table.
  const RefractionDataTable({
    super.key,
    required this.columns,
    required this.data,
    this.sortBy,
    this.sortDir = SortDirection.asc,
    this.onSort,
    this.filters,
    this.onFilter,
    this.onRowTap,
    this.emptyMessage = 'No data available',
    this.loading = false,
    this.loadingRows = 5,
    this.loadingLabel = 'Loading…',
    this.semanticLabel = 'Table',
    this.style,
  });

  @override
  State<RefractionDataTable<T>> createState() => _RefractionDataTableState<T>();
}

class _RefractionDataTableState<T> extends State<RefractionDataTable<T>> {
  String? _sortBy;
  SortDirection _sortDir = SortDirection.asc;
  Map<String, String> _filters = {};
  late Map<String, TextEditingController> _filterControllers;
  int? _hoveredRowIndex;
  int? _pressedRowIndex;
  int? _focusedRowIndex;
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
  }

  void _handleFilter(String columnId, String value) {
    setState(() {
      _filters[columnId] = value;
    });
    widget.onFilter?.call(columnId, value);
  }

  List<T> _getFilteredAndSortedData() {
    List<T> result = List.from(widget.data);

    for (final entry in _filters.entries) {
      final filterValue = entry.value;
      if (filterValue.isEmpty) continue;

      final col = widget.columns.firstWhere(
        (c) => c.id == entry.key,
        orElse: () => widget.columns.first,
      );
      if (col.id != entry.key) continue;

      final lowerFilter = filterValue.toLowerCase();
      result = result.where((row) {
        final cellValue = col.accessor(row);
        return cellValue.toLowerCase().contains(lowerFilter);
      }).toList();
    }

    if (_sortBy != null) {
      final col = widget.columns.firstWhere(
        (c) => c.id == _sortBy,
        orElse: () => widget.columns.first,
      );
      if (col.id == _sortBy) result = col._sorted(result, _sortDir);
    }

    return result;
  }

  @override
  Widget build(BuildContext context) {
    final theme = RefractionTheme.of(context).data;
    final style = RefractionComponentStyle.resolve(context, widget.style);
    final sortedData = _getFilteredAndSortedData();
    final standIns = widget.loading && sortedData.isEmpty
        ? widget.loadingRows
        : 0;
    // A row that is gone does not say that the pointer or the focus left it.
    int? stillThere(int? index) =>
        index != null && index < sortedData.length ? index : null;
    _hoveredRowIndex = stillThere(_hoveredRowIndex);
    _pressedRowIndex = stillThere(_pressedRowIndex);
    _focusedRowIndex = stillThere(_focusedRowIndex);
    final hasFilterable = widget.columns.any((c) => c.filterable);
    final lineWidth = style?.borderWidth ?? theme.borderWidth;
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
    final hovered =
        style?.hoverBackground ?? theme.colors.muted.withValues(alpha: 0.5);
    final pressed =
        style?.pressedBackground ??
        PressLook.fill(hovered, theme.colors.foreground);
    final ring = Border.all(
      color: style?.focusRingColor ?? theme.colors.ring,
      width: theme.focusRingWidth,
    );

    final table = Table(
      // As wide as their content, and an equal share of what is left.
      defaultColumnWidth: const IntrinsicColumnWidth(flex: 1),
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        TableRow(
          decoration: BoxDecoration(
            color: style?.headBackground,
            border: hasFilterable ? null : headLine,
          ),
          children: [
            for (final col in widget.columns)
              _buildHeaderCell(theme, style, col),
          ],
        ),
        if (hasFilterable)
          TableRow(
            decoration: BoxDecoration(
              color: style?.headBackground,
              border: headLine,
            ),
            children: [
              for (final col in widget.columns)
                _buildFilterCell(theme, style, col),
            ],
          ),
        for (final (index, row) in sortedData.indexed)
          TableRow(
            decoration: BoxDecoration(
              color: _pressedRowIndex == index
                  ? pressed
                  : _hoveredRowIndex == index
                  ? hovered
                  : Colors.transparent,
              border: _focusedRowIndex == index && theme.focusRingWidth > 0
                  ? ring
                  : index == sortedData.length - 1
                  ? null
                  : rowLine,
            ),
            children: [
              for (final (column, col) in widget.columns.indexed)
                // As high as the row, so that the row has no gaps between its
                // cells for the pointer.
                TableCell(
                  verticalAlignment: TableCellVerticalAlignment.intrinsicHeight,
                  child: MouseRegion(
                    onEnter: (_) => setState(() => _hoveredRowIndex = index),
                    onExit: (_) {
                      if (_hoveredRowIndex == index) {
                        setState(() => _hoveredRowIndex = null);
                      }
                    },
                    child: _rowAction(
                      index,
                      row,
                      first: column == 0,
                      child: _buildDataCell(theme, style, col, row),
                    ),
                  ),
                ),
            ],
          ),
        for (var index = 0; index < standIns; index++)
          TableRow(
            decoration: BoxDecoration(
              border: index == standIns - 1 ? null : rowLine,
            ),
            children: [
              for (final col in widget.columns)
                _buildStandInCell(theme, style, col),
            ],
          ),
      ],
    );

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        KeyboardScrollRegion(
          horizontal: _scroll,
          semanticLabel: widget.semanticLabel,
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              controller: _scroll,
              scrollDirection: Axis.horizontal,
              child: AtLeastWide(width: constraints.maxWidth, child: table),
            ),
          ),
        ),
        if (sortedData.isEmpty && !widget.loading)
          Padding(
            padding:
                style?.emptyPadding ??
                EdgeInsets.symmetric(
                  horizontal: theme.spacingLg,
                  vertical: theme.spacingXl + theme.spacingLg,
                ),
            child: Text(
              widget.emptyMessage,
              textAlign: TextAlign.center,
              style: theme.resolvedTypography.body
                  .copyWith(color: theme.colors.mutedForeground)
                  .merge(style?.emptyTextStyle),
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

  /// Makes a cell of a row do what a press on the row does.
  Widget _rowAction(
    int index,
    T row, {
    required bool first,
    required Widget child,
  }) {
    final onRowTap = widget.onRowTap;
    if (onRowTap == null) return child;
    return _ActionCell(
      onTap: () => onRowTap(row),
      carriesFocus: first,
      onPressedChanged: (pressed) => setState(
        () => _pressedRowIndex = pressed
            ? index
            : _pressedRowIndex == index
            ? null
            : _pressedRowIndex,
      ),
      onFocusShown: (shown) => setState(
        () => _focusedRowIndex = shown
            ? index
            : _focusedRowIndex == index
            ? null
            : _focusedRowIndex,
      ),
      child: child,
    );
  }

  EdgeInsets _cellPadding(
    RefractionThemeData theme,
    RefractionDataTableStyle? style,
  ) =>
      style?.cellPadding ??
      EdgeInsets.symmetric(
        horizontal: theme.spacingMd,
        vertical: theme.spacingSm,
      );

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
        )
        .merge(style?.headTextStyle);
    final box = BoxConstraints(
      minHeight: style?.headHeight ?? theme.controlHeightMd + theme.spacingXs,
    );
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

    if (!col.sortable) {
      return cell(
        Text(col.header, style: text, textAlign: col._align.textAlign),
      );
    }
    return _SortHeader(
      direction: _sortBy == col.id ? _sortDir : null,
      onTap: () => _handleSort(col.id),
      ringColor: style?.focusRingColor ?? theme.colors.ring,
      builder: (active, arrow) {
        final color = active
            ? style?.sortedForeground ?? theme.colors.foreground
            : text.color;
        final parts = [
          Flexible(
            child: Text(
              col.header,
              style: text.copyWith(color: color),
              textAlign: col._align.textAlign,
            ),
          ),
          SizedBox(width: theme.spacingXs),
          arrow(color, (text.fontSize ?? type.caption.fontSize!) * 7 / 6),
        ];
        return cell(
          Row(
            mainAxisSize: MainAxisSize.min,
            // The words of a column at the end stand over its figures, and the
            // arrow before them.
            children: col._align == RefractionTableAlign.end
                ? parts.reversed.toList()
                : parts,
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
          label: 'Filter ${col.header}',
          child: RefractionInput(
            controller: _filterControllers[col.id],
            placeholder: 'Filter...',
            style: style?.filterStyle?.merge(compact) ?? compact,
            onChanged: (value) => _handleFilter(col.id, value),
          ),
        ),
      ),
    );
  }

  TextStyle _cellText(
    RefractionThemeData theme,
    RefractionDataTableStyle? style,
    DataTableColumn<T> col,
  ) => theme.resolvedTypography.body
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
    final touch = switch (Theme.of(context).platform) {
      TargetPlatform.android || TargetPlatform.iOS => true,
      _ => false,
    };
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: touch && widget.onRowTap != null ? 44 : 0,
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

  Widget _buildDataCell(
    RefractionThemeData theme,
    RefractionDataTableStyle? style,
    DataTableColumn<T> col,
    T row,
  ) {
    final text = _cellText(theme, style, col);
    final cell = col.cell;
    return AnimatedOpacity(
      opacity: widget.loading ? style?.busyOpacity ?? 0.7 : 1,
      duration: motionOf(context),
      child: _cellBox(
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
              constraints: const BoxConstraints(maxWidth: 240),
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
  final ValueChanged<bool> onPressedChanged;

  /// Told when the keyboard's focus ring is to be shown and hidden.
  final ValueChanged<bool> onFocusShown;
  final Widget child;

  const _ActionCell({
    required this.onTap,
    required this.carriesFocus,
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
  final VoidCallback onTap;
  final Color ringColor;

  /// Draws the header. `active` is true while the column is sorted, and under
  /// the pointer.
  final Widget Function(bool active, _Arrow arrow) builder;

  const _SortHeader({
    required this.direction,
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
      button: true,
      child: InkWell(
        onTap: widget.onTap,
        onHover: (value) => setState(() => _hovered = value),
        onFocusChange: (value) => setState(() => _focused = value),
        splashFactory: NoSplash.splashFactory,
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(theme.radiusSm),
            border: ring
                ? Border.all(
                    color: widget.ringColor,
                    width: theme.focusRingWidth,
                  )
                : null,
          ),
          child: widget.builder(
            sorted || _hovered,
            (color, size) => AnimatedOpacity(
              opacity: sorted
                  ? 1
                  : _hovered || ring
                  ? 0.6
                  : 0,
              duration: duration,
              child: AnimatedRotation(
                turns: widget.direction == SortDirection.desc ? 0.5 : 0,
                duration: duration,
                curve: theme.motionCurve,
                child: Icon(Icons.arrow_upward, size: size, color: color),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
