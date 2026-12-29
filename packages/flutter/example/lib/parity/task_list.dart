import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

Widget _owner(String letters) =>
    RefractionAvatar(fallbackText: letters, sizeName: RefractionAvatarSize.xs);

Widget _status(String words) => RefractionBadge(
  variant: RefractionBadgeVariant.secondary,
  child: Text(words),
);

void _tick(bool _) {}

final List<Widget> _groups = [
  RefractionTaskGroup(
    title: 'Overdue',
    bucket: RefractionTaskDueBucket.overdue,
    counts: const RefractionTaskGroupCounts(open: 1, overdue: 1, done: 0),
    children: [
      RefractionTaskRow(
        taskId: '1',
        title: 'Send the report',
        completed: false,
        onCompletedChanged: _tick,
        onTap: () {},
        dueLabel: '3 days ago',
        dueTone: RefractionTaskDueTone.overdue,
        owner: _owner('AL'),
        unseen: true,
      ),
    ],
  ),
  RefractionTaskGroup(
    title: 'Today',
    bucket: RefractionTaskDueBucket.today,
    count: 2,
    children: [
      RefractionTaskRow(
        taskId: '2',
        title: 'Review the design',
        completed: false,
        onCompletedChanged: _tick,
        onTap: () {},
        dueLabel: 'Today',
        dueTone: RefractionTaskDueTone.soon,
        status: _status('In review'),
        owner: _owner('GH'),
      ),
      const RefractionTaskRow(
        taskId: '3',
        title: 'Order the badges',
        completed: false,
        readOnly: true,
        readOnlyReason: 'Only the owner can change this',
      ),
    ],
  ),
  RefractionTaskGroup(
    title: 'Done',
    bucket: RefractionTaskDueBucket.done,
    count: 1,
    children: [
      RefractionTaskRow(
        taskId: '4',
        title: 'Book the room',
        completed: true,
        onCompletedChanged: _tick,
        onTap: () {},
      ),
    ],
  ),
];

Widget _list(List<Widget> children) =>
    RefractionTaskList(semanticLabel: 'Tasks', children: children);

final Map<String, WidgetBuilder> examples = {
  'basic': (_) => _list(_groups),
  'selection': (_) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      RefractionTaskList(
        semanticLabel: 'Tasks',
        selectionMode: true,
        initialSelectedIds: const {'1'},
        children: _groups,
      ),
      RefractionBulkActionBar(
        count: 1,
        onClear: () {},
        children: [
          RefractionButton(
            variant: RefractionButtonVariant.outline,
            size: RefractionButtonSize.sm,
            onPressed: () {},
            child: const Text('Complete'),
          ),
          RefractionButton(
            variant: RefractionButtonVariant.outline,
            size: RefractionButtonSize.sm,
            onPressed: () {},
            child: const Text('Move'),
          ),
        ],
      ),
    ],
  ),
  'empty': (_) => _list(const [
    RefractionTaskGroup(
      title: 'Today',
      bucket: RefractionTaskDueBucket.today,
      count: 0,
      emptyLabel: 'Nothing is due today',
      children: [],
    ),
    RefractionTaskGroup(
      title: 'Later',
      bucket: RefractionTaskDueBucket.upcoming,
      count: 0,
      children: [],
    ),
  ]),
  'long': (_) => _list([
    RefractionTaskGroup(
      title:
          'Everything that was promised to the people who came to the first meeting',
      bucket: RefractionTaskDueBucket.upcoming,
      count: 1,
      children: [
        RefractionTaskRow(
          taskId: '1',
          title:
              'Write down every step of the launch so that anyone on the team can follow it without asking anybody',
          completed: false,
          onCompletedChanged: _tick,
          dueLabel: 'Thursday 15 January',
          status: _status('Waiting for others'),
          owner: _owner('KJ'),
        ),
      ],
    ),
  ]),
  'rtl': (_) =>
      Directionality(textDirection: TextDirection.rtl, child: _list(_groups)),
};
