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
    initialValue: [_people.first],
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

@widgetbook.UseCase(name: 'States', type: RefractionMultiCombobox)
Widget multiComboboxStates(BuildContext context) => SizedBox(
  width: 360,
  child: Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      const RefractionMultiCombobox(
        semanticLabel: 'Reviewers',
        placeholder: 'Add people',
        options: _people,
        invalid: true,
      ),
      RefractionMultiCombobox(
        semanticLabel: 'Reviewers',
        options: _people,
        initialValue: _people.sublist(0, 2),
        enabled: false,
      ),
      // The text goes on beside the last name while there is room.
      const RefractionMultiCombobox(
        semanticLabel: 'Reviewers',
        options: _people,
        initialValue: _people,
      ),
    ],
  ),
);
