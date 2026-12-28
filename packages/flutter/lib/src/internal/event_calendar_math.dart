import 'dart:math' as math;

/// Dates and layout for the event calendar.
///
/// A day is a UTC midnight, and days are counted by calendar fields, so a
/// daylight-saving change never moves one. A moment is its wall clock: whole
/// minutes since 1970-01-01 00:00 as the clock on the wall shows them.
const minutesPerDay = 24 * 60;

/// The day [moment] falls on by its own clock.
DateTime calendarDay(DateTime moment) =>
    DateTime.utc(moment.year, moment.month, moment.day);

DateTime addDays(DateTime day, int days) =>
    DateTime.utc(day.year, day.month, day.day + days);

/// [day] moved by [months], kept within the month it lands in: a month after
/// 31 January is the end of February.
DateTime addMonths(DateTime day, int months) {
  final last = DateTime.utc(day.year, day.month + months + 1, 0);
  return DateTime.utc(last.year, last.month, math.min(day.day, last.day));
}

int dayNumber(DateTime day) =>
    calendarDay(day).millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;

int wallMinutes(DateTime moment) =>
    dayNumber(moment) * minutesPerDay + moment.hour * 60 + moment.minute;

/// The first day of the week of [day]; [weekStartsOn] is a [DateTime.weekday].
DateTime startOfWeek(DateTime day, int weekStartsOn) =>
    addDays(day, -((day.weekday - weekStartsOn) % 7));

/// The weeks that cover the month of [day], four to six of them.
List<List<DateTime>> monthWeeks(DateTime day, int weekStartsOn) {
  final last = DateTime.utc(day.year, day.month + 1, 0);
  var start = startOfWeek(DateTime.utc(day.year, day.month), weekStartsOn);
  final weeks = <List<DateTime>>[];
  while (!start.isAfter(last)) {
    weeks.add([for (var i = 0; i < 7; i++) addDays(start, i)]);
    start = addDays(start, 7);
  }
  return weeks;
}

/// An event as the layout sees it. [end] is not part of it.
class CalendarEntry<T> {
  final T value;
  final String id;
  final int start;
  final int end;
  final bool markedAllDay;

  CalendarEntry({
    required this.value,
    required this.id,
    required this.start,
    required int end,
    this.markedAllDay = false,
  }) : end = math.max(start, end);

  int get firstDay => (start / minutesPerDay).floor();

  /// An event that ends at midnight does not touch the next day.
  int get lastDay => math.max(firstDay, ((end - 1) / minutesPerDay).floor());

  /// Drawn as a bar over whole days: marked so, or a day long or more.
  bool get allDay => markedAllDay || end - start >= minutesPerDay;

  int get _order => allDay ? firstDay * minutesPerDay : start;
}

/// By start, whole-day events ahead of that day's others, longer first.
int compareEntries<T>(CalendarEntry<T> a, CalendarEntry<T> b) {
  if (a._order != b._order) return a._order - b._order;
  if (a.allDay != b.allDay) return a.allDay ? -1 : 1;
  final length = (b.end - b.start) - (a.end - a.start);
  return length != 0 ? length : a.id.compareTo(b.id);
}

/// An entry on one of the visible days, or over several of them.
class CalendarPiece<T> {
  final CalendarEntry<T> entry;

  /// The first and last visible day it covers, as indexes.
  final int firstIndex;
  final int lastIndex;

  /// The minutes of the day a timed piece covers.
  final int from;
  final int to;

  /// Whether it goes on before or after what is drawn here.
  final bool continuesBefore;
  final bool continuesAfter;

  /// Its row in the all-day area, or its column among overlapping pieces.
  int row = 0;

  /// How many columns it spans, out of [columns].
  int span = 1;
  int columns = 1;

  /// Steps in from the start of the day, in a cascade.
  int level = 0;

  /// How many starting with it are not drawn and are counted on it.
  int folded = 0;

  CalendarPiece({
    required this.entry,
    required this.firstIndex,
    required this.lastIndex,
    this.from = 0,
    this.to = minutesPerDay,
    required this.continuesBefore,
    required this.continuesAfter,
  });
}

