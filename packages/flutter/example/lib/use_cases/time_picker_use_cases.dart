import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Start and end', type: RefractionTimePicker)
Widget defaultTimePicker(BuildContext context) => const _Meeting();

class _Meeting extends StatefulWidget {
  const _Meeting();

  @override
  State<_Meeting> createState() => _MeetingState();
}

class _MeetingState extends State<_Meeting> {
  TimeOfDay? _start = const TimeOfDay(hour: 9, minute: 30);
  TimeOfDay? _end;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 240,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        RefractionTimePicker(
          value: _start,
          semanticLabel: 'Starts at',
          onChanged: (time) => setState(() => _start = time),
        ),
        RefractionTimePicker(
          value: _end,
          semanticLabel: 'Ends at',
          placeholder: 'End time',
          start: _start,
          onChanged: (time) => setState(() => _end = time),
        ),
      ],
    ),
  );
}
