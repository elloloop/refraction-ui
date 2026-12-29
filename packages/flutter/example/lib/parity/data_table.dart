import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

typedef _Person = ({String name, String role, int score});

const List<_Person> _people = [
  (name: 'Grace Hopper', role: 'Admiral', score: 98),
  (name: 'Ada Lovelace', role: 'Analyst', score: 120),
  (name: 'Alan Turing', role: 'Researcher', score: 87),
  (name: 'Katherine Johnson', role: 'Mathematician', score: 105),
  (name: 'Barbara Liskov', role: 'Professor', score: 9),
];

List<DataTableColumn<_Person>> _columns({bool filterable = false}) => [
  DataTableColumn(
    id: 'name',
    header: 'Name',
    accessor: (p) => p.name,
    sortable: true,
    filterable: filterable,
  ),
  DataTableColumn(
    id: 'role',
    header: 'Role',
    accessor: (p) => p.role,
    sortable: true,
    filterable: filterable,
  ),
  DataTableColumn(
    id: 'score',
    header: 'Score',
    accessor: (p) => '${p.score}',
    sortable: true,
    numeric: true,
  ),
];

Widget _column(List<Widget> children) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  spacing: 24,
  children: children,
);

Widget _table({
  List<_Person>? data,
  bool filterable = false,
  bool selectable = false,
  bool loading = false,
  int loadingRows = 5,
  int? pageSize,
  String? caption,
  String? emptyMessage,
  RefractionDataTableSize size = RefractionDataTableSize.md,
  String? sortBy,
  SortDirection sortDir = SortDirection.asc,
  Set<Object> selected = const {},
  void Function(_Person)? onRowTap,
}) => RefractionDataTable<_Person>(
  columns: _columns(filterable: filterable),
  data: data ?? _people.sublist(0, 4),
  getRowKey: (p) => p.name,
  selectable: selectable,
  initialSelectedIds: selected,
  loading: loading,
  loadingRows: loadingRows,
  pageSize: pageSize,
  caption: caption,
  emptyMessage: emptyMessage ?? 'No data available',
  size: size,
  sortBy: sortBy,
  sortDir: sortDir,
  onRowTap: onRowTap,
);

final Map<String, WidgetBuilder> examples = {
  'sortable': (_) => _table(caption: 'Scores for this term'),
  'filterable': (_) => _table(filterable: true),
  'selectable': (_) =>
      _table(data: _people, selectable: true, pageSize: 3, onRowTap: (_) {}),
  'loading': (_) => _column([
    _table(data: const [], loading: true, loadingRows: 3),
    _table(data: _people.sublist(0, 2), loading: true),
  ]),
  'empty': (_) => _column([
    _table(data: const []),
    _table(
      data: const [],
      emptyMessage:
          'Nobody has joined yet. Invite a colleague to see their scores here.',
    ),
  ]),
  'sizes': (_) => _column([
    _table(
      size: RefractionDataTableSize.sm,
      data: _people.sublist(0, 2),
      sortBy: 'score',
      sortDir: SortDirection.desc,
    ),
    _table(size: RefractionDataTableSize.lg, data: _people.sublist(0, 2)),
  ]),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _table(
      selectable: true,
      selected: const {'Ada Lovelace'},
      sortBy: 'name',
    ),
  ),
};
