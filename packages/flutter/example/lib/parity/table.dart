import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _people = [
  ('Ada Lovelace', 'Active', '1,240.00'),
  ('Grace Hopper', 'Invited', '86.50'),
  ('Alan Turing', 'Active', '12,004.75'),
  ('Katherine Johnson', 'Paused', '0.00'),
];

Widget _table({
  List<(String, String, String)> rows = _people,
  String? caption,
  RefractionTableDensity density = RefractionTableDensity.standard,
  RefractionTableHeadTone headTone = RefractionTableHeadTone.standard,
}) => RefractionTable(
  caption: caption,
  density: density,
  headTone: headTone,
  columns: const [
    RefractionTableColumn(label: 'Name'),
    RefractionTableColumn(label: 'Status', align: RefractionTableAlign.center),
    RefractionTableColumn(
      label: 'Balance',
      align: RefractionTableAlign.end,
      numeric: true,
    ),
  ],
  rows: [
    for (final (name, status, balance) in rows)
      RefractionTableRow(
        selected: name == 'Alan Turing',
        cells: [Text(name), Text(status), Text(balance)],
      ),
  ],
);

final Map<String, WidgetBuilder> examples = {
  'basic': (_) => _table(caption: 'Balances at the end of March'),
  'compact': (_) => _table(
    density: RefractionTableDensity.compact,
    headTone: RefractionTableHeadTone.eyebrow,
  ),
  'wide': (_) => RefractionTable(
    columns: [
      for (final name in const [
        'Name',
        'Email address',
        'Team',
        'Location',
        'Started',
        'Last seen',
      ])
        RefractionTableColumn(label: name),
    ],
    rows: const [
      RefractionTableRow(
        cells: [
          Text('Ada Lovelace'),
          Text('ada.lovelace@example.com'),
          Text('Analytical engines'),
          Text('London'),
          Text('4 January 2024'),
          Text('Yesterday'),
        ],
      ),
    ],
  ),
  'fixed': (_) => const RefractionTable(
    fixed: true,
    columns: [
      RefractionTableColumn(label: 'Title'),
      RefractionTableColumn(label: 'Summary'),
    ],
    rows: [
      RefractionTableRow(
        cells: [
          Text(
            'Notes on the analytical engine and what it might one day compose',
          ),
          Text(
            'A long summary that has to wrap over several lines because each column takes half of the width.',
          ),
        ],
      ),
      RefractionTableRow(cells: [Text('Compilers'), Text('Short.')]),
    ],
  ),
  'empty': (_) => _table(rows: const [], caption: 'No balances yet'),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _table(caption: 'Balances at the end of March'),
  ),
};
