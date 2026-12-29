import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

DateTime _june(int day, [int hours = 0, int minutes = 0]) =>
    DateTime(2026, 6, day, hours, minutes);
final _today = _june(10);

Widget _column(List<Widget> children) =>
    SizedBox(width: 280, child: Column(spacing: 16, children: children));

final Map<String, WidgetBuilder> examples = {
  'states': (_) => _column([
    RefractionDatePicker(semanticLabel: 'Due date', today: _today),
    RefractionDatePicker(
      semanticLabel: 'Chosen',
      today: _today,
      initialValue: _june(18),
    ),
    RefractionDatePicker(
      semanticLabel: 'Invalid',
      today: _today,
      invalid: true,
    ),
    RefractionDatePicker(
      semanticLabel: 'Read only',
      today: _today,
      initialValue: _june(18),
      readOnly: true,
    ),
    RefractionDatePicker(
      semanticLabel: 'Disabled',
      today: _today,
      initialValue: _june(18),
      enabled: false,
    ),
  ]),
  'single': (_) => _column([
    RefractionDatePicker(
      semanticLabel: 'Due date',
      today: _today,
      initialValue: _june(18),
    ),
  ]),
  'shortcuts': (_) => _column([
    RefractionDatePicker(
      semanticLabel: 'Due date',
      today: _today,
      minDate: _june(4),
      maxDate: _june(12),
      presets: RefractionDatePreset.defaults(),
    ),
  ]),
  'time': (_) => _column([
    RefractionDatePicker(
      semanticLabel: 'Starts',
      today: _today,
      initialValue: _june(18, 9, 30),
      showTime: true,
    ),
  ]),
  'typed': (_) => _column([
    RefractionDatePicker(
      semanticLabel: 'Due date',
      today: _today,
      minDate: _june(4),
      maxDate: _june(26),
    ),
  ]),
  'long': (_) => _column([
    RefractionDatePicker(
      semanticLabel: 'Due date',
      today: _today,
      initialValue: _june(18),
      formatDate: (_) => 'Thursday, the eighteenth of June 2026',
    ),
    RefractionDatePicker(
      semanticLabel: 'Start',
      today: _today,
      placeholder: 'Pick the day on which the work should be finished',
    ),
    RefractionDatePicker(
      semanticLabel: 'Written',
      today: _today,
      initialValue: _june(18),
      format: 'DD/MM/YYYY',
    ),
  ]),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _column([
      RefractionDatePicker(
        semanticLabel: 'Due date',
        today: _today,
        initialValue: _june(18),
      ),
    ]),
  ),
};
