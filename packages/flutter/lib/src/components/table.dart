import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';

/// How much room every cell of a [RefractionTable] has.
enum RefractionTableDensity {
  /// Header at least 32 pixels, cells padded 8 by 6.
  compact(32, EdgeInsets.symmetric(horizontal: 8, vertical: 6)),

  /// Header at least 36 pixels, cells padded 12 by 10.
  standard(36, EdgeInsets.symmetric(horizontal: 12, vertical: 10));

  const RefractionTableDensity(this._headerHeight, this._padding);

  final double _headerHeight;
  final EdgeInsets _padding;
}

/// How the header of a [RefractionTable] looks.
enum RefractionTableHeadTone {
  /// Small quiet text.
  standard,

  /// Smaller, spaced capitals.
  eyebrow,
}

/// Where the content of a column sits.
enum RefractionTableAlign {
  /// The start of the reading direction.
  start(AlignmentDirectional.centerStart, TextAlign.start),

  /// The middle.
  center(AlignmentDirectional.center, TextAlign.center),

  /// The end of the reading direction.
  end(AlignmentDirectional.centerEnd, TextAlign.end);

  const RefractionTableAlign(this._alignment, this._textAlign);

  final AlignmentDirectional _alignment;
  final TextAlign _textAlign;
}

/// One column of a [RefractionTable].
@immutable
class RefractionTableColumn {
  /// The column's name, shown in the header.
  final String label;

  /// Shown in the header in place of [label], such as a checkbox.
  final Widget? header;

  /// Where the header and the cells sit.
  final RefractionTableAlign align;

  /// For numbers: figures of one width, never wrapped.
  final bool numeric;

  /// The column's width. By default it follows its content, or shares the
  /// width with the others in a [RefractionTable.fixed] table.
  final TableColumnWidth? width;

  /// Creates a column.
  const RefractionTableColumn({
    required this.label,
    this.header,
    this.align = RefractionTableAlign.start,
    this.numeric = false,
    this.width,
  });
}

/// One row of a [RefractionTable].
@immutable
class RefractionTableRow {
  /// Keeps the state of the row's cells when rows move.
  final LocalKey? key;

  /// One widget per column. Text takes the table's style. A cell cannot be a
  /// [LayoutBuilder], because the columns are sized from their content.
  final List<Widget> cells;

  /// Creates a row.
  const RefractionTableRow({this.key, required this.cells});
}

/// A table whose cells can hold any widget, such as a badge or a button.
///
/// Columns are as wide as their content and share what is left. Text wraps
/// before the table scrolls sideways; while it can scroll, it takes focus and
/// the left and right arrow keys move it.
///
/// ```dart
/// RefractionTable(
///   columns: const [
///     RefractionTableColumn(label: 'Name'),
///     RefractionTableColumn(
///       label: 'Score',
///       numeric: true,
///       align: RefractionTableAlign.end,
///     ),
///   ],
///   rows: const [
///     RefractionTableRow(cells: [Text('Ada Lovelace'), Text('98')]),
///   ],
/// )
/// ```
///
/// See also:
///
///  * [RefractionDataTable], a table of strings that sorts and filters.
class RefractionTable extends StatefulWidget {
  /// The columns.
  final List<RefractionTableColumn> columns;

  /// The rows, all built at once.
  final List<RefractionTableRow> rows;

  /// How much room every cell has.
  final RefractionTableDensity density;

  /// How the header looks.
  final RefractionTableHeadTone headTone;

  /// Fits the columns to the width, whatever they hold, and never scrolls.
  final bool fixed;

  /// A line under the table.
  final String? caption;

  /// Names the table for a screen reader.
  final String? semanticLabel;

  /// Creates a table.
  const RefractionTable({
    super.key,
    required this.columns,
    required this.rows,
    this.density = RefractionTableDensity.standard,
    this.headTone = RefractionTableHeadTone.standard,
    this.fixed = false,
    this.caption,
    this.semanticLabel,
  });

  @override
  State<RefractionTable> createState() => _RefractionTableState();
}

class _RefractionTableState extends State<RefractionTable> {
  static const double _step = 48;

  final _scroll = ScrollController();
  late final _focusNode = FocusNode(debugLabel: 'RefractionTable')
    ..addListener(() => setState(() {}));
  bool _scrolls = false;

