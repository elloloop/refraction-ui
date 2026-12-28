import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

/// What the screen has to show.
enum ScheduleLayoutState {
  /// The events are there.
  ready,

  /// The events are on their way.
  loading,

  /// Nothing is planned yet.
  empty,

  /// The events could not be loaded.
  error,
}

/// A calendar of events by day, week and month, and as a list on a phone.
class ScheduleLayout extends StatefulWidget {
  /// What the screen has to show.
  final ScheduleLayoutState state;

  /// Creates the screen.
  const ScheduleLayout({super.key, this.state = ScheduleLayoutState.ready});

  @override
  State<ScheduleLayout> createState() => _ScheduleLayoutState();
}

// ---------------------------------------------------------------------------
// Sample data. Replace it with what your server sends.
// ---------------------------------------------------------------------------

/// The moment the sample is looked at. In your app: `DateTime.now().toUtc()`,
/// renewed every minute.
final _now = _at(14, 14, 40);

/// [RefractionCalendar] always starts its weeks on Sunday, so the large
/// calendar does too: two calendars on one screen agree.
const _weekStartsOn = DateTime.sunday;
const _slotMinutes = 30;
const _dayMinutes = 24 * 60;
const _oneDay = Duration(days: 1);
const _untitled = 'Untitled event';

/// The words and date formats the calendar uses, for the texts around it.
const _words = RefractionEventCalendarLabels();

/// A moment of October 2026, in UTC.
DateTime _at(int day, [int hour = 0, int minute = 0]) =>
    DateTime.utc(2026, 10, day, hour, minute);

/// A time zone, and how far its clocks are from UTC on the sample's dates.
///
/// In your app start with the reader's own zone and ask the `timezone` package
/// for the distance: it changes with daylight saving time.
enum _Zone {
  newYork('New York', Duration(hours: -4)),
  london('London', Duration(hours: 1)),
  kolkata('Kolkata', Duration(hours: 5, minutes: 30)),
  tokyo('Tokyo', Duration(hours: 9));

  const _Zone(this.city, this._ahead);

  final String city;
  final Duration _ahead;

  /// What the clock on the wall says at [instant].
  DateTime clock(DateTime instant) => instant.add(_ahead);

  /// The instant at which the clock on the wall says [clock].
  DateTime instant(DateTime clock) => clock.subtract(_ahead);

  /// "New York (GMT-4)"
  String get label {
    final minutes = _ahead.inMinutes.abs();
    final rest = minutes % 60 == 0 ? '' : ':${minutes % 60}';
    final sign = _ahead.isNegative ? '-' : '+';
    return '$city (GMT$sign${minutes ~/ 60}$rest)';
  }
}

/// A calendar that can be shown or hidden.
enum _Source {
  mine('My calendar', RefractionEventCalendarColor.primary),
  team('Product team', RefractionEventCalendarColor.info),
  customers('Customer calls', RefractionEventCalendarColor.success),
  away('Time away', RefractionEventCalendarColor.warning),
  leah('Leah Osei', RefractionEventCalendarColor.muted, busyOnly: true);

  const _Source(this.title, this.color, {this.busyOnly = false});

  final String title;
  final RefractionEventCalendarColor color;

  /// Somebody else's calendar that shares when they are busy and nothing more.
  final bool busyOnly;

  /// The same colour for the small signs beside the name.
  ({Color fill, Color on}) colors(RefractionColors colors) => switch (this) {
    mine => (fill: colors.primary, on: colors.primaryForeground),
    team => (fill: colors.info, on: colors.infoForeground),
    customers => (fill: colors.success, on: colors.successForeground),
    away => (fill: colors.warning, on: colors.warningForeground),
    leah => (fill: colors.mutedForeground, on: colors.background),
  };
}

enum _Reply {
  going('Going'),
  maybe('Maybe'),
  none('No reply yet');

  const _Reply(this.label);

  final String label;

  Color color(RefractionColors colors) => switch (this) {
    going => colors.success,
    maybe => colors.warning,
    none => colors.mutedForeground,
  };
}

class _Entry {
  final String id;
  final String title;
  final _Source source;

  /// Timed: two instants. All day: two dates, the second being the day after
  /// the last.
  final DateTime start;
  final DateTime end;
  final bool allDay;
  final String? place;
  final List<(String, _Reply)> guests;
  final String? notes;

  const _Entry(
    this.id,
    this.title,
    this.source,
    this.start,
    this.end, {
    this.allDay = false,
    this.place,
    this.guests = const [],
    this.notes,
  });

  /// The event on the clock of [zone]. Whole days are the same in every zone.
  RefractionEventCalendarEvent on(_Zone zone) => RefractionEventCalendarEvent(
    id: id,
    title: title,
    start: allDay ? start : zone.clock(start),
    end: allDay ? end : zone.clock(end),
    allDay: allDay,
    color: source.color,
    category: source.title,
  );
}

