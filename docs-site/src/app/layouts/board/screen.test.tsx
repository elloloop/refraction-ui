// @vitest-environment jsdom
import * as React from 'react'
import { cleanup, createEvent, fireEvent, render, screen, within } from '@testing-library/react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import BoardLayout from './screen'

const STATES = ['ready', 'loading', 'empty', 'error'] as const

const button = (name: string | RegExp) => screen.getByRole('button', { name })
const press = (name: string | RegExp) => fireEvent.click(button(name))
const field = (label: string) => screen.getByLabelText<HTMLInputElement>(label)
const fill = (label: string, value: string) => fireEvent.change(field(label), { target: { value } })
const column = (title: string) => screen.getByRole('group', { name: title })
/** What needs doing on the cards of a stage, from the top. */
const cards = (title: string) =>
  within(column(title))
    .queryAllByRole('listitem')
    .map((item) => within(item).getAllByRole('button')[0].textContent)
const card = (title: string) => screen.getByRole('group', { name: title })
const choose = (title: string, item: string) => {
  press(`Move ${title}`)
  fireEvent.click(screen.getByRole('menuitem', { name: item }))
}
const add = (title: string) => {
  fill('What needs doing?', title)
  press('Add')
}

const BRAKE = 'Rear brake rubs on the rim'
const CHAIN = 'Replace worn chain and cassette'
const GEARS = 'Gears skip under load'

beforeEach(() => {
  // jsdom has no media queries, and some components ask for reduced motion.
  vi.stubGlobal('matchMedia', (query: string) => ({
    matches: false,
    media: query,
    addEventListener: () => {},
    removeEventListener: () => {},
  }))
})

afterEach(() => {
  cleanup()
  vi.unstubAllGlobals()
})

describe('board layout', () => {
  it.each(STATES)('has one main heading when %s', (state) => {
    render(<BoardLayout state={state} />)
    expect(screen.getAllByRole('heading', { level: 1 }).map((heading) => heading.textContent)).toEqual(['Repairs'])
  })

  it('shows every stage with its cards, and what its limit leaves', () => {
    render(<BoardLayout />)
    expect(cards('Waiting')).toHaveLength(5)
    expect(cards('Repair')).toHaveLength(3)
    expect(cards('Ready')).toHaveLength(2)
    within(column('Repair')).getByText('Full: 3 of 3. Finish one first.')
    within(column('Test')).getByText('Limit 2. Room for 2 more.')
    within(column('Test')).getByText('Move a finished repair here.')
    within(card(GEARS)).getByText('Late, due 12 May')
  })
})

describe('adding', () => {
  it('starts in the first stage with the main action, and stays open for the next one', () => {
    render(<BoardLayout />)
    fill('Search repairs', 'brake')
    press('New repair')
    expect(document.activeElement).toBe(field('What needs doing?'))
    add('Squeaking pedal')
    expect(cards('Waiting')).toHaveLength(6)
    expect(cards('Waiting').at(-1)).toBe('Squeaking pedal')
    expect(field('What needs doing?').value).toBe('')
    expect(document.activeElement).toBe(field('What needs doing?'))
    add('Loose headset')
    expect(cards('Waiting').at(-1)).toBe('Loose headset')
  })

  it('adds at the end of any other stage', () => {
    render(<BoardLayout />)
    fireEvent.click(within(column('Test')).getByRole('button', { name: 'Add repair' }))
    add('Check the lights')
    expect(cards('Test')).toEqual(['Check the lights'])
  })

  it('says what is missing, and goes back to its button on Escape', () => {
    render(<BoardLayout />)
    press('New repair')
    press('Add')
    expect(screen.getByRole('alert').textContent).toContain('Write what needs doing')
    expect(cards('Waiting')).toHaveLength(5)
    fireEvent.keyDown(field('What needs doing?'), { key: 'Escape' })
    expect(screen.queryByLabelText('What needs doing?')).toBeNull()
    expect(document.activeElement).toBe(within(column('Waiting')).getByRole('button', { name: 'Add repair' }))
  })
})

