import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// The line of the small text of a table, in the head and the caption, in text
/// sizes: 16 high at 12.
const tableSmallLeading = 4 / 3;

/// Keeps room in a body cell for the lines of its row. A browser gives a line
/// room of its own; a table here paints it over the row.
///
/// The line under the head stands at the top of the [first] row, which is where
/// a browser paints it. The first row keeps room for that one, a row in between
/// for the line under it, and the [last] row has none under it.
Widget betweenLines(
  double line,
  Widget cell, {
  required bool first,
  required bool last,
}) => Padding(
  padding: EdgeInsets.only(
    top: first ? line : 0,
    bottom: first || last ? 0 : line,
  ),
  child: cell,
);

/// Gives its child [width], or the least the child can be drawn in if that is
/// more. This is how a browser sizes a table: wrap first, then scroll.
///
/// For the package's own tables, inside a view that scrolls sideways.
class AtLeastWide extends SingleChildRenderObjectWidget {
  final double width;

  const AtLeastWide({super.key, required this.width, required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderAtLeastWide(width);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderProxyBox renderObject,
  ) {
    (renderObject as _RenderAtLeastWide).width = width;
  }
}

class _RenderAtLeastWide extends RenderProxyBox {
  _RenderAtLeastWide(this._width);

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

/// A column as wide as a browser makes it in a table laid out automatically.
///
/// With room to spare, every column gets a share in proportion to the width of
/// its longest line. With less than that, each gets the least it can be drawn
/// in and then a share of the rest in proportion to what it still lacks. A
/// browser weighs the columns against each other, so each one reads them all.
class BrowserColumnWidth extends TableColumnWidth {
  /// The column this width is given to.
  final int column;

  /// The widths that columns ask for, by column.
  final Map<int, double> asked;

  /// The width of column [column].
  const BrowserColumnWidth(this.column, {this.asked = const {}});

  double _widest(Iterable<RenderBox> cells, double Function(RenderBox) of) =>
      cells.fold(0, (width, cell) => math.max(width, of(cell)));

  @override
  double maxIntrinsicWidth(Iterable<RenderBox> cells, double containerWidth) {
    final table = cells.firstOrNull?.parent as RenderTable?;
    if (table == null) return asked[column] ?? 0;
    final least = <double>[];
    final most = <double>[];
    for (var x = 0; x < table.columns; x++) {
      final cells = table.column(x);
      final narrowest = _widest(
        cells,
        (cell) => cell.getMinIntrinsicWidth(double.infinity),
      );
      final own = asked[x];
      least.add(own == null ? narrowest : math.max(own, narrowest));
      most.add(
        own == null
            ? _widest(
                cells,
                (cell) => cell.getMaxIntrinsicWidth(double.infinity),
              )
            : least.last,
      );
    }
    if (!containerWidth.isFinite) return most[column];
    final leastSum = least.fold(0.0, (sum, width) => sum + width);
    final mostSum = most.fold(0.0, (sum, width) => sum + width);
    if (containerWidth <= leastSum) return least[column];
    if (containerWidth < mostSum) {
      return least[column] +
          (containerWidth - leastSum) *
              (most[column] - least[column]) /
              (mostSum - leastSum);
    }
    // Room to spare goes to the columns that asked for no width of their own,
    // or to all of them when every one did.
    final open = [
      for (var x = 0; x < table.columns; x++)
        if (!asked.containsKey(x)) x,
    ];
    if (open.isNotEmpty && !open.contains(column)) return most[column];
    final sharing = open.isEmpty
        ? List.generate(table.columns, (x) => x)
        : open;
    final weight = sharing.fold(0.0, (sum, x) => sum + most[x]);
    return most[column] +
        (containerWidth - mostSum) *
            (weight == 0 ? 1 / sharing.length : most[column] / weight);
  }

  @override
  double minIntrinsicWidth(Iterable<RenderBox> cells, double containerWidth) {
    final narrowest = _widest(
      cells,
      (cell) => cell.getMinIntrinsicWidth(double.infinity),
    );
    return math.max(asked[column] ?? 0, narrowest);
  }
}

/// A [Table] whose own node in the accessibility tree has a name. A screen
/// reader lists tables by it, and a [Semantics] around a [Table] does not reach
/// that node.
class NamedTable extends Table {
  /// The name, if the table has one.
  final String? label;

  /// Creates a table named [label].
  NamedTable({
    super.key,
    required this.label,
    super.children,
    super.columnWidths,
    super.defaultColumnWidth,
    super.defaultVerticalAlignment,
  });

  @override
  RenderTable createRenderObject(BuildContext context) {
    final table = _RenderNamedTable(
      columns: children.firstOrNull?.children.length ?? 0,
      rows: children.length,
      textDirection: Directionality.of(context),
    );
    updateRenderObject(context, table);
    return table;
  }

  @override
  void updateRenderObject(BuildContext context, RenderTable renderObject) {
    super.updateRenderObject(context, renderObject);
    (renderObject as _RenderNamedTable).label = label;
  }
}

class _RenderNamedTable extends RenderTable {
  _RenderNamedTable({super.columns, super.rows, required super.textDirection});

  String? _label;

  set label(String? value) {
    if (value == _label) return;
    _label = value;
    markNeedsSemanticsUpdate();
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    if (_label case final label?) {
      config
        ..label = label
        ..textDirection = textDirection;
    }
  }
}

/// Gives its child all the width there is, as a browser does a block. Where
/// there is no end to it, as in a row, the child is as wide as what it holds.
class FillWidth extends SingleChildRenderObjectWidget {
  const FillWidth({super.key, required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderFillWidth();
}

class _RenderFillWidth extends RenderProxyBox {
  BoxConstraints _filled(BoxConstraints constraints) =>
      constraints.hasBoundedWidth
      ? constraints.tighten(width: constraints.maxWidth)
      : constraints;

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      child!.getDryLayout(_filled(constraints));

  @override
  void performLayout() {
    child!.layout(_filled(constraints), parentUsesSize: true);
    size = child!.size;
  }
}
