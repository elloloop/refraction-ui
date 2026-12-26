import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

final _events = [
  RefractionEventCalendarEvent(
    id: 'conference',
    title: 'Conference',
    start: DateTime(2026, 10, 12),
    end: DateTime(2026, 10, 15),
    allDay: true,
    color: RefractionEventCalendarColor.success,
  ),
  RefractionEventCalendarEvent(
    id: 'review',
    title: 'Design review',
    start: DateTime(2026, 10, 14, 9),
    end: DateTime(2026, 10, 14, 10, 30),
  ),
  RefractionEventCalendarEvent(
    id: 'pairing',
    title: 'Pairing with Grace Hopper',
    start: DateTime(2026, 10, 14, 9, 30),
    end: DateTime(2026, 10, 14, 11),
    color: RefractionEventCalendarColor.warning,
    category: 'Focus time',
  ),
  RefractionEventCalendarEvent(
    id: 'lunch',
    title: 'Lunch',
    start: DateTime(2026, 10, 14, 12),
    end: DateTime(2026, 10, 14, 13),
    color: RefractionEventCalendarColor.muted,
  ),
  RefractionEventCalendarEvent(
    id: 'call',
    title: 'Call with Ada Lovelace',
    start: DateTime(2026, 10, 14, 15),
    end: DateTime(2026, 10, 14, 15, 30),
    color: RefractionEventCalendarColor.info,
  ),
];

Widget _calendar(
  RefractionEventCalendarView view, {
  RefractionEventCalendarStyle? style,
}) => SingleChildScrollView(
  child: SizedBox(
    width: 640,
    child: RefractionEventCalendar(
      now: DateTime(2026, 10, 14, 10, 15),
      initialView: view,
      height: 320,
      dayStartHour: 8,
      dayEndHour: 18,
      events: _events,
      onSelectEvent: (_) {},
      onCreate: (_) {},
      style: style,
    ),
  ),
);

@widgetbook.UseCase(name: 'Week', type: RefractionEventCalendar)
Widget defaultEventCalendar(BuildContext context) =>
    _calendar(RefractionEventCalendarView.week);

@widgetbook.UseCase(name: 'Month', type: RefractionEventCalendar)
Widget monthEventCalendar(BuildContext context) =>
    _calendar(RefractionEventCalendarView.month);

@widgetbook.UseCase(name: 'Compact month', type: RefractionEventCalendar)
Widget compactMonthEventCalendar(BuildContext context) => _calendar(
  RefractionEventCalendarView.month,
  style: const RefractionEventCalendarStyle(dayHeight: 64),
);
