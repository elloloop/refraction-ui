import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

final _now = DateTime(2026, 10, 14, 11, 45);

DateTime _at(int day, double hours) =>
    DateTime(2026, 10, day, 0, (hours * 60).round());

RefractionEventCalendarEvent _timed(
  String id,
  String title,
  int day,
  double from,
  double to,
  RefractionEventCalendarColor color, [
  String? category,
]) => RefractionEventCalendarEvent(
  id: id,
  title: title,
  start: _at(day, from),
  end: _at(day, to),
  color: color,
  category: category,
);

RefractionEventCalendarEvent _allDay(
  String id,
  String title,
  int first,
  int last,
  RefractionEventCalendarColor color,
) => RefractionEventCalendarEvent(
  id: id,
  title: title,
  allDay: true,
  start: _at(first, 0),
  end: _at(last + 1, 0),
  color: color,
);

const _primary = RefractionEventCalendarColor.primary;
const _secondary = RefractionEventCalendarColor.secondary;
const _tertiary = RefractionEventCalendarColor.tertiary;
const _accent = RefractionEventCalendarColor.accent;
const _success = RefractionEventCalendarColor.success;
const _warning = RefractionEventCalendarColor.warning;
const _info = RefractionEventCalendarColor.info;
const _destructive = RefractionEventCalendarColor.destructive;
const _muted = RefractionEventCalendarColor.muted;

final _week = [
  _allDay('conference', 'Conference', 12, 14, _success),
  _allDay('away', 'Grace is away', 16, 16, _muted),
  _timed('planning', 'Planning', 12, 9, 10.5, _primary, 'Product'),
  _timed('review', 'Design review', 14, 9, 10.5, _primary),
  _timed('pairing', 'Pairing', 14, 9.5, 11, _warning, 'Focus time'),
  _timed('lunch', 'Lunch', 14, 12, 13, _muted),
  _timed('call', 'Call with Ada', 15, 15, 15.5, _info),
  _timed('retro', 'Retro', 16, 11, 12, _destructive),
  _timed('demo', 'Demo', 13, 13, 14.5, _accent),
  _timed('sync', 'Sync', 15, 10, 11, _secondary),
  _timed('talk', 'Talk', 12, 13, 14, _tertiary),
];

final _month = [
  ..._week,
  _timed('a', 'Breakfast', 21, 8, 9, _tertiary),
  _timed('b', 'Customer call', 21, 10, 11, _success),
  _timed('c', 'Budget', 21, 11.5, 12, _warning),
  _timed('d', 'Demo', 21, 14, 15, _primary),
  _allDay('holiday', 'Public holiday', 26, 26, _muted),
];

final _long = [
  _allDay(
    'l0',
    'Company offsite in the mountains with every team and their guests',
    14,
    14,
    _success,
  ),
  _timed(
    'l1',
    'Quarterly planning with everybody who works on the analytical engine',
    14,
    9,
    11,
    _primary,
    'Product and research',
  ),
  _timed(
    'l2',
    'A short call that has a very long name indeed',
    14,
    11,
    11.25,
    _info,
  ),
  _timed('l3', 'Interview', 14, 13, 13.5, _warning, 'Hiring'),
];

final _busy = [
  _timed('o1', 'Design review', 14, 9, 11, _primary),
  _timed('o2', 'Pairing', 14, 9, 10.5, _warning),
  _timed('o3', 'Interview', 14, 9.5, 11, _info),
  _timed('o4', 'Standup', 14, 9, 9.5, _success),
  _timed('o5', 'Demo', 14, 13, 14, _accent),
];

final Map<String, WidgetBuilder> examples = {
  'week': (context) => RefractionEventCalendar(
    now: _now,
    events: _week,
    onSelectEvent: (_) {},
    onCreate: (_) {},
  ),
  'month': (context) => RefractionEventCalendar(
    now: _now,
    events: _month,
    initialView: RefractionEventCalendarView.month,
    onSelectEvent: (_) {},
    onCreate: (_) {},
  ),
  'day': (context) => RefractionEventCalendar(
    now: _now,
    events: _busy,
    initialView: RefractionEventCalendarView.day,
    onSelectEvent: (_) {},
    onCreate: (_) {},
  ),
  'long': (context) => RefractionEventCalendar(
    now: _now,
    events: _long,
    initialView: RefractionEventCalendarView.day,
    dayStartHour: 8,
    dayEndHour: 15,
  ),
  'cascade': (context) => RefractionEventCalendar(
    now: _now,
    events: _busy,
    eventOverlap: RefractionEventCalendarOverlap.cascade,
    eventAppearance: RefractionEventCalendarAppearance.tint,
    onSelectEvent: (_) {},
  ),
  'loading': (context) =>
      RefractionEventCalendar(now: _now, events: const [], loading: true),
  'empty': (context) => RefractionEventCalendar(
    now: _now,
    events: const [],
    initialView: RefractionEventCalendarView.month,
    weekStartsOn: DateTime.monday,
  ),
  'rtl': (context) => Directionality(
    textDirection: TextDirection.rtl,
    child: RefractionEventCalendar(
      now: _now,
      events: _week,
      onSelectEvent: (_) {},
      onCreate: (_) {},
    ),
  ),
};
