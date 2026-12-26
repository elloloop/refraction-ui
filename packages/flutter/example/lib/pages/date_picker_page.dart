import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import '../dev_tools/preview_canvas.dart';

class DatePickerPage extends StatefulWidget {
  const DatePickerPage({super.key});

  @override
  State<DatePickerPage> createState() => _DatePickerPageState();
}

class _DatePickerPageState extends State<DatePickerPage> {
  DateTime? _due;
  DateTime? _meeting;

  @override
  Widget build(BuildContext context) {
    final data = RefractionTheme.of(context).data;
    final today = DateUtils.dateOnly(DateTime.now());

    Widget section(String title, Widget picker) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [
        Text(title, style: data.resolvedTypography.title),
        picker,
      ],
    );

    return PreviewCanvas(
      title: "Date Picker",
      description:
          "A field for a date, typed or chosen in a calendar, with a time if "
          "you need one.",
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 48,
            children: [
              section(
                "One-press dates above the days",
                RefractionDatePicker(
                  value: _due,
                  semanticLabel: 'Due date',
                  presets: RefractionDatePreset.defaults(),
                  onChanged: (date) => setState(() => _due = date),
                  onClear: () => setState(() => _due = null),
                ),
              ),
              section(
                "With a time",
                RefractionDatePicker(
                  value: _meeting,
                  semanticLabel: 'Meeting',
                  showTime: true,
                  onChanged: (date) => setState(() => _meeting = date),
                  onClear: () => setState(() => _meeting = null),
                ),
              ),
              section(
                "Only the days of a week around today",
                RefractionDatePicker(
                  minDate: DateTime(today.year, today.month, today.day - 7),
                  maxDate: DateTime(today.year, today.month, today.day + 7),
                ),
              ),
              section(
                "A form of your own",
                RefractionDatePicker(initialValue: today, format: 'YYYY-MM-DD'),
              ),
              section(
                "Read-only, and off",
                Column(
                  spacing: 12,
                  children: [
                    RefractionDatePicker(initialValue: today, readOnly: true),
                    RefractionDatePicker(initialValue: today, enabled: false),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
