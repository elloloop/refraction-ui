import 'dart:async';

import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

import 'icons.dart';

const _groups = [
  RefractionCommandDialogGroup(
    heading: 'Pages',
    scope: 'pages',
    items: [
      RefractionCommandDialogItem(
        id: 'dashboard',
        label: 'Dashboard',
        description: 'Numbers for this week',
        icon: PlusIcon(),
      ),
      RefractionCommandDialogItem(
        id: 'projects',
        label: 'Projects',
        icon: MailIcon(),
      ),
      RefractionCommandDialogItem(id: 'settings', label: 'Settings'),
    ],
  ),
  RefractionCommandDialogGroup(
    heading: 'People',
    scope: 'people',
    items: [
      RefractionCommandDialogItem(
        id: 'ada',
        label: 'Ada Lovelace',
        description: 'Analysis team',
      ),
      RefractionCommandDialogItem(
        id: 'grace',
        label: 'Grace Hopper',
        description: 'Away until Friday',
        disabled: true,
      ),
    ],
  ),
];

final _long = [
  RefractionCommandDialogGroup(
    heading:
        'Notes with a heading that goes on much further than one line of a narrow window can hold',
    items: [
      const RefractionCommandDialogItem(
        id: 'n',
        label:
            'Notes on the analytical engine, with every table and the whole of the second pass',
        description:
            'Last changed by Ada Lovelace on the third of March, after the meeting with the analysis team',
      ),
      for (var i = 0; i < 12; i++)
        RefractionCommandDialogItem(id: 'n$i', label: 'Note number ${i + 1}'),
    ],
  ),
];

List<RefractionCommandDialogGroup> _search(String query) {
  final q = query.trim().toLowerCase();
  return [
    for (final group in _groups)
      RefractionCommandDialogGroup(
        heading: group.heading,
        scope: group.scope,
        items: [
          for (final item in group.items)
            if ('${item.label} ${item.description ?? ''}'
                .toLowerCase()
                .contains(q))
              item,
        ],
      ),
  ];
}

class _Palette extends StatefulWidget {
  const _Palette(this.kind);

  final String kind;

  @override
  State<_Palette> createState() => _PaletteState();
}

class _PaletteState extends State<_Palette> {
  String _last = 'Nothing opened';

  FutureOr<List<RefractionCommandDialogGroup>> _onSearch(String query) {
    if (widget.kind == 'long') return _long;
    if (widget.kind == 'loading') {
      return query.isEmpty
          ? _groups
          : Completer<List<RefractionCommandDialogGroup>>().future;
    }
    if (widget.kind == 'error') {
      if (query.isEmpty) return _groups;
      throw StateError('The search failed');
    }
    return _search(query);
  }

  void _onSelected(RefractionCommandDialogItem item) =>
      setState(() => _last = 'Opened ${item.label}');

  List<RefractionCommandDialogFilter> get _filters => widget.kind == 'filters'
      ? const [
          RefractionCommandDialogFilter(id: 'pages', label: 'Pages'),
          RefractionCommandDialogFilter(id: 'people', label: 'People'),
        ]
      : const [];

  @override
  Widget build(BuildContext context) => RefractionCommandDialog(
    onSearch: _onSearch,
    onSelected: _onSelected,
    filters: _filters,
    child: Builder(
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          Text(_last),
          RefractionButton(
            variant: RefractionButtonVariant.outline,
            onPressed: () => RefractionCommandDialog.show(
              context,
              onSearch: _onSearch,
              onSelected: _onSelected,
              filters: _filters,
            ),
            child: const Text('Search'),
          ),
        ],
      ),
    ),
  );
}

final Map<String, WidgetBuilder> examples = {
  'grouped': (context) => const _Palette('grouped'),
  'filters': (context) => const _Palette('filters'),
  'loading': (context) => const _Palette('loading'),
  'error': (context) => const _Palette('error'),
  'long-text': (context) => const _Palette('long'),
};
