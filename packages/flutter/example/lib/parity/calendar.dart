import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

DateTime _june(int day) => DateTime(2026, 6, day);
final _today = _june(10);

final Map<String, WidgetBuilder> examples = {
  'single': (_) =>
      RefractionCalendar(today: _today, initialSelectedDate: _june(18)),
  'limits': (_) => RefractionCalendar(
    today: _today,
    minDate: _june(4),
    maxDate: _june(26),
    disabledDates: [_june(16), _june(17)],
  ),
  'multiple': (_) => RefractionCalendar(
    today: _today,
    selectionMode: RefractionCalendarSelectionMode.multiple,
    initialSelectedDates: [_june(9), _june(10), _june(18)],
  ),
  'range': (_) => RefractionCalendar(
    today: _today,
    selectionMode: RefractionCalendarSelectionMode.range,
    initialSelectedRange: DateTimeRange(start: _june(9), end: _june(24)),
  ),
  'markers': (_) => RefractionCalendar(
    today: _today,
    weekStartsOn: DateTime.monday,
    eventMarkersBuilder: (context, date) => [
      if (date.month == 6 && const [4, 10, 18].contains(date.day))
        Container(
          width: 4,
          height: 4,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: RefractionTheme.of(context).data.colors.primary,
          ),
        ),
    ],
  ),
  'rtl': (_) => Directionality(
    textDirection: TextDirection.rtl,
    child: RefractionCalendar(
      today: _today,
      selectionMode: RefractionCalendarSelectionMode.range,
      initialSelectedRange: DateTimeRange(start: _june(9), end: _june(24)),
    ),
  ),
};
