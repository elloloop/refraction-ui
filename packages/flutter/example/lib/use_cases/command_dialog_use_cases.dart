import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

const _people = [
  RefractionCommandDialogItem(
    id: 'ada',
    label: 'Ada Lovelace',
    description: 'Mathematician',
  ),
  RefractionCommandDialogItem(id: 'alan', label: 'Alan Turing'),
  RefractionCommandDialogItem(id: 'grace', label: 'Grace Hopper'),
];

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
