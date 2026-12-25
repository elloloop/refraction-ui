// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import {
  DEFAULT_KANBAN_LABELS,
  isKanbanCardPress,
  mountKanbanMover,
  type KanbanMove,
  type KanbanMover,
} from '../src/index.js'

/*
 * Three columns of 100 by 200, side by side from 0. Cards are 40 high, with 10
 * between them, from the top of the column.
 */
const CARD = 40
const STEP = 50

let board: HTMLElement
let mover: KanbanMover
let moves: KanbanMove[]
let canMove: ((move: KanbanMove) => boolean) | undefined
let stays: boolean

function box(element: Element, left: number, top: number, width: number, height: number) {
  element.getBoundingClientRect = () =>
    ({ left, top, width, height, right: left + width, bottom: top + height }) as DOMRect
}

function layOut() {
  box(board, 0, 0, 300, 200)
  board.querySelectorAll<HTMLElement>('[data-rfr-kanban-column]').forEach((column, x) => {
    box(column, x * 100, 0, 100, 200)
    const cards = column.querySelectorAll<HTMLElement>('[data-rfr-kanban-item]')
    box(column.querySelector('[data-rfr-kanban-body]')!, x * 100, 0, 100, Math.max(0, cards.length * STEP - 10))
    cards.forEach((card, y) => box(card, x * 100, y * STEP, 100, CARD))
  })
}

const card = (id: string) => `
  <div data-rfr-kanban-item="${id}" data-rfr-kanban-name="Card ${id}" data-rfr-kanban-movable>
    <div data-rfr-kanban-card id="text-${id}"><span>${id}</span><a href="#there">Link</a><input></div>
    <button data-rfr-kanban-open></button>
    <button data-rfr-kanban-move aria-haspopup="menu" aria-expanded="false"></button>
  </div>`

const column = (id: string, cards: string[], more = '') => `
  <div data-rfr-kanban-column="${id}" data-rfr-kanban-name="Column ${id}" data-rfr-kanban-count="${cards.length}" ${more}>
    <div data-rfr-kanban-body>${cards.map(card).join('')}</div>
  </div>`

const find = (selector: string) => board.querySelector<HTMLElement>(selector)!
const item = (id: string) => find(`[data-rfr-kanban-item="${id}"]`)
const moveButton = (id: string) => item(id).querySelector<HTMLElement>('[data-rfr-kanban-move]')!
const said = () => document.querySelector('[role="status"]')?.textContent
const rows = () => Array.from(board.querySelectorAll<HTMLElement>('[role="menuitem"]'))
const press = (target: Element, key: string, init: KeyboardEventInit = {}) => {
  const event = new KeyboardEvent('keydown', { key, bubbles: true, cancelable: true, ...init })
  target.dispatchEvent(event)
  return event
}
const point = (target: EventTarget, type: string, clientX: number, clientY: number, init: PointerEventInit = {}) =>
  target.dispatchEvent(
    new PointerEvent(type, {
      pointerId: 1,
      isPrimary: true,
      pointerType: 'mouse',
      button: 0,
      buttons: type === 'pointerup' ? 0 : 1,
      clientX,
      clientY,
      bubbles: true,
      cancelable: true,
      ...init,
    }),
  )

/** Puts the card where the move says, as an app would. */
function carryOut({ cardId, to, index }: KanbanMove) {
  const moved = item(cardId)
  moved.remove()
  const body = find(`[data-rfr-kanban-column="${to}"] [data-rfr-kanban-body]`)
  body.insertBefore(moved, body.children[index] ?? null)
  board.querySelectorAll<HTMLElement>('[data-rfr-kanban-column]').forEach((element) => {
    element.dataset.rfrKanbanCount = String(element.querySelectorAll('[data-rfr-kanban-item]').length)
  })
  layOut()
  mover.settle()
}

beforeEach(() => {
  vi.useFakeTimers({ toFake: ['setTimeout', 'clearTimeout', 'requestAnimationFrame', 'cancelAnimationFrame'] })
  document.body.innerHTML = `<div id="board">${column('todo', ['a', 'b', 'c'])}${column('doing', ['d'])}${column('done', [])}</div>`
  board = document.getElementById('board')!
  layOut()
  moves = []
  canMove = undefined
  stays = false
  mover = mountKanbanMover(board, () => ({
    onMove: (move) => {
      moves.push(move)
      if (stays) return false
    },
    canMove,
    cardCap: 5,
    labels: DEFAULT_KANBAN_LABELS,
  }))
})

