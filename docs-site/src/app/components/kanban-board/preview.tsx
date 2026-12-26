'use client'

import type * as React from 'react'
import { KanbanBoard, KanbanCard } from '@refraction-ui/react-kanban-board'
import { Face, type CastMember } from '../cast'

const columns = [
  { id: 'next', title: 'Next', accent: 'hsl(var(--category-3))' },
  { id: 'doing', title: 'In progress', accent: 'hsl(var(--category-1))' },
  { id: 'done', title: 'Done', accent: 'hsl(var(--category-2))' },
]

type Task = { column: string; title: string; tag: string; hue: string; who: CastMember }

const cards: Task[] = [
  { column: 'next', title: 'Map of the shops', tag: 'Web', hue: 'bg-category-5-wash text-category-5-foreground', who: 'alan' },
  { column: 'next', title: 'Gift cards', tag: 'Shop', hue: 'bg-category-4-wash text-category-4-foreground', who: 'grace' },
  { column: 'doing', title: 'Faster search', tag: 'App', hue: 'bg-category-1-wash text-category-1-foreground', who: 'ada' },
  { column: 'doing', title: 'Dark mode', tag: 'App', hue: 'bg-category-1-wash text-category-1-foreground', who: 'margaret' },
  { column: 'done', title: 'New checkout', tag: 'Shop', hue: 'bg-category-4-wash text-category-4-foreground', who: 'katherine' },
  { column: 'done', title: 'Sign in once', tag: 'Web', hue: 'bg-category-5-wash text-category-5-foreground', who: 'edsger' },
]

function Board({ count, className }: { count: number; className: string }) {
  const shown = columns.slice(0, count)
  return (
    <div className={className}>
      <KanbanBoard
        columns={shown}
        cards={cards.filter((card) => shown.some(({ id }) => id === card.column))}
        getCardColumnId={(card) => card.column}
        getCardKey={(card) => card.title}
        renderCard={(card) => (
          <KanbanCard>
            <span className="block truncate">{card.title}</span>
            <span className="mt-2 flex items-center justify-between">
              <span className={`rounded-full px-2 py-0.5 text-[0.6875rem] font-medium ${card.hue}`}>{card.tag}</span>
              <Face who={card.who} className="size-5" />
            </span>
          </KanbanCard>
        )}
      />
    </div>
  )
}

/** What the components page shows for Kanban Board. */
export default function Preview() {
  return (
    <div
      className="w-full"
      style={
        {
          '--rfr-kanban-board-column-bg': 'hsl(var(--background))',
          '--rfr-kanban-board-column-padding-x': '0.5rem',
          '--rfr-kanban-board-column-padding-y': '0.5rem',
        } as React.CSSProperties
      }
    >
      <Board count={3} className="hidden [--rfr-kanban-board-column-width:11.15rem] @md:block" />
      <Board count={2} className="[--rfr-kanban-board-column-width:9.6rem] @md:hidden" />
    </div>
  )
}
