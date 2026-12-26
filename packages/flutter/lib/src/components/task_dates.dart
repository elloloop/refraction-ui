import 'package:flutter/foundation.dart';

import '../internal/calendar_month.dart';
import '../internal/event_calendar_math.dart';

/// Where a task stands against today, in the order the groups of a
/// `RefractionTaskList` have from top to bottom.
enum RefractionTaskDueBucket {
  /// Its day has passed.
  overdue('Overdue'),

  /// It is due today.
  today('Today'),

  /// It is due on a later day.
  upcoming('Upcoming'),

  /// It has no due date.
  noDate('No due date'),

  /// It is done, whatever its due date.
  done('Done');

  const RefractionTaskDueBucket(this.label);

  /// The title of its group, in English.
  final String label;
}

/// How urgently a due date reads.
enum RefractionTaskDueTone {
  /// There is time.
  normal,

  /// It is due today.
  soon,

  /// Its day has passed.
  overdue,
}

/// The words for a due date. Give those you want to say otherwise, such as in
/// another language.
@immutable
class RefractionTaskDueLabels {
  /// Due today.
  final String today;

  /// Due a day later.
  final String tomorrow;

  /// Due a day earlier.
  final String yesterday;

  /// Due more than a day earlier.
  final String Function(int days) overdue;

  /// Due within the next days.
  final String Function(int days) inDays;

  /// Due on a day further away.
  final String Function(DateTime day) date;

  /// Creates the words. What is left out is English.
  const RefractionTaskDueLabels({
    this.today = 'Today',
    this.tomorrow = 'Tomorrow',
    this.yesterday = 'Yesterday',
    this.overdue = _overdue,
    this.inDays = _inDays,
    this.date = _date,
  });

  static String _overdue(int days) => '${days}d overdue';
  static String _inDays(int days) => 'in ${days}d';
  static String _date(DateTime day) =>
      '${CalendarMonth.defaultMonthLabels[day.month - 1].substring(0, 3)} '
      '${day.day}';
}

/// A due date in words, and how urgently it reads: what a `RefractionTaskRow`
/// takes as its `dueLabel` and `dueTone`.
@immutable
class RefractionTaskDue {
  /// Such as "Today", "3d overdue", "in 4d" or "Sep 30".
  final String label;

  /// How urgently it reads.
  final RefractionTaskDueTone tone;

  /// Creates a description.
  const RefractionTaskDue(this.label, this.tone);

  /// How many days ahead a date is still said as "in 4d" and not as a day of
  /// the month.
  static const int relativeHorizonDays = 6;

  /// Says when [due] is, seen from [today]. Null without a due date.
  ///
  /// [today] is always given and never read from the clock, so that a list
  /// stays the same while it is on the screen and can be tested. Both count as
  /// the day they fall on by their own clock: give a moment from a server as
  /// `moment.toLocal()`.
  static RefractionTaskDue? describe(
    DateTime? due, {
    required DateTime today,
    RefractionTaskDueLabels labels = const RefractionTaskDueLabels(),
  }) {
    if (due == null) return null;
    return switch (dayNumber(due) - dayNumber(today)) {
      0 => RefractionTaskDue(labels.today, RefractionTaskDueTone.soon),
      1 => RefractionTaskDue(labels.tomorrow, RefractionTaskDueTone.normal),
      -1 => RefractionTaskDue(labels.yesterday, RefractionTaskDueTone.overdue),
      final days when days < 0 => RefractionTaskDue(
        labels.overdue(-days),
        RefractionTaskDueTone.overdue,
      ),
      final days when days <= relativeHorizonDays => RefractionTaskDue(
        labels.inDays(days),
        RefractionTaskDueTone.normal,
      ),
      _ => RefractionTaskDue(labels.date(due), RefractionTaskDueTone.normal),
    };
  }

  @override
  bool operator ==(Object other) =>
      other is RefractionTaskDue && other.label == label && other.tone == tone;

  @override
  int get hashCode => Object.hash(label, tone);

  @override
  String toString() => 'RefractionTaskDue($label, ${tone.name})';
}

/// The words of a [RefractionTaskGroupCounts]. Give those you want to say
/// otherwise, such as in another language.
@immutable
class RefractionTaskCountLabels {
  /// Those that are still to do.
  final String Function(int count) open;

  /// Those of them whose day has passed.
  final String Function(int count) overdue;

  /// Those that are done.
  final String Function(int count) done;

