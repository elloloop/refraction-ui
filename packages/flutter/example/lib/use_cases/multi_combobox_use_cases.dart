import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

const _people = [
  RefractionMultiComboboxOption(value: 'ada', label: 'Ada Lovelace'),
  RefractionMultiComboboxOption(value: 'alan', label: 'Alan Turing'),
  RefractionMultiComboboxOption(value: 'grace', label: 'Grace Hopper'),
];

@widgetbook.UseCase(name: 'People', type: RefractionMultiCombobox)
Widget defaultMultiCombobox(BuildContext context) => SizedBox(
  width: 360,
  child: RefractionMultiCombobox(
    semanticLabel: 'Reviewers',
    placeholder: 'Add people',
    options: _people,
    defaultValue: [_people.first],
    onCreate: (query) =>
        RefractionMultiComboboxOption(value: query, label: query),
  ),
);

@widgetbook.UseCase(name: 'At most two', type: RefractionMultiCombobox)
Widget limitedMultiCombobox(BuildContext context) => const SizedBox(
  width: 360,
  child: RefractionMultiCombobox(
    semanticLabel: 'Reviewers',
    options: _people,
    max: 2,
  ),
);
