import { describe, it, expect } from 'vitest'
import * as React from 'react'
import { renderToString } from 'react-dom/server'
import { KanbanBoard, KanbanCard, KanbanColumn } from '../src/kanban-board.js'
import type { KanbanColumnDef } from '../src/kanban-board.js'

interface Candidate {
  id: string
  name: string
  stageId: string
}

const columns: KanbanColumnDef[] = [
  { id: 'applied', title: 'Applied', accent: '#6366f1' },
  { id: 'screen', title: 'Phone Screen', note: 'Technical screen required' },
  { id: 'offer', title: 'Offer' },
]

const candidates: Candidate[] = [
  { id: '1', name: 'Alice', stageId: 'applied' },
  { id: '2', name: 'Bob', stageId: 'screen' },
  { id: '3', name: 'Carol', stageId: 'applied' },
]

function renderBoard(
  overrides: Partial<Parameters<typeof KanbanBoard>[0]> = {},
) {
  return renderToString(
    React.createElement(KanbanBoard<Candidate>, {
      columns,
      cards: candidates,
      getCardColumnId: (c) => c.stageId,
      getCardKey: (c) => c.id,
      renderCard: (c) => React.createElement(KanbanCard, null, c.name),
      ...overrides,
    }),
  )
}

describe('KanbanBoard (SSR)', () => {
  it('renders one column section per column def', () => {
    const html = renderBoard()
    // Each column has its title in the header
    expect(html).toContain('Applied')
    expect(html).toContain('Phone Screen')
    expect(html).toContain('Offer')
  })

  it('distributes cards to their correct columns', () => {
    const html = renderBoard()
    expect(html).toContain('Alice')
    expect(html).toContain('Bob')
    expect(html).toContain('Carol')
  })

  it('shows correct count for each column', () => {
    const html = renderBoard()
    // Applied has 2, Screen has 1, Offer has 0
    // Count badges are rendered as text inside the count class element.
    // We verify the board role and that counts appear somewhere.
    expect(html).toContain('role="group"')
    // The count "2" for Applied and "1" for Screen should be present.
    expect(html).toContain('>2<')
    expect(html).toContain('>1<')
    expect(html).toContain('>0<')
  })

  it('renders "+N more" when cards exceed cardCap', () => {
    const manyCards: Candidate[] = Array.from({ length: 7 }, (_, i) => ({
      id: `c${i}`,
      name: `Candidate ${i}`,
      stageId: 'applied',
    }))
    const html = renderBoard({ cards: manyCards, cardCap: 5 })
    expect(html).toContain('+2 more')
  })

  it('does not render "+N more" when cards are within cap', () => {
    const html = renderBoard({ cardCap: 10 })
    expect(html).not.toContain('more')
  })

  it('applies accent CSS var on column with accent', () => {
    const html = renderBoard()
    expect(html).toContain('--kanban-accent')
    expect(html).toContain('#6366f1')
  })

  it('renders the column note when provided', () => {
    const html = renderBoard()
    expect(html).toContain('Technical screen required')
  })

  it('renders the board role="group" and aria-label', () => {
    const html = renderBoard()
    expect(html).toContain('role="group"')
    expect(html).toContain('aria-label="Board"')
  })
})