/// The whole-day bars over [dayCount] days from [first], stacked into rows.
List<CalendarPiece<T>> allDayPieces<T>(
  List<CalendarEntry<T>> sorted,
  int first,
  int dayCount,
) {
  final last = first + dayCount - 1;
  final pieces = [
    for (final entry in sorted)
      if (entry.allDay && entry.firstDay <= last && entry.lastDay >= first)
        CalendarPiece(
          entry: entry,
          firstIndex: math.max(entry.firstDay, first) - first,
          lastIndex: math.min(entry.lastDay, last) - first,
          continuesBefore: entry.firstDay < first,
          continuesAfter: entry.lastDay > last,
        ),
  ];
  final order = [...pieces]
    ..sort((a, b) {
      if (a.firstIndex != b.firstIndex) return a.firstIndex - b.firstIndex;
      final length =
          (b.lastIndex - b.firstIndex) - (a.lastIndex - a.firstIndex);
      return length != 0 ? length : compareEntries(a.entry, b.entry);
    });
  final rowEnds = <int>[];
  for (final piece in order) {
    var row = rowEnds.indexWhere((end) => end < piece.firstIndex);
    if (row == -1) {
      row = rowEnds.length;
      rowEnds.add(piece.lastIndex);
    } else {
      rowEnds[row] = piece.lastIndex;
    }
    piece.row = row;
  }
  return order;
}

/// The timed pieces of one day, cut to the hours shown and set side by side
/// where they overlap, or as a [cascade]. A piece is drawn at least
/// [minMinutes] long.
List<CalendarPiece<T>> timedPieces<T>(
  List<CalendarEntry<T>> sorted,
  int day, {
  required int dayStart,
  required int dayEnd,
  int minMinutes = 30,
  bool cascade = false,
  String? lead,
}) {
  final pieces = _cut(sorted, day, dayStart, dayEnd, minMinutes);
  if (cascade) return cascaded(pieces, lead: lead);
  _setColumns(pieces);
  return pieces;
}

/// An event that starts this soon after another would cover its title.
const cascadeMinutes = 30;

/// Steps in that a cascade takes at the most.
const cascadeLevels = 3;

/// The pieces drawn in a cascade, each with its level. One that starts within
/// [cascadeMinutes] of another it overlaps is left out and counted on it.
List<CalendarPiece<T>> cascaded<T>(
  List<CalendarPiece<T>> pieces, {
  String? lead,
}) {
  // The lead is placed before those it would be folded into, so it is shown.
  final first = pieces.where((piece) => piece.entry.id == lead).firstOrNull;
  var leadFrom = first?.from ?? 0;
  if (first != null) {
    for (final other in pieces) {
      if (other.from < first.to &&
          first.from < other.to &&
          first.from - other.from < cascadeMinutes) {
        leadFrom = math.min(leadFrom, other.from);
      }
    }
  }
  int from(CalendarPiece<T> piece) => piece == first ? leadFrom : piece.from;
  final order = [...pieces]
    ..sort((a, b) {
      if (from(a) != from(b)) return from(a) - from(b);
      if (a == first || b == first) return a == first ? -1 : 1;
      return b.to - a.to;
    });
  final shown = <CalendarPiece<T>>[];
  for (final piece in order) {
    final under = [
      for (final other in shown)
        if (other.from < piece.to && piece.from < other.to) other,
    ];
    final host = under
        .where((other) => piece.from - other.from < cascadeMinutes)
        .firstOrNull;
    if (host != null) {
      host.folded++;
      continue;
    }
    final step = under.fold(
      0,
      (most, other) => math.max(most, other.level + 1),
    );
    piece.level = math.min(step, cascadeLevels);
    shown.add(piece);
  }
  return shown;
}

/// The hours to show so that no event is left out: from [dayStart] to [dayEnd],
/// widened by whole hours to hold the first piece of every event that has none
/// within them. An event that is only cut off changes nothing; its piece says
/// that it goes on.
(int, int) widenHours<T>(
  List<CalendarEntry<T>> sorted,
  int day,
  int dayCount, {
  required int dayStart,
  required int dayEnd,
  int minMinutes = 30,
}) {
  List<CalendarPiece<T>> pieces(int from, int to) => [
    for (var i = 0; i < dayCount; i++)
      ..._cut(sorted, day + i, from, to, minMinutes),
  ];
  final held = {for (final piece in pieces(dayStart, dayEnd)) piece.entry};
  var (start, end) = (dayStart, dayEnd);
  for (final piece in pieces(0, minutesPerDay)) {
    if (!held.add(piece.entry)) continue;
    start = math.min(start, piece.from ~/ 60 * 60);
    end = math.max(end, (piece.to / 60).ceil() * 60);
  }
  return (start, end);
}

