import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

const _tasks = [
  'Write the outline',
  'Draft the first part',
  'Ask Grace Hopper to read it',
  'Publish',
];

class _Tasks extends StatefulWidget {
  const _Tasks({this.start = _tasks, this.disabled = false});

  final List<String> start;
  final bool disabled;

  @override
  State<_Tasks> createState() => _TasksState();
}

class _TasksState extends State<_Tasks> {
  late List<String> items = widget.start;

  @override
  Widget build(BuildContext context) => RefractionSortableList<String>(
    semanticLabel: 'Tasks',
    items: items,
    getKey: (task, index) => task,
    onReorder: (next) => setState(() => items = next),
    disabled: widget.disabled,
    renderItem: (task, {required index, required dragHandle}) => Text(task),
  );
}

Widget _rich(BuildContext context) {
  final muted = RefractionTheme.of(context).data.colors.mutedForeground;
  return RefractionSortableList<(String, String)>(
    semanticLabel: 'People',
    items: const [
      ('Ada Lovelace', 'Owner'),
      ('Grace Hopper', 'Editor'),
      ('Alan Turing', 'Viewer'),
    ],
    getKey: (person, index) => person.$1,
    renderItem: (person, {required index, required dragHandle}) => Row(
      spacing: 12,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              person.$1,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            Text(
              'Joined this year',
              style: TextStyle(fontSize: 12, height: 4 / 3, color: muted),
            ),
          ],
        ),
        Text(person.$2, style: TextStyle(color: muted)),
      ],
    ),
  );
}

final Map<String, WidgetBuilder> examples = {
  'basic': (_) => const _Tasks(),
  'rich': _rich,
  'disabled': (_) => const _Tasks(disabled: true),
  'long': (_) => const _Tasks(
    start: [
      'Collect every note that anybody has written about the engine since the start of the year',
      'Averyveryveryveryveryveryveryveryveryveryveryveryveryverylongsinglewordindeed',
    ],
  ),
  'rtl': (_) =>
      const Directionality(textDirection: TextDirection.rtl, child: _Tasks()),
};
