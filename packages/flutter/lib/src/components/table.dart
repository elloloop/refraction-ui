import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../internal/at_least_wide.dart';
import '../internal/keyboard_scroll_region.dart';
import '../internal/theme_measures.dart';
import '../theme/refraction_component_style.dart';
import '../theme/refraction_theme.dart';
import '../theme/refraction_theme_data.dart';

/// How much room every cell of a [RefractionTable] has.
enum RefractionTableDensity {
  /// Header at least 32 pixels, cells padded 8 by 6.
  compact,

  /// Header at least 36 pixels, cells padded 12 by 10.
  standard,
}

/// How the header of a [RefractionTable] looks.
enum RefractionTableHeadTone {
  /// Small quiet text.
  standard,

  /// Smaller, spaced capitals.
  eyebrow,
}

/// Where the content of a column, or the caption, sits.
enum RefractionTableAlign {
  /// The start of the reading direction.
  start(AlignmentDirectional.centerStart, TextAlign.start),

  /// The middle.
  center(AlignmentDirectional.center, TextAlign.center),

  /// The end of the reading direction.
  end(AlignmentDirectional.centerEnd, TextAlign.end);

  const RefractionTableAlign(this.alignment, this.textAlign);

  /// Where the content sits in its cell.
  final AlignmentDirectional alignment;

  /// How the lines of a text sit under each other.
  final TextAlign textAlign;
}

/// The look of a [RefractionTable], down to the pixel.
///
/// What a field leaves out comes from the theme's tokens. [densities] and
/// [headTones] correct single densities and header looks; a header look wins
/// over a density, and both win over the fields beside them.
class RefractionTableStyle
    extends RefractionComponentStyle<RefractionTableStyle> {
  /// The text of the cells, on top of the theme's.
  final TextStyle? textStyle;

  /// The room around the content of a cell. The header takes its left and
  /// right.
  final EdgeInsets? cellPadding;

  /// The lines under the header and between the rows.
  final Color? borderColor;

  /// The width of the lines.
  final double? borderWidth;

  /// The fill of a row that is [RefractionTableRow.selected].
  final Color? selectedBackground;

  /// The outline while the table scrolls sideways and has the keyboard's
  /// focus.
  final Color? focusRingColor;

  /// The fill of the header.
  final Color? headBackground;

  /// The text of the header, on top of the theme's.
  final TextStyle? headTextStyle;

  /// The least height of the header.
  final double? headHeight;

  /// The text of the caption, on top of the theme's.
  final TextStyle? captionTextStyle;

  /// The room around the caption.
  final EdgeInsetsGeometry? captionPadding;

  /// Where the caption sits. Defaults to [RefractionTableAlign.center].
  final RefractionTableAlign? captionAlign;

  /// Corrections for single densities.
  final Map<RefractionTableDensity, RefractionTableStyle> densities;

  /// Corrections for single header looks.
  final Map<RefractionTableHeadTone, RefractionTableStyle> headTones;

  /// Creates a style. Everything is optional.
  const RefractionTableStyle({
    this.textStyle,
    this.cellPadding,
    this.borderColor,
    this.borderWidth,
    this.selectedBackground,
    this.focusRingColor,
    this.headBackground,
    this.headTextStyle,
    this.headHeight,
    this.captionTextStyle,
    this.captionPadding,
    this.captionAlign,
    this.densities = const {},
    this.headTones = const {},
  });

  @override
  RefractionTableStyle merge(RefractionTableStyle? other) {
    if (other == null) return this;
    return RefractionTableStyle(
      textStyle: other.textStyle?.merge(textStyle) ?? textStyle,
      cellPadding: cellPadding ?? other.cellPadding,
      borderColor: borderColor ?? other.borderColor,
      borderWidth: borderWidth ?? other.borderWidth,
      selectedBackground: selectedBackground ?? other.selectedBackground,
      focusRingColor: focusRingColor ?? other.focusRingColor,
      headBackground: headBackground ?? other.headBackground,
      headTextStyle: other.headTextStyle?.merge(headTextStyle) ?? headTextStyle,
      headHeight: headHeight ?? other.headHeight,
      captionTextStyle:
          other.captionTextStyle?.merge(captionTextStyle) ?? captionTextStyle,
      captionPadding: captionPadding ?? other.captionPadding,
      captionAlign: captionAlign ?? other.captionAlign,
      densities: densities.isEmpty ? other.densities : densities,
      headTones: headTones.isEmpty ? other.headTones : headTones,
    );
  }

  /// The style of one table: the corrections of its header look and density,
  /// then the fields that hold for every table.
  RefractionTableStyle of(
    RefractionTableDensity density,
    RefractionTableHeadTone headTone,
  ) {
    final base = densities[density]?.merge(this) ?? this;
    return headTones[headTone]?.merge(base) ?? base;
  }

  static RefractionTableStyle? _resolve(
    BuildContext context,
    RefractionTable table,
  ) {
    final themed = RefractionTheme.of(context).data
        .componentStyle<RefractionTableStyle>()
        ?.of(table.density, table.headTone);
    return table.style?.of(table.density, table.headTone).merge(themed) ??
        themed;
  }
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

  /// Whether the row is one of those chosen: it is filled, and a screen reader
  /// says [RefractionTable.selectedLabel] with each cell. What chooses it, such
  /// as a checkbox, is a cell.
  final bool selected;

  /// Called when the row is pressed. A keyboard and a screen reader need the
  /// same thing on a button in one of the cells.
  final VoidCallback? onTap;

  /// Creates a row.
  const RefractionTableRow({
    this.key,
    required this.cells,
    this.selected = false,
    this.onTap,
  });
}

