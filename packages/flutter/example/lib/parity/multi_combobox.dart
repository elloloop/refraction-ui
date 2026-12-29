import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _ada = RefractionMultiComboboxOption(value: 'ada', label: 'Ada Lovelace');
const _grace = RefractionMultiComboboxOption(
  value: 'grace',
  label: 'Grace Hopper',
);
const _katherine = RefractionMultiComboboxOption(
  value: 'katherine',
  label: 'Katherine Johnson',
);
const _margaret = RefractionMultiComboboxOption(
  value: 'margaret',
  label: 'Margaret Hamilton',
);
const _long = RefractionMultiComboboxOption(
  value: 'long',
  label:
      'Augusta Ada King, Countess of Lovelace and author of the first programme',
);
const _people = [
  _ada,
  _grace,
  _katherine,
  _margaret,
  RefractionMultiComboboxOption(
    value: 'annie',
    label: 'Annie Easley',
    disabled: true,
  ),
  RefractionMultiComboboxOption(value: 'radia', label: 'Radia Perlman'),
  _long,
];

void _nothing(List<RefractionMultiComboboxOption> value) {}

Widget _pick(
  String label, {
  List<RefractionMultiComboboxOption> options = _people,
  List<RefractionMultiComboboxOption>? chosen,
  bool invalid = false,
  bool enabled = true,
  bool loading = false,
  int? max,
  RefractionMultiComboboxOption? Function(String)? onCreate,
}) => RefractionMultiCombobox(
  options: options,
  semanticLabel: label,
  placeholder: 'Add people',
  initialValue: chosen,
  invalid: invalid,
  enabled: enabled,
  loading: loading,
  max: max,
  onCreate: onCreate,
  onChanged: _nothing,
);

Widget _column(List<Widget> children) =>
    SizedBox(width: 320, child: Column(spacing: 16, children: children));

final Map<String, WidgetBuilder> examples = {
  'states': (_) => _column([
    _pick('Reviewers'),
    _pick('Authors', chosen: [_ada, _grace]),
    _pick('Invalid', invalid: true),
    _pick('Disabled', chosen: [_ada], enabled: false),
  ]),
  'wrapped': (_) => _column([
    _pick('Team', chosen: [_ada, _grace, _katherine, _margaret]),
    _pick('Long', chosen: [_long]),
  ]),
  'full': (_) => _column([
    _pick('Pair', chosen: [_ada, _grace], max: 2),
  ]),
  'loading': (_) =>
      _column([_pick('Searching', options: const [], loading: true)]),
  'create': (_) => _column([
    _pick(
      'Guests',
      onCreate: (query) =>
          RefractionMultiComboboxOption(value: query, label: query),
    ),
  ]),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _column([
      _pick('Authors', chosen: [_ada, _grace]),
    ]),
  ),
};
