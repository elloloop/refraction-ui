import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  DateTime? _selectedSingleDate;
  List<DateTime> _selectedMultipleDates = [];
  DateTimeRange? _selectedRange;

  @override
  void initState() {
    super.initState();
    _selectedSingleDate = DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    final theme = RefractionTheme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendar'),
        backgroundColor: theme.colors.background,
        foregroundColor: theme.colors.foreground,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: theme.colors.border, height: 1),
        ),
      ),
      backgroundColor: theme.colors.background,
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _section(
            theme,
            title: 'Single Selection',
            calendar: RefractionCalendar(
              selectedDate: _selectedSingleDate,
              onDateSelected: (date) =>
                  setState(() => _selectedSingleDate = date),
            ),
            caption: 'Selected: ${_name(_selectedSingleDate)}',
          ),
          _section(
            theme,
            title: 'Multiple Selection',
            calendar: RefractionCalendar(
              selectionMode: RefractionCalendarSelectionMode.multiple,
              selectedDates: _selectedMultipleDates,
              onDatesSelected: (dates) =>
                  setState(() => _selectedMultipleDates = dates),
            ),
            caption:
                'Selected: ${_selectedMultipleDates.map(_name).join(', ')}',
          ),
          _section(
            theme,
            title: 'Range Selection',
            calendar: RefractionCalendar(
              selectionMode: RefractionCalendarSelectionMode.range,
              selectedRange: _selectedRange,
              onRangeSelected: (range) =>
                  setState(() => _selectedRange = range),
            ),
            caption:
                'Selected: ${_name(_selectedRange?.start)} - ${_name(_selectedRange?.end)}',
          ),
          _section(
            theme,
            title: 'Days that cannot be chosen',
            calendar: RefractionCalendar(
              initialSelectedDate: DateTime.now(),
              minDate: DateTime.now().subtract(const Duration(days: 7)),
              maxDate: DateTime.now().add(const Duration(days: 45)),
              disabledDates: [
                for (final days in [2, 3, 9])
                  DateTime.now().add(Duration(days: days)),
              ],
            ),
          ),
          _section(
            theme,
            title: 'Markers, only to look at',
            calendar: RefractionCalendar(
              selectionMode: RefractionCalendarSelectionMode.none,
              showOutsideDays: false,
              eventMarkersBuilder: (context, date) => [
                if (date.day % 5 == 0)
                  Container(
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: theme.colors.primary,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _name(DateTime? date) =>
      date == null ? 'None' : date.toString().split(' ')[0];

  Widget _section(
    RefractionTheme theme, {
    required String title,
    required Widget calendar,
    String? caption,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 48),
      child: Column(
        spacing: 16,
        children: [
          Text(
            title,
            style: theme.data.textStyle.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          calendar,
          if (caption != null)
            Text(
              caption,
              style: theme.data.textStyle,
              textAlign: TextAlign.center,
            ),
        ],
      ),
    );
  }
}