final _sample = [
  for (final day in [2, 5, 7, 9, 12, 14, 16, 19, 21, 23, 26, 28, 30])
    _Entry(
      'stand-up-$day',
      'Team stand-up',
      _Source.team,
      _at(day, 13),
      _at(day, 13, 30),
      place: 'Video call',
    ),
  _Entry(
    'kick-off',
    'Quarter kick-off',
    _Source.team,
    _at(1, 14),
    _at(1, 16),
    place: 'Large meeting room',
  ),
  _Entry('budget', 'Budget check', _Source.mine, _at(8, 18), _at(8, 18, 45)),
  _Entry(
    'launch-week',
    'Launch week',
    _Source.team,
    _at(12),
    _at(17),
    allDay: true,
    notes:
        'Release 4.2 goes out on Friday. Keep Thursday afternoon free for the '
        'rehearsal.',
  ),
  _Entry(
    'roadmap',
    'Roadmap review',
    _Source.team,
    _at(12, 14),
    _at(12, 15, 30),
    place: 'Large meeting room',
  ),
  _Entry(
    'harbour',
    'Call with Harbour Books',
    _Source.customers,
    _at(12, 18),
    _at(12, 19),
    place: 'Video call',
  ),
  _Entry(
    'interview',
    'Interview: support lead',
    _Source.mine,
    _at(13, 15),
    _at(13, 16),
    place: 'Room 2',
  ),
  _Entry(
    'design',
    'Design review',
    _Source.team,
    _at(13, 15, 30),
    _at(13, 16, 30),
    place: 'Room 4',
  ),
  _Entry('leah-tuesday', 'Busy', _Source.leah, _at(13, 19), _at(13, 20)),
  _Entry(
    'pricing',
    'Pricing page review',
    _Source.team,
    _at(14, 14),
    _at(14, 15, 30),
    place: 'Room 4',
    guests: const [
      ('Mina Park', _Reply.going),
      ('Omar Haddad', _Reply.going),
      ('Elena Rossi', _Reply.maybe),
      ('Tom Becker', _Reply.none),
    ],
    notes:
        'Decide between the two layouts of the plan table. Read the test '
        'results before the meeting; they are pinned in the team channel.',
  ),
  _Entry(
    'juniper',
    'Call with Juniper Bakery',
    _Source.customers,
    _at(14, 15),
    _at(14, 16),
    place: 'Video call',
    guests: const [
      ('Dana Whitfield', _Reply.going),
      ('Omar Haddad', _Reply.maybe),
    ],
    notes: 'They want to add a second shop. Ask how many people need access.',
  ),
  _Entry('leah-wednesday', 'Busy', _Source.leah, _at(14, 15), _at(14, 15, 45)),
  _Entry(
    'release-notes',
    'Write the release notes',
    _Source.mine,
    _at(14, 18),
    _at(14, 19, 30),
  ),
  _Entry(
    'omar',
    'One-to-one with Omar',
    _Source.mine,
    _at(14, 20, 30),
    _at(14, 21),
    place: 'Room 2',
  ),
  _Entry(
    'mina-away',
    'Mina away',
    _Source.away,
    _at(15),
    _at(17),
    allDay: true,
  ),
  _Entry(
    'rehearsal',
    'Release rehearsal',
    _Source.team,
    _at(15, 17),
    _at(15, 18, 30),
    place: 'Video call',
  ),
  _Entry('release', 'Release 4.2', _Source.team, _at(16, 14), _at(16, 16)),
  _Entry(
    'week-review',
    'Look back at the week',
    _Source.mine,
    _at(16, 19),
    _at(16, 19, 30),
  ),
  _Entry(
    'elena-away',
    'Elena away',
    _Source.away,
    _at(20),
    _at(21),
    allDay: true,
  ),
  _Entry(
    'lantern',
    'Call with Lantern Travel',
    _Source.customers,
    _at(22, 15),
    _at(22, 15, 45),
    place: 'Video call',
  ),
  _Entry(
    'research',
    'Research read-out',
    _Source.team,
    _at(27, 17),
    _at(27, 18),
    place: 'Large meeting room',
  ),
];

// ---------------------------------------------------------------------------
// Dates and times. A clock on the wall is written as a UTC DateTime, so that
// no zone of the device and no change of the clocks gets into it.
// ---------------------------------------------------------------------------

DateTime _dayOf(DateTime moment) =>
    DateTime.utc(moment.year, moment.month, moment.day);

/// The date fields and the small month take days of the device's own zone.
DateTime _local(DateTime day) => DateTime(day.year, day.month, day.day);

int _minutesOf(DateTime moment) => moment.hour * 60 + moment.minute;

DateTime _weekOf(DateTime day) =>
    day.subtract(Duration(days: (day.weekday - _weekStartsOn + 7) % 7));

bool _overlap(
  RefractionEventCalendarEvent event,
  DateTime start,
  DateTime end,
) => event.start.isBefore(end) && event.end.isAfter(start);

bool _isOnDay(RefractionEventCalendarEvent event, DateTime day) =>
    _overlap(event, day, day.add(_oneDay));

DateTime _lastDayOf(RefractionEventCalendarEvent event) =>
    _dayOf(event.end.subtract(const Duration(minutes: 1)));

/// "10:00 AM – 11:30 AM", "All day" or "All day, Oct 12 – Oct 16"
String _timeText(RefractionEventCalendarEvent event) {
  final first = _dayOf(event.start);
  final last = _lastDayOf(event);
  final days = '${_words.shortDate(first)} – ${_words.shortDate(last)}';
  final start = _words.time(_minutesOf(event.start));
  final end = _words.time(_minutesOf(event.end));
  return switch ((event.allDay, first == last)) {
    (true, true) => _words.allDay,
    (true, false) => '${_words.allDay}, $days',
    (false, true) => '$start – $end',
    (false, false) =>
      '${_words.shortDate(first)}, $start – ${_words.shortDate(last)}, $end',
  };
}

/// The time with its day. An event of several days names them in its time.
String _whenText(RefractionEventCalendarEvent event) {
  final first = _dayOf(event.start);
  final time = _timeText(event);
  return first == _lastDayOf(event) ? '${_words.longDate(first)}, $time' : time;
}

/// 7 AM to 8 PM, and more when an event lies outside: the grid leaves out what
/// does not fit its hours.
(int, int) _visibleHours(Iterable<RefractionEventCalendarEvent> events) {
  var (from, to) = (7, 20);
  for (final event in events.where((event) => !event.allDay)) {
    if (_dayOf(event.start) != _lastDayOf(event)) return (0, 24);
    final minutes = event.end.difference(_dayOf(event.start)).inMinutes;
    from = math.min(from, event.start.hour);
    to = math.max(to, (minutes / 60).ceil());
  }
  return (from, to);
}

// ---------------------------------------------------------------------------
// The screen
// ---------------------------------------------------------------------------

/// What to do with the event whose details are open beside it.
enum _Choice { open, edit }

class _ScheduleLayoutState extends State<ScheduleLayout> {
  late ScheduleLayoutState _state;
  late List<_Entry> _entries;

