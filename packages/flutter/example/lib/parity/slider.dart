import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

Widget _column(List<Widget> children) => SizedBox(
  width: 320,
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: children,
  ),
);

Widget _slider(
  String? name,
  double value, {
  double step = 1,
  bool disabled = false,
}) => RefractionSlider(
  semanticLabel: name,
  initialValue: value,
  min: 0,
  max: 100,
  step: step,
  disabled: disabled,
);

Widget _ends(String low, String high) => Row(
  mainAxisAlignment: MainAxisAlignment.spaceBetween,
  children: [
    for (final word in [low, high])
      Text(word, style: const TextStyle(fontSize: 14, height: 20 / 14)),
  ],
);

final Map<String, WidgetBuilder> examples = {
  'basic': (_) => _column([_slider('Volume', 40), _ends('Quiet', 'Loud')]),
  'ends': (_) => _column([
    _slider('Lowest', 0),
    _slider('Highest', 100),
    _ends('None', 'All'),
  ]),
  'stepped': (_) =>
      _column([_slider('Quarters', 50, step: 25), _ends('None', 'All')]),
  'disabled': (_) =>
      _column([_slider('Locked', 60, disabled: true), _ends('Quiet', 'Loud')]),
  'field': (_) => _column([
    RefractionField(
      label: 'Brightness',
      hint: 'How bright the screen is.',
      child: _slider(null, 70),
    ),
    _ends('Dim', 'Bright'),
  ]),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _column([_slider('עוצמה', 30), _ends('שקט', 'חזק')]),
  ),
};
