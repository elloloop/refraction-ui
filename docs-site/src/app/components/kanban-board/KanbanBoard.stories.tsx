import type * as React from 'react'
import { KanbanBoard, KanbanCard, KanbanColumn } from '@refraction-ui/react-kanban-board'
import { KanbanBoardExamples } from './examples'

const meta = { title: 'Data Display/KanbanBoard' }
export default meta

export const Basic = { render: () => <KanbanBoardExamples section="basic" /> }
export const Moving = { render: () => <KanbanBoardExamples section="moving" /> }
export const AddingAndScrolling = { render: () => <KanbanBoardExamples section="adding" /> }
export const WithAccentsAndNotes = {
  render: () => <KanbanBoardExamples section="accents" />,
}
export const OverflowCap = {
  render: () => <KanbanBoardExamples section="overflow" />,
}

const text = (title: string, line?: string) => (
  <>
    <p className="font-medium">{title}</p>
    {line && <p className="mt-0.5 text-xs text-muted-foreground">{line}</p>}
  </>
)

/** Accents, a note, limits, cards that open and move, what does not fit, an empty column and a header of one's own. */
export const Everything = {
  render: () => (
    <div className="space-y-4">
      <KanbanBoard
        columns={[
          { id: 'a', title: 'Over its limit', accent: 'hsl(var(--chart-1))', limit: 3 },
          { id: 'b', limit: 3, title: 'A title that somebody typed without a thought for the width', note: 'A note that runs over two lines, because it has more to say' },
          { id: 'c', title: 'Empty', accent: 'hsl(var(--chart-2))' },
        ]}
        cards={['1', '2', '3', '4', '5'].map((id) => ({ id, column: id === '5' ? 'b' : 'a' }))}
        getCardColumnId={(card) => card.column}
        getCardKey={(card) => card.id}
        getCardLabel={(card) => `Card ${card.id}`}
        cardCap={2}
        renderCard={(card) => <KanbanCard>{text(`Card ${card.id}`, 'It opens and it moves')}</KanbanCard>}
        onCardClick={() => {}}
        onCardMove={() => {}}
        onAddCard={() => {}}
      />
      <div className="flex items-start gap-3">
        <KanbanColumn def={{ id: 'd', title: 'Cards' }}>
          <KanbanCard>{text('Static')}</KanbanCard>
          <KanbanCard accent="hsl(var(--chart-3))">{text('With an accent', 'On its top edge')}</KanbanCard>
          <KanbanCard>
            {text('A-very-long-word-that-has-no-place-to-break-at-all', 'And a line of text that goes on for longer than the card is wide')}
          </KanbanCard>
        </KanbanColumn>
        <KanbanBoard
          columns={[{ id: 'e', title: 'Shipped' }]}
          cards={[]}
          getCardColumnId={() => 'e'}
          getCardKey={() => 'e'}
          renderCard={() => null}
          columnHeader={(def, count) => (
            <p className="text-sm text-muted-foreground">
              A header of your own: {def.title}, {count}
            </p>
          )}
        />
      </div>
    </div>
  ),
}

/** Another look, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      style={{
        '--rfr-kanban-board-gap': '1.25rem',
        '--rfr-kanban-board-column-width': '15rem',
        '--rfr-kanban-board-column-bg': 'transparent',
        '--rfr-kanban-board-column-padding-x': '0px',
        '--rfr-kanban-board-title-fg': 'hsl(var(--primary-text,var(--primary)))',
        '--rfr-kanban-board-title-font-size': '1rem',
        '--rfr-kanban-board-count-bg': 'hsl(var(--primary))',
        '--rfr-kanban-board-count-fg': 'hsl(var(--primary-foreground))',
        '--rfr-kanban-board-count-bg-over': 'hsl(var(--destructive))',
        '--rfr-kanban-board-count-fg-over': 'hsl(var(--destructive-foreground))',
        '--rfr-kanban-board-count-radius': '0.25rem',
        '--rfr-kanban-board-accent': 'hsl(var(--primary))',
        '--rfr-kanban-board-accent-height': '3px',
        '--rfr-kanban-board-card-bg': 'hsl(var(--primary-soft))',
        '--rfr-kanban-board-card-fg': 'hsl(var(--primary-soft-foreground))',
        '--rfr-kanban-board-card-border': 'transparent',
        '--rfr-kanban-board-card-radius': '1rem',
        '--rfr-kanban-board-card-shadow': 'none',
        '--rfr-kanban-board-card-padding': '1rem',
        '--rfr-kanban-board-move-fg': 'hsl(var(--primary-soft-foreground))',
        '--rfr-kanban-board-move-radius': '9999px',
        '--rfr-kanban-board-drop-border-width': '4px',
      } as React.CSSProperties}
    >
      <KanbanBoard
        columns={[
          { id: 'next', title: 'Next', limit: 1 },
          { id: 'now', title: 'Now' },
        ]}
        cards={[
          { id: '1', title: 'Review the new icons', column: 'next' },
          { id: '2', title: 'Plan the next month', column: 'next' },
          { id: '3', title: 'Write the release notes', column: 'now' },
        ]}
        getCardColumnId={(card) => card.column}
        getCardKey={(card) => card.id}
        getCardLabel={(card) => card.title}
        renderCard={(card) => <KanbanCard>{text(card.title)}</KanbanCard>}
        onCardMove={() => {}}
        onAddCard={() => {}}
      />
    </div>
  ),
}