  /// The event saved last, which a cascade always shows.
  String? _lastSaved;
  final _hidden = <_Source>{};
  _Zone _zone = _Zone.newYork;
  RefractionEventCalendarView _view = RefractionEventCalendarView.week;
  late DateTime _date = _today;
  String? _pageId;
  int _created = 0;

  /// Where the calendar is pressed now, for the details beside that place.
  Offset? _pressedAt;

  /// What had the keyboard's focus when the page of an event was opened.
  FocusNode? _openedFrom;

  DateTime get _today => _dayOf(_zone.clock(_now));

  bool get _isReady =>
      _state == ScheduleLayoutState.ready ||
      _state == ScheduleLayoutState.empty;

  @override
  void initState() {
    super.initState();
    _load(widget.state);
  }

  @override
  void didUpdateWidget(ScheduleLayout oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state != oldWidget.state) _load(widget.state);
  }

  void _load(ScheduleLayoutState state) {
    _state = state;
    _entries = state == ScheduleLayoutState.empty ? [] : [..._sample];
    _pageId = null;
  }

  _Entry? _entryOf(String? id) =>
      _entries.where((entry) => entry.id == id).firstOrNull;

  /// The events of the calendars that are shown, on the clock of the zone.
  List<RefractionEventCalendarEvent> get _events => [
    if (_isReady)
      for (final entry in _entries)
        if (!_hidden.contains(entry.source)) entry.on(_zone),
  ];

  /// The first day of the period on screen and the day after its last.
  (DateTime, DateTime) _period(RefractionEventCalendarView view) {
    switch (view) {
      case RefractionEventCalendarView.day:
        return (_date, _date.add(_oneDay));
      case RefractionEventCalendarView.week:
        final first = _weekOf(_date);
        return (first, first.add(_oneDay * 7));
      case RefractionEventCalendarView.month:
        return (
          DateTime.utc(_date.year, _date.month),
          DateTime.utc(_date.year, _date.month + 1),
        );
    }
  }

  // --- Events -------------------------------------------------------------

  /// "New event", without a chosen time: the next half hour of today, or 9 AM
  /// of the day on screen.
  void _create(RefractionEventCalendarView view, {DateTime? day}) {
    final (first, end) = _period(view);
    final showsToday = !_today.isBefore(first) && _today.isBefore(end);
    final target = day ?? (showsToday ? _today : _date);
    final now = _minutesOf(_zone.clock(_now));
    final start = target.add(
      Duration(
        minutes: target == _today
            ? (now ~/ _slotMinutes + 1) * _slotMinutes
            : 9 * 60,
      ),
    );
    _fillIn(_Draft.of(start, start.add(const Duration(minutes: _slotMinutes))));
  }

  Future<void> _edit(_Entry entry) {
    final event = entry.on(_zone);
    return _fillIn(
      _Draft.of(
        event.start,
        event.end,
        allDay: event.allDay,
      ).copyWith(id: entry.id, title: entry.title, source: entry.source),
    );
  }

  Future<void> _fillIn(_Draft draft) async {
    final saved = await RefractionDialog.show<_Draft>(
      context: context,
      title: Text(draft.id == null ? 'New event' : 'Edit event'),
      content: _EventForm(draft: draft, zone: _zone, events: _events),
      // The form has its own, which know what was filled in.
      actions: const [],
    );
    if (saved == null || !mounted) return;
    final old = _entryOf(saved.id);
    final title = saved.title.trim();
    final entry = _Entry(
      old?.id ?? 'new-${_created += 1}',
      title.isEmpty ? _untitled : title,
      saved.source,
      saved.allDay ? saved.day : _zone.instant(saved.startsAt),
      saved.allDay ? saved.lastDay.add(_oneDay) : _zone.instant(saved.endsAt),
      allDay: saved.allDay,
      place: old?.place,
      guests: old?.guests ?? const [],
      notes: old?.notes,
    );
    setState(() {
      _lastSaved = entry.id;
      _entries = [
        for (final other in _entries)
          if (other.id != entry.id) other,
        entry,
      ];
      // What was just saved is on screen: its calendar is shown and its day is
      // in view.
      _hidden.remove(entry.source);
      _date = saved.day;
    });
  }

  void _delete(_Entry entry) {
    setState(() {
      _entries = [
        for (final other in _entries)
          if (other != entry) other,
      ];
      _pageId = null;
    });
    unawaited(
      RefractionSnackbar.show(
        context: context,
        message: '${entry.title} deleted',
        actionLabel: 'Undo',
        onAction: () {
          if (mounted) setState(() => _entries = [..._entries, entry]);
        },
      ),
    );
  }

  /// Shows the details beside the event that was pressed.
  Future<void> _peek(String id) async {
    final entry = _entryOf(id);
    if (entry == null) return;
    final focused = FocusManager.instance.primaryFocus;
    final choice = await _showDetails(
      context,
      entry: entry,
      zone: _zone,
      beside: _pressedAt ?? focused?.rect.centerRight,
    );
    if (!mounted) return;
    switch (choice) {
      case _Choice.open:
        _openPage(id, from: focused);
      case _Choice.edit:
        await _edit(entry);
      case null:
    }
  }

  void _openPage(String id, {FocusNode? from}) {
    _openedFrom = from ?? FocusManager.instance.primaryFocus;
    setState(() => _pageId = id);
  }

  void _closePage() {
    setState(() => _pageId = null);
    // Once the calendar can have the focus again.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_openedFrom?.context != null) _openedFrom!.requestFocus();
    });
  }

  // --- Layout -------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final page = _entryOf(_pageId);
    return PopScope(
      canPop: page == null,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _closePage();
      },
      child: Scaffold(
        backgroundColor: context.refractionColors.background,
        body: SafeArea(
          bottom: false,
          child: Stack(
            children: [
              // Kept under the page, so that it is where it was on the way back.
              Positioned.fill(
                child: ExcludeFocus(
                  excluding: page != null,
                  child: Offstage(
                    offstage: page != null,
                    child: LayoutBuilder(builder: _calendar),
                  ),
                ),
              ),
              if (page != null)
                Positioned.fill(
                  child: _EventPage(
                    entry: page,
                    zone: _zone,
                    onBack: _closePage,
                    onEdit: () => _edit(page),
                    onDelete: () => _delete(page),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _calendar(BuildContext context, BoxConstraints constraints) {
    final line = BorderSide(color: context.refractionColors.border);
    final phone = constraints.maxWidth < 768;
    final wide = constraints.maxWidth >= 1024;
    // On a phone the period is always a week.
    final view = phone ? RefractionEventCalendarView.week : _view;
    final events = _events;
    final size = phone
        ? RefractionButtonSize.lg
        : RefractionButtonSize.defaultSize;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: phone ? 16 : 24,
            vertical: 16,
          ),
          decoration: BoxDecoration(border: Border(bottom: line)),
          child: RefractionPageHeader(
            title: const Text('Calendar'),
            description: _summary(events, view, phone: phone),
            actions: [
              // On a phone this stands with the week, so that the main button
              // fits beside the title.
              if (!wide && !phone)
                RefractionButton(
                  variant: RefractionButtonVariant.outline,
                  size: size,
                  onPressed: _showPanel,
                  child: const Text('Calendars'),
                ),
              RefractionButton(
                size: size,
                onPressed: _isReady ? () => _create(view) : null,
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [Icon(Icons.add), Text('New event')],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (wide)
                Container(
                  width: 256,
                  decoration: BoxDecoration(
                    border: BorderDirectional(end: line),
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: _panel(setState),
                  ),
                ),
              Expanded(
                child: switch (_state) {
                  ScheduleLayoutState.error => _failure(),
                  _ when phone => _Agenda(
                    firstDay: _weekOf(_date),
                    today: _today,
                    now: _zone.clock(_now),
                    events: events,
                    placeOf: (id) => _entryOf(id)?.place,
                    loading: !_isReady,
                    onDateChanged: (day) => setState(() => _date = day),
                    onOpen: _openPage,
                    onAdd: (day) => _create(view, day: day),
                    onCalendars: _showPanel,
                  ),
                  _ => _grid(events, constraints.maxHeight),
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// How much there is in the period, said aloud when it changes.
  Widget _summary(
    List<RefractionEventCalendarEvent> events,
    RefractionEventCalendarView view, {
    required bool phone,
  }) {
    if (_isReady && _hidden.length == _Source.values.length) {
      return Wrap(
        spacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Semantics(
            liveRegion: true,
            child: const Text('All calendars are hidden.'),
          ),
          IntrinsicWidth(
            child: RefractionButton(
              variant: RefractionButtonVariant.link,
              size: RefractionButtonSize.sm,
              onPressed: () => setState(_hidden.clear),
              child: const Text('Show all'),
            ),
          ),
        ],
      );
    }
    final (first, end) = _period(view);
    final count = events.where((event) => _overlap(event, first, end)).length;
    final text = switch (count) {
      _ when !_isReady => '${_zone.city} time',
      0 =>
        'No events in this ${view.name}. Press '
            '${phone ? 'New event' : 'an empty time'} to add one.',
      1 => '1 event in this ${view.name}, ${_zone.city} time',
      _ => '$count events in this ${view.name}, ${_zone.city} time',
    };
    return Semantics(liveRegion: true, child: Text(text));
  }

  Widget _failure() => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: RefractionEmptyState(
        tone: RefractionEmptyStateTone.danger,
        icon: const Icon(Icons.error_outline),
        title: const Text('Events could not be loaded'),
        description: const Text(
          'Your events are safe. Check your connection and try again.',
        ),
        actions: [
          RefractionButton(
            variant: RefractionButtonVariant.outline,
            onPressed: () => setState(() => _load(ScheduleLayoutState.ready)),
            child: const Text('Try again'),
          ),
        ],
      ),
    ),
  );

  Widget _grid(List<RefractionEventCalendarEvent> events, double height) {
    final (from, to) = _visibleHours(events);
    return Stack(
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Listener(
            onPointerDown: (press) => _pressedAt = press.position,
            // After the press has done its work; the next one may be a key.
            onPointerUp: (_) => scheduleMicrotask(() => _pressedAt = null),
            onPointerCancel: (_) => _pressedAt = null,
            child: RefractionEventCalendar(
              events: events,
              now: _zone.clock(_now),
              // Quiet fills, and titles that stay readable where times overlap.
              eventAppearance: RefractionEventCalendarAppearance.tint,
              eventOverlap: RefractionEventCalendarOverlap.cascade,
              leadEventId: _lastSaved,
              view: _view,
              onViewChanged: (view) => setState(() => _view = view),
              date: _date,
              onDateChanged: (day) => setState(() => _date = _dayOf(day)),
              weekStartsOn: _weekStartsOn,
              slotMinutes: _slotMinutes,
              dayStartHour: from,
              dayEndHour: to,
              // What the window leaves under the header, the days and the
              // events of whole days.
              height: math.max(384, height - 340),
              onSelectEvent: (event) => _peek(event.id),
              onCreate: _isReady
                  ? (range) => _fillIn(
                      _Draft.of(range.start, range.end, allDay: range.allDay),
                    )
                  : null,
            ),
          ),
        ),
        if (!_isReady)
          Positioned.fill(
            child: IgnorePointer(
              child: Center(
                child: Semantics(
                  liveRegion: true,
                  child: const RefractionStatusBadge(
                    label: 'Loading events',
                    variant: RefractionBadgeVariant.secondary,
                    pulsing: true,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  // --- A month to jump with, the calendars and the time zone --------------

  /// Where there is no room for the panel beside the calendar.
  void _showPanel() => RefractionSheet.show<void>(
    context: context,
    title: const Text('Calendars'),
    description: const Text(
      'Choose a day, the calendars to show and the time zone.',
    ),
    content: StatefulBuilder(
      builder: (context, refresh) => _panel((change) {
        setState(change);
        refresh(() {});
      }),
    ),
    actions: [
      Builder(
        builder: (sheet) => RefractionButton(
          onPressed: () => Navigator.of(sheet).pop(),
          child: const Text('Done'),
        ),
      ),
    ],
  );

  Widget _panel(StateSetter change) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final type = theme.resolvedTypography;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 24,
      children: [
        RefractionCalendar(
          initialMonth: DateTime(_date.year, _date.month),
          selectedDate: _local(_date),
          // A press on the chosen day lets go of it; here one is always chosen.
          onDateSelected: (day) {
            if (day != null) change(() => _date = _dayOf(day));
          },
          style: const RefractionCalendarStyle(
            padding: EdgeInsets.zero,
            daySize: 30,
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Semantics(
              header: true,
              headingLevel: 2,
              child: Text(
                'Calendars',
                style: type.body.copyWith(
                  color: colors.foreground,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            for (final source in _Source.values)
              if (source.colors(colors) case (:final fill, :final on))
                RefractionField(
                  label: source.title,
                  hint: source.busyOnly ? 'Busy times only' : null,
                  layout: RefractionFieldLayout.inline,
                  child: RefractionCheckbox(
                    value: !_hidden.contains(source),
                    onChanged: (shown) => change(
                      () => shown ?? false
                          ? _hidden.remove(source)
                          : _hidden.add(source),
                    ),
                    // The box has the colour that the events have.
                    style: RefractionCheckboxStyle(
                      borderColor: fill,
                      checkedBackground: fill,
                      foreground: on,
                    ),
                  ),
                ),
          ],
        ),
        RefractionField(
          label: 'Time zone',
          child: RefractionFieldControl(
            child: RefractionSelect<_Zone>(
              value: _zone,
              onChanged: (zone) => change(() => _zone = zone ?? _zone),
              items: [
                for (final zone in _Zone.values)
                  DropdownMenuItem(value: zone, child: Text(zone.label)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Event details: beside the event, then on a page
// ---------------------------------------------------------------------------

/// Shows the details of [entry] next to the point [beside].
///
/// `RefractionPopover` opens only from a trigger of its own, and the events are
/// drawn by the calendar. A route gives what a popover needs: Escape and a
/// press outside close it, and the focus goes back to the event.
Future<_Choice?> _showDetails(
  BuildContext context, {
  required _Entry entry,
  required _Zone zone,
  required Offset? beside,
}) {
  final theme = context.refractionTheme;
  return showGeneralDialog<_Choice>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close event details',
    barrierColor: Colors.transparent,
    transitionDuration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : theme.motionDuration,
    pageBuilder: (context, _, _) => RefractionTheme(
      data: theme,
      child: CustomSingleChildLayout(
        delegate: _Beside(
          beside,
          room: MediaQuery.paddingOf(context) + const EdgeInsets.all(8),
        ),
        child: _EventDetails(entry: entry, zone: zone),
      ),
    ),
  );
}

/// To the right of a point, or to its left where there is no room; always
/// inside the window. Without a point it starts from the middle.
class _Beside extends SingleChildLayoutDelegate {
  const _Beside(this.point, {required this.room});

  final Offset? point;

  /// What stays free at the edges of the window.
  final EdgeInsets room;

  static const _gap = 12.0;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen().deflate(room);

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final free = room.deflateRect(Offset.zero & size);
    final point = this.point ?? free.center;
    final right = point.dx + _gap;
    final fits = right + childSize.width <= free.right;
    final x = fits ? right : point.dx - _gap - childSize.width;
    final y = point.dy - childSize.height / 3;
    return Offset(
      math.max(free.left, x),
      y.clamp(free.top, math.max(free.top, free.bottom - childSize.height)),
    );
  }

  @override
  bool shouldRelayout(_Beside oldDelegate) =>
      oldDelegate.point != point || oldDelegate.room != room;
}

class _EventDetails extends StatelessWidget {
  const _EventDetails({required this.entry, required this.zone});

  final _Entry entry;
  final _Zone zone;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final type = theme.resolvedTypography;
    final body = type.body.copyWith(color: colors.popoverForeground);
    final quiet = body.copyWith(color: colors.mutedForeground);
    final corners = BorderRadius.circular(theme.radiusLg);
    void close([_Choice? choice]) => Navigator.of(context).pop(choice);

    return Semantics(
      namesRoute: true,
      explicitChildNodes: true,
      label: 'Event details',
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: corners,
          boxShadow: theme.elevationMd,
        ),
        child: Material(
          color: colors.popover,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: corners,
            side: BorderSide(color: colors.border),
          ),
          child: SizedBox(
            width: 320,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                spacing: 12,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 12,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: _Swatch(entry.source),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 4,
                          children: [
                            Text(
                              entry.title,
                              style: body.copyWith(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(_whenText(entry.on(zone)), style: quiet),
                            if (!entry.allDay)
                              Text('${zone.city} time', style: quiet),
                          ],
                        ),
                      ),
                      RefractionIconButton(
                        icon: const Icon(Icons.close),
                        label: 'Close',
                        size: RefractionIconButtonSize.sm,
                        minTapTarget: 32,
                        showTooltip: false,
                        onPressed: close,
                      ),
                    ],
                  ),
                  if (entry.source.busyOnly)
                    Text(_busyOnlyText(entry.source), style: body)
                  else ...[
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        if (entry.place case final place?)
                          Text(place, style: body),
                        if (entry.guests.isNotEmpty)
                          Text(
                            [
                              for (final (name, _) in entry.guests) name,
                            ].join(', '),
                            style: body,
                          ),
                        Text(entry.source.title, style: quiet),
                      ],
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        IntrinsicWidth(
                          child: RefractionButton(
                            size: RefractionButtonSize.sm,
                            onPressed: () => close(_Choice.open),
                            child: const Text('Open event'),
                          ),
                        ),
                        IntrinsicWidth(
                          child: RefractionButton(
                            size: RefractionButtonSize.sm,
                            variant: RefractionButtonVariant.outline,
                            onPressed: () => close(_Choice.edit),
                            child: const Text('Edit'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String _busyOnlyText(_Source source) =>
    '${source.title} shares only the times when they are busy.';

/// The colour of a calendar beside its name, which says the same in words.
class _Swatch extends StatelessWidget {
  const _Swatch(this.source);

  final _Source source;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 12,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: source.colors(context.refractionColors).fill,
        borderRadius: BorderRadius.circular(3),
      ),
    ),
  );
}

class _EventPage extends StatelessWidget {
  const _EventPage({
    required this.entry,
    required this.zone,
    required this.onBack,
    required this.onEdit,
    required this.onDelete,
  });

  final _Entry entry;
  final _Zone zone;
  final VoidCallback onBack;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final type = theme.resolvedTypography;
    final body = type.body.copyWith(color: colors.foreground);
    final source = entry.source;

    Widget fact(String label, Widget value) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [
        SizedBox(
          width: 96,
          child: Text(
            label,
            style: body.copyWith(color: colors.mutedForeground),
          ),
        ),
        Expanded(child: value),
      ],
    );

    return FocusScope(
      autofocus: true,
      child: Semantics(
        scopesRoute: true,
        namesRoute: true,
        explicitChildNodes: true,
        label: entry.title,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: IntrinsicWidth(
                      child: RefractionButton(
                        variant: RefractionButtonVariant.ghost,
                        size: RefractionButtonSize.lg,
                        onPressed: onBack,
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 8,
                          children: [
                            Icon(Icons.chevron_left),
                            Text('Back to calendar'),
                          ],
                        ),
                      ),
                    ),
                  ),
                  RefractionPageHeader(
                    title: Text(entry.title),
                    description: Text(_whenText(entry.on(zone))),
                    actions: [
                      if (!source.busyOnly) ...[
                        RefractionButton(
                          variant: RefractionButtonVariant.outline,
                          onPressed: onDelete,
                          child: const Text('Delete'),
                        ),
                        RefractionButton(
                          onPressed: onEdit,
                          child: const Text('Edit event'),
                        ),
                      ],
                    ],
                  ),
                  Divider(height: 17, thickness: 1, color: colors.border),
                  if (!entry.allDay)
                    fact('Time zone', Text(zone.city, style: body)),
                  if (entry.place case final place?)
                    fact('Place', Text(place, style: body)),
                  fact(
                    'Calendar',
                    Row(
                      spacing: 8,
                      children: [
                        _Swatch(source),
                        Flexible(child: Text(source.title, style: body)),
                      ],
                    ),
                  ),
                  if (source.busyOnly)
                    fact('Details', Text(_busyOnlyText(source), style: body)),
                  if (entry.notes case final notes?)
                    fact('Notes', Text(notes, style: body)),
                  if (entry.guests.isNotEmpty) ..._guests(body, colors),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _guests(TextStyle body, RefractionColors colors) => [
    const SizedBox(height: 8),
    Semantics(
      header: true,
      headingLevel: 2,
      child: Text(
        'Guests (${entry.guests.length})',
        style: body.copyWith(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    for (final (name, reply) in entry.guests)
      Row(
        spacing: 12,
        children: [
          ExcludeSemantics(
            child: RefractionAvatar(
              fallbackText: [
                for (final word in name.split(' ')) word[0],
              ].join(),
              size: 32,
            ),
          ),
          Expanded(child: Text(name, style: body)),
          RefractionStatusBadge(
            label: reply.label,
            dotColor: reply.color(colors),
          ),
        ],
      ),
  ];
}

// ---------------------------------------------------------------------------
// Agenda: the week as a list, for a phone
// ---------------------------------------------------------------------------

class _Agenda extends StatefulWidget {
  const _Agenda({
    required this.firstDay,
    required this.today,
    required this.now,
    required this.events,
    required this.placeOf,
    required this.loading,
    required this.onDateChanged,
    required this.onOpen,
    required this.onAdd,
    required this.onCalendars,
  });

  final VoidCallback onCalendars;
  final DateTime firstDay;
  final DateTime today;

  /// The time on the clock of the zone.
  final DateTime now;
  final List<RefractionEventCalendarEvent> events;
  final String? Function(String id) placeOf;
  final bool loading;
  final ValueChanged<DateTime> onDateChanged;
  final ValueChanged<String> onOpen;
  final ValueChanged<DateTime> onAdd;

  @override
  State<_Agenda> createState() => _AgendaState();
}

class _AgendaState extends State<_Agenda> {
  final _sections = List.generate(7, (_) => GlobalKey());

  List<DateTime> get _days => [
    for (var i = 0; i < 7; i++) widget.firstDay.add(_oneDay * i),
  ];

  @override
  void initState() {
    super.initState();
    _startAtToday();
  }

  @override
  void didUpdateWidget(_Agenda oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.firstDay != oldWidget.firstDay) _startAtToday();
  }

  /// The week that holds today opens at today; any other week at its first day.
  void _startAtToday() => WidgetsBinding.instance.addPostFrameCallback(
    (_) => _scrollTo(widget.today, Duration.zero),
  );

  void _scrollTo(DateTime day, Duration duration) {
    if (!mounted) return;
    final section = _sections[math.max(0, _days.indexOf(day))].currentContext;
    if (section == null) return;
    unawaited(Scrollable.ensureVisible(section, duration: duration));
  }

  void _goTo(DateTime day) => _scrollTo(
    day,
    MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : context.refractionTheme.motionDuration,
  );

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final type = theme.resolvedTypography;
    final days = _days;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 0),
          child: Row(
            spacing: 4,
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  headingLevel: 2,
                  liveRegion: true,
                  child: Text(
                    _words.weekTitle(days.first, days.last),
                    style: type.body.copyWith(
                      color: colors.foreground,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              RefractionButton(
                variant: RefractionButtonVariant.outline,
                size: RefractionButtonSize.lg,
                onPressed: () {
                  widget.onDateChanged(widget.today);
                  _goTo(widget.today);
                },
                child: Text(_words.today),
              ),
              RefractionIconButton(
                icon: const Icon(Icons.calendar_month_outlined),
                label: 'Calendars',
                onPressed: widget.onCalendars,
              ),
              RefractionIconButton(
                icon: const Icon(Icons.chevron_left),
                label: 'Previous week',
                onPressed: () =>
                    widget.onDateChanged(days.first.subtract(_oneDay * 7)),
              ),
              RefractionIconButton(
                icon: const Icon(Icons.chevron_right),
                label: 'Next week',
                onPressed: () =>
                    widget.onDateChanged(days.first.add(_oneDay * 7)),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: colors.border)),
          ),
          child: Row(
            children: [
              for (final day in days) Expanded(child: _dayButton(day)),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (index, day) in days.indexed)
                  Column(
                    key: _sections[index],
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [_dayHeader(day), _dayEvents(day)],
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  List<RefractionEventCalendarEvent> _eventsOn(DateTime day) =>
      [
        for (final event in widget.events)
          if (_isOnDay(event, day)) event,
      ]..sort((a, b) {
        if (a.allDay != b.allDay) return a.allDay ? -1 : 1;
        return a.start.compareTo(b.start);
      });

  /// One day of the week: goes to that day in the list.
  Widget _dayButton(DateTime day) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final type = theme.resolvedTypography;
    final isToday = day == widget.today;
    final count = _eventsOn(day).length;
    return Semantics(
      button: true,
      label: [
        _words.longDate(day),
        if (isToday) _words.today,
        _words.eventCount(count),
      ].join(', '),
      excludeSemantics: true,
      onTap: () => _goTo(day),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(theme.radiusMd),
          hoverColor: colors.muted,
          focusColor: colors.accent,
          onTap: () => _goTo(day),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              spacing: 4,
              children: [
                Text(
                  _words.weekdays[day.weekday - 1],
                  style: type.caption.copyWith(color: colors.mutedForeground),
                ),
                Container(
                  constraints: const BoxConstraints(
                    minWidth: 28,
                    minHeight: 28,
                  ),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isToday ? colors.primary : null,
                  ),
                  child: Text(
                    '${day.day}',
                    style: type.body.copyWith(
                      fontWeight: FontWeight.w500,
                      color: isToday
                          ? colors.primaryForeground
                          : colors.foreground,
                    ),
                  ),
                ),
                SizedBox.square(
                  dimension: 4,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: count > 0 ? colors.mutedForeground : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _dayHeader(DateTime day) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    final body = theme.resolvedTypography.body;
    return Container(
      padding: const EdgeInsetsDirectional.only(start: 16, end: 8),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              headingLevel: 3,
              child: Text.rich(
                TextSpan(
                  text:
                      '${_words.weekdays[day.weekday - 1]}, '
                      '${_words.shortDate(day)}',
                  children: [
                    if (day == widget.today)
                      TextSpan(
                        text: '  ${_words.today}',
                        style: TextStyle(
                          color: colors.mutedForeground,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                  ],
                ),
                style: body.copyWith(
                  color: colors.foreground,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          RefractionIconButton(
            icon: const Icon(Icons.add),
            label: 'New event on ${_words.longDate(day)}',
            onPressed: widget.loading ? null : () => widget.onAdd(day),
          ),
        ],
      ),
    );
  }

  Widget _dayEvents(DateTime day) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    if (widget.loading) {
      return Semantics(
        label: day == widget.firstDay ? 'Loading events' : null,
        liveRegion: day == widget.firstDay,
        child: const Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              RefractionSkeleton(shape: SkeletonShape.text, width: 220),
              RefractionSkeleton(shape: SkeletonShape.text, width: 140),
            ],
          ),
        ),
      );
    }
    final events = _eventsOn(day);
    if (events.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          'Nothing planned',
          style: theme.resolvedTypography.body.copyWith(
            color: colors.mutedForeground,
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.all(8),
      child: RefractionListItemGroup(
        kind: RefractionListKind.navigation,
        children: [
          for (final event in events)
            RefractionListItem(
              key: ValueKey((day, event.id)),
              leading: _Bar(_colorOf(event)),
              title: Text(event.title),
              subtitle: Text(
                [
                  _timeText(event),
                  ?widget.placeOf(event.id),
                  ?event.category,
                ].join(' · '),
              ),
              trailing:
                  !event.allDay &&
                      !event.start.isAfter(widget.now) &&
                      event.end.isAfter(widget.now)
                  ? const RefractionBadge(
                      variant: RefractionBadgeVariant.secondary,
                      child: Text('Now'),
                    )
                  : null,
              onTap: () => widget.onOpen(event.id),
            ),
        ],
      ),
    );
  }

  Color _colorOf(RefractionEventCalendarEvent event) => _Source.values
      .firstWhere((source) => source.color == event.color)
      .colors(context.refractionColors)
      .fill;
}

/// The colour of an event's calendar, at the start of its row.
class _Bar extends StatelessWidget {
  const _Bar(this.color);

  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 4,
    height: 36,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(2),
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// New event and Edit event
// ---------------------------------------------------------------------------

class _Draft {
  /// Set when an event is being edited.
  final String? id;
  final String title;
  final _Source source;
  final bool allDay;
  final DateTime day;

  /// The last day of an event of whole days.
  final DateTime lastDay;

  /// Minutes since midnight. An end at or before the start is on the next day.
  final int start;
  final int end;

  const _Draft({
    this.id,
    this.title = '',
    this.source = _Source.mine,
    required this.allDay,
    required this.day,
    required this.lastDay,
    required this.start,
    required this.end,
  });

  /// A draft from [from] to [to] on the clock.
  factory _Draft.of(DateTime from, DateTime to, {bool allDay = false}) =>
      _Draft(
        allDay: allDay,
        day: _dayOf(from),
        lastDay: allDay ? _dayOf(to).subtract(_oneDay) : _dayOf(from),
        start: allDay ? 9 * 60 : _minutesOf(from),
        end: allDay ? 9 * 60 + _slotMinutes : _minutesOf(to),
      );

  DateTime get startsAt => day.add(Duration(minutes: start));

  DateTime get endsAt =>
      day.add(Duration(minutes: end > start ? end : end + _dayMinutes));

  _Draft copyWith({
    String? id,
    String? title,
    _Source? source,
    bool? allDay,
    DateTime? day,
    DateTime? lastDay,
    int? start,
    int? end,
  }) => _Draft(
    id: id ?? this.id,
    title: title ?? this.title,
    source: source ?? this.source,
    allDay: allDay ?? this.allDay,
    day: day ?? this.day,
    lastDay: lastDay ?? this.lastDay,
    start: start ?? this.start,
    end: end ?? this.end,
  );
}

class _EventForm extends StatefulWidget {
  const _EventForm({
    required this.draft,
    required this.zone,
    required this.events,
  });

  final _Draft draft;
  final _Zone zone;

  /// The events on screen, to say which ones the new one overlaps.
  final List<RefractionEventCalendarEvent> events;

  @override
  State<_EventForm> createState() => _EventFormState();
}

class _EventFormState extends State<_EventForm> {
  late _Draft _draft = widget.draft;
  late final _title = TextEditingController(text: widget.draft.title);

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  void _set(_Draft draft) => setState(() => _draft = draft);

  void _save() =>
      Navigator.of(context).pop(_draft.copyWith(title: _title.text));

  /// "Overlaps Pricing page review, 10:00 AM – 11:30 AM, and 2 more."
  String? get _overlaps {
    if (_draft.allDay) return null;
    final others = [
      for (final event in widget.events)
        if (!event.allDay &&
            event.id != _draft.id &&
            _overlap(event, _draft.startsAt, _draft.endsAt))
          event,
    ]..sort((a, b) => a.start.compareTo(b.start));
    if (others.isEmpty) return null;
    final more = others.length == 1 ? '' : ', and ${others.length - 1} more';
    return 'Overlaps ${others.first.title}, ${_timeText(others.first)}$more.';
  }

  static TimeOfDay _time(int minutes) =>
      TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);

  static int _minutes(TimeOfDay time) => time.hour * 60 + time.minute;

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final quiet = theme.resolvedTypography.body.copyWith(
      color: theme.colors.mutedForeground,
    );
    final draft = _draft;
    return SizedBox(
      width: 440,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            Text(
              draft.allDay
                  ? 'An all-day event has the same date in every time zone.'
                  : 'Times are in ${widget.zone.city} time.',
              style: quiet,
            ),
            RefractionField(
              label: 'Title',
              child: RefractionInput(
                controller: _title,
                placeholder: _untitled,
                onSubmitted: (_) => _save(),
              ),
            ),
            RefractionField(
              label: 'All day',
              layout: RefractionFieldLayout.inline,
              child: RefractionCheckbox(
                value: draft.allDay,
                onChanged: (allDay) =>
                    _set(draft.copyWith(allDay: allDay ?? false)),
              ),
            ),
            if (draft.allDay) ..._days() else ..._times(),
            RefractionField(
              label: 'Calendar',
              child: RefractionFieldControl(
                child: RefractionSelect<_Source>(
                  value: draft.source,
                  onChanged: (source) => _set(draft.copyWith(source: source)),
                  items: [
                    for (final source in _Source.values)
                      if (!source.busyOnly)
                        DropdownMenuItem(
                          value: source,
                          child: Text(source.title),
                        ),
                  ],
                ),
              ),
            ),
            if (_overlaps case final overlaps?)
              Semantics(liveRegion: true, child: Text(overlaps, style: quiet)),
            OverflowBar(
              alignment: MainAxisAlignment.end,
              overflowAlignment: OverflowBarAlignment.end,
              spacing: 8,
              overflowSpacing: 8,
              children: [
                IntrinsicWidth(
                  child: RefractionButton(
                    variant: RefractionButtonVariant.outline,
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                ),
                IntrinsicWidth(
                  child: RefractionButton(
                    onPressed: _save,
                    child: Text(
                      draft.id == null ? 'Create event' : 'Save changes',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _days() => [
    RefractionField(
      label: 'First day',
      child: RefractionDatePicker(
        value: _local(_draft.day),
        onChanged: (date) {
          final day = _dayOf(date);
          _set(
            _draft.copyWith(
              day: day,
              lastDay: _draft.lastDay.isBefore(day) ? day : null,
            ),
          );
        },
      ),
    ),
    RefractionField(
      label: 'Last day',
      child: RefractionDatePicker(
        value: _local(_draft.lastDay),
        minDate: _local(_draft.day),
        onChanged: (date) => _set(_draft.copyWith(lastDay: _dayOf(date))),
      ),
    ),
  ];

  List<Widget> _times() => [
    RefractionField(
      label: 'Date',
      child: RefractionDatePicker(
        value: _local(_draft.day),
        onChanged: (date) =>
            _set(_draft.copyWith(day: _dayOf(date), lastDay: _dayOf(date))),
      ),
    ),
    Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [
        Expanded(
          child: RefractionField(
            label: 'Start',
            child: RefractionTimePicker(
              value: _time(_draft.start),
              onChanged: (time) {
                if (time == null) return;
                // Moving the start keeps the length.
                final start = _minutes(time);
                final end = _draft.end + start - _draft.start;
                _set(_draft.copyWith(start: start, end: end % _dayMinutes));
              },
            ),
          ),
        ),
        Expanded(
          child: RefractionField(
            label: 'End',
            hint: _draft.end <= _draft.start ? 'Ends the next day.' : null,
            child: RefractionTimePicker(
              value: _time(_draft.end),
              start: _time(_draft.start),
              onChanged: (time) {
                if (time != null) _set(_draft.copyWith(end: _minutes(time)));
              },
            ),
          ),
        ),
      ],
    ),
  ];
}