afterEach(() => {
  mover.destroy()
  vi.useRealTimers()
})

describe('keys', () => {
  it('moves a card with Shift and an arrow, from anything on it that has the focus', () => {
    expect(press(moveButton('b'), 'ArrowDown', { shiftKey: true }).defaultPrevented).toBe(true)
    press(item('b').querySelector('[data-rfr-kanban-open]')!, 'ArrowRight', { shiftKey: true })
    expect(moves).toEqual([
      { cardId: 'b', from: 'todo', to: 'todo', index: 2 },
      { cardId: 'b', from: 'todo', to: 'doing', index: 0 },
    ])
  })

  it('leaves the arrows alone without Shift, with another key, and where text is written', () => {
    press(moveButton('b'), 'ArrowDown')
    press(moveButton('b'), 'ArrowDown', { shiftKey: true, altKey: true })
    expect(press(item('b').querySelector('input')!, 'ArrowRight', { shiftKey: true }).defaultPrevented).toBe(false)
    expect(moves).toEqual([])
  })

  it('leaves a card that stays alone', () => {
    delete item('b').dataset.rfrKanbanMovable
    press(moveButton('b'), 'ArrowDown', { shiftKey: true })
    expect(moves).toEqual([])
  })

  it('goes the other way where the page does', () => {
    board.style.direction = 'rtl'
    press(moveButton('d'), 'ArrowLeft', { shiftKey: true })
    expect(moves).toEqual([{ cardId: 'd', from: 'doing', to: 'done', index: 0 }])
  })

  it('says so when a move is refused, and does not report it', () => {
    canMove = ({ to }) => to !== 'doing'
    press(moveButton('b'), 'ArrowRight', { shiftKey: true })
    expect(moves).toEqual([])
    expect(said()).toBe('Cannot move Card b there')
  })

  it('says so too when whoever owns the cards keeps one where it is', () => {
    stays = true
    press(moveButton('b'), 'ArrowRight', { shiftKey: true })
    expect(moves).toHaveLength(1)
    expect(said()).toBe('Cannot move Card b there')
  })
})

describe('settle', () => {
  it('says where the card stands now, once it is there', () => {
    press(moveButton('b'), 'ArrowRight', { shiftKey: true })
    mover.settle()
    expect(said()).toBe('')
    carryOut(moves[0])
    expect(said()).toBe('Moved Card b to Column doing, 1 of 2')
  })

  it('says it once', () => {
    press(moveButton('b'), 'ArrowRight', { shiftKey: true })
    carryOut(moves[0])
    vi.runOnlyPendingTimers()
    mover.settle()
    expect(said()).toBe('')
  })

  it('adds that the column is over its limit', () => {
    find('[data-rfr-kanban-column="doing"]').dataset.rfrKanbanFull = ''
    press(moveButton('b'), 'ArrowRight', { shiftKey: true })
    carryOut(moves[0])
    expect(said()).toBe('Moved Card b to Column doing, 1 of 2, over the limit')
  })

  it('gives the card back the focus it lost on the way', () => {
    const open = item('b').querySelector<HTMLElement>('[data-rfr-kanban-open]')!
    open.focus()
    press(open, 'ArrowRight', { shiftKey: true })
    carryOut(moves[0])
    expect(document.activeElement).toBe(open)
  })

  it('leaves the focus where somebody else has put it', () => {
    const elsewhere = document.body.appendChild(document.createElement('button'))
    moveButton('b').focus()
    press(moveButton('b'), 'ArrowRight', { shiftKey: true })
    elsewhere.focus()
    carryOut(moves[0])
    expect(document.activeElement).toBe(elsewhere)
  })
})