/// A table whose cells can hold any widget, such as a badge or a button.
///
/// Columns share the width as a browser shares it between the columns of a
/// table: in proportion to what they hold. Text wraps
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

  /// A line under the table, in the middle unless the style's
  /// [RefractionTableStyle.captionAlign] puts it elsewhere.
  final String? caption;

  /// Names the table for a screen reader, in place of [caption].
  final String? semanticLabel;

  /// What a screen reader says with each cell of a selected row.
  final String selectedLabel;

  /// The look of this one table, before the theme's own table style.
  final RefractionTableStyle? style;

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
    this.selectedLabel = 'Selected',
    this.style,
  });

  @override
  State<RefractionTable> createState() => _RefractionTableState();
}

/// The space between the capitals of an eyebrow head, in text sizes.
const _eyebrowTracking = 0.05;

class _RefractionTableState extends State<RefractionTable> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  EdgeInsets _padding(RefractionThemeData theme, RefractionTableStyle? style) =>
      style?.cellPadding ??
      switch (widget.density) {
        RefractionTableDensity.compact => EdgeInsets.symmetric(
          horizontal: theme.spacingSm,
          vertical: theme.spacingXs * 1.5,
        ),
        RefractionTableDensity.standard => EdgeInsets.symmetric(
          horizontal: theme.spacingMd,
          vertical: theme.spacingXs * 2.5,
        ),
      };

  Widget _head(
    RefractionThemeData theme,
    RefractionTableStyle? style,
    RefractionTableColumn column,
  ) {
    final type = theme.resolvedTypography;
    final eyebrow = widget.headTone == RefractionTableHeadTone.eyebrow;
    final text =
        (eyebrow
                ? type.kicker.copyWith(
                    letterSpacing: type.kicker.fontSize! * _eyebrowTracking,
                  )
                : type.caption.copyWith(fontWeight: type.label.fontWeight))
            .copyWith(
              color: theme.colors.mutedForeground,
              height: tableSmallLeading,
            )
            .merge(style?.headTextStyle);
    final height =
        style?.headHeight ??
        switch (widget.density) {
          RefractionTableDensity.compact => theme.controlHeightSm,
          RefractionTableDensity.standard => theme.rowHeight,
        };
    final cell = Semantics(
      role: SemanticsRole.columnHeader,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: height),
        child: Padding(
          padding: _padding(
            theme,
            style,
          ).copyWith(top: theme.spacingXs, bottom: theme.spacingXs),
          child: Align(
            alignment: column.align.alignment,
            heightFactor: 1,
            child: DefaultTextStyle(
              style: text,
              textAlign: column.align.textAlign,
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
    return cell;
  }

  Widget _cell(
    RefractionThemeData theme,
    RefractionTableStyle? style,
    RefractionTableColumn column,
    Widget child, {
    required bool selected,
    required VoidCallback? onTap,
  }) {
    // A value, which the web build keeps: it drops the selected state of a cell.
    final cell = Semantics(
      value: selected ? widget.selectedLabel : null,
      child: Padding(
        padding: _padding(theme, style),
        child: Align(
          alignment: column.align.alignment,
          heightFactor: 1,
          child: DefaultTextStyle(
            style: theme.resolvedTypography.body
                .copyWith(
                  color: theme.colors.foreground,
                  // The line of a label: 20 high at the size of the text.
                  height: theme.resolvedTypography.label.height,
                  fontFeatures: column.numeric
                      ? const [FontFeature.tabularFigures()]
                      : null,
                )
                .merge(style?.textStyle),
            textAlign: column.align.textAlign,
            softWrap: !column.numeric,
            child: child,
          ),
        ),
      ),
    );
    return onTap == null
        ? cell
        : GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: cell,
          );
  }

  BoxDecoration? _rowLook({
    Color? fill,
    BorderSide? above,
    BorderSide? below,
  }) => fill == null && above == null && below == null
      ? null
      : BoxDecoration(
          color: fill,
          border: above == null && below == null
              ? null
              : Border(
                  top: above ?? BorderSide.none,
                  bottom: below ?? BorderSide.none,
                ),
        );

  Widget _table(RefractionThemeData theme, RefractionTableStyle? style) {
    final line = BorderSide(
      color: style?.borderColor ?? theme.colors.borderSubtle,
      width: style?.borderWidth ?? theme.lineWidth,
    );
    final asked = <int, double>{
      for (final (i, column) in widget.columns.indexed)
        if (column.width case FixedColumnWidth(:final value)) i: value,
    };
    return NamedTable(
      label: widget.semanticLabel ?? widget.caption,
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      defaultColumnWidth: const FlexColumnWidth(),
      columnWidths: {
        for (final (i, column) in widget.columns.indexed)
          if (column.width case final width?
              when widget.fixed || width is! FixedColumnWidth)
            i: width
          else if (!widget.fixed)
            i: BrowserColumnWidth(i, asked: asked),
      },
      children: [
        TableRow(
          decoration: BoxDecoration(
            color: style?.headBackground ?? theme.colors.surfaceSubtle,
            // With rows, the first one draws this line at its top.
            border: widget.rows.isEmpty ? Border(bottom: line) : null,
          ),
          children: [
            for (final c in widget.columns)
              widget.rows.isEmpty
                  ? Padding(
                      padding: EdgeInsets.only(bottom: line.width),
                      child: _head(theme, style, c),
                    )
                  : _head(theme, style, c),
          ],
        ),
        for (final (i, row) in widget.rows.indexed)
          TableRow(
            key: row.key,
            decoration: _rowLook(
              fill: row.selected
                  ? style?.selectedBackground ?? theme.colors.muted
                  : null,
              above: i == 0 ? line : null,
              below: i == widget.rows.length - 1 ? null : line,
            ),
            children: [
              for (final (j, column) in widget.columns.indexed)
                betweenLines(
                  line.width,
                  first: i == 0,
                  last: i == widget.rows.length - 1,
                  _cell(
                    theme,
                    style,
                    column,
                    row.cells[j],
                    selected: row.selected,
                    onTap: row.onTap,
                  ),
                ),
            ],
          ),
      ],
    );
  }

  Widget _scrolling(Widget table, Color? ring) => KeyboardScrollRegion(
    horizontal: _scroll,
    ringColor: ring,
    child: LayoutBuilder(
      builder: (context, constraints) => Scrollbar(
        controller: _scroll,
        child: SingleChildScrollView(
          controller: _scroll,
          scrollDirection: Axis.horizontal,
          child: AtLeastWide(width: constraints.maxWidth, child: table),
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
    final style = RefractionTableStyle._resolve(context, widget);
    final table = _table(theme, style);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          widget.fixed ? table : _scrolling(table, style?.focusRingColor),
          if (widget.caption case final caption?)
            Padding(
              padding:
                  style?.captionPadding ??
                  _padding(
                    theme,
                    style,
                  ).copyWith(top: theme.spacingMd, bottom: 0),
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
        ],
      ),
    );
  }
}
