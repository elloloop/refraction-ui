import { FlutterPreview } from '@/components/flutter-preview'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'

export default function KanbanBoardPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-primary/10 px-2 py-0.5 text-xs font-medium text-primary">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">KanbanBoard</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          Cards in columns, one for each stage. With <code>onCardMove</code> people move them with a mouse or a finger,
          with Shift and the arrow keys, or with the menu of the button on each card.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <FlutterPreview path="/docs/kanban-board" />
        <div className="h-4"></div>
        <CodeBlock 
          language="dart"
          code={`import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

typedef Task = ({String id, String title, String stage});

class MyBoard extends StatefulWidget {
  const MyBoard({super.key});

  @override
  State<MyBoard> createState() => _MyBoardState();
}

class _MyBoardState extends State<MyBoard> {
  List<Task> tasks = [
    (id: '1', title: 'Write the outline', stage: 'todo'),
    (id: '2', title: 'Draw the map', stage: 'doing'),
  ];

  @override
  Widget build(BuildContext context) => RefractionKanbanBoard<Task>(
    columns: const [
      KanbanColumnDef(id: 'todo', title: 'To do'),
      KanbanColumnDef(id: 'doing', title: 'Doing', limit: 3),
    ],
    cards: tasks,
    getCardKey: (task) => task.id,
    getCardColumnId: (task) => task.stage,
    getCardLabel: (task) => task.title,
    renderCard: (task, column) =>
        RefractionKanbanCard(child: Text(task.title)),
    // Leave this out for a board that only shows its cards.
    onCardMove: (move) => setState(() {
      tasks = move.applyTo(
        tasks,
        getCardKey: (task) => task.id,
        getCardColumnId: (task) => task.stage,
        setCardColumnId: (task, stage) =>
            (id: task.id, title: task.title, stage: stage),
      );
    }),
    onAddCard: (columnId) {
      // Open your form for a new card.
    },
  );
}`} />
      </section>
    </div>
  )
}
