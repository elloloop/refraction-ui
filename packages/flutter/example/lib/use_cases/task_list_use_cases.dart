import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

/// Given and never read from the clock, so that the stories look the same every
/// day.
final _today = DateTime(2026, 10, 17);

typedef _Task = ({
  String id,
  String title,
  DateTime? due,
  bool done,
  String owner,
  bool unseen,
});

final List<_Task> _demoTasks = [
  (
    id: 't1',
    title: 'Send the Q3 report to finance',
    due: DateTime(2026, 10, 14),
    done: false,
    owner: 'SA',
    unseen: true,
  ),
  (
    id: 't2',
    title: 'Review the onboarding copy',
    due: DateTime(2026, 10, 17),
    done: false,
    owner: 'JL',
    unseen: false,
  ),
  (
    id: 't3',
    title: 'Book the offsite venue',
    due: DateTime(2026, 10, 17),
    done: false,
    owner: 'MK',
    unseen: false,
  ),
  (
    id: 't4',
    title: 'Draft the hiring plan',
    due: DateTime(2026, 10, 21),
    done: false,
    owner: 'SA',
    unseen: false,
  ),
  (
    id: 't5',
    title: 'Renew the domain',
    due: DateTime(2026, 11, 2),
    done: false,
    owner: 'JL',
    unseen: false,
  ),
  (
    id: 't6',
    title: 'Tidy the shared drive',
    due: null,
    done: false,
    owner: 'MK',
    unseen: false,
  ),
  (
    id: 't7',
    title: 'Ship the pricing page',
    due: DateTime(2026, 10, 12),
    done: true,
    owner: 'SA',
    unseen: false,
  ),
];

_Task _finished(_Task task, {required bool done}) => (
  id: task.id,
  title: task.title,
  due: task.due,
  done: done,
  owner: task.owner,
  unseen: false,
);

@widgetbook.UseCase(name: 'By due date', type: RefractionTaskList)
Widget groupedTaskListUseCase(BuildContext context) => const _TaskListDemo();

@widgetbook.UseCase(name: 'Branded', type: RefractionTaskList)
Widget brandedTaskListUseCase(BuildContext context) {
  final colors = context.refractionTheme.colors;
  return _TaskListDemo(
    style: RefractionTaskListStyle(
      gap: 24,
      groupBackground: colors.muted,
      groupBorderWidth: 0,
      groupBorderRadius: BorderRadius.circular(20),
      headerHoverBackground: colors.accent,
      titleTextStyle: const TextStyle(fontSize: 16),
      rowHeight: 52,
      dueBackground: colors.background,
      checkBorderRadius: BorderRadius.circular(5),
    ),
  );
}

@widgetbook.UseCase(name: 'Selecting', type: RefractionTaskList)
Widget selectingTaskListUseCase(BuildContext context) =>
    const _TaskListDemo(selecting: true);

@widgetbook.UseCase(name: 'States', type: RefractionTaskList)
Widget statesTaskListUseCase(BuildContext context) => const _StatesDemo();

class _TaskListDemo extends StatefulWidget {
  final bool selecting;
  final RefractionTaskListStyle? style;

  const _TaskListDemo({this.selecting = false, this.style});

  @override
  State<_TaskListDemo> createState() => _TaskListDemoState();
}

class _TaskListDemoState extends State<_TaskListDemo> {
  late final _dates = RefractionTaskDates<_Task>(
    today: _today,
    dueOf: (task) => task.due,
    isDone: (task) => task.done,
  );
  List<_Task> _tasks = _demoTasks;
  Set<String> _selected = {'t2', 't3'};
  String? _opened;

  void _setDone(Set<String> ids, {required bool done}) => setState(() {
    _tasks = [
      for (final task in _tasks)
        ids.contains(task.id) ? _finished(task, done: done) : task,
    ];
  });

