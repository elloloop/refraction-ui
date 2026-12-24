import 'dart:math' as math;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../internal/event_calendar_math.dart';
import '../internal/pressable.dart';
import '../theme/refraction_colors.dart';
import '../theme/refraction_theme.dart';
import 'button.dart';
import 'icon_button.dart';
import 'segmented_control.dart';

/// How much of time a [RefractionEventCalendar] shows.
enum RefractionEventCalendarView {
  /// One day, by the hour.
  day,

  /// Seven days, by the hour.
  week,

  /// The weeks of a month.
  month,
}

/// The theme colour an event is filled with. The title and time are always
/// written on it, so colour is never the only sign of anything.
enum RefractionEventCalendarColor {
  /// The primary colour.
  primary,

  /// The secondary colour.
  secondary,

  /// The tertiary colour.
  tertiary,

  /// The accent colour.
  accent,

  /// The success colour.
  success,

  /// The warning colour.
  warning,

  /// The information colour.
  info,

  /// The destructive colour.
  destructive,

  /// The muted colour.
  muted,
}

/// An event on a [RefractionEventCalendar].
///
/// [start] and [end] are read as a wall clock: their year, month, day, hour and
/// minute as they are. Give them in the time zone to be shown.
class RefractionEventCalendarEvent {
  /// Names the event. No two events have the same id.
  final String id;

  /// What the event is.
  final String title;

  /// When it starts.
  final DateTime start;

  /// When it ends; this moment is not part of it.
  final DateTime end;

  /// Whether it takes whole days. An event a day long or more is drawn so too.
  final bool allDay;

  /// The colour of its fill.
  final RefractionEventCalendarColor color;

  /// Says in words what the colour means.
  final String? category;

  /// Creates an event.
  const RefractionEventCalendarEvent({
    required this.id,
    required this.title,
    required this.start,
    required this.end,
    this.allDay = false,
    this.color = RefractionEventCalendarColor.primary,
    this.category,
  });
}

/// The time a new event was asked for.
class RefractionEventCalendarRange {
  /// When it starts.
  final DateTime start;

  /// When it ends; this moment is not part of it.
  final DateTime end;

  /// Whether whole days were chosen.
  final bool allDay;

  /// Creates a range.
  const RefractionEventCalendarRange({
    required this.start,
    required this.end,
    this.allDay = false,
  });

  @override
  bool operator ==(Object other) =>
      other is RefractionEventCalendarRange &&
      other.start == start &&
      other.end == end &&
      other.allDay == allDay;

  @override
  int get hashCode => Object.hash(start, end, allDay);

  @override
  String toString() => 'RefractionEventCalendarRange($start, $end, $allDay)';
}

const _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];
const _weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

String _short(String name) => name.substring(0, 3);

String _viewName(RefractionEventCalendarView view) => switch (view) {
  RefractionEventCalendarView.day => 'Day',
  RefractionEventCalendarView.week => 'Week',
  RefractionEventCalendarView.month => 'Month',
};

String _previous(RefractionEventCalendarView view) => 'Previous ${view.name}';

String _next(RefractionEventCalendarView view) => 'Next ${view.name}';

String _longDate(DateTime day) =>
    '${_weekdays[day.weekday - 1]}, ${_months[day.month - 1]} ${day.day}, '
    '${day.year}';

String _shortDate(DateTime day) =>
    '${_short(_months[day.month - 1])} ${day.day}';

String _monthTitle(DateTime day) => '${_months[day.month - 1]} ${day.year}';

String _weekTitle(DateTime first, DateTime last) {
  if (first.year != last.year) {
    return '${_shortDate(first)}, ${first.year} – '
        '${_shortDate(last)}, ${last.year}';
  }
  final end = first.month == last.month ? '${last.day}' : _shortDate(last);
  return '${_shortDate(first)} – $end, ${last.year}';
}

String _time(int minutes) {
  final hour = minutes ~/ 60 % 24;
  final minute = (minutes % 60).toString().padLeft(2, '0');
  return '${(hour + 11) % 12 + 1}:$minute ${hour < 12 ? 'AM' : 'PM'}';
}

String _more(int count) => '+$count more';

String _showMore(int count, String day) =>
    'Show $count more ${count == 1 ? 'event' : 'events'} on $day';

String _eventCount(int count) => switch (count) {
  0 => 'No events',
  1 => '1 event',
  _ => '$count events',
};

/// The words and date formats of a [RefractionEventCalendar], in English unless
/// given.
class RefractionEventCalendarLabels {
  /// Names the whole calendar.
  final String calendar;

  /// The button that goes to today, and what marks today's date.
  final String today;

  /// Names the button that goes back.
  final String Function(RefractionEventCalendarView view) previous;

  /// Names the button that goes on.
  final String Function(RefractionEventCalendarView view) next;

  /// The name of each view.
  final String Function(RefractionEventCalendarView view) viewName;

  /// Marks whole days.
  final String allDay;

  /// The words for the events a month's cell has no room for.
  final String Function(int count) more;

  /// What a screen reader says for [more].
  final String Function(int count, String day) showMore;

  /// How many events a day of a month has.
  final String Function(int count) eventCount;

  /// The short names of the days of the week, Monday first.
  final List<String> weekdays;

  /// A day in full.
  final String Function(DateTime day) longDate;

  /// A day by its month and number.
  final String Function(DateTime day) shortDate;