  /// Stands between two of them.
  final String separator;

  /// Creates the words. What is left out is English.
  const RefractionTaskCountLabels({
    this.open = _open,
    this.overdue = _overdue,
    this.done = _done,
    this.separator = ' · ',
  });

  static String _open(int count) => '$count open';
  static String _overdue(int count) => '$count overdue';
  static String _done(int count) => '$count done';
}

/// How many tasks of a group are open, overdue and done.
@immutable
class RefractionTaskGroupCounts {
  /// Those that are still to do.
  final int open;

  /// Those of [open] whose day has passed.
  final int overdue;

  /// Those that are done.
  final int done;

  /// Creates the counts.
  const RefractionTaskGroupCounts({
    this.open = 0,
    this.overdue = 0,
    this.done = 0,
  });

  /// The counts in words, such as "4 open · 1 overdue". One of zero is left
  /// out; only a group with nothing in it says "0 open".
  String summary([
    RefractionTaskCountLabels labels = const RefractionTaskCountLabels(),
  ]) => [
    if (open > 0 || done == 0) labels.open(open),
    if (overdue > 0) labels.overdue(overdue),
    if (done > 0) labels.done(done),
  ].join(labels.separator);

  @override
  bool operator ==(Object other) =>
      other is RefractionTaskGroupCounts &&
      other.open == open &&
      other.overdue == overdue &&
      other.done == done;

  @override
  int get hashCode => Object.hash(open, overdue, done);

  @override
  String toString() =>
      'RefractionTaskGroupCounts(open: $open, overdue: $overdue, done: $done)';
}

/// Sorts tasks of any kind by when they are due.
///
/// ```dart
/// final dates = RefractionTaskDates<Task>(
///   today: today,
///   dueOf: (task) => task.due,
///   isDone: (task) => task.done,
/// );
///
/// RefractionTaskList(
///   semanticLabel: 'My tasks',
///   children: [
///     for (final MapEntry(key: bucket, value: items)
///         in dates.group(tasks).entries)
///       if (items.isNotEmpty)
///         RefractionTaskGroup(
///           title: bucket.label,
///           bucket: bucket,
///           counts: dates.count(items),
///           children: [for (final task in items) TaskLine(task)],
///         ),
///   ],
/// )
/// ```
@immutable
class RefractionTaskDates<T> {
  /// The day the due dates are seen from. It is always given and never read
  /// from the clock.
  final DateTime today;

  /// Reads when a task is due. It counts as the day it falls on by its own
  /// clock: give a moment from a server as `moment.toLocal()`.
  final DateTime? Function(T task) dueOf;

  /// Reads whether a task is done.
  final bool Function(T task) isDone;

  /// Creates it for the tasks of an app.
  const RefractionTaskDates({
    required this.today,
    required this.dueOf,
    required this.isDone,
  });

  /// The group [task] belongs to.
  RefractionTaskDueBucket bucketOf(T task) {
    if (isDone(task)) return RefractionTaskDueBucket.done;
    final due = dueOf(task);
    if (due == null) return RefractionTaskDueBucket.noDate;
    final days = dayNumber(due) - dayNumber(today);
    if (days == 0) return RefractionTaskDueBucket.today;
    return days < 0
        ? RefractionTaskDueBucket.overdue
        : RefractionTaskDueBucket.upcoming;
  }

  /// The tasks of every bucket, from top to bottom, each in the order they came
  /// in. A bucket without a task has an empty list.
  Map<RefractionTaskDueBucket, List<T>> group(Iterable<T> tasks) {
    final groups = {
      for (final bucket in RefractionTaskDueBucket.values) bucket: <T>[],
    };
    for (final task in tasks) {
      groups[bucketOf(task)]!.add(task);
    }
    return groups;
  }

  /// How many of [tasks] are open, overdue and done.
  RefractionTaskGroupCounts count(Iterable<T> tasks) {
    final groups = group(tasks);
    final done = groups[RefractionTaskDueBucket.done]!.length;
    return RefractionTaskGroupCounts(
      open: tasks.length - done,
      overdue: groups[RefractionTaskDueBucket.overdue]!.length,
      done: done,
    );
  }

  /// The due date of [task] in words, or null where it has none.
  RefractionTaskDue? describe(
    T task, {
    RefractionTaskDueLabels labels = const RefractionTaskDueLabels(),
  }) => RefractionTaskDue.describe(dueOf(task), today: today, labels: labels);
}
