import { describe, expect, it, vi } from 'vitest'
import {
  DEFAULT_KANBAN_LABELS,
  applyKanbanMove,
  fillKanbanLabel,
  isKanbanCardMovable,
  isKanbanColumnOver,
  kanbanCountLabel,
  kanbanDropIndex,
  kanbanEdgeScroll,
  kanbanHeadingTag,
  kanbanMoveChoices,
  planKanbanMove,
  planKanbanMoveForKey,
  type KanbanMove,
  type KanbanMoveRules,
} from '../src/index.js'

const rules: KanbanMoveRules = {
  columns: [
    { id: 'todo', cardIds: ['a', 'b', 'c'] },
    { id: 'doing', cardIds: ['d'] },
    { id: 'done', cardIds: [] },
  ],
}

describe('planKanbanMove', () => {
  it('goes to the top of another column when no place is given', () => {
    expect(planKanbanMove(rules, 'b', 'doing')).toEqual({ cardId: 'b', from: 'todo', to: 'doing', index: 0 })
  })

  it('counts places without the card itself', () => {
    expect(planKanbanMove(rules, 'a', 'todo', 2)).toEqual({ cardId: 'a', from: 'todo', to: 'todo', index: 2 })
  })

  it('keeps a place inside the column', () => {
    expect(planKanbanMove(rules, 'a', 'doing', 9)?.index).toBe(1)
    expect(planKanbanMove(rules, 'a', 'todo', 9)?.index).toBe(2)
    expect(planKanbanMove(rules, 'c', 'todo', -4)?.index).toBe(0)
  })

  it('never puts a card below what the column shows', () => {
    expect(planKanbanMove({ ...rules, cardCap: 3 }, 'd', 'todo', 3)?.index).toBe(2)
  })

  it('is nothing for a card that would stay, and for what the board does not have', () => {
    expect(planKanbanMove(rules, 'b', 'todo', 1)).toBeUndefined()
    expect(planKanbanMove(rules, 'c', 'todo', 7)).toBeUndefined()
    expect(planKanbanMove(rules, 'x', 'todo')).toBeUndefined()
    expect(planKanbanMove(rules, 'a', 'x')).toBeUndefined()
  })
})

describe('planKanbanMoveForKey', () => {
  it('goes one place up or down, and stops at the ends', () => {
    expect(planKanbanMoveForKey(rules, 'b', 'ArrowUp')).toMatchObject({ to: 'todo', index: 0 })
    expect(planKanbanMoveForKey(rules, 'b', 'ArrowDown')).toMatchObject({ to: 'todo', index: 2 })
    expect(planKanbanMoveForKey(rules, 'a', 'ArrowUp')).toBeUndefined()
    expect(planKanbanMoveForKey(rules, 'c', 'ArrowDown')).toBeUndefined()
  })

  it('goes to the column beside it, and stops at the last one', () => {
    expect(planKanbanMoveForKey(rules, 'd', 'ArrowRight')).toMatchObject({ to: 'done', index: 0 })
    expect(planKanbanMoveForKey(rules, 'd', 'ArrowLeft')).toMatchObject({ to: 'todo', index: 0 })
    expect(planKanbanMoveForKey(rules, 'a', 'ArrowLeft')).toBeUndefined()
  })

  it('follows a page that runs from right to left', () => {
    expect(planKanbanMoveForKey(rules, 'd', 'ArrowLeft', true)).toMatchObject({ to: 'done' })
    expect(planKanbanMoveForKey(rules, 'd', 'ArrowRight', true)).toMatchObject({ to: 'todo' })
    expect(planKanbanMoveForKey(rules, 'b', 'ArrowUp', true)).toMatchObject({ index: 0 })
  })

  it('leaves every other key alone', () => {
    expect(planKanbanMoveForKey(rules, 'b', 'Enter')).toBeUndefined()
  })
})

describe('kanbanMoveChoices', () => {
  it('offers the other columns, then up and down', () => {
    const choices = kanbanMoveChoices(rules, 'a')
    expect(choices.map(({ kind, move, enabled }) => [kind, move?.to, enabled])).toEqual([
      ['column', 'doing', true],
      ['column', 'done', true],
      ['up', undefined, false],
      ['down', 'todo', true],
    ])
  })

  it('shows what is refused, but does not offer it', () => {
    const choices = kanbanMoveChoices({ ...rules, canMove: ({ to }) => to !== 'done' }, 'a')
    expect(choices.find(({ move }) => move?.to === 'done')?.enabled).toBe(false)
    expect(choices.find(({ move }) => move?.to === 'doing')?.enabled).toBe(true)
  })
})