  /// The title of a month.
  final String Function(DateTime day) monthTitle;

  /// The title of a week, from its first and last days.
  final String Function(DateTime first, DateTime last) weekTitle;

  /// A time of day, from minutes since midnight.
  final String Function(int minutes) time;

  /// Creates the words of a calendar.
  const RefractionEventCalendarLabels({
    this.calendar = 'Calendar',
    this.today = 'Today',
    this.previous = _previous,
    this.next = _next,
    this.viewName = _viewName,
    this.allDay = 'All day',
    this.more = _more,
    this.showMore = _showMore,
    this.eventCount = _eventCount,
    this.weekdays = const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
    this.longDate = _longDate,
    this.shortDate = _shortDate,
    this.monthTitle = _monthTitle,
    this.weekTitle = _weekTitle,
    this.time = _time,
  });
}

typedef _Entry = CalendarEntry<RefractionEventCalendarEvent>;
typedef _Piece = CalendarPiece<RefractionEventCalendarEvent>;

/// Events by day, week or month.
///
/// The calendar never reads the clock: give [now]. The view and the day shown
/// are its own unless [view] and [date] are given.
///
/// A click or tap on empty time asks for a new event there; a mouse drag, or a
/// long press and drag, covers more. When the grid has focus the arrow keys
/// move over days and times, Page Up and Page Down over months, weeks or days,
/// Home and End to the edges, and Enter or Space asks for a new event. Tab goes
/// on to the events; Escape comes back.
///
/// ```dart
/// RefractionEventCalendar(
///   now: DateTime(2026, 10, 14, 9, 30),
///   events: [
///     RefractionEventCalendarEvent(
///       id: 'review',
///       title: 'Design review',
///       start: DateTime(2026, 10, 14, 10),
///       end: DateTime(2026, 10, 14, 11),
///     ),
///   ],
///   onSelectEvent: (event) => open(event.id),
/// )
/// ```
class RefractionEventCalendar extends StatefulWidget {
  /// The events, in any order.
  final List<RefractionEventCalendarEvent> events;

  /// The moment it is now, for today and the line across the current time.
  final DateTime now;

  /// The view shown. Leave it out to let the calendar keep it.
  final RefractionEventCalendarView? view;

  /// The view to start with when [view] is left out.
  final RefractionEventCalendarView initialView;

  /// Told when another view is chosen.
  final ValueChanged<RefractionEventCalendarView>? onViewChanged;

  /// A day within the period shown. Leave it out to let the calendar keep it.
  final DateTime? date;

  /// The day to start with when [date] is left out; today if this is too.
  final DateTime? initialDate;

  /// Told when another period is gone to.
  final ValueChanged<DateTime>? onDateChanged;

  /// Told the time a new event is asked for. Without it none can be asked for.
  final ValueChanged<RefractionEventCalendarRange>? onCreate;

  /// Told which event was pressed.
  final ValueChanged<RefractionEventCalendarEvent>? onSelectEvent;

  /// The first day of the week, as a [DateTime.weekday].
  final int weekStartsOn;

  /// The first hour of the day and week views.
  final int dayStartHour;

  /// The hour the day and week views stop at.
  final int dayEndHour;

  /// The step of the time grid, and of new events, in minutes.
  final int slotMinutes;

  /// How many rows of events a month's cell has.
  final int maxEventsPerCell;

  /// The height the hours of the day and week views scroll within.
  final double height;

  /// The words and date formats.
  final RefractionEventCalendarLabels labels;

  /// Creates a calendar.
  const RefractionEventCalendar({
    super.key,
    required this.events,
    required this.now,
    this.view,
    this.initialView = RefractionEventCalendarView.week,
    this.onViewChanged,
    this.date,
    this.initialDate,
    this.onDateChanged,
    this.onCreate,
    this.onSelectEvent,
    this.weekStartsOn = DateTime.sunday,
    this.dayStartHour = 0,
    this.dayEndHour = 24,
    this.slotMinutes = 30,
    this.maxEventsPerCell = 3,
    this.height = 560,
    this.labels = const RefractionEventCalendarLabels(),
  }) : assert(weekStartsOn >= 1 && weekStartsOn <= 7, 'weekStartsOn is 1 to 7'),
       assert(
         dayStartHour >= 0 && dayStartHour < dayEndHour && dayEndHour <= 24,
         'the hours must run from 0 to 24',
       ),
       assert(slotMinutes > 0 && slotMinutes <= 60, 'slotMinutes is 1 to 60'),
       assert(maxEventsPerCell > 0, 'maxEventsPerCell must be more than 0');

  @override
  State<RefractionEventCalendar> createState() =>
      _RefractionEventCalendarState();
}

/// The range being dragged out: minutes of one day, or whole days.
class _Drag {
  final bool days;
  final DateTime anchorDay;
  final int anchor;
  DateTime day;
  int minutes;

  _Drag({required this.days, required this.anchorDay, this.anchor = 0})
    : day = anchorDay,
      minutes = anchor;
}

class _RefractionEventCalendarState extends State<RefractionEventCalendar> {
  static const double _minColumn = 72;

  final _gridFocus = FocusNode(debugLabel: 'RefractionEventCalendar');
  final _vertical = ScrollController();
  final _horizontal = ScrollController();
  late RefractionEventCalendarView _view = widget.initialView;
  late DateTime _date = calendarDay(widget.initialDate ?? widget.now);
  late DateTime _cursorDay = _anchor;
  late int _cursorMinutes = _snap(widget.now.hour * 60 + widget.now.minute);
  _Drag? _drag;