  @override
  void dispose() {
    _scroll.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  bool _onMetrics(ScrollMetricsNotification notification) {
    final scrolls = notification.metrics.maxScrollExtent > 0;
    if (scrolls != _scrolls) setState(() => _scrolls = scrolls);
    return false;
  }

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent || !node.hasPrimaryFocus) {
      return KeyEventResult.ignored;
    }
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final direction = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowRight => rtl ? -1 : 1,
      LogicalKeyboardKey.arrowLeft => rtl ? 1 : -1,
      _ => 0,
    };
    if (direction == 0) return KeyEventResult.ignored;
    _scroll.jumpTo(
      (_scroll.offset + direction * _step).clamp(
        0,
        _scroll.position.maxScrollExtent,
      ),
    );
    return KeyEventResult.handled;
  }

  Widget _head(RefractionThemeData theme, RefractionTableColumn column) {
    final eyebrow = widget.headTone == RefractionTableHeadTone.eyebrow;
    final style = theme.textStyle.copyWith(
      color: theme.colors.mutedForeground,
      fontSize: eyebrow ? 11 : 12,
      fontWeight: eyebrow ? FontWeight.w600 : FontWeight.w500,
      letterSpacing: eyebrow ? 0.55 : null,
    );
    return Semantics(
      role: SemanticsRole.columnHeader,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: widget.density._headerHeight),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: widget.density._padding.left,
            vertical: 4,
          ),
          child: Align(
            alignment: column.align._alignment,
            heightFactor: 1,
            child: DefaultTextStyle(
              style: style,
              textAlign: column.align._textAlign,
              child:
                  column.header ??
                  Text(
                    eyebrow ? column.label.toUpperCase() : column.label,
                    // Some screen readers spell capitals out.
                    semanticsLabel: column.label,
                  ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _cell(
    RefractionThemeData theme,
    RefractionTableColumn column,
    Widget child,
  ) => Padding(
    padding: widget.density._padding,
    child: Align(
      alignment: column.align._alignment,
      heightFactor: 1,
      child: DefaultTextStyle(
        style: theme.textStyle.copyWith(
          color: theme.colors.foreground,
          fontSize: 14,
          fontFeatures: column.numeric
              ? const [FontFeature.tabularFigures()]
              : null,
        ),
        textAlign: column.align._textAlign,
        softWrap: !column.numeric,
        child: child,
      ),
    ),
  );

  Widget _table(RefractionThemeData theme) {
    final line = BorderSide(color: theme.colors.borderSubtle);
    return Table(
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      defaultColumnWidth: widget.fixed
          ? const FlexColumnWidth()
          : const IntrinsicColumnWidth(flex: 1),
      columnWidths: {
        for (final (i, column) in widget.columns.indexed) i: ?column.width,
      },
      children: [
        TableRow(
          decoration: BoxDecoration(
            color: theme.colors.surfaceSubtle,
            border: Border(bottom: line),
          ),
          children: [for (final c in widget.columns) _head(theme, c)],
        ),
        for (final (i, row) in widget.rows.indexed)
          TableRow(
            key: row.key,
            decoration: i == widget.rows.length - 1
                ? null
                : BoxDecoration(border: Border(bottom: line)),
            children: [
              for (final (j, column) in widget.columns.indexed)
                _cell(theme, column, row.cells[j]),
            ],
          ),
      ],
    );
  }

  Widget _scrolling(RefractionThemeData theme) =>
      NotificationListener<ScrollMetricsNotification>(
        onNotification: _onMetrics,
        child: Focus(
          focusNode: _focusNode,
          canRequestFocus: _scrolls,
          skipTraversal: !_scrolls,
          onKeyEvent: _onKeyEvent,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              border: _focusNode.hasPrimaryFocus
                  ? Border.all(color: theme.colors.ring, width: 2)
                  : null,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) => Scrollbar(
                controller: _scroll,
                child: SingleChildScrollView(
                  controller: _scroll,
                  scrollDirection: Axis.horizontal,
                  child: _AtLeast(
                    width: constraints.maxWidth,
                    child: _table(theme),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    assert(
      widget.rows.every((row) => row.cells.length == widget.columns.length),
      'every row needs one cell per column',
    );
    final theme = context.refractionTheme;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.semanticLabel,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          widget.fixed ? _table(theme) : _scrolling(theme),
          if (widget.caption case final caption?)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                caption,
                textAlign: TextAlign.center,
                style: theme.textStyle.copyWith(
                  color: theme.colors.mutedForeground,
                  fontSize: 12,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Gives its child [width], or the least the child can be drawn in if that is
/// more. This is how a browser sizes a table: wrap first, then scroll.
class _AtLeast extends SingleChildRenderObjectWidget {
  final double width;

  const _AtLeast({required this.width, required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderAtLeast(width);

  @override
  void updateRenderObject(BuildContext context, _RenderAtLeast renderObject) {
    renderObject.width = width;
  }
}

class _RenderAtLeast extends RenderProxyBox {
  _RenderAtLeast(this._width);

  double _width;

  set width(double value) {
    if (value == _width) return;
    _width = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final width = math.max(
      _width,
      child!.getMinIntrinsicWidth(double.infinity),
    );
    child!.layout(BoxConstraints.tightFor(width: width), parentUsesSize: true);
    size = constraints.constrain(child!.size);
  }
}
