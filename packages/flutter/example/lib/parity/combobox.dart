import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _cities = [
  RefractionComboboxItem(value: 'amsterdam', label: 'Amsterdam'),
  RefractionComboboxItem(value: 'barcelona', label: 'Barcelona'),
  RefractionComboboxItem(value: 'copenhagen', label: 'Copenhagen'),
  RefractionComboboxItem(value: 'dublin', label: 'Dublin'),
  RefractionComboboxItem(value: 'edinburgh', label: 'Edinburgh'),
  RefractionComboboxItem(value: 'florence', label: 'Florence'),
  RefractionComboboxItem(value: 'geneva', label: 'Geneva', disabled: true),
  RefractionComboboxItem(value: 'helsinki', label: 'Helsinki'),
  RefractionComboboxItem(value: 'lisbon', label: 'Lisbon'),
  RefractionComboboxItem(value: 'prague', label: 'Prague'),
  RefractionComboboxItem(value: 'stockholm', label: 'Stockholm'),
  RefractionComboboxItem(
    value: 'long',
    label: 'Llanfair on the northern shore of the long winding river',
  ),
];

void _nothing(String? value) {}

Widget _city(
  String label, {
  String? chosen,
  bool invalid = false,
  bool disabled = false,
  RefractionComboboxSize size = RefractionComboboxSize.defaultSize,
}) => RefractionCombobox<String>(
  items: _cities,
  semanticLabel: label,
  placeholder: 'Choose a city',
  initialValue: chosen,
  invalid: invalid,
  disabled: disabled,
  size: size,
  onChanged: _nothing,
);

Widget _typed(
  String label, {
  String? chosen,
  bool invalid = false,
  bool disabled = false,
}) => RefractionCombobox<String>.field(
  items: _cities,
  semanticLabel: label,
  placeholder: 'Search cities…',
  initialValue: chosen,
  invalid: invalid,
  disabled: disabled,
  onChanged: _nothing,
);

Widget _column(List<Widget> children) =>
    SizedBox(width: 240, child: Column(spacing: 16, children: children));

final Map<String, WidgetBuilder> examples = {
  'states': (_) => _column([
    _city('City'),
    _city('Home', chosen: 'dublin'),
    _city('Long', chosen: 'long'),
    _city('Invalid', invalid: true),
    _city('Disabled', chosen: 'dublin', disabled: true),
  ]),
  'sizes': (_) => _column([
    _city('Small', chosen: 'lisbon', size: RefractionComboboxSize.sm),
    _city('Default', chosen: 'lisbon'),
    _city('Large', chosen: 'lisbon', size: RefractionComboboxSize.lg),
  ]),
  'field': (_) => _column([
    _typed('Destination'),
    _typed('Origin', chosen: 'prague'),
    _typed('Wrong', invalid: true),
    _typed('Closed', chosen: 'prague', disabled: true),
  ]),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _column([
      _city('City'),
      _city('Home', chosen: 'dublin'),
      _typed('Origin', chosen: 'prague'),
    ]),
  ),
};