describe('a column', () => {
  it('has a heading for its title, at the level that is asked for', () => {
    expect(renderBoard()).toMatch(/<h3 [^>]*>Applied<\/h3>/)
    expect(renderBoard({ headingLevel: 2 })).toMatch(/<h2 [^>]*>Applied<\/h2>/)
  })

  it('shows its count against its limit, and says so when there are more', () => {
    const limited = (limit: number) => renderBoard({ columns: [{ id: 'applied', title: 'Applied', limit }] })
    expect(limited(2)).toContain('>2/2<')
    expect(limited(2)).toContain('>2 of 2<')
    expect(limited(2)).not.toContain('--rfr-badge-warning')
    expect(limited(1)).toContain('>2 of 1, over the limit<')
    expect(limited(1)).toContain('--rfr-badge-warning')
    expect(limited(1)).toContain('<svg')
  })

  it('scrolls its cards under its title only when asked', () => {
    expect(renderBoard()).not.toContain('overflow-y-auto')
    const html = renderBoard({ scrollCards: true })
    expect(html).toContain('overflow-y-auto')
    // Nothing in it has the focus, so the list itself takes it.
    expect(html).toContain('role="group" aria-label="Applied" tabindex="0"')
    expect(renderBoard({ scrollCards: true, onCardClick: () => {} })).not.toContain('tabindex')
  })

  it('has a button that adds a card, or whatever the app puts in its place', () => {
    expect(renderBoard()).not.toContain('Add card')
    expect(renderBoard({ onAddCard: () => {} })).toContain('aria-label="Add card to Offer"')
    const html = renderBoard({
      onAddCard: () => {},
      columnFooter: ({ id }) => (id === 'offer' ? React.createElement('form') : undefined),
    })
    expect(html).toContain('<form>')
    expect(html).not.toContain('Add card to Offer')
    expect(html).toContain('Add card to Applied')
  })

  it('has all of that without a board too', () => {
    const html = renderToString(
      React.createElement(
        KanbanColumn,
        { def: { id: 'a', title: 'Applied', limit: 1 }, count: 2, headingLevel: 4, scrollCards: true, onAddCard: () => {} },
        'Alice',
      ),
    )
    expect(html).toMatch(/<h4 [^>]*>Applied/)
    expect(html).toContain('over the limit')
    expect(html).toContain('overflow-y-auto')
    expect(html).toContain('Add card to Applied')
  })

  it('takes a header and a footer of your own without a board too', () => {
    const html = renderToString(
      React.createElement(
        KanbanColumn,
        {
          def: { id: 'a', title: 'Applied' },
          header: React.createElement('header', null, 'Mine'),
          footer: React.createElement('footer', null, 'Below'),
          onAddCard: () => {},
        },
        'Alice',
      ),
    )
    expect(html).toContain('<header>Mine</header>')
    expect(html).not.toContain('<h3')
    expect(html).toContain('<footer>Below</footer>')
    expect(html).not.toContain('Add card')
  })

  it('names the button for the cards it leaves out in your own words', () => {
    const html = renderBoard({ cardCap: 1, labels: { more: 'noch {count}' } })
    expect(html).toContain('>noch 1<')
    expect(html).not.toContain('more<')
  })
})

describe('cards that move', () => {
  it('do not unless the app asks for it', () => {
    const html = renderBoard()
    expect(html).not.toContain('<button')
    expect(html).not.toContain('data-rfr-kanban-item')
    expect(html).not.toContain('cursor-grab')
  })

  it('have a button for it that says which card it moves', () => {
    const html = renderBoard({ onCardMove: () => {}, getCardLabel: (c: Candidate) => c.name } as never)
    expect(html).toContain('aria-label="Move Alice"')
    expect(html).toContain('aria-haspopup="menu"')
    expect(html).toContain('aria-keyshortcuts="Shift+ArrowUp')
  })

  it('are described by what stands on them when they have no name', () => {
    const html = renderBoard({ onCardMove: () => {} })
    const id = /aria-label="Move card" aria-describedby="([^"]+)"/.exec(html)?.[1]
    expect(html).toContain(`<div id="${id}">`)
  })

  it('have none when they can go nowhere', () => {
    const html = renderBoard({ onCardMove: () => {}, canMoveCard: ({ cardId }) => cardId !== '2' })
    expect(html.match(/data-rfr-kanban-move=/g)).toHaveLength(2)
    expect(html.match(/data-rfr-kanban-movable=/g)).toHaveLength(2)
  })

  it('speak the language of the app', () => {
    const html = renderBoard({ onCardMove: () => {}, labels: { move: 'Verschiebe {card}', card: 'Karte' } })
    expect(html).toContain('aria-label="Verschiebe Karte"')
  })
})

describe('KanbanCard', () => {
  const card = (props: React.ComponentProps<typeof KanbanCard>) =>
    renderToString(React.createElement(KanbanCard, props, 'Alice'))

  it('is a button when it can be clicked', () => {
    const html = card({ clickable: true, onClick: () => {} })
    expect(html).toContain('role="button"')
    expect(html).toContain('tabindex="0"')
  })

  it('is no button without anything to do, and keeps a role of its own', () => {
    expect(card({ clickable: true })).not.toContain('role=')
    expect(card({ onClick: () => {} })).not.toContain('role=')
    const html = card({ clickable: true, onClick: () => {}, role: 'article' })
    expect(html).toContain('role="article"')
    expect(html).not.toContain('tabindex')
  })

  it('hands its accent to its top edge', () => {
    expect(card({ accent: 'teal' })).toContain('--kanban-accent:teal')
    expect(card({})).not.toContain('--kanban-accent')
  })
})
