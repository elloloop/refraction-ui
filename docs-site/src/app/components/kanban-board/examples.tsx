'use client'

import * as React from 'react'
import { KanbanBoard, KanbanCard, applyKanbanMove } from '@refraction-ui/react-kanban-board'
import type { KanbanColumnDef } from '@refraction-ui/react-kanban-board'
import { Face, type CastMember } from '../cast'

interface KanbanBoardExamplesProps {
  section: 'basic' | 'moving' | 'adding' | 'accents' | 'overflow'
}

interface Task {
  id: string
  title: string
  area: keyof typeof areas
  due: string
  who: CastMember
  stage: string
}

const areas = {
  App: 'bg-category-1-wash text-category-1-foreground',
  Shop: 'bg-category-4-wash text-category-4-foreground',
  Web: 'bg-category-5-wash text-category-5-foreground',
}

const stages: KanbanColumnDef[] = [
  { id: 'next', title: 'Next' },
  { id: 'doing', title: 'In progress' },
  { id: 'review', title: 'In review' },
  { id: 'done', title: 'Done' },
]

const tasks: Task[] = [
  { id: 'map', title: 'Map of the shops', area: 'Web', due: '24 Mar', who: 'alan', stage: 'next' },
  { id: 'gift', title: 'Gift cards', area: 'Shop', due: '28 Mar', who: 'grace', stage: 'next' },
  { id: 'search', title: 'Faster search', area: 'App', due: '14 Mar', who: 'ada', stage: 'doing' },
  { id: 'returns', title: 'Free returns', area: 'Shop', due: '18 Mar', who: 'katherine', stage: 'doing' },
  { id: 'dark', title: 'Dark mode', area: 'App', due: '11 Mar', who: 'margaret', stage: 'review' },
  { id: 'checkout', title: 'New checkout', area: 'Shop', due: '3 Mar', who: 'barbara', stage: 'done' },
  { id: 'sign-in', title: 'Sign in once', area: 'Web', due: '6 Mar', who: 'edsger', stage: 'done' },
]

/** Four columns fit the width of the page; on a narrower one the board scrolls. */
const FOUR_ACROSS = '[--rfr-kanban-board-column-width:12rem]'

function TaskCard({ task }: { task: Task }) {
  return (
    <KanbanCard>
      <p className="font-medium">{task.title}</p>
      <div className="mt-2.5 flex items-center gap-2 text-xs">
        <span className={`rounded-full px-2 py-0.5 font-medium ${areas[task.area]}`}>{task.area}</span>
        <span className="tabular-nums text-muted-foreground">{task.due}</span>
        <Face who={task.who} className="ms-auto" />
      </div>
    </KanbanCard>
  )
}

export function KanbanBoardExamples({ section }: KanbanBoardExamplesProps) {
  if (section === 'basic') {
    return (
      <KanbanBoard
        className={FOUR_ACROSS}
        columns={stages}
        cards={tasks}
        getCardColumnId={(task) => task.stage}
        getCardKey={(task) => task.id}
        renderCard={(task) => <TaskCard task={task} />}
      />
    )
  }
  if (section === 'moving') return <MovingExample />
  if (section === 'adding') return <AddingExample />
  if (section === 'accents') return <AccentsExample />
  if (section === 'overflow') return <OverflowExample />
  return null
}

const limitedStages = stages.map((stage) => (stage.id === 'doing' ? { ...stage, limit: 2 } : stage))

function MovingExample() {
  const [shown, setShown] = React.useState(tasks)

  return (
    <KanbanBoard
      className={FOUR_ACROSS}
      columns={limitedStages}
      cards={shown}
      getCardColumnId={(task) => task.stage}
      getCardKey={(task) => task.id}
      getCardLabel={(task) => task.title}
      renderCard={(task) => <TaskCard task={task} />}
      onCardMove={(move) =>
        setShown((all) =>
          applyKanbanMove(all, move, {
            getCardKey: (task) => task.id,
            getCardColumnId: (task) => task.stage,
            setCardColumnId: (task, stage) => ({ ...task, stage }),
          }),
        )
      }
      // Nothing is done before somebody has reviewed it.
      canMoveCard={({ from, to }) => to !== 'done' || from === 'review' || from === 'done'}
    />
  )
}

function AddingExample() {
  const [shown, setShown] = React.useState(tasks)

  return (
    <KanbanBoard
      className={`h-64 ${FOUR_ACROSS}`}
      columns={stages}
      cards={shown}
      getCardColumnId={(task) => task.stage}
      getCardKey={(task) => task.id}
      renderCard={(task) => <TaskCard task={task} />}
      cardCap={Infinity}
      scrollCards
      onAddCard={(stage) =>
        setShown((all) => [
          ...all,
          { id: `new-${all.length}`, title: `New task ${all.length - tasks.length + 1}`, area: 'App', due: '30 Mar', who: 'ada', stage },
        ])
      }
    />
  )
}

const accentStages: KanbanColumnDef[] = [
  { id: 'next', title: 'Next', accent: 'hsl(var(--chart-1))' },
  { id: 'doing', title: 'In progress', accent: 'hsl(var(--chart-2))', note: 'Two at a time' },
  { id: 'review', title: 'In review', accent: 'hsl(var(--chart-3))', note: 'Needs two readers' },
  { id: 'done', title: 'Done', accent: 'hsl(var(--chart-4))' },
]

function AccentsExample() {
  const [opened, setOpened] = React.useState<string | null>(null)

  return (
    <div className="space-y-3">
      <KanbanBoard
        className={FOUR_ACROSS}
        columns={accentStages}
        cards={tasks}
        getCardColumnId={(task) => task.stage}
        getCardKey={(task) => task.id}
        getCardLabel={(task) => task.title}
        renderCard={(task) => <TaskCard task={task} />}
        onCardClick={(task) => setOpened(task.title)}
      />
      <p className="text-sm text-muted-foreground" aria-live="polite">
        {opened ? `You opened “${opened}”.` : 'Choose a card to open it.'}
      </p>
    </div>
  )
}

const manyTasks: Task[] = [
  ...tasks,
  { id: 'reviews', title: 'Reviews with photos', area: 'Shop', due: '2 Apr', who: 'barbara', stage: 'next' },
  { id: 'offline', title: 'Reading offline', area: 'App', due: '4 Apr', who: 'ada', stage: 'next' },
  { id: 'language', title: 'Pages in Welsh', area: 'Web', due: '9 Apr', who: 'edsger', stage: 'next' },
]

function OverflowExample() {
  const [expanded, setExpanded] = React.useState(false)

  return (
    <KanbanBoard
      className={FOUR_ACROSS}
      columns={stages}
      cards={manyTasks}
      getCardColumnId={(task) => task.stage}
      getCardKey={(task) => task.id}
      renderCard={(task) => <TaskCard task={task} />}
      cardCap={expanded ? manyTasks.length : 2}
      onShowMore={() => setExpanded(true)}
    />
  )
}