List<CalendarPiece<T>> _cut<T>(
  List<CalendarEntry<T>> sorted,
  int day,
  int dayStart,
  int dayEnd,
  int minMinutes,
) {
  final midnight = day * minutesPerDay;
  final pieces = <CalendarPiece<T>>[];
  for (final entry in sorted) {
    if (entry.allDay || entry.firstDay > day || entry.lastDay < day) continue;
    final start = math.max(entry.start, midnight) - midnight;
    final end = math.min(entry.end, midnight + minutesPerDay) - midnight;
    final drawnEnd = math.max(end, start + minMinutes);
    if (start >= dayEnd || drawnEnd <= dayStart) continue;
    final from = math.max(start, dayStart);
    final to = math.min(drawnEnd, dayEnd);
    pieces.add(
      CalendarPiece(
        entry: entry,
        firstIndex: 0,
        lastIndex: 0,
        from: from,
        to: to,
        continuesBefore: entry.start < midnight + from,
        continuesAfter: entry.end > midnight + to,
      ),
    );
  }
  return pieces;
}

/// When the blocks that stand for a day's events start after its first hour,
/// and how long they are. One row for each day of the week.
const _placeholderWeek = [
  [(60, 60)],
  [(0, 90), (240, 60)],
  [(90, 60)],
  [(30, 60), (180, 90)],
  [(120, 120)],
  [(0, 60), (210, 60)],
  [(60, 90)],
];

/// The blocks that stand for the events of the visible day [index] while they
/// load, by their first and last minutes: in the morning where the night is
/// shown too, and not the same in every week.
List<(int, int)> placeholderBlocks(
  int index, {
  required int dayStart,
  required int dayEnd,
}) {
  final first = math.max(dayStart, math.min(8 * 60, dayEnd - 60));
  return [
    for (final (after, length)
        in _placeholderWeek[(index + index ~/ 7 * 2) % 7])
      if (first + after < dayEnd)
        (first + after, math.min(first + after + length, dayEnd)),
  ];
}

/// Each run of overlapping pieces shares the width: a piece takes the first
/// free column, then widens over the columns to its side that stay free.
void _setColumns<T>(List<CalendarPiece<T>> pieces) {
  final order = [...pieces]
    ..sort((a, b) => a.from != b.from ? a.from - b.from : b.to - a.to);
  var cluster = <CalendarPiece<T>>[];
  var ends = <int>[];
  var clusterEnd = 0;

  void close() {
    for (final piece in cluster) {
      piece.columns = ends.length;
      while (piece.row + piece.span < ends.length &&
          !cluster.any(
            (other) =>
                other.row == piece.row + piece.span &&
                other.from < piece.to &&
                piece.from < other.to,
          )) {
        piece.span++;
      }
    }
    cluster = [];
    ends = [];
  }

  for (final piece in order) {
    if (piece.from >= clusterEnd) close();
    var column = ends.indexWhere((end) => end <= piece.from);
    if (column == -1) {
      column = ends.length;
      ends.add(piece.to);
    } else {
      ends[column] = piece.to;
    }
    piece.row = column;
    cluster.add(piece);
    clusterEnd = math.max(clusterEnd, piece.to);
  }
  close();
}

/// Every entry that touches [day], for a month's cell.
List<CalendarPiece<T>> dayPieces<T>(List<CalendarEntry<T>> sorted, int day) => [
  for (final entry in sorted)
    if (entry.firstDay <= day && entry.lastDay >= day)
      CalendarPiece(
        entry: entry,
        firstIndex: 0,
        lastIndex: 0,
        continuesBefore: entry.firstDay < day,
        continuesAfter: entry.lastDay > day,
      ),
];

/// How many of [count] events a cell with [rows] rows shows. When they do not
/// all fit, one row goes to the "more" control.
int visibleInCell(int count, int rows) =>
    count <= math.max(1, rows) ? count : math.max(1, rows) - 1;
