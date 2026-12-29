import * as React from 'react'
import { KanbanBoard, KanbanCard, applyKanbanMove, type KanbanMove } from '@refraction-ui/react-kanban-board'
import type { Examples } from '../main'

type Task = { id: string; stage: string; title: string; who: string }

const columns = [
  { id: 'todo', title: 'To do' },
  { id: 'doing', title: 'Doing', limit: 1 },
  { id: 'done', title: 'Done', accent: '#16a34a' },
]
const tasks: Task[] = [
  { id: '1', stage: 'todo', title: 'Draft the plan', who: 'Ada Lovelace' },
  { id: '2', stage: 'todo', title: 'Book the room', who: 'Alan Turing' },
  { id: '3', stage: 'doing', title: 'Write the tests', who: 'Grace Hopper' },
  { id: '4', stage: 'doing', title: 'Review the design', who: 'Barbara Liskov' },
  { id: '5', stage: 'done', title: 'Name the project', who: 'Katherine Johnson' },
]

const card = (task: Task) => (
  <KanbanCard>
    <div>{task.title}</div>
    <div className="text-[12px] leading-4 text-muted-foreground">{task.who}</div>
  </KanbanCard>
)

function Board({ cards, ...rest }: { cards: Task[] } & Partial<React.ComponentProps<typeof KanbanBoard<Task>>>) {
  const [all, setAll] = React.useState(cards)
  return (
    <KanbanBoard<Task>
      columns={columns}
      cards={all}
      getCardColumnId={(task) => task.stage}
      getCardKey={(task) => task.id}
      getCardLabel={(task) => task.title}
      renderCard={card}
      onCardClick={() => {}}
      onCardMove={(move: KanbanMove) =>
        setAll((now) =>
          applyKanbanMove(now, move, {
            getCardColumnId: (task) => task.stage,
            getCardKey: (task) => task.id,
            setCardColumnId: (task, stage) => ({ ...task, stage }),
          }),
        )
      }
      {...rest}
    />
  )
}

const plain = {
  getCardColumnId: (task: Task) => task.stage,
  getCardKey: (task: Task) => task.id,
  renderCard: card,
}

const examples: Examples = {
  basic: () => <Board cards={tasks} />,
  more: () => (
    <Board
      cards={tasks}
      columns={[
        { id: 'todo', title: 'To do', note: 'Picked up on Monday' },
        { id: 'doing', title: 'Doing' },
      ]}
      cardCap={1}
      onShowMore={() => {}}
      onAddCard={() => {}}
    />
  ),
  plain: () => <KanbanBoard<Task> columns={columns} cards={tasks} {...plain} />,
  empty: () => <KanbanBoard<Task> columns={columns} cards={[]} {...plain} />,
  long: () => (
    <Board
      columns={[{ id: 'todo', title: 'Everything that still has to be done before the launch', note: 'A long note that says how cards get into this column and who looks after them' }]}
      cards={[{ id: '1', stage: 'todo', title: 'Write down every step of the launch so that anyone on the team can follow it without asking', who: 'Ada Lovelace' }]}
    />
  ),
  rtl: () => (
    <div dir="rtl">
      <Board cards={tasks} />
    </div>
  ),
}

export default examples
