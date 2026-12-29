import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _days = [
  SlotDay(id: '2026-06-15', weekday: 'Mon', dayNum: 15),
  SlotDay(id: '2026-06-16', weekday: 'Tue', dayNum: 16),
  SlotDay(id: '2026-06-17', weekday: 'Wed', dayNum: 17),
  SlotDay(id: '2026-06-18', weekday: 'Thu', dayNum: 18),
  SlotDay(id: '2026-06-19', weekday: 'Fri', dayNum: 19),
];

const _times = [
  '9:00 AM',
  '10:00 AM',
  '11:00 AM',
  '2:00 PM',
  '3:30 PM',
  '4:00 PM',
];

const _slotsByDay = <String, List<String>>{
  '2026-06-15': _times,
  '2026-06-16': _times,
  '2026-06-17': ['9:00 AM', '11:00 AM'],
  '2026-06-18': [],
  '2026-06-19': _times,
};

final Map<String, WidgetBuilder> examples = {
  'basic': (context) => const RefractionSlotPicker(
    days: _days,
    slotsByDay: _slotsByDay,
    defaultValue: SlotSelection(dayId: '2026-06-16', slot: '11:00 AM'),
    disabledSlots: ['10:00 AM'],
    timezoneLabel: 'London time',
  ),
  'unchosen': (context) =>
      const RefractionSlotPicker(days: _days, slotsByDay: _slotsByDay),
  'none': (context) => const RefractionSlotPicker(
    days: _days,
    slotsByDay: _slotsByDay,
    initialSelectedDayId: '2026-06-18',
  ),
  'long': (context) => const RefractionSlotPicker(
    days: [
      ..._days,
      SlotDay(id: '2026-06-22', weekday: 'Mon', dayNum: 22),
      SlotDay(id: '2026-06-23', weekday: 'Tue', dayNum: 23),
      SlotDay(id: '2026-06-24', weekday: 'Wed', dayNum: 24),
      SlotDay(id: '2026-06-25', weekday: 'Thu', dayNum: 25),
      SlotDay(id: '2026-06-26', weekday: 'Fri', dayNum: 26),
    ],
    slotsByDay: {
      '2026-06-15': [
        '9:00 AM to 10:30 AM',
        '11:00 AM to 12:30 PM',
        '2:00 PM to 3:30 PM',
      ],
    },
    initialSelectedDayId: '2026-06-15',
    timezoneLabel:
        'Central European Summer Time, two hours ahead of Coordinated Universal Time',
    dayLabel: 'Pick the day on which you would like to meet',
    timeLabel: 'Pick a time',
  ),
  'rtl': (context) => const Directionality(
    textDirection: TextDirection.rtl,
    child: RefractionSlotPicker(
      days: _days,
      slotsByDay: _slotsByDay,
      defaultValue: SlotSelection(dayId: '2026-06-16', slot: '11:00 AM'),
      timezoneLabel: 'London time',
    ),
  ),
};
