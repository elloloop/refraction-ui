import 'package:flutter_test/flutter_test.dart';
import 'package:refraction_ui/refraction_ui.dart';

typedef _Task = ({String id, DateTime? due, bool done});

void main() {
  final today = DateTime(2026, 10, 17, 9, 30);

  RefractionTaskDue? due(
    DateTime? date, [
    RefractionTaskDueLabels labels = const RefractionTaskDueLabels(),
  ]) => RefractionTaskDue.describe(date, today: today, labels: labels);

  _Task task(String id, DateTime? due, {bool done = false}) =>
      (id: id, due: due, done: done);

  final dates = RefractionTaskDates<_Task>(
    today: today,
    dueOf: (task) => task.due,
    isDone: (task) => task.done,
  );

  group('a due date', () {
    test('is said as seen from today', () {
      const normal = RefractionTaskDueTone.normal;
      const soon = RefractionTaskDueTone.soon;
      const overdue = RefractionTaskDueTone.overdue;
      expect(
        due(DateTime(2026, 10, 17)),
        const RefractionTaskDue('Today', soon),
      );
      expect(
        due(DateTime(2026, 10, 18)),
        const RefractionTaskDue('Tomorrow', normal),
      );
      expect(
        due(DateTime(2026, 10, 16)),
        const RefractionTaskDue('Yesterday', overdue),
      );
      expect(
        due(DateTime(2026, 10, 14)),
        const RefractionTaskDue('3d overdue', overdue),
      );
      expect(
        due(DateTime(2026, 10, 23)),
        const RefractionTaskDue('in 6d', normal),
      );
      expect(
        due(DateTime(2026, 10, 24)),
        const RefractionTaskDue('Oct 24', normal),
      );
      expect(due(null), isNull);
    });

    test('counts days, not hours', () {
      expect(due(DateTime(2026, 10, 17, 0, 1))!.label, 'Today');
      expect(due(DateTime(2026, 10, 17, 23, 59))!.label, 'Today');
      expect(due(DateTime(2026, 10, 18, 0, 1))!.label, 'Tomorrow');
      // A day on which the clocks change has 23 or 25 hours.
      final before = DateTime(2026, 10, 24);
      expect(
        RefractionTaskDue.describe(
          DateTime(2026, 10, 27),
          today: before,
        )!.label,
        'in 3d',
      );
    });

    test('takes other words', () {
      final labels = RefractionTaskDueLabels(
        today: 'Heute',
        overdue: (days) => 'seit $days Tagen',
        date: (day) => '${day.day}.${day.month}.',
      );
      expect(due(today, labels)!.label, 'Heute');
      expect(due(DateTime(2026, 10, 12), labels)!.label, 'seit 5 Tagen');
      expect(due(DateTime(2026, 11, 2), labels)!.label, '2.11.');
      expect(due(DateTime(2026, 10, 18), labels)!.label, 'Tomorrow');
    });
  });

  group('the groups', () {
    final late = task('late', DateTime(2026, 10, 14));
    final now = task('now', DateTime(2026, 10, 17, 18));
    final later = task('later', DateTime(2026, 11, 2));
    final whenever = task('whenever', null);
    final done = task('done', DateTime(2026, 10, 12), done: true);

    test('go from overdue to done, and keep the order of the tasks', () {
      final second = task('second', DateTime(2026, 10, 10));
      final groups = dates.group([done, whenever, later, now, late, second]);
      expect(groups.keys, RefractionTaskDueBucket.values);
      expect(groups, {
        RefractionTaskDueBucket.overdue: [late, second],
        RefractionTaskDueBucket.today: [now],
        RefractionTaskDueBucket.upcoming: [later],
        RefractionTaskDueBucket.noDate: [whenever],
        RefractionTaskDueBucket.done: [done],
      });
      expect(dates.group([])[RefractionTaskDueBucket.today], isEmpty);
    });

    test('count what is open, overdue and done', () {
      expect(
        dates.count([late, now, done]),
        const RefractionTaskGroupCounts(open: 2, overdue: 1, done: 1),
      );
    });

    test('say the counts that are not zero', () {
      String said(int open, int overdue, int done) => RefractionTaskGroupCounts(
        open: open,
        overdue: overdue,
        done: done,
      ).summary();
      expect(said(4, 1, 0), '4 open · 1 overdue');
      expect(said(0, 0, 2), '2 done');
      expect(said(0, 0, 0), '0 open');
      expect(
        const RefractionTaskGroupCounts(open: 2, done: 1).summary(
          RefractionTaskCountLabels(
            open: (count) => '$count offen',
            separator: ', ',
          ),
        ),
        '2 offen, 1 done',
      );
    });

    test('describe the due date of a task', () {
      expect(dates.describe(late)!.label, '3d overdue');
      expect(dates.describe(whenever), isNull);
    });
  });
}
