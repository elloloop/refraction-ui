import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

const _columns = [
  RefractionTableColumn(label: 'Name'),
  RefractionTableColumn(label: 'Status'),
  RefractionTableColumn(
    label: 'Score',
    numeric: true,
    align: RefractionTableAlign.end,
  ),
];

const _rows = [
  RefractionTableRow(
    cells: [
      Text('Ada Lovelace'),
      RefractionBadge(child: Text('Active')),
      Text('98'),
    ],
  ),
  RefractionTableRow(
    cells: [
      Text('Alan Turing'),
      RefractionBadge(child: Text('Away')),
      Text('87'),
    ],
  ),
];

@widgetbook.UseCase(name: 'People', type: RefractionTable)
Widget defaultTable(BuildContext context) => const SizedBox(
  width: 360,
  child: RefractionTable(
    columns: _columns,
    rows: _rows,
    caption: 'Scores this week',
  ),
);

@widgetbook.UseCase(name: 'Compact with small capitals', type: RefractionTable)
Widget compactTable(BuildContext context) => const SizedBox(
  width: 360,
  child: RefractionTable(
    columns: _columns,
    rows: _rows,
    density: RefractionTableDensity.compact,
    headTone: RefractionTableHeadTone.eyebrow,
  ),
);
