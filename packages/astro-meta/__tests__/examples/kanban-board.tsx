import { KanbanBoard, KanbanCard, KanbanColumn } from '@refraction-ui/react-kanban-board'
import { astroOnly, type Pair } from '../to-astro'

const AstroKanbanBoard = astroOnly('KanbanBoard')

const columns = [
  { id: 'todo', title: 'To do', accent: 'hsl(var(--chart-1))', note: 'Three at a time' },
  { id: 'done', title: 'Done' },
]
const cards = ['Order paper', 'Call the printer', 'Send the draft'].map((title) => ({ title, columnId: 'todo', subtitle: 'This week' }))

/** Astro takes no function that draws a card, so its cards have a title and a line below it. */
export default {
  react: (
    <KanbanBoard
      columns={columns}
      cards={cards}
      cardCap={2}
      getCardColumnId={(card) => card.columnId}
      getCardKey={(card) => card.title}
      renderCard={(card) => (
        <KanbanCard>
          <p className="font-medium">{card.title}</p>
          <p className="mt-0.5 text-xs text-muted-foreground">{card.subtitle}</p>
        </KanbanCard>
      )}
    />
  ),
  astro: <AstroKanbanBoard columns={columns} cards={cards} cardCap={2} />,
} satisfies Pair

export const parts = (
  <KanbanColumn def={columns[0]}>
    <KanbanCard accent="hsl(var(--chart-2))">Order paper</KanbanCard>
    <KanbanCard clickable>Call the printer</KanbanCard>
  </KanbanColumn>
)

const limited = [
  { id: 'todo', title: 'To do', limit: 2 },
  { id: 'done', title: 'Done' },
]

/** Astro has no handlers: a word turns each part on, and an event tells of it. */
export const moving = {
  react: (
    <KanbanBoard
      columns={limited}
      cards={cards}
      headingLevel={2}
      getCardColumnId={(card) => card.columnId}
      getCardKey={(card) => card.title}
      getCardLabel={(card) => card.title}
      renderCard={(card) => (
        <KanbanCard>
          <p className="font-medium">{card.title}</p>
          <p className="mt-0.5 text-xs text-muted-foreground">{card.subtitle}</p>
        </KanbanCard>
      )}
      onCardMove={() => {}}
      onCardClick={() => {}}
      onAddCard={() => {}}
      labels={{ addCard: 'Add task', addCardTo: 'Add task to {column}' }}
    />
  ),
  astro: (
    <AstroKanbanBoard
      columns={limited}
      cards={cards}
      headingLevel={2}
      movable
      clickable
      addCard
      labels={{ addCard: 'Add task', addCardTo: 'Add task to {column}' }}
    />
  ),
  // Where moves are said aloud: Astro's script adds it once the page has loaded.
  except: '[role=status]',
} satisfies Pair

/** A header and a footer of your own, and other words for the cards left out. */
export const ownParts = (
  <KanbanColumn def={columns[1]} header={<h3>Done this week</h3>} footer={<p>Nothing to add</p>}>
    <KanbanCard>Order paper</KanbanCard>
  </KanbanColumn>
)

export const inOtherWords = {
  react: (
    <KanbanBoard
      columns={columns}
      cards={cards}
      cardCap={1}
      labels={{ more: 'noch {count}' }}
      getCardColumnId={(card) => card.columnId}
      getCardKey={(card) => card.title}
      renderCard={(card) => (
        <KanbanCard>
          <p className="font-medium">{card.title}</p>
          <p className="mt-0.5 text-xs text-muted-foreground">{card.subtitle}</p>
        </KanbanCard>
      )}
    />
  ),
  astro: <AstroKanbanBoard columns={columns} cards={cards} cardCap={1} labels={{ more: 'noch {count}' }} />,
} satisfies Pair

export const scrolling = (
  <KanbanColumn def={{ id: 'todo', title: 'To do', limit: 5 }} headingLevel={4} scrollCards>
    <KanbanCard>Order paper</KanbanCard>
    <KanbanCard>Call the printer</KanbanCard>
  </KanbanColumn>
)
