import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

@widgetbook.UseCase(name: 'Start and end', type: RefractionTimePicker)
Widget defaultTimePicker(BuildContext context) => const _Meeting();

@widgetbook.UseCase(name: 'States', type: RefractionTimePicker)
Widget timePickerStates(BuildContext context) {
  const time = TimeOfDay(hour: 9, minute: 30);
  return SizedBox(
    width: 240,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        // It keeps the time itself.
        RefractionTimePicker(initialValue: time, onChanged: (_) {}),
        RefractionTimePicker(placeholder: 'Any time', onChanged: (_) {}),
        const RefractionTimePicker(initialValue: time, readOnly: true),
        const RefractionTimePicker(initialValue: time, enabled: false),
        RefractionTimePicker(
          initialValue: time,
          invalid: true,
          onChanged: (_) {},
        ),
      ],
    ),
  );
}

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
