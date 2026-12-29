import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

void _nothing(TimeOfDay? value) {}

TimeOfDay _at(int hour, [int minute = 0]) =>
    TimeOfDay(hour: hour, minute: minute);

Widget _column(List<Widget> children) =>
    SizedBox(width: 240, child: Column(spacing: 16, children: children));

final Map<String, WidgetBuilder> examples = {
  'states': (_) => _column([
    const RefractionTimePicker(
      semanticLabel: 'Starts',
      placeholder: 'Pick a time',
      onChanged: _nothing,
    ),
    RefractionTimePicker(
      semanticLabel: 'Chosen',
      initialValue: _at(9, 30),
      onChanged: _nothing,
    ),
    RefractionTimePicker(
      semanticLabel: 'Invalid',
      initialValue: _at(9, 30),
      invalid: true,
      onChanged: _nothing,
    ),
    RefractionTimePicker(
      semanticLabel: 'Read only',
      initialValue: _at(9, 30),
      readOnly: true,
      onChanged: _nothing,
    ),
    RefractionTimePicker(
      semanticLabel: 'Disabled',
      initialValue: _at(9, 30),
      enabled: false,
      onChanged: _nothing,
    ),
    RefractionTimePicker(
      semanticLabel: 'Twenty four',
      initialValue: _at(21, 30),
      use24HourClock: true,
      onChanged: _nothing,
    ),
    const RefractionTimePicker(
      semanticLabel: 'Long',
      placeholder: 'Pick the time at which the meeting should start',
      onChanged: _nothing,
    ),
  ]),
  'single': (_) => _column([
    RefractionTimePicker(
      semanticLabel: 'Starts',
      initialValue: _at(9, 30),
      onChanged: _nothing,
    ),
  ]),
  'end': (_) => _column([
    RefractionTimePicker(
      semanticLabel: 'Ends',
      start: _at(9, 30),
      step: 30,
      initialValue: _at(11),
      onChanged: _nothing,
    ),
  ]),
  'limits': (_) => _column([
    RefractionTimePicker(
      semanticLabel: 'Starts',
      min: _at(9),
      max: _at(10),
      onChanged: _nothing,
    ),
  ]),
  'low': (_) => Padding(
    padding: const EdgeInsets.only(top: 600),
    child: _column([
      RefractionTimePicker(
        semanticLabel: 'Late',
        initialValue: _at(18),
        onChanged: _nothing,
      ),
    ]),
  ),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: _column([
      RefractionTimePicker(
        semanticLabel: 'Starts',
        start: _at(9),
        step: 30,
        initialValue: _at(10),
        onChanged: _nothing,
      ),
    ]),
  ),
};