describe('menu', () => {
  const open = (id: string) => moveButton(id).click()

  it('lists the other columns, then up and down', () => {
    open('a')
    expect(rows().map((row) => row.textContent)).toEqual(['Column doing', 'Column done', 'Move up', 'Move down'])
    expect(find('[role="menu"]').getAttribute('aria-label')).toBe('Move Card a')
    expect(find('[role="menu"] [role="group"]').getAttribute('aria-label')).toBe('Move to')
    expect(moveButton('a').getAttribute('aria-expanded')).toBe('true')
    expect(document.activeElement).toBe(rows()[0])
  })

  it('moves the card without any dragging', () => {
    open('a')
    press(rows()[0], 'ArrowDown')
    press(document.activeElement!, 'Enter')
    expect(moves).toEqual([{ cardId: 'a', from: 'todo', to: 'done', index: 0 }])
    expect(find('[role="menu"]')).toBeNull()
    expect(document.activeElement).toBe(moveButton('a'))
    expect(moveButton('a').getAttribute('aria-expanded')).toBe('false')
  })

  it('does not offer what is refused or leads nowhere', () => {
    canMove = ({ to }) => to !== 'done'
    open('a')
    expect(rows().map((row) => row.getAttribute('aria-disabled'))).toEqual([null, 'true', 'true', null])
    rows()[1].click()
    expect(moves).toEqual([])
    press(rows()[0], 'ArrowDown')
    expect(document.activeElement).toBe(rows()[3])
    press(rows()[3], 'ArrowDown')
    expect(document.activeElement).toBe(rows()[0])
    press(rows()[0], 'End')
    expect(document.activeElement).toBe(rows()[3])
  })

  it('closes with Escape, and only the menu does', () => {
    const outside = vi.fn()
    document.addEventListener('keydown', outside)
    open('a')
    press(document.activeElement!, 'Escape')
    document.removeEventListener('keydown', outside)
    expect(find('[role="menu"]')).toBeNull()
    expect(outside).not.toHaveBeenCalled()
    expect(document.activeElement).toBe(moveButton('a'))
  })

  it('closes on a press outside, and on a second press of its button', () => {
    open('a')
    point(document.body, 'pointerdown', 0, 0)
    expect(find('[role="menu"]')).toBeNull()
    open('a')
    open('a')
    expect(find('[role="menu"]')).toBeNull()
  })
})

