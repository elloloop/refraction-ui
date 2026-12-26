import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';
import 'package:widgetbook_annotation/widgetbook_annotation.dart' as widgetbook;

// Exporting types directly needed for cases

@widgetbook.UseCase(name: 'Default', type: RefractionKanbanBoard)
Widget defaultKanbanBoardUseCase(BuildContext context) {
  return const _KanbanBoardDemo();
}

/// Cards that can be moved, a column with a limit, and a button to add a card.
@widgetbook.UseCase(name: 'Moving and adding', type: RefractionKanbanBoard)
Widget movingKanbanBoardUseCase(BuildContext context) {
  return const _MovingKanbanBoardDemo();
}

/// Cards that open on a press, a header of one's own, and accents of the theme.
@widgetbook.UseCase(name: 'Opening cards', type: RefractionKanbanBoard)
Widget openingKanbanBoardUseCase(BuildContext context) {
  final colors = context.refractionColors;
  return Padding(
    padding: const EdgeInsets.all(16),
    child: RefractionKanbanBoard<_Task>(
      columns: [
        KanbanColumnDef(id: 'todo', title: 'To do', accentColor: colors.primary),
        KanbanColumnDef(id: 'done', title: 'Done', accentColor: colors.success),
      ],
      cards: const [
        _Task(id: '1', title: 'Draft schema', stageId: 'todo'),
        _Task(id: '2', title: 'Write tests', stageId: 'todo'),
        _Task(id: '3', title: 'Code review', stageId: 'done'),
      ],
      getCardColumnId: (task) => task.stageId,
      getCardKey: (task) => task.id,
      getCardLabel: (task) => task.title,
      renderCard: (task, column) => RefractionKanbanCard(child: Text(task.title)),
      columnHeader: (column, count) => column.id == 'done'
          ? RefractionBadge(
              variant: RefractionBadgeVariant.success,
              child: Text('Done, $count'),
            )
          : null,
      onCardTap: (task) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Opened ${task.title}')),
      ),
    ),
  );
}

class _Task {
  final String id;
  final String title;
  final String stageId;
  final String? accent;

  const _Task({
    required this.id,
    required this.title,
    required this.stageId,
    this.accent,
  });
}

class _KanbanBoardDemo extends StatefulWidget {
  const _KanbanBoardDemo();

  @override
  State<_KanbanBoardDemo> createState() => _KanbanBoardDemoState();
}

class _KanbanBoardDemoState extends State<_KanbanBoardDemo> {
  final List<KanbanColumnDef> _columns = const [
    KanbanColumnDef(
      id: 'todo',
      title: 'To Do',
      accent: '#FF3B30',
      note: 'Tasks waiting to start',
    ),
    KanbanColumnDef(
      id: 'progress',
      title: 'In Progress',
      accent: '#007AFF',
      note: 'Active development',
    ),
    KanbanColumnDef(
      id: 'done',
      title: 'Done',
      accent: '#34C759',
      note: 'Completed tasks',
    ),
  ];

  final List<_Task> _tasks = const [
    _Task(id: '1', title: 'Draft schema', stageId: 'todo', accent: '#FF3B30'),
    _Task(id: '2', title: 'Write tests', stageId: 'todo'),
    _Task(id: '3', title: 'Implement adapter', stageId: 'progress', accent: '#007AFF'),
    _Task(id: '4', title: 'Code review', stageId: 'progress'),
    _Task(id: '5', title: 'CI setup', stageId: 'progress'),
    _Task(id: '6', title: 'Setup repository', stageId: 'done', accent: '#34C759'),
    _Task(id: '7', title: 'Initial commit', stageId: 'done'),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: RefractionKanbanBoard<_Task>(
        columns: _columns,
        cards: _tasks,
        getCardColumnId: (task) => task.stageId,
        getCardKey: (task) => task.id,
        cardCap: 3,
        onShowMore: (columnId) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Show more clicked for column: $columnId')),
          );
        },
        renderCard: (task, colDef) {
          return RefractionKanbanCard(
            accent: task.accent,
            clickable: true,
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Tapped task: ${task.title}')),
              );
            },
            child: Text(task.title),
          );
        },
      ),
    );
  }
}

class _MovingKanbanBoardDemo extends StatefulWidget {
  const _MovingKanbanBoardDemo();

  @override
  State<_MovingKanbanBoardDemo> createState() => _MovingKanbanBoardDemoState();
}

class _MovingKanbanBoardDemoState extends State<_MovingKanbanBoardDemo> {
  List<_Task> _tasks = const [
    _Task(id: '1', title: 'Draft schema', stageId: 'todo'),
    _Task(id: '2', title: 'Write tests', stageId: 'todo'),
    _Task(id: '3', title: 'Implement adapter', stageId: 'progress'),
    _Task(id: '4', title: 'Code review', stageId: 'progress'),
    _Task(id: '5', title: 'Initial commit', stageId: 'done'),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: RefractionKanbanBoard<_Task>(
        columns: const [
          KanbanColumnDef(id: 'todo', title: 'To do'),
          KanbanColumnDef(id: 'progress', title: 'In progress', limit: 2),
          KanbanColumnDef(id: 'done', title: 'Done'),
        ],
        cards: _tasks,
        cardCap: 20,
        getCardColumnId: (task) => task.stageId,
        getCardKey: (task) => task.id,
        getCardLabel: (task) => task.title,
        renderCard: (task, column) =>
            RefractionKanbanCard(child: Text(task.title)),
        // What is done stays done.
        canMoveCard: (move) => move.from != 'done' || move.to == 'done',
        onCardMove: (move) => setState(() {
          _tasks = move.applyTo(
            _tasks,
            getCardKey: (task) => task.id,
            getCardColumnId: (task) => task.stageId,
            setCardColumnId: (task, stageId) =>
                _Task(id: task.id, title: task.title, stageId: stageId),
          );
        }),
        onAddCard: (columnId) => setState(() {
          final number = _tasks.length + 1;
          _tasks = [
            ..._tasks,
            _Task(id: '$number', title: 'Task $number', stageId: columnId),
          ];
        }),
      ),
    );
  }
}