  /// The period the time grid was last scrolled to the current time for.
  Object? _scrolledFor;

  // Sizes from the last layout, to keep the cursor in view.
  double _slotHeight = 0;
  double _columnWidth = 0;
  double _gutter = 0;

  RefractionEventCalendarView get _shownView => widget.view ?? _view;
  DateTime get _anchor =>
      widget.date == null ? _date : calendarDay(widget.date!);
  RefractionEventCalendarLabels get _labels => widget.labels;
  int get _start => widget.dayStartHour * 60;
  int get _end => widget.dayEndHour * 60;
  int get _slot => widget.slotMinutes;
  int get _lastSlot => _start + (_end - _start - 1) ~/ _slot * _slot;

  /// The start of the slot [minutes] falls in, within the hours shown.
  int _snap(int minutes) =>
      (((minutes - _start) / _slot).floor() * _slot + _start).clamp(
        _start,
        _lastSlot,
      );

  List<DateTime> get _days => switch (_shownView) {
    RefractionEventCalendarView.day => [_anchor],
    RefractionEventCalendarView.week => [
      for (var i = 0; i < 7; i++)
        addDays(startOfWeek(_anchor, widget.weekStartsOn), i),
    ],
    RefractionEventCalendarView.month => monthWeeks(
      _anchor,
      widget.weekStartsOn,
    ).expand((week) => week).toList(),
  };

  /// The cursor, brought into the days shown.
  DateTime get _cursor {
    final days = _days;
    return days.contains(_cursorDay) ? _cursorDay : _anchor;
  }

  @override
  void initState() {
    super.initState();
    _gridFocus.addListener(_onFocus);
  }

  @override
  void dispose() {
    _gridFocus.dispose();
    _vertical.dispose();
    _horizontal.dispose();
    super.dispose();
  }

  void _onFocus() => setState(() {});

  /// A moment in the zone [RefractionEventCalendar.now] is in.
  DateTime _moment(DateTime day, int minutes) => (widget.now.isUtc
      ? DateTime.utc
      : DateTime.new)(day.year, day.month, day.day, 0, minutes);

  void _setView(RefractionEventCalendarView view) {
    if (view == _shownView) return;
    setState(() => _view = view);
    widget.onViewChanged?.call(view);
  }

  void _setDate(DateTime day) {
    if (day == _anchor) return;
    setState(() => _date = day);
    widget.onDateChanged?.call(_moment(day, 0));
  }

  DateTime _step(DateTime day, int direction) => switch (_shownView) {
    RefractionEventCalendarView.day => addDays(day, direction),
    RefractionEventCalendarView.week => addDays(day, 7 * direction),
    RefractionEventCalendarView.month => addMonths(day, direction),
  };

  void _goToToday() {
    final today = calendarDay(widget.now);
    setState(() => _cursorDay = today);
    _setDate(today);
  }

  void _createSlots(DateTime day, int a, int b) => widget.onCreate?.call(
    RefractionEventCalendarRange(
      start: _moment(day, math.min(a, b)),
      end: _moment(day, math.min(math.max(a, b) + _slot, _end)),
    ),
  );

  void _createDays(DateTime a, DateTime b) => widget.onCreate?.call(
    RefractionEventCalendarRange(
      start: _moment(a.isAfter(b) ? b : a, 0),
      end: _moment(addDays(a.isAfter(b) ? a : b, 1), 0),
      allDay: true,
    ),
  );

  /// Puts the cursor where the reader pressed.
  void _place(DateTime day, [int? minutes]) {
    _gridFocus.requestFocus();
    setState(() {
      _cursorDay = day;
      if (minutes != null) _cursorMinutes = minutes;
    });
  }

