import { KanbanBoardExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const kanbanBoardProps = [
  {
    name: 'columns',
    type: 'KanbanColumnDef[]',
    description:
      'Column definitions in left-to-right render order. Each def has `id`, `title`, optional `accent` color, optional `note`, and an optional `limit`, the most cards it should hold.',
  },
  {
    name: 'cards',
    type: 'T[]',
    description: 'All cards to distribute across columns.',
  },
  {
    name: 'getCardColumnId',
    type: '(card: T) => string',
    description: 'Selector returning the column id for a card.',
  },
  {
    name: 'getCardKey',
    type: '(card: T) => string',
    description: 'Selector returning a unique React key for a card.',
  },
  {
    name: 'getCardLabel',
    type: '(card: T) => string',
    description: 'The name of a card, for its buttons and for what is said when it moves.',
  },
  {
    name: 'renderCard',
    type: '(card: T, column: KanbanColumnDef) => ReactNode',
    description: 'Draws one card, most often a `KanbanCard`.',
  },
  {
    name: 'cardCap',
    type: 'number',
    default: '5',
    description:
      'Most cards a column shows. The rest stand behind a “+N more” button.',
  },
  {
    name: 'onCardClick',
    type: '(card: T) => void',
    description:
      'Called when somebody presses a card, and not when they press a link or a button on it. Each card is a button then. In Astro: `clickable` and the event `rfr-kanban-card-click`.',
  },
  {
    name: 'onCardMove',
    type: '(move: KanbanMove) => void',
    description:
      'Lets people move the cards, and tells of each move: `{ cardId, from, to, index }`. The board shows it once `cards` has changed. In Astro: `movable` and the event `rfr-kanban-move`, after which the card moves by itself.',
  },
  {
    name: 'canMoveCard',
    type: '(move: KanbanMove) => boolean',
    description: 'Refuses a move by answering `false`. In Astro: `preventDefault()` on the event.',
  },
  {
    name: 'onAddCard',
    type: '(columnId: string) => void',
    description:
      'Shows a button below the cards of each column that adds one. In Astro: `addCard` and the event `rfr-kanban-add`.',
  },
  {
    name: 'columnFooter',
    type: '(def: KanbanColumnDef, count: number) => ReactNode',
    description:
      'What stands below the cards of a column, such as a form for a new one. It takes the place of the button of `onAddCard`; return nothing to keep that.',
  },
  {
    name: 'scrollCards',
    type: 'boolean',
    default: 'false',
    description: 'Lets the cards of a column scroll under its title, once the board has a height.',
  },
  {
    name: 'headingLevel',
    type: 'number',
    default: '3',
    description: 'Heading level of a column title, 1–6.',
  },
  {
    name: 'labels',
    type: 'Partial<KanbanLabels>',
    description:
      'Your own words, for a language other than English, such as `{ more: \'noch {count}\' }`. The type `KanbanLabels` names them all.',
  },
  {
    name: 'columnHeader',
    type: '(def: KanbanColumnDef, count: number) => ReactNode',
    description:
      'Draws a header of your own instead of the title and the number of cards.',
  },
  {
    name: 'onShowMore',
    type: '(columnId: string) => void',
    description: 'Called when somebody presses “+N more” in a column. Raise `cardCap` there to show the rest.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes for the board container.',
  },
]

const kanbanColumnProps = [
  {
    name: 'def',
    type: 'KanbanColumnDef',
    description: 'The column: its `id`, `title`, and its `accent`, `note` and `limit` if it has any.',
  },
  {
    name: 'count',
    type: 'number',
    description: 'The number beside the title. Left out, it is the number of cards inside.',
  },
  {
    name: 'header / footer',
    type: 'ReactNode',
    description:
      'What stands above the cards instead of the title and the number, and what stands below them instead of the button of `onAddCard`. In Astro these are slots.',
  },
  {
    name: 'onAddCard',
    type: '() => void',
    description: 'Shows a button below the cards that adds one. In Astro: `addCard` and the event `rfr-kanban-add`.',
  },
  {
    name: 'headingLevel / scrollCards / labels',
    type: 'number / boolean / Partial<KanbanLabels>',
    description: 'As on the board.',
  },
]

const kanbanCardProps = [
  {
    name: 'accent',
    type: 'string',
    description: 'The color of the top edge of the card, any CSS color.',
  },
  {
    name: 'clickable',
    type: 'boolean',
    description:
      'Whether the card answers to the pointer. With an `onClick` it is a button, for the keyboard too. On by default on a board with `onCardClick`.',
  },
]

const usageCode = `import { useState } from 'react'
import { KanbanBoard, KanbanCard, applyKanbanMove, type KanbanColumnDef } from '@refraction-ui/react'

const stages: KanbanColumnDef[] = [
  { id: 'next', title: 'Next', accent: 'hsl(var(--chart-1))' },
  { id: 'doing', title: 'In progress', limit: 2 },
  { id: 'done', title: 'Done', accent: 'hsl(var(--chart-4))' },
]

const firstTasks = [
  { id: 'gift', title: 'Gift cards', due: '28 Mar', stage: 'next' },
  { id: 'search', title: 'Faster search', due: '14 Mar', stage: 'doing' },
  { id: 'checkout', title: 'New checkout', due: '3 Mar', stage: 'done' },
]

type Task = (typeof firstTasks)[number]

const access = {
  getCardKey: (task: Task) => task.id,
  getCardColumnId: (task: Task) => task.stage,
  setCardColumnId: (task: Task, stage: string) => ({ ...task, stage }),
}

export function Board({ onOpen }: { onOpen: (id: string) => void }) {
  const [tasks, setTasks] = useState(firstTasks)

  return (
    <KanbanBoard
      columns={stages}
      cards={tasks}
      getCardColumnId={(task) => task.stage}
      getCardKey={(task) => task.id}
      getCardLabel={(task) => task.title}
      renderCard={(task) => (
        <KanbanCard>
          <p className="font-medium">{task.title}</p>
          <p className="mt-0.5 text-xs text-muted-foreground">{task.due}</p>
        </KanbanCard>
      )}
      onCardClick={(task) => onOpen(task.id)}
      onCardMove={(move) => setTasks((all) => applyKanbanMove(all, move, access))}
    />
  )
}`

const astroCode = `---
import { KanbanBoard } from '@refraction-ui/astro'

const stages = [
  { id: 'next', title: 'Next', accent: 'hsl(var(--chart-1))' },
  { id: 'doing', title: 'In progress', limit: 2 },
  { id: 'done', title: 'Done', accent: 'hsl(var(--chart-4))' },
]

const tasks = [
  { id: 'gift', columnId: 'next', title: 'Gift cards', subtitle: '28 Mar' },
  { id: 'search', columnId: 'doing', title: 'Faster search', subtitle: '14 Mar' },
  { id: 'checkout', columnId: 'done', title: 'New checkout', subtitle: '3 Mar' },
]
---

<KanbanBoard columns={stages} cards={tasks} movable clickable />

<script>
  document.addEventListener('rfr-kanban-move', (event) => {
    // Send it to your server. event.preventDefault() keeps the card where it is.
    const { cardId, from, to, index } = (event as CustomEvent).detail
  })
</script>`

const brandCode = `/* Once for the whole app, or on any element around some boards. */
:root {
  --rfr-kanban-board-gap: 1.25rem;
  --rfr-kanban-board-column-width: 15rem;
  --rfr-kanban-board-column-bg: transparent;
  --rfr-kanban-board-column-padding-x: 0px;
  --rfr-kanban-board-accent: hsl(var(--primary));
  --rfr-kanban-board-card-radius: 1rem;
  --rfr-kanban-board-card-shadow: none;
}`

export default function KanbanBoardPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Kanban Board</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A board of columns for work that moves through stages, such as tasks, orders or
          applications. Each column has a title, a count, and room for an accent and a note.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">A board</h2>
        <p className="text-sm text-muted-foreground">
          Hand it the <code className="text-xs bg-muted px-1 rounded-sm">columns</code> and the{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">cards</code>. The board puts each card in its column and counts them;{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">renderCard</code> draws what stands on it.
        </p>
        <KanbanBoardExamples section="basic" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroCode }} />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Moving cards</h2>
        <p className="text-sm text-muted-foreground">
          With <code className="text-xs bg-muted px-1 rounded-sm">onCardMove</code> a card can be dragged, by a finger too once it rests on
          the card. The button in its corner moves it without dragging, and Shift with the arrow keys does so from the keyboard. The board
          tells of a move and your app changes the cards; <code className="text-xs bg-muted px-1 rounded-sm">applyKanbanMove</code> does
          that for a list.
        </p>
        <p className="text-sm text-muted-foreground">
          Here <code className="text-xs bg-muted px-1 rounded-sm">canMoveCard</code> lets only what is in review be done. A{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">limit</code> forbids nothing: the count says when a column holds more.
        </p>
        <KanbanBoardExamples section="moving" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Adding cards</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded-sm">onAddCard</code> puts a button below the cards of each column. On a board with a
          height, <code className="text-xs bg-muted px-1 rounded-sm">scrollCards</code> keeps it and the title in place while the cards
          scroll between them.
        </p>
        <KanbanBoardExamples section="adding" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Accents and notes</h2>
        <p className="text-sm text-muted-foreground">
          An <code className="text-xs bg-muted px-1 rounded-sm">accent</code> draws a bar under the title of a column: any CSS color, and
          best one of the theme&apos;s own, so that it follows dark mode. A{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">note</code> says what holds for that stage. With{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">onCardClick</code> each card is a button, for the keyboard too, and a
          link or a button on it still works by itself.
        </p>
        <KanbanBoardExamples section="accents" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Long columns</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded-sm">cardCap</code> is the most cards a column shows. The rest stand behind a
          button, which calls <code className="text-xs bg-muted px-1 rounded-sm">onShowMore</code> with the column.
        </p>
        <KanbanBoardExamples section="overflow" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The colors, corners and sizes of the columns, their accent bars and the cards are custom properties. Each one left out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">kanbanBoardTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={kanbanBoardProps} />
        <h3 className="text-base font-semibold tracking-tight text-foreground">KanbanColumn</h3>
        <p className="text-sm text-muted-foreground">
          One column without a board, with <code className="text-xs bg-muted px-1 rounded-sm">KanbanCard</code> elements inside.
        </p>
        <PropsTable props={kanbanColumnProps} />
        <h3 className="text-base font-semibold tracking-tight text-foreground">KanbanCard</h3>
        <PropsTable props={kanbanCardProps} />
      </section>
    </div>
  )
}