describe('isKanbanCardMovable', () => {
  it('is true once there is another place', () => {
    expect(isKanbanCardMovable(rules, 'd')).toBe(true)
    expect(isKanbanCardMovable({ columns: [{ id: 'todo', cardIds: ['a', 'b'] }] }, 'a')).toBe(true)
    expect(isKanbanCardMovable({ columns: [{ id: 'todo', cardIds: ['a'] }] }, 'a')).toBe(false)
  })

  it('is false for a card that may go nowhere', () => {
    const canMove = vi.fn(({ cardId }: KanbanMove) => cardId !== 'a')
    expect(isKanbanCardMovable({ ...rules, canMove }, 'a')).toBe(false)
    expect(isKanbanCardMovable({ ...rules, canMove }, 'b')).toBe(true)
  })
})

describe('kanbanDropIndex', () => {
  const cards = [
    { top: 0, bottom: 40 },
    { top: 50, bottom: 90 },
  ]

  it('is above a card until the pointer is past its middle', () => {
    expect(kanbanDropIndex(10, cards)).toBe(0)
    expect(kanbanDropIndex(30, cards)).toBe(1)
    expect(kanbanDropIndex(200, cards)).toBe(2)
    expect(kanbanDropIndex(200, [])).toBe(0)
  })
})

describe('kanbanEdgeScroll', () => {
  it('scrolls only near an end, and faster the nearer it is', () => {
    expect(kanbanEdgeScroll(200, 0, 400)).toBe(0)
    expect(kanbanEdgeScroll(40, 0, 400)).toBeLessThan(0)
    expect(kanbanEdgeScroll(5, 0, 400)).toBeLessThan(kanbanEdgeScroll(40, 0, 400))
    expect(kanbanEdgeScroll(395, 0, 400)).toBeGreaterThan(kanbanEdgeScroll(360, 0, 400))
  })

  it('goes no faster past the end, and nowhere when nothing is seen', () => {
    expect(kanbanEdgeScroll(900, 0, 400)).toBe(kanbanEdgeScroll(400, 0, 400))
    expect(kanbanEdgeScroll(10, 0, 0)).toBe(0)
  })

  it('leaves a middle to rest in, however little is seen', () => {
    expect(kanbanEdgeScroll(20, 0, 40)).toBe(0)
  })
})

describe('applyKanbanMove', () => {
  interface Card {
    id: string
    column: string
  }
  const access = {
    getCardKey: (card: Card) => card.id,
    getCardColumnId: (card: Card) => card.column,
    setCardColumnId: (card: Card, column: string): Card => ({ ...card, column }),
  }
  const cards: Card[] = [
    { id: 'a', column: 'todo' },
    { id: 'd', column: 'doing' },
    { id: 'b', column: 'todo' },
    { id: 'c', column: 'todo' },
  ]
  const inColumn = (list: Card[], column: string) => list.filter((card) => card.column === column).map(({ id }) => id)

  it('puts the card in its new place', () => {
    const next = applyKanbanMove(cards, { cardId: 'a', from: 'todo', to: 'doing', index: 0 }, access)
    expect(inColumn(next, 'doing')).toEqual(['a', 'd'])
    expect(inColumn(next, 'todo')).toEqual(['b', 'c'])
  })

  it('agrees with every move that is planned', () => {
    for (const { move } of kanbanMoveChoices(rules, 'b')) {
      const next = applyKanbanMove(cards, move!, access)
      expect(inColumn(next, move!.to)[move!.index]).toBe('b')
      expect(next).toHaveLength(cards.length)
    }
    expect(inColumn(applyKanbanMove(cards, planKanbanMove(rules, 'a', 'todo', 2)!, access), 'todo')).toEqual(['b', 'c', 'a'])
  })

  it('leaves the list it was given alone', () => {
    applyKanbanMove(cards, { cardId: 'a', from: 'todo', to: 'done', index: 0 }, access)
    expect(cards.map(({ id, column }) => id + column)).toEqual(['atodo', 'ddoing', 'btodo', 'ctodo'])
    expect(applyKanbanMove(cards, { cardId: 'x', from: 'todo', to: 'done', index: 0 }, access)).toEqual(cards)
  })
})

describe('kanbanHeadingTag', () => {
  it('is a heading that there is', () => {
    expect([undefined, 2, 0, 9].map((level) => kanbanHeadingTag(level))).toEqual(['h3', 'h2', 'h1', 'h6'])
  })
})

describe('the limit of a column', () => {
  it('is passed by one card more, never by a full column', () => {
    expect(isKanbanColumnOver(3, 3)).toBe(false)
    expect(isKanbanColumnOver(4, 3)).toBe(true)
    expect(isKanbanColumnOver(1, 0)).toBe(true)
    expect(isKanbanColumnOver(99, undefined)).toBe(false)
  })

  it('is said in words', () => {
    expect(kanbanCountLabel(2, 3, DEFAULT_KANBAN_LABELS)).toBe('2 of 3')
    expect(kanbanCountLabel(4, 3, DEFAULT_KANBAN_LABELS)).toBe('4 of 3, over the limit')
  })
})

describe('fillKanbanLabel', () => {
  it('fills the places it has a value for', () => {
    expect(fillKanbanLabel('{card} to {column}, {other}', { card: 'Fix', column: 'Done' })).toBe('Fix to Done, {other}')
  })
})
