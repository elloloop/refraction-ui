import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

class _Task {
  const _Task(this.id, this.stage, this.title, this.who);
  final String id;
  final String stage;
  final String title;
  final String who;
}

const _columns = [
  KanbanColumnDef(id: 'todo', title: 'To do'),
  KanbanColumnDef(id: 'doing', title: 'Doing', limit: 1),
  KanbanColumnDef(id: 'done', title: 'Done', accent: '#16a34a'),
];
const _tasks = [
  _Task('1', 'todo', 'Draft the plan', 'Ada Lovelace'),
  _Task('2', 'todo', 'Book the room', 'Alan Turing'),
  _Task('3', 'doing', 'Write the tests', 'Grace Hopper'),
  _Task('4', 'doing', 'Review the design', 'Barbara Liskov'),
  _Task('5', 'done', 'Name the project', 'Katherine Johnson'),
];

Widget _card(_Task task, KanbanColumnDef column) => RefractionKanbanCard(
  child: Builder(
    builder: (context) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(task.title),
        Text(
          task.who,
          style: TextStyle(
            fontSize: 12,
            height: 4 / 3,
            color: context.refractionColors.mutedForeground,
          ),
        ),
      ],
    ),
  ),
);

class _Board extends StatefulWidget {
  const _Board({
    this.columns = _columns,
    this.cards = _tasks,
    this.cardCap = 5,
    this.onShowMore,
    this.onAddCard,
  });

  final List<KanbanColumnDef> columns;
  final List<_Task> cards;
  final int cardCap;
  final void Function(String)? onShowMore;
  final void Function(String)? onAddCard;

  @override
  State<_Board> createState() => _BoardState();
}

class _BoardState extends State<_Board> {
  late var _all = widget.cards;

  @override
  Widget build(BuildContext context) => RefractionKanbanBoard<_Task>(
    columns: widget.columns,
    cards: _all,
    getCardColumnId: (task) => task.stage,
    getCardKey: (task) => task.id,
    getCardLabel: (task) => task.title,
    renderCard: _card,
    cardCap: widget.cardCap,
    onShowMore: widget.onShowMore,
    onAddCard: widget.onAddCard,
    onCardTap: (_) {},
    onCardMove: (move) => setState(() {
      _all = move.applyTo(
        _all,
        getCardKey: (task) => task.id,
        getCardColumnId: (task) => task.stage,
        setCardColumnId: (task, stage) =>
            _Task(task.id, stage, task.title, task.who),
      );
    }),
  );
}

Widget _plain(List<_Task> cards) => RefractionKanbanBoard<_Task>(
  columns: _columns,
  cards: cards,
  getCardColumnId: (task) => task.stage,
  getCardKey: (task) => task.id,
  renderCard: _card,
);

final Map<String, WidgetBuilder> examples = {
  'basic': (_) => const _Board(),
  'more': (_) => _Board(
    columns: const [
      KanbanColumnDef(id: 'todo', title: 'To do', note: 'Picked up on Monday'),
      KanbanColumnDef(id: 'doing', title: 'Doing'),
    ],
    cardCap: 1,
    onShowMore: (_) {},
    onAddCard: (_) {},
  ),
  'plain': (_) => _plain(_tasks),
  'empty': (_) => _plain(const []),
  'long': (_) => const _Board(
    columns: [
      KanbanColumnDef(
        id: 'todo',
        title: 'Everything that still has to be done before the launch',
        note:
            'A long note that says how cards get into this column and who looks after them',
      ),
    ],
    cards: [
      _Task(
        '1',
        'todo',
        'Write down every step of the launch so that anyone on the team can follow it without asking',
        'Ada Lovelace',
      ),
    ],
  ),
  'rtl': (_) =>
      const Directionality(textDirection: TextDirection.rtl, child: _Board()),
};