  void _createAtCursor() {
    if (_shownView == RefractionEventCalendarView.month) {
      _createDays(_cursor, _cursor);
    } else {
      _createSlots(_cursor, _cursorMinutes, _cursorMinutes);
    }
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.escape && _drag != null) {
      setState(() => _drag = null);
      return KeyEventResult.handled;
    }
    if (!node.hasPrimaryFocus) return KeyEventResult.ignored;
    if (key == LogicalKeyboardKey.enter || key == LogicalKeyboardKey.space) {
      if (event is KeyDownEvent) _createAtCursor();
      return KeyEventResult.handled;
    }
    final view = _shownView;
    final month = view == RefractionEventCalendarView.month;
    final forward = Directionality.of(context) == TextDirection.rtl ? -1 : 1;
    final weekStart = startOfWeek(_cursor, widget.weekStartsOn);
    var day = _cursor;
    var minutes = _cursorMinutes;
    if (key == LogicalKeyboardKey.arrowLeft) {
      day = addDays(day, -forward);
    } else if (key == LogicalKeyboardKey.arrowRight) {
      day = addDays(day, forward);
    } else if (key == LogicalKeyboardKey.pageUp) {
      day = _step(day, -1);
    } else if (key == LogicalKeyboardKey.pageDown) {
      day = _step(day, 1);
    } else if (key == LogicalKeyboardKey.arrowUp) {
      if (month) {
        day = addDays(day, -7);
      } else {
        minutes = math.max(_start, minutes - _slot);
      }
    } else if (key == LogicalKeyboardKey.arrowDown) {
      if (month) {
        day = addDays(day, 7);
      } else {
        minutes = math.min(_lastSlot, minutes + _slot);
      }
    } else if (key == LogicalKeyboardKey.home) {
      if (view == RefractionEventCalendarView.day) {
        minutes = _start;
      } else {
        day = weekStart;
      }
    } else if (key == LogicalKeyboardKey.end) {
      if (view == RefractionEventCalendarView.day) {
        minutes = _lastSlot;
      } else {
        day = addDays(weekStart, 6);
      }
    } else {
      return KeyEventResult.ignored;
    }
    // Whether the period must change, asked before the cursor moves.
    final leaves =
        !_days.contains(day) ||
        month && (day.month != _anchor.month || day.year != _anchor.year);
    setState(() {
      _cursorDay = day;
      _cursorMinutes = minutes;
    });
    if (leaves) _setDate(day);
    if (!month) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _showCursor());
    }
    return KeyEventResult.handled;
  }

  static void _reveal(ScrollController controller, double from, double to) {
    if (!controller.hasClients) return;
    final position = controller.position;
    final offset = from < position.pixels
        ? from
        : to > position.pixels + position.viewportDimension
        ? to - position.viewportDimension
        : position.pixels;
    controller.jumpTo(offset.clamp(0, position.maxScrollExtent));
  }

  void _showCursor() {
    if (!mounted) return;
    final top = (_cursorMinutes - _start) / _slot * _slotHeight;
    _reveal(_vertical, top, top + _slotHeight);
    final left = _gutter + _days.indexOf(_cursor) * _columnWidth;
    _reveal(_horizontal, left, left + _columnWidth);
  }

  void _scrollToNow() {
    final minutes = widget.now.hour * 60 + widget.now.minute;
    if (!mounted ||
        !_vertical.hasClients ||
        !_days.contains(calendarDay(widget.now))) {
      return;
    }
    final position = _vertical.position;
    final line = (minutes - _start) / _slot * _slotHeight;
    _vertical.jumpTo(
      (line - position.viewportDimension / 3).clamp(
        0,
        position.maxScrollExtent,
      ),
    );
  }

  /// What a screen reader says for an event, and the time written on it.
  ({String time, String label}) _describe(RefractionEventCalendarEvent event) {
    final entry = _entry(event);
    final first = calendarDay(event.start);
    final oneDay = entry.firstDay == entry.lastDay;
    final last = addDays(first, entry.lastDay - entry.firstDay);
    String clock(DateTime moment) =>
        _labels.time(moment.hour * 60 + moment.minute);
    final time = event.allDay
        ? oneDay
              ? _labels.allDay
              : '${_labels.allDay}, ${_labels.shortDate(first)} – '
                    '${_labels.shortDate(last)}'
        : oneDay
        ? '${clock(event.start)} – ${clock(event.end)}'
        : '${_labels.shortDate(first)}, ${clock(event.start)} – '
              '${_labels.shortDate(calendarDay(event.end))}, '
              '${clock(event.end)}';
    return (
      time: time,
      label: [
        event.title,
        time,
        if (oneDay) _labels.longDate(first),
        ?event.category,
      ].join(', '),
    );
  }

  static _Entry _entry(RefractionEventCalendarEvent event) => CalendarEntry(
    value: event,
    id: event.id,
    start: wallMinutes(event.start),
    end: wallMinutes(event.end),
    markedAllDay: event.allDay,
  );

  Widget _event(
    _Piece piece,
    DateTime day, {
    required bool timed,
    String? lead,
  }) {
    final event = piece.entry.value;
    final text = _describe(event);
    return Focus(
      key: ValueKey(event.id),
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: (node, key) {
        if (key is! KeyDownEvent ||
            key.logicalKey != LogicalKeyboardKey.escape) {
          return KeyEventResult.ignored;
        }
        _place(day);
        return KeyEventResult.handled;
      },
      child: _EventBlock(
        event: event,
        label: text.label,
        lead: lead,
        meta: [if (timed) text.time, ?event.category].join(' · '),
        stacked: timed,
        continuesBefore: piece.continuesBefore,
        continuesAfter: piece.continuesAfter,
        onPressed: widget.onSelectEvent == null
            ? null
            : () => widget.onSelectEvent!(event),
      ),
    );
  }

  Widget _header(BuildContext context, List<DateTime> days) {
    final theme = context.refractionTheme;
    final view = _shownView;
    final title = switch (view) {
      RefractionEventCalendarView.day => _labels.longDate(_anchor),
      RefractionEventCalendarView.week => _labels.weekTitle(
        days.first,
        days.last,
      ),
      RefractionEventCalendarView.month => _labels.monthTitle(_anchor),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Wrap(
        spacing: 12,
        runSpacing: 8,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          // Wraps, for large text on a narrow screen.
          Wrap(
            spacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              // The button would otherwise take the whole line.
              IntrinsicWidth(
                child: RefractionButton(
                  variant: RefractionButtonVariant.outline,
                  size: RefractionButtonSize.sm,
                  onPressed: _goToToday,
                  child: Text(_labels.today),
                ),
              ),
              RefractionIconButton(
                icon: const Icon(Icons.chevron_left),
                label: _labels.previous(view),
                onPressed: () => _setDate(_step(_anchor, -1)),
              ),
              RefractionIconButton(
                icon: const Icon(Icons.chevron_right),
                label: _labels.next(view),
                onPressed: () => _setDate(_step(_anchor, 1)),
              ),
            ],
          ),
          Semantics(
            header: true,
            liveRegion: true,
            child: Text(
              title,
              style: theme.textStyle.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: RefractionSegmentedControl<RefractionEventCalendarView>(
              size: RefractionSegmentedControlSize.sm,
              value: view,
              onValueChange: _setView,
              items: [
                for (final option in RefractionEventCalendarView.values)
                  RefractionSegmentedControlItem(
                    value: option,
                    label: _labels.viewName(option),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  TextStyle _caption(BuildContext context) => context.refractionTheme.textStyle
      .copyWith(fontSize: 12, color: context.refractionColors.mutedForeground);

  Widget _dayNumber(BuildContext context, DateTime day, {String? text}) {
    final colors = context.refractionColors;
    final today = day == calendarDay(widget.now);
    final size = MediaQuery.textScalerOf(context).scale(24);
    return Container(
      height: size,
      constraints: BoxConstraints(minWidth: size),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: today ? colors.primary : null,
        borderRadius: BorderRadius.circular(size / 2),
      ),
      child: Center(
        widthFactor: 1,
        child: Text(
          text ?? '${day.day}',
          maxLines: 1,
          style: context.refractionTheme.textStyle.copyWith(
            fontSize: 13,
            fontWeight: today ? FontWeight.w600 : FontWeight.w400,
            color: today ? colors.primaryForeground : null,
          ),
        ),
      ),
    );
  }

  String _dayLabel(DateTime day) => day == calendarDay(widget.now)
      ? '${_labels.longDate(day)}, ${_labels.today}'
      : _labels.longDate(day);

  bool get _showsCursor =>
      _gridFocus.hasPrimaryFocus &&
      FocusManager.instance.highlightMode == FocusHighlightMode.traditional;

  Widget _monthGrid(BuildContext context, List<_Entry> entries, double width) {
    final colors = context.refractionColors;
    final scaler = MediaQuery.textScalerOf(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final weeks = monthWeeks(_anchor, widget.weekStartsOn);
    final row = scaler.scale(12) * 1.5 + 6;
    final number = scaler.scale(24);
    final height = 12 + number + widget.maxEventsPerCell * (row + 2);
    final column = width / 7;
    final border = BorderSide(color: colors.borderSubtle);
    final drag = _drag;

    DateTime at(Offset position) {
      final x = (position.dx / column).floor().clamp(0, 6);
      final y = (position.dy / height).floor().clamp(0, weeks.length - 1);
      return weeks[y][rtl ? 6 - x : x];
    }

    bool dragged(DateTime day) =>
        drag != null &&
        !day.isBefore(
          drag.anchorDay.isBefore(drag.day) ? drag.anchorDay : drag.day,
        ) &&
        !day.isAfter(
          drag.anchorDay.isBefore(drag.day) ? drag.day : drag.anchorDay,
        );

    Widget cell(DateTime day) {
      final pieces = dayPieces(entries, dayNumber(day));
      final shown = visibleInCell(pieces.length, widget.maxEventsPerCell);
      final outside = day.month != _anchor.month;
      final cursor = _showsCursor && _cursor == day;
      return SizedBox(
        width: column,
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: dragged(day)
                ? colors.accent
                : outside
                ? colors.surfaceSubtle
                : null,
            border: BorderDirectional(top: border, start: border),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: Semantics(
                  container: true,
                  button: widget.onCreate != null,
                  selected: cursor,
                  label:
                      '${_dayLabel(day)}, '
                      '${_labels.eventCount(pieces.length)}',
                  onTap: widget.onCreate == null
                      ? null
                      : () => _createDays(day, day),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: cursor
                          ? Border.all(color: colors.ring, width: 2)
                          : null,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // The cell's own name says the date.
                    IgnorePointer(
                      child: ExcludeSemantics(
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: _dayNumber(
                            context,
                            day,
                            text: day.day == 1 ? _labels.shortDate(day) : null,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    for (final piece in pieces.take(shown))
                      Container(
                        height: row,
                        margin: const EdgeInsets.only(bottom: 2),
                        child: _event(
                          piece,
                          day,
                          timed: false,
                          lead: piece.entry.allDay || piece.continuesBefore
                              ? null
                              : _labels.time(piece.entry.start % minutesPerDay),
                        ),
                      ),
                    if (shown < pieces.length)
                      SizedBox(
                        height: row,
                        child: _More(
                          text: _labels.more(pieces.length - shown),
                          label: _labels.showMore(
                            pieces.length - shown,
                            _labels.longDate(day),
                          ),
                          onPressed: () {
                            setState(() => _cursorDay = day);
                            _setDate(day);
                            _setView(RefractionEventCalendarView.day);
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    Widget grid = Column(
      children: [
        for (final week in weeks) Row(children: [...week.map(cell)]),
      ],
    );
    if (widget.onCreate != null) {
      grid = _DragArea(
        onTap: (position) {
          final day = at(position);
          _place(day);
          _createDays(day, day);
        },
        onStart: (position) {
          final day = at(position);
          _place(day);
          setState(() => _drag = _Drag(days: true, anchorDay: day));
        },
        onUpdate: (position) {
          if (_drag != null) setState(() => _drag!.day = at(position));
        },
        onEnd: _finishDrag,
        onCancel: () => setState(() => _drag = null),
        child: grid,
      );
    }

    return Column(
      children: [
        Row(
          children: [
            for (final day in weeks.first)
              SizedBox(
                width: column,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    _labels.weekdays[day.weekday - 1],
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.clip,
                    style: _caption(context),
                  ),
                ),
              ),
          ],
        ),
        grid,
      ],
    );
  }

  void _finishDrag() {
    final drag = _drag;
    if (drag == null) return;
    setState(() => _drag = null);
    if (drag.days) {
      _createDays(drag.anchorDay, drag.day);
    } else {
      _createSlots(drag.anchorDay, drag.anchor, drag.minutes);
    }
  }

  Widget _timeGrid(BuildContext context, List<_Entry> entries, double width) {
    final colors = context.refractionColors;
    final scaler = MediaQuery.textScalerOf(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final days = _days;
    final gutter = _gutter = math.max(64.0, scaler.scale(12) * 5 + 8);
    final column = _columnWidth = math.max(
      days.length == 1 ? width - gutter : _minColumn,
      (width - gutter) / days.length,
    );
    final hourHeight = math.max(64.0, scaler.scale(12) * 3);
    final slotHeight = _slotHeight = hourHeight * _slot / 60;
    final slots = [for (var m = _start; m < _end; m += _slot) m];
    final total = (_end - _start) / 60 * hourHeight;
    final border = BorderSide(color: colors.borderSubtle);
    final drag = _drag;

    final period = (days.first, days.length);
    if (_scrolledFor != period) {
      _scrolledFor = period;
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToNow());
    }

    final bars = allDayPieces(entries, dayNumber(days.first), days.length);
    final barHeight = scaler.scale(12) * 1.5 + 6;
    final rows = bars.fold(1, (most, bar) => math.max(most, bar.row + 1));

    int dayIndexAt(double dx) =>
        (rtl ? days.length - 1 - (dx / column).floor() : (dx / column).floor())
            .clamp(0, days.length - 1);

    Widget allDayArea = SizedBox(
      width: column * days.length,
      height: rows * (barHeight + 2) + 4,
      child: Stack(
        children: [
          for (final (i, day) in days.indexed)
            PositionedDirectional(
              start: i * column,
              width: column,
              top: 0,
              bottom: 0,
              child: Semantics(
                container: true,
                button: widget.onCreate != null,
                label: '${_labels.allDay}, ${_dayLabel(day)}',
                onTap: widget.onCreate == null
                    ? null
                    : () => _createDays(day, day),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color:
                        drag != null &&
                            drag.days &&
                            (!day.isBefore(drag.anchorDay) &&
                                    !day.isAfter(drag.day) ||
                                !day.isAfter(drag.anchorDay) &&
                                    !day.isBefore(drag.day))
                        ? colors.accent
                        : null,
                    border: BorderDirectional(start: border),
                  ),
                ),
              ),
            ),
          for (final bar in bars)
            PositionedDirectional(
              start: bar.firstIndex * column + 2,
              width: (bar.lastIndex - bar.firstIndex + 1) * column - 4,
              top: bar.row * (barHeight + 2) + 2,
              height: barHeight,
              child: _event(bar, days[bar.firstIndex], timed: false),
            ),
        ],
      ),
    );
    if (widget.onCreate != null) {
      DateTime at(Offset position) => days[dayIndexAt(position.dx)];
      allDayArea = _DragArea(
        onTap: (position) {
          _place(at(position));
          _createDays(at(position), at(position));
        },
        onStart: (position) {
          _place(at(position));
          setState(() => _drag = _Drag(days: true, anchorDay: at(position)));
        },
        onUpdate: (position) {
          if (_drag != null) setState(() => _drag!.day = at(position));
        },
        onEnd: _finishDrag,
        onCancel: () => setState(() => _drag = null),
        child: allDayArea,
      );
    }

    int minutesAt(Offset position) =>
        _snap(_start + (position.dy / slotHeight * _slot).floor());

    Widget dayColumn(DateTime day) {
      final pieces = timedPieces(
        entries,
        dayNumber(day),
        dayStart: _start,
        dayEnd: _end,
      );
      final cursor = _showsCursor && _cursor == day;
      final now = widget.now.hour * 60 + widget.now.minute;
      Widget cells = Column(
        children: [
          for (final minutes in slots)
            Semantics(
              container: true,
              button: widget.onCreate != null,
              selected: cursor && _cursorMinutes == minutes,
              label: '${_dayLabel(day)}, ${_labels.time(minutes)}',
              onTap: widget.onCreate == null
                  ? null
                  : () => _createSlots(day, minutes, minutes),
              child: Container(
                width: column,
                // A last slot may reach past the hours shown.
                height: math.min(
                  slotHeight,
                  total - (minutes - _start) / 60 * hourHeight,
                ),
                decoration: BoxDecoration(
                  border: cursor && _cursorMinutes == minutes
                      ? Border.all(color: colors.ring, width: 2)
                      : BorderDirectional(
                          start: border,
                          top: minutes % 60 == 0 ? border : BorderSide.none,
                        ),
                ),
              ),
            ),
        ],
      );
      if (widget.onCreate != null) {
        cells = _DragArea(
          onTap: (position) {
            final minutes = minutesAt(position);
            _place(day, minutes);
            _createSlots(day, minutes, minutes);
          },
          onStart: (position) {
            final minutes = minutesAt(position);
            _place(day, minutes);
            setState(
              () => _drag = _Drag(days: false, anchorDay: day, anchor: minutes),
            );
          },
          onUpdate: (position) {
            if (_drag != null) {
              setState(() => _drag!.minutes = minutesAt(position));
            }
          },
          onEnd: _finishDrag,
          onCancel: () => setState(() => _drag = null),
          child: cells,
        );
      }
      double y(int minutes) => (minutes - _start) / 60 * hourHeight;
      return SizedBox(
        width: column,
        height: total,
        child: Stack(
          children: [
            cells,
            for (final piece in pieces)
              PositionedDirectional(
                start: piece.row * column / piece.columns + 1,
                width: piece.span * column / piece.columns - 2,
                top: y(piece.from),
                height: math.max(0, y(piece.to) - y(piece.from) - 2),
                child: _event(piece, day, timed: true),
              ),
            if (drag != null && !drag.days && drag.anchorDay == day)
              Positioned(
                left: 2,
                right: 2,
                top: y(math.min(drag.anchor, drag.minutes)),
                height:
                    y(
                      math.min(
                        math.max(drag.anchor, drag.minutes) + _slot,
                        _end,
                      ),
                    ) -
                    y(math.min(drag.anchor, drag.minutes)),
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.primary.withValues(alpha: 0.1),
                      border: Border.all(color: colors.primary, width: 2),
                      borderRadius: BorderRadius.circular(
                        context.refractionTheme.radiusSm,
                      ),
                    ),
                  ),
                ),
              ),
            if (day == calendarDay(widget.now) && now >= _start && now < _end)
              Positioned(
                left: 0,
                right: 0,
                top: y(now) - 1,
                height: 2,
                child: IgnorePointer(
                  child: ColoredBox(
                    key: const ValueKey('now'),
                    color: colors.destructive,
                  ),
                ),
              ),
          ],
        ),
      );
    }

    final head = DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.border)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              SizedBox(width: gutter),
              for (final day in days)
                SizedBox(
                  width: column,
                  child: Semantics(
                    header: true,
                    label: _dayLabel(day),
                    child: ExcludeSemantics(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Column(
                          children: [
                            Text(
                              _labels.weekdays[day.weekday - 1],
                              maxLines: 1,
                              style: _caption(context),
                            ),
                            _dayNumber(context, day),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          Row(
            children: [
              SizedBox(
                width: gutter,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: Text(
                    _labels.allDay,
                    textAlign: TextAlign.end,
                    style: _caption(context),
                  ),
                ),
              ),
              allDayArea,
            ],
          ),
        ],
      ),
    );

    final body = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Each slot's name says its time.
        ExcludeSemantics(
          child: SizedBox(
            width: gutter,
            height: total,
            child: Stack(
              children: [
                for (final minutes in slots)
                  if (minutes % 60 == 0)
                    PositionedDirectional(
                      end: 8,
                      top: (minutes - _start) / 60 * hourHeight,
                      child: Text(
                        _labels.time(minutes),
                        maxLines: 1,
                        style: _caption(context),
                      ),
                    ),
              ],
            ),
          ),
        ),
        for (final day in days) dayColumn(day),
      ],
    );

    return SingleChildScrollView(
      controller: _horizontal,
      scrollDirection: Axis.horizontal,
      child: SizedBox(
        width: gutter + column * days.length,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: widget.height),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              head,
              Flexible(
                child: SingleChildScrollView(
                  controller: _vertical,
                  child: body,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final entries = [for (final event in widget.events) _entry(event)]
      ..sort(compareEntries);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: _labels.calendar,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: colors.background,
          borderRadius: BorderRadius.circular(theme.radiusLg),
        ),
        foregroundDecoration: BoxDecoration(
          border: Border.all(color: colors.border),
          borderRadius: BorderRadius.circular(theme.radiusLg),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _header(context, _days),
              ColoredBox(
                color: colors.border,
                child: const SizedBox(height: 1),
              ),
              Focus(
                focusNode: _gridFocus,
                onKeyEvent: _onKey,
                child: LayoutBuilder(
                  builder: (context, constraints) =>
                      _shownView == RefractionEventCalendarView.month
                      ? _monthGrid(context, entries, constraints.maxWidth)
                      : _timeGrid(context, entries, constraints.maxWidth),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Turns presses on empty time into positions: a tap, a mouse drag, or a long
/// press and drag, which leaves a finger's swipe to scroll.
class _DragArea extends StatelessWidget {
  final ValueChanged<Offset> onTap;
  final ValueChanged<Offset> onStart;
  final ValueChanged<Offset> onUpdate;
  final VoidCallback onEnd;
  final VoidCallback onCancel;
  final Widget child;

  const _DragArea({
    required this.onTap,
    required this.onStart,
    required this.onUpdate,
    required this.onEnd,
    required this.onCancel,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => Listener(
    // A drag that is taken away still reports an end; this comes first.
    onPointerCancel: (_) => onCancel(),
    child: GestureDetector(
      excludeFromSemantics: true,
      supportedDevices: const {PointerDeviceKind.mouse},
      dragStartBehavior: DragStartBehavior.down,
      onPanStart: (details) => onStart(details.localPosition),
      onPanUpdate: (details) => onUpdate(details.localPosition),
      onPanEnd: (_) => onEnd(),
      child: GestureDetector(
        excludeFromSemantics: true,
        behavior: HitTestBehavior.opaque,
        onTapUp: (details) => onTap(details.localPosition),
        onLongPressStart: (details) => onStart(details.localPosition),
        onLongPressMoveUpdate: (details) => onUpdate(details.localPosition),
        onLongPressEnd: (_) => onEnd(),
        child: child,
      ),
    ),
  );
}

(Color, Color) _fill(RefractionColors colors, RefractionEventCalendarColor c) {
  // For the colours the theme gives no text colour of their own.
  Color on(Color background) =>
      background.computeLuminance() > 0.18 ? Colors.black : Colors.white;
  return switch (c) {
    RefractionEventCalendarColor.primary => (
      colors.primary,
      colors.primaryForeground,
    ),
    RefractionEventCalendarColor.secondary => (
      colors.secondary,
      colors.secondaryForeground,
    ),
    RefractionEventCalendarColor.tertiary => (
      colors.tertiary,
      colors.tertiaryForeground,
    ),
    RefractionEventCalendarColor.accent => (
      colors.accent,
      colors.accentForeground,
    ),
    RefractionEventCalendarColor.success => (
      colors.success,
      on(colors.success),
    ),
    RefractionEventCalendarColor.warning => (
      colors.warning,
      on(colors.warning),
    ),
    RefractionEventCalendarColor.info => (colors.info, on(colors.info)),
    RefractionEventCalendarColor.destructive => (
      colors.destructive,
      colors.destructiveForeground,
    ),
    RefractionEventCalendarColor.muted => (colors.muted, colors.foreground),
  };
}

class _EventBlock extends StatelessWidget {
  final RefractionEventCalendarEvent event;
  final String label;
  final String? lead;
  final String meta;

  /// Title over time, rather than side by side.
  final bool stacked;
  final bool continuesBefore;
  final bool continuesAfter;

  /// What a press does. Without it the block is only read.
  final VoidCallback? onPressed;

  const _EventBlock({
    required this.event,
    required this.label,
    required this.lead,
    required this.meta,
    required this.stacked,
    required this.continuesBefore,
    required this.continuesAfter,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final (background, foreground) = _fill(theme.colors, event.color);
    final style = theme.textStyle.copyWith(
      fontSize: 12,
      height: 1.25,
      color: foreground,
    );
    final title = Text(
      event.title,
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.ellipsis,
      style: style.copyWith(fontWeight: FontWeight.w600),
    );
    final details = Text(
      meta,
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.ellipsis,
      style: style,
    );
    final content = stacked
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [title, if (meta.isNotEmpty) details],
          )
        : LayoutBuilder(
            builder: (context, constraints) {
              // Each arrow is two characters; a narrow bar has no room.
              final mark = MediaQuery.textScalerOf(context).scale(24);
              var marks =
                  (continuesBefore ? mark : 0.0) +
                  (continuesAfter ? mark : 0.0);
              final showMarks = constraints.maxWidth >= marks * 1.5;
              if (!showMarks) marks = 0;
              return Row(
                children: [
                  if (showMarks && continuesBefore) Text('‹ ', style: style),
                  // The time is whole where it can be: cut, "9:00 AM" reads
                  // as either half of the day.
                  if (lead != null)
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: (constraints.maxWidth - marks) * 0.75,
                      ),
                      child: Text(
                        '$lead ',
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.clip,
                        style: style,
                      ),
                    ),
                  Expanded(child: title),
                  if (showMarks && continuesAfter) Text(' ›', style: style),
                ],
              );
            },
          );
    Widget block(BuildContext context, bool hovered, bool focused) => Semantics(
      container: onPressed == null,
      label: label,
      child: ExcludeSemantics(
        child: Container(
          clipBehavior: Clip.hardEdge,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          decoration: BoxDecoration(
            color: hovered
                ? Color.alphaBlend(
                    theme.colors.foreground.withValues(alpha: 0.08),
                    background,
                  )
                : background,
            borderRadius: BorderRadius.circular(theme.radiusSm),
            border: Border.all(
              color: focused ? theme.colors.ring : theme.colors.background,
              width: focused ? 2 : 1,
            ),
          ),
          // A short event shows what fits of it.
          child: OverflowBox(
            alignment: AlignmentDirectional.topStart,
            minHeight: 0,
            maxHeight: double.infinity,
            child: content,
          ),
        ),
      ),
    );
    return onPressed == null
        // Takes the press, so that it does not ask for a new event below.
        ? GestureDetector(
            excludeFromSemantics: true,
            onTap: () {},
            child: block(context, false, false),
          )
        : Pressable(onPressed: onPressed, builder: block);
  }
}

class _More extends StatelessWidget {
  final String text;
  final String label;
  final VoidCallback onPressed;

  const _More({
    required this.text,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    return Pressable(
      onPressed: onPressed,
      builder: (context, hovered, focused) => Semantics(
        label: label,
        child: ExcludeSemantics(
          child: Container(
            alignment: AlignmentDirectional.centerStart,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: hovered ? theme.colors.accent : null,
              borderRadius: BorderRadius.circular(theme.radiusSm),
              border: focused
                  ? Border.all(color: theme.colors.ring, width: 2)
                  : null,
            ),
            child: Text(
              text,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              style: theme.textStyle.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: hovered
                    ? theme.colors.accentForeground
                    : theme.colors.mutedForeground,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
