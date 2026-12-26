// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { KanbanBoard, KanbanCard, applyKanbanMove, type KanbanBoardProps, type KanbanMove } from '../src/index.js'

;(globalThis as { IS_REACT_ACT_ENVIRONMENT?: boolean }).IS_REACT_ACT_ENVIRONMENT = true

interface Task {
  id: string
  title: string
  stage: string
}

const columns = [
  { id: 'todo', title: 'To do' },
  { id: 'done', title: 'Done', limit: 1 },
]
const tasks: Task[] = [
  { id: 'a', title: 'Write', stage: 'todo' },
  { id: 'b', title: 'Check', stage: 'todo' },
  { id: 'c', title: 'Plan', stage: 'done' },
]

let container: HTMLElement
let root: Root

beforeEach(() => {
  container = document.body.appendChild(document.createElement('div'))
  root = createRoot(container)
})

afterEach(() => {
  act(() => root.unmount())
  container.remove()
})

const basics = {
  columns,
  cards: tasks,
  getCardColumnId: (task: Task) => task.stage,
  getCardKey: (task: Task) => task.id,
  getCardLabel: (task: Task) => task.title,
  renderCard: (task: Task) => (
    <KanbanCard>
      <span>{task.title}</span> <a href="#more">More</a>
    </KanbanCard>
  ),
}

const render = (props: Partial<KanbanBoardProps<Task>>) => act(() => root.render(<KanbanBoard {...basics} {...props} />))
const item = (id: string) => container.querySelector<HTMLElement>(`[data-rfr-kanban-item="${id}"]`)!
const button = (name: string) => container.querySelector<HTMLElement>(`button[aria-label="${name}"]`)!
const click = (element: Element) => act(() => (element as HTMLElement).click())
const press = (element: Element, key: string) =>
  act(() => {
    element.dispatchEvent(new KeyboardEvent('keydown', { key, shiftKey: true, bubbles: true, cancelable: true }))
  })
const said = () => document.querySelector('[role="status"]')?.textContent

/** A board that keeps its own cards. */
function Tasks(props: Partial<KanbanBoardProps<Task>>) {
  const [cards, setCards] = React.useState(tasks)
  return (
    <KanbanBoard
      {...basics}
      cards={cards}
      onCardMove={(move) =>
        setCards((all) =>
          applyKanbanMove(all, move, {
            getCardKey: (task) => task.id,
            getCardColumnId: (task) => task.stage,
            setCardColumnId: (task, stage) => ({ ...task, stage }),
          }),
        )
      }
      {...props}
    />
  )
}
const inColumn = (id: string) =>
  Array.from(container.querySelectorAll<HTMLElement>(`[data-rfr-kanban-column="${id}"] [data-rfr-kanban-item]`)).map(
    ({ dataset }) => dataset.rfrKanbanItem,
  )

describe('onCardClick', () => {
  it('is told of the card that is pressed', () => {
    const onCardClick = vi.fn()
    render({ onCardClick })
    click(item('b').querySelector('span')!)
    expect(onCardClick.mock.calls).toEqual([[tasks[1]]])
  })

  it('makes each card a button for the keyboard, outside of what is on it', () => {
    const onCardClick = vi.fn()
    render({ onCardClick })
    const open = button('Check')
    expect(open.tagName).toBe('BUTTON')
    expect(open.closest('[data-rfr-kanban-card]')).toBeNull()
    expect(open.querySelector('a')).toBeNull()
    click(open)
    expect(onCardClick).toHaveBeenCalledOnce()
  })

  it('is named by what stands on the card when that has no name', () => {
    render({ onCardClick: () => {}, getCardLabel: undefined })
    const open = item('a').querySelector('[data-rfr-kanban-open]')!
    expect(document.getElementById(open.getAttribute('aria-labelledby')!)?.textContent).toBe('Write More')
  })

  it('leaves a press on a link to the link', () => {
    const onCardClick = vi.fn()
    render({ onCardClick })
    click(item('b').querySelector('a')!)
    expect(onCardClick).not.toHaveBeenCalled()
  })

  it('is not told when the card is moved by its button', () => {
    const onCardClick = vi.fn()
    render({ onCardClick, onCardMove: () => {} })
    click(button('Move Check'))
    expect(container.querySelector('[role="menu"]')).not.toBeNull()
    expect(onCardClick).not.toHaveBeenCalled()
  })
})

describe('onAddCard', () => {
  it('is told of the column', () => {
    const onAddCard = vi.fn()
    render({ onAddCard })
    click(button('Add card to Done'))
    expect(onAddCard.mock.calls).toEqual([['done']])
  })
})

describe('onCardMove', () => {
  it('reports a move and leaves the cards to the app', () => {
    const onCardMove = vi.fn()
    render({ onCardMove })
    press(button('Move Write'), 'ArrowRight')
    expect(onCardMove.mock.calls).toEqual([[{ cardId: 'a', from: 'todo', to: 'done', index: 0 }]])
    expect(inColumn('todo')).toEqual(['a', 'b'])
  })

  it('moves the card once the app does, with the focus, and says where it is', () => {
    act(() => root.render(<Tasks />))
    button('Move Write').focus()
    press(button('Move Write'), 'ArrowRight')
    expect(inColumn('done')).toEqual(['a', 'c'])
    expect(document.activeElement).toBe(button('Move Write'))
    expect(said()).toBe('Moved Write to Done, 1 of 2, over the limit')
  })

  it('moves the card from its menu', () => {
    act(() => root.render(<Tasks />))
    click(button('Move Write'))
    const down = Array.from(container.querySelectorAll('[role="menuitem"]')).find((row) => row.textContent === 'Move down')!
    click(down)
    expect(inColumn('todo')).toEqual(['b', 'a'])
    expect(document.activeElement).toBe(button('Move Write'))
  })

  it('asks the app of today, not the one it began with', () => {
    const moves: [string, KanbanMove][] = []
    render({ onCardMove: (move) => moves.push(['first', move]) })
    render({ onCardMove: (move) => moves.push(['second', move]), canMoveCard: ({ to }) => to !== 'done' })
    press(button('Move Write'), 'ArrowRight')
    expect(moves).toEqual([])
    expect(said()).toBe('Cannot move Write there')
    press(button('Move Write'), 'ArrowDown')
    expect(moves.map(([who]) => who)).toEqual(['second'])
  })

  it('goes away with the prop', () => {
    render({ onCardMove: () => {} })
    render({ onCardMove: undefined })
    expect(container.querySelector('[data-rfr-kanban-move]')).toBeNull()
    expect(document.querySelector('[role="status"]')).toBeNull()
  })

  it('still hands the board to a ref', () => {
    const ref = React.createRef<HTMLDivElement>()
    const props = { ...basics, onCardMove: () => {}, ref }
    act(() => root.render(React.createElement(KanbanBoard<Task>, props)))
    expect(ref.current?.getAttribute('aria-label')).toBe('Board')
  })
})