describe('moving', () => {
  it('goes through the menu, keeps the focus on the card, and can be undone', () => {
    render(<BoardLayout />)
    choose(GEARS, 'Test')
    expect(cards('Repair')).not.toContain(GEARS)
    expect(cards('Test')).toEqual([GEARS])
    expect(document.activeElement?.textContent).toBe(GEARS)
    screen.getByText('Moved to Test')
    press('Undo')
    expect(cards('Test')).toEqual([])
    expect(cards('Repair')[0]).toBe(GEARS)
  })

  it('may go over a limit, and says so', () => {
    render(<BoardLayout />)
    choose(BRAKE, 'Repair (full)')
    screen.getByText('Moved to Repair: 4 of 3, over the limit')
    within(column('Repair')).getByText('Over: 4 of 3. Finish one first.')
    expect(cards('Repair')[0]).toBe(BRAKE)
  })

  it('goes with Shift and the arrow keys', () => {
    render(<BoardLayout />)
    const keys = (title: string, key: string, shiftKey = true) =>
      fireEvent.keyDown(within(card(title)).getAllByRole('button')[0], { key, shiftKey })
    keys(BRAKE, 'ArrowDown', false)
    expect(cards('Waiting').slice(0, 2)).toEqual([BRAKE, CHAIN])
    keys(BRAKE, 'ArrowDown')
    expect(cards('Waiting').slice(0, 2)).toEqual([CHAIN, BRAKE])
    keys(BRAKE, 'ArrowUp')
    expect(cards('Waiting').slice(0, 2)).toEqual([BRAKE, CHAIN])
    keys(BRAKE, 'ArrowLeft')
    expect(cards('Waiting')[0]).toBe(BRAKE)
    keys(BRAKE, 'ArrowRight')
    expect(cards('Repair')[0]).toBe(BRAKE)
  })

  it('goes by dragging, to where the card is dropped', () => {
    render(<BoardLayout />)
    // jsdom lays nothing out, so every card has its middle at 0.
    const drag = (type: 'dragOver' | 'drop', over: string, clientY: number) => {
      const event = createEvent[type](column(over))
      Object.defineProperty(event, 'clientY', { value: clientY })
      fireEvent(column(over), event)
      return event
    }
    const dataTransfer = { setData: vi.fn(), effectAllowed: '' }

    expect(drag('dragOver', 'Ready', 1).defaultPrevented).toBe(false)
    fireEvent.dragStart(card(BRAKE), { dataTransfer })
    expect(drag('dragOver', 'Ready', 1).defaultPrevented).toBe(true)
    drag('drop', 'Ready', 1)
    expect(cards('Ready').at(-1)).toBe(BRAKE)

    fireEvent.dragStart(card(CHAIN), { dataTransfer })
    drag('drop', 'Ready', -1)
    expect(cards('Ready')[0]).toBe(CHAIN)
  })
})

describe('filters', () => {
  it('narrow every stage, while limits still count all cards', () => {
    render(<BoardLayout />)
    fireEvent.change(screen.getByLabelText('Mechanic'), { target: { value: 'tomas' } })
    expect(cards('Repair')).toEqual([GEARS])
    screen.getByText('2 of 10 repairs')
    within(column('Repair')).getByText('Full: 3 of 3. Finish one first.')
    within(column('Waiting')).getByText('No match in this stage.')
    fireEvent.change(screen.getByLabelText('Promised for'), { target: { value: 'late' } })
    screen.getByText('1 of 10 repairs')
  })

  it('say when nothing matches, and can be cleared', () => {
    render(<BoardLayout />)
    fill('Search repairs', 'unicycle')
    screen.getByRole('heading', { name: 'No repairs match' })
    fireEvent.click(screen.getAllByRole('button', { name: 'Clear filters' })[0])
    expect(cards('Waiting')).toHaveLength(5)
    expect(field('Search repairs').value).toBe('')
  })
})

describe('the opened card', () => {
  it('opens in a sheet, saves each change, and gives the focus back', () => {
    render(<BoardLayout />)
    fireEvent.click(within(card(GEARS)).getByRole('button', { name: GEARS }))
    const sheet = within(screen.getByRole('dialog', { name: GEARS }))
    fireEvent.change(sheet.getByLabelText('Mechanic'), { target: { value: 'yuki' } })
    fireEvent.change(sheet.getByLabelText('Stage'), { target: { value: 'test' } })
    fireEvent.click(sheet.getByRole('button', { name: 'Close' }))
    expect(screen.queryByRole('dialog')).toBeNull()
    expect(cards('Test')).toEqual([GEARS])
    within(card(GEARS)).getByLabelText('Yuki Arai')
    expect(document.activeElement?.textContent).toBe(GEARS)
  })

  it('stays closed when the menu of the card is used', () => {
    render(<BoardLayout />)
    choose(CHAIN, 'Move up')
    expect(cards('Waiting')[0]).toBe(CHAIN)
    expect(screen.queryByRole('dialog')).toBeNull()
  })
})

describe('states', () => {
  it('keeps the filters in place and disabled while loading', () => {
    render(<BoardLayout state="loading" />)
    screen.getByText('Loading repairs')
    expect(field('Search repairs').disabled).toBe(true)
    expect(screen.queryByRole('button', { name: 'New repair' })).toBeNull()
  })

  it('offers the main action once when there are no repairs', () => {
    render(<BoardLayout state="empty" />)
    screen.getByRole('heading', { name: 'No repairs yet' })
    press('New repair')
    add('First repair')
    expect(cards('Waiting')).toEqual(['First repair'])
  })

  it('loads again after an error', () => {
    render(<BoardLayout state="error" />)
    expect(screen.getByRole('alert').textContent).toContain('The board did not load')
    press('Try again')
    expect(cards('Waiting')).toHaveLength(5)
  })
})
