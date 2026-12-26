import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

const _people = [
  RefractionCommandDialogItem(
    id: 'ada',
    label: 'Ada Lovelace',
    description: 'Mathematician',
    icon: RefractionAvatar(fallbackText: 'AL', sizeName: RefractionAvatarSize.xs),
  ),
  RefractionCommandDialogItem(
    id: 'alan',
    label: 'Alan Turing',
    description: 'Research',
    icon: RefractionAvatar(fallbackText: 'AT', sizeName: RefractionAvatarSize.xs),
  ),
  RefractionCommandDialogItem(
    id: 'grace',
    label: 'Grace Hopper',
    description: 'Platform',
    icon: RefractionAvatar(fallbackText: 'GH', sizeName: RefractionAvatarSize.xs),
  ),
];
const _notes = RefractionCommandDialogItem(
  id: 'notes',
  label: 'Notes on the engine',
  scope: 'pages',
);

List<RefractionCommandDialogGroup> _find(String query) => [
  RefractionCommandDialogGroup(
    heading: 'People',
    scope: 'people',
    items: [
      for (final person in _people)
        if (person.label.toLowerCase().contains(query.toLowerCase())) person,
    ],
  ),
];

@widgetbook.UseCase(name: 'Default', type: RefractionCommandDialog)
Widget commandDialog(BuildContext context) => Builder(
  builder: (context) => RefractionButton(
    onPressed: () => RefractionCommandDialog.show(
      context,
      onSearch: _find,
      onSelected: (_) {},
      filters: const [
        RefractionCommandDialogFilter(id: 'people', label: 'People'),
      ],
    ),
    child: const Text('Search'),
  ),
);

@widgetbook.UseCase(name: 'Recent items', type: RefractionCommandDialog)
Widget recentCommandDialog(BuildContext context) => Builder(
  builder: (context) => RefractionButton(
    onPressed: () => RefractionCommandDialog.show(
      context,
      onSearch: _find,
      onSelected: (_) {},
      recentItems: const [_notes],
      filters: const [
        RefractionCommandDialogFilter(id: 'people', label: 'People'),
        RefractionCommandDialogFilter(id: 'pages', label: 'Pages'),
      ],
    ),
    child: const Text('Search'),
  ),
);

@widgetbook.UseCase(name: 'From a server', type: RefractionCommandDialog)
Widget serverCommandDialog(BuildContext context) => Builder(
  builder: (context) => RefractionButton(
    onPressed: () => RefractionCommandDialog.show(
      context,
      onSearch: (query) => Future.delayed(
        const Duration(milliseconds: 800),
        // "x" is a search that fails.
        () => query == 'x' ? throw StateError('no connection') : _find(query),
      ),
      onSelected: (_) {},
    ),
    child: const Text('Search a server'),
  ),
);
