import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

void _nothing() {}

Widget _row(List<Widget> children) => Wrap(
  spacing: 12,
  runSpacing: 12,
  crossAxisAlignment: WrapCrossAlignment.center,
  children: children,
);

const _names = [
  'Design',
  'Research',
  'Ada Lovelace',
  'Grace Hopper',
  'Billing',
  'Mobile',
  'Alan Turing',
  'Search',
];

final Map<String, WidgetBuilder> examples = {
  'categories': (_) => _row([
    for (var category = 1; category <= 8; category++)
      RefractionColorChip(label: 'Category $category', dot: category),
  ]),
  'names': (_) =>
      _row([for (final name in _names) RefractionColorChip(label: name)]),
  'hints': (_) => _row(const [
    RefractionColorChip(label: 'Design', hint: '4 open'),
    RefractionColorChip(label: 'Mixed', dot: 2, wash: 5),
    RefractionColorChip(
      label: 'Research',
      hint: 'Ada Lovelace',
      onEdit: _nothing,
    ),
  ]),
  'editable': (_) => Padding(
    padding: const EdgeInsets.only(top: 64),
    child: _row(const [
      RefractionColorChip(label: 'Design', dot: 1, onEdit: _nothing),
      RefractionColorChip(
        label: 'Billing',
        dot: 4,
        onEdit: _nothing,
        editLabel: 'Change the Billing colour',
      ),
      RefractionColorChip(
        label: 'Search',
        dot: 6,
        onEdit: _nothing,
        editTooltip: 'Rename or recolour',
      ),
    ]),
  ),
  'long': (_) => const SizedBox(
    width: 240,
    child: RefractionColorChip(
      label: 'Everything that Grace Hopper wants to see before the release',
      hint: '12 open',
      onEdit: _nothing,
    ),
  ),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: SizedBox(
      width: double.infinity,
      child: _row(const [
        RefractionColorChip(label: 'Design', hint: '4 open'),
        RefractionColorChip(label: 'Billing', onEdit: _nothing),
      ]),
    ),
  ),
};
