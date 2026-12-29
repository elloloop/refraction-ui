import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

Widget _column(List<Widget> children) => SizedBox(
  width: 320,
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 16,
    children: children,
  ),
);

const List<RefractionSwatchOption<String>> _colours = [
  RefractionSwatchOption(
    value: 'teal',
    label: 'Teal',
    color: Color(0xFF0F766E),
  ),
  RefractionSwatchOption(
    value: 'amber',
    label: 'Amber',
    color: Color(0xFFF59E0B),
  ),
  RefractionSwatchOption(
    value: 'rose',
    label: 'Rose',
    color: Color(0xFFE11D48),
  ),
  RefractionSwatchOption(
    value: 'violet',
    label: 'Violet',
    color: Color(0xFF7C3AED),
  ),
];

const List<RefractionSwatchOption<String>> _edges = [
  RefractionSwatchOption(
    value: 'white',
    label: 'White',
    color: Color(0xFFFFFFFF),
  ),
  RefractionSwatchOption(
    value: 'yellow',
    label: 'Yellow',
    color: Color(0xFFFDE047),
  ),
  RefractionSwatchOption(
    value: 'grey',
    label: 'Grey',
    color: Color(0xFF808080),
  ),
  RefractionSwatchOption(
    value: 'black',
    label: 'Black',
    color: Color(0xFF000000),
  ),
];

final List<RefractionSwatchOption<String>> _many = [
  for (var index = 0; index < 12; index++)
    RefractionSwatchOption(
      value: 'shade${index + 1}',
      label: 'Shade ${index + 1}',
      color: _colours[index % _colours.length].color,
    ),
];

class _Picker extends StatefulWidget {
  const _Picker({
    required this.start,
    this.options = _colours,
    this.disabled = false,
    this.name = 'Colour',
  });

  final String start;
  final List<RefractionSwatchOption<String>> options;
  final bool disabled;
  final String name;

  @override
  State<_Picker> createState() => _PickerState();
}

class _PickerState extends State<_Picker> {
  late String _value = widget.start;

  @override
  Widget build(BuildContext context) => RefractionSwatchPicker<String>(
    label: widget.name,
    options: widget.options,
    value: _value,
    onChanged: (next) => setState(() => _value = next),
    disabled: widget.disabled,
  );
}

final Map<String, WidgetBuilder> examples = {
  'basic': (_) => _column(const [_Picker(start: 'teal')]),
  'edges': (_) => _column(const [
    _Picker(name: 'White chosen', start: 'white', options: _edges),
    _Picker(name: 'Yellow chosen', start: 'yellow', options: _edges),
    _Picker(name: 'Grey chosen', start: 'grey', options: _edges),
    _Picker(name: 'Black chosen', start: 'black', options: _edges),
  ]),
  'unknown': (_) => _column(const [_Picker(start: 'none')]),
  'disabled': (_) => _column(const [_Picker(start: 'rose', disabled: true)]),
  'many': (_) => _column([_Picker(start: 'shade2', options: _many)]),
  'field': (_) => const SizedBox(
    width: 320,
    child: RefractionField(
      label: 'Label colour',
      hint: 'Shown on every card.',
      child: _Picker(start: 'amber'),
    ),
  ),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _column(const [_Picker(start: 'teal', name: 'צבע')]),
  ),
};