describe('dragging', () => {
  const dragging = () => board.hasAttribute('data-rfr-kanban-dragging')
  const over = () => find('[data-rfr-kanban-over]')?.dataset.rfrKanbanColumn

  it('drops a card where the pointer lets go of it', () => {
    point(item('a').querySelector('span')!, 'pointerdown', 10, 10)
    point(window, 'pointermove', 150, 60)
    expect(dragging()).toBe(true)
    expect(over()).toBe('doing')
    expect(item('a').dataset.rfrKanbanDragged).toBe('')
    point(window, 'pointerup', 150, 60)
    expect(moves).toEqual([{ cardId: 'a', from: 'todo', to: 'doing', index: 1 }])
    expect(dragging()).toBe(false)
    expect(over()).toBeUndefined()
    expect(board.querySelectorAll('[aria-hidden="true"]')).toHaveLength(0)
  })

  it('shows a line where the card will land, and a copy of it under the pointer', () => {
    point(item('a').querySelector('span')!, 'pointerdown', 10, 10)
    point(window, 'pointermove', 50, 80)
    const [line, copy] = Array.from(board.querySelectorAll<HTMLElement>('[aria-hidden="true"]'))
    // Between the second card, that ends at 90, and the third.
    expect(line.style.transform).toBe('translate(0px, 95px)')
    expect(line.style.visibility).toBe('visible')
    expect(copy.style.transform).toBe('translate(40px, 70px)')
    expect(copy.querySelector('[id]')).toBeNull()
    expect(copy.hasAttribute('data-rfr-kanban-item')).toBe(false)
    point(window, 'pointerup', 50, 80)
    expect(moves).toEqual([{ cardId: 'a', from: 'todo', to: 'todo', index: 1 }])
  })

  it('takes a card into an empty column at any height', () => {
    point(item('a').querySelector('span')!, 'pointerdown', 10, 10)
    point(window, 'pointermove', 250, 180)
    point(window, 'pointerup', 250, 180)
    expect(moves).toEqual([{ cardId: 'a', from: 'todo', to: 'done', index: 0 }])
  })

  it('is no drag until the pointer has gone a little way', () => {
    point(item('a').querySelector('span')!, 'pointerdown', 10, 10)
    point(window, 'pointermove', 12, 12)
    expect(dragging()).toBe(false)
    point(window, 'pointerup', 12, 12)
    expect(moves).toEqual([])
  })

  it('ends without a move with Escape, away from the board, and where it began', () => {
    const start = () => {
      point(item('a').querySelector('span')!, 'pointerdown', 10, 10)
      point(window, 'pointermove', 150, 60)
    }
    start()
    press(document.body, 'Escape')
    expect(dragging()).toBe(false)
    point(window, 'pointerup', 150, 60)
    start()
    point(window, 'pointerup', 900, 900)
    start()
    point(window, 'pointerup', 12, 12)
    expect(moves).toEqual([])
  })

  it('has no place where a move is refused', () => {
    canMove = ({ to }) => to !== 'doing'
    point(item('a').querySelector('span')!, 'pointerdown', 10, 10)
    point(window, 'pointermove', 150, 60)
    expect(over()).toBeUndefined()
    point(window, 'pointerup', 150, 60)
    expect(moves).toEqual([])
  })

  it('leaves links and fields on a card alone', () => {
    for (const selector of ['a', 'input']) {
      point(item('a').querySelector(selector)!, 'pointerdown', 10, 10)
      point(window, 'pointermove', 150, 60)
      expect(dragging()).toBe(false)
    }
  })

  it('takes the click that follows for the end of the drag', () => {
    const clicked = vi.fn()
    board.addEventListener('click', clicked)
    point(moveButton('a'), 'pointerdown', 10, 10)
    point(window, 'pointermove', 150, 60)
    point(window, 'pointerup', 150, 60)
    moveButton('a').click()
    expect(clicked).not.toHaveBeenCalled()
    vi.runOnlyPendingTimers()
    moveButton('a').click()
    expect(clicked).toHaveBeenCalledOnce()
  })

  it('lets a finger scroll, and lifts the card once it rests', () => {
    const touch = { pointerType: 'touch' }
    const text = item('a').querySelector('span')!
    point(text, 'pointerdown', 10, 10, touch)
    point(window, 'pointermove', 10, 40, touch)
    vi.advanceTimersByTime(400)
    expect(dragging()).toBe(false)

    point(text, 'pointerdown', 10, 10, touch)
    vi.advanceTimersByTime(300)
    expect(dragging()).toBe(true)
    const scroll = new Event('touchmove', { bubbles: true, cancelable: true })
    text.dispatchEvent(scroll)
    expect(scroll.defaultPrevented).toBe(true)
    point(window, 'pointermove', 250, 20, touch)
    point(window, 'pointerup', 250, 20, touch)
    expect(moves).toEqual([{ cardId: 'a', from: 'todo', to: 'done', index: 0 }])
  })

  it('lets a finger drag at once by the button', () => {
    const touch = { pointerType: 'touch' }
    point(moveButton('a'), 'pointerdown', 10, 10, touch)
    point(window, 'pointermove', 150, 10, touch)
    expect(dragging()).toBe(true)
  })

  it('scrolls the board while the card is held at its edge', () => {
    point(item('a').querySelector('span')!, 'pointerdown', 10, 10)
    point(window, 'pointermove', 295, 100)
    vi.advanceTimersByTime(100)
    expect(board.scrollLeft).toBeGreaterThan(0)
  })

  it('stops when the card is gone', () => {
    point(item('a').querySelector('span')!, 'pointerdown', 10, 10)
    point(window, 'pointermove', 150, 60)
    item('a').remove()
    point(window, 'pointermove', 150, 70)
    expect(dragging()).toBe(false)
  })
})

describe('destroy', () => {
  it('takes away everything it put on the page', () => {
    moveButton('a').click()
    mover.destroy()
    expect(find('[role="menu"]')).toBeNull()
    expect(document.querySelector('[role="status"]')).toBeNull()
    press(moveButton('b'), 'ArrowDown', { shiftKey: true })
    expect(moves).toEqual([])
  })
})

describe('isKanbanCardPress', () => {
  it('is a press on the card, and not on what is pressed for its own sake', () => {
    const inItem = (selector: string) => item('a').querySelector(selector)!
    expect(isKanbanCardPress(inItem('span'), item('a'))).toBe(true)
    expect(isKanbanCardPress(inItem('[data-rfr-kanban-open]'), item('a'))).toBe(true)
    expect(isKanbanCardPress(inItem('a'), item('a'))).toBe(false)
    expect(isKanbanCardPress(moveButton('a'), item('a'))).toBe(false)
    expect(isKanbanCardPress(document.body, item('a'))).toBe(false)
  })
})