  Widget _row(_Task task) {
    final due = _dates.describe(task);
    return RefractionTaskRow(
      taskId: task.id,
      title: task.title,
      completed: task.done,
      unseen: task.unseen,
      dueLabel: due?.label,
      dueTone: due?.tone ?? RefractionTaskDueTone.normal,
      owner: RefractionAvatar(
        fallbackText: task.owner,
        semanticLabel: 'Assigned to ${task.owner}',
        sizeName: RefractionAvatarSize.sm,
      ),
      onCompletedChanged: (done) => _setDone({task.id}, done: done),
      onTap: widget.selecting
          ? null
          : () => setState(() => _opened = task.title),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          RefractionTaskList(
            semanticLabel: widget.selecting ? 'Tasks to triage' : 'My tasks',
            selectionMode: widget.selecting,
            selectedIds: widget.selecting ? _selected : null,
            onSelectedIdsChanged: (ids) => setState(() => _selected = ids),
            style: widget.style,
            children: [
              for (final MapEntry(key: bucket, value: tasks)
                  in _dates.group(_tasks).entries)
                if (tasks.isNotEmpty)
                  RefractionTaskGroup(
                    key: ValueKey(bucket),
                    title: bucket.label,
                    bucket: bucket,
                    counts: _dates.count(tasks),
                    children: [for (final task in tasks) _row(task)],
                  ),
            ],
          ),
          if (widget.selecting)
            // Below the list, so that the first selection does not push the
            // rows away.
            RefractionBulkActionBar(
              count: _selected.length,
              onClear: () => setState(() => _selected = {}),
              children: [
                RefractionButton(
                  size: RefractionButtonSize.sm,
                  variant: RefractionButtonVariant.outline,
                  onPressed: () {
                    _setDone(_selected, done: true);
                    _selected = {};
                  },
                  child: const Text('Complete'),
                ),
                RefractionButton(
                  size: RefractionButtonSize.sm,
                  variant: RefractionButtonVariant.destructive,
                  onPressed: () => setState(() {
                    _tasks = [
                      for (final task in _tasks)
                        if (!_selected.contains(task.id)) task,
                    ];
                    _selected = {};
                  }),
                  child: const Text('Delete'),
                ),
              ],
            )
          else
            Semantics(
              liveRegion: true,
              child: Text(
                _opened == null
                    ? 'Tap a task to open it.'
                    : 'You opened “$_opened”.',
                style: theme.resolvedTypography.body.copyWith(
                  color: theme.colors.mutedForeground,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _StatesDemo extends StatefulWidget {
  const _StatesDemo();

  @override
  State<_StatesDemo> createState() => _StatesDemoState();
}

class _StatesDemoState extends State<_StatesDemo> {
  final _done = {'s4'};

  ValueChanged<bool> _finish(String id) =>
      (done) => setState(() => done ? _done.add(id) : _done.remove(id));

  @override
  Widget build(BuildContext context) {
    final colors = context.refractionTheme.colors;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: RefractionTaskList(
        semanticLabel: 'This week’s tasks',
        children: [
          RefractionTaskGroup(
            title: 'This week',
            counts: RefractionTaskGroupCounts(
              open: 4 - _done.length,
              done: _done.length,
            ),
            children: [
              RefractionTaskRow(
                taskId: 's1',
                title: 'Approve the budget',
                completed: _done.contains('s1'),
                onCompletedChanged: _finish('s1'),
                dueLabel: 'Tomorrow',
                status: RefractionStatusBadge(
                  label: 'In review',
                  dotColor: colors.pending,
                ),
              ),
              RefractionTaskRow(
                taskId: 's2',
                title: 'Answer the venue',
                completed: _done.contains('s2'),
                onCompletedChanged: _finish('s2'),
                unseen: !_done.contains('s2'),
                dueLabel: 'Today',
                dueTone: RefractionTaskDueTone.soon,
              ),
              const RefractionTaskRow(
                taskId: 's3',
                title: 'Sign the lease',
                readOnly: true,
                readOnlyReason: 'Only Sam can complete this task',
                dueLabel: '3d overdue',
                dueTone: RefractionTaskDueTone.overdue,
              ),
              RefractionTaskRow(
                taskId: 's4',
                title: 'Order the name badges',
                completed: _done.contains('s4'),
                onCompletedChanged: _finish('s4'),
                dueLabel: 'Oct 12',
              ),
            ],
          ),
          const RefractionTaskGroup(
            title: 'Later this month',
            emptyLabel: 'Nothing scheduled.',
          ),
        ],
      ),
    );
  }
}
