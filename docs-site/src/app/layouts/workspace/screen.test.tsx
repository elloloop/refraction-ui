// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import WorkspaceLayout, { type WorkspaceState } from './screen'

;(globalThis as { IS_REACT_ACT_ENVIRONMENT?: boolean }).IS_REACT_ACT_ENVIRONMENT = true

let container: HTMLDivElement
let root: Root

beforeEach(() => {
  container = document.createElement('div')
  document.body.appendChild(container)
  root = createRoot(container)
  windowIs(1280)
})

afterEach(() => {
  act(() => root.unmount())
  container.remove()
  vi.useRealTimers()
  vi.unstubAllGlobals()
})

const show = (state?: WorkspaceState, viewer = false) => act(() => root.render(<WorkspaceLayout state={state} viewer={viewer} />))

/** Answers every media query for a window of this width. */
function windowIs(width: number) {
  vi.stubGlobal('matchMedia', (query: string) => {
    const [, bound, size] = /\((min|max)-width: (\d+)px\)/.exec(query) ?? []
    return {
      matches: bound === 'min' ? width >= Number(size) : width <= Number(size),
      addEventListener: () => {},
      removeEventListener: () => {},
    }
  })
}

const all = (selector: string) => [...document.body.querySelectorAll<HTMLElement>(selector)]
const named = (element: HTMLElement) => element.getAttribute('aria-label') ?? element.textContent ?? ''
function button(name: string): HTMLButtonElement {
  const found = all('button').find((element) => named(element) === name)
  if (!found) throw new Error(`No button named "${name}". There are: ${all('button').map(named).join(', ')}`)
  return found as HTMLButtonElement
}
const hasButton = (name: string) => all('button').some((element) => named(element) === name)
const click = (element: HTMLElement) => act(() => element.click())
const canvas = () => all('[role="group"][aria-label*="Arrow keys move the view"]')[0]
const onCanvas = (name: string) => {
  const found = [...canvas().querySelectorAll('button')].find((element) => element.textContent?.includes(name))
  if (!found) throw new Error(`"${name}" is not on the canvas`)
  return found
}
const field = (label: string) => {
  const found = all('label').find((element) => element.textContent === label) as HTMLLabelElement | undefined
  if (!found) throw new Error(`No field "${label}"`)
  return document.getElementById(found.htmlFor) as HTMLInputElement
}
function type(input: HTMLInputElement, value: string) {
  act(() => {
    Object.getOwnPropertyDescriptor(Object.getPrototypeOf(input), 'value')?.set?.call(input, value)
    input.dispatchEvent(new Event('input', { bubbles: true }))
  })
}
const key = (name: string, options: KeyboardEventInit = {}, target: EventTarget = document.body) =>
  act(() => void target.dispatchEvent(new KeyboardEvent('keydown', { key: name, bubbles: true, cancelable: true, ...options })))

describe('Workspace layout', () => {
  it.each([
    ['ready', 'Returns process'],
    ['empty', 'Untitled diagram'],
    ['loading', 'Opening the diagram'],
    ['error', 'Returns process'],
  ] as const)('has one main heading when %s', (state, heading) => {
    show(state)
    expect(all('h1').map((element) => element.textContent)).toEqual([heading])
  })

  it('shares the diagram: a wrong address is explained, a right one is invited', () => {
    show()
    click(button('Share'))
    expect(all('[role="dialog"]')).toHaveLength(1)

    type(field('Email'), 'sam')
    click(button('Invite'))
    expect(document.body.textContent).toContain('Write a full email address')

    type(field('Email'), 'sam@example.com')
    click(button('Invite'))
    expect(all('[aria-label="People with access"] li').at(-1)?.textContent).toBe('sam@example.comCan view')
    expect(field('Email').value).toBe('')
  })

  it('shows the details of what is selected, and of the diagram when nothing is', () => {
    show()
    expect(field('What it shows').value).toContain('What happens from the moment')

    click(onCanvas('Offer store credit'))
    expect(field('Name').value).toBe('Offer store credit')
    expect(onCanvas('Offer store credit').getAttribute('aria-pressed')).toBe('true')

    click(canvas())
    expect(field('What it shows')).toBeTruthy()
  })

  it('says when a change is being saved and when it is', () => {
    vi.useFakeTimers()
    show()
    const said = () => all('header [role="status"]')[0].textContent
    expect(said()).toBe('Saved')
    click(onCanvas('Offer store credit'))
    type(field('Name'), 'Offer a voucher')
    expect(onCanvas('Offer a voucher')).toBeTruthy()
    expect(said()).toBe('Saving…')
    act(() => void vi.advanceTimersByTime(1000))
    expect(said()).toBe('Saved')
  })

  it('undoes typing in one field as one change, and a deletion from the message about it', () => {
    show()
    click(onCanvas('Offer store credit'))
    type(field('Name'), 'Offer a')
    type(field('Name'), 'Offer a voucher')
    click(button('Undo'))
    expect(field('Name').value).toBe('Offer store credit')
    expect(button('Undo').disabled).toBe(true)

    key('Delete')
    expect(() => onCanvas('Offer store credit')).toThrow()
    const message = all('[role="status"]').find((element) => element.textContent?.includes('deleted'))
    click(message!.querySelector('button')!)
    expect(onCanvas('Offer store credit')).toBeTruthy()
  })

  it('draws a line with the connect tool, and leaves keys alone while somebody types', () => {
    show()
    click(onCanvas('Write to the customer'))
    key('c', {}, field('Name'))
    expect(button('Select and move').getAttribute('aria-pressed')).toBe('true')

    key('c')
    expect(button('Connect two steps').getAttribute('aria-pressed')).toBe('true')
    click(onCanvas('Write to the customer'))
    click(onCanvas('Offer store credit'))
    expect(all('[aria-label="Leads to"]')[0].textContent).toContain('Offer store credit')
  })

  it('hides and shows a side panel without touching the canvas', () => {
    show()
    const before = canvas()
    const panel = document.querySelector<HTMLElement>('[data-pane-index="0"]')!
    click(button('Hide steps'))
    expect(panel.style.display).toBe('none')
    click(button('Show steps'))
    expect(panel.style.display).toBe('flex')
    expect(canvas()).toBe(before)
  })

  it('starts an empty diagram with one press', () => {
    show('empty')
    expect(document.body.textContent).toContain('Start with the first thing that happens')
    click(button('Add the first step'))
    expect(onCanvas('Untitled step')).toBeTruthy()
    expect(field('Name')).toBe(document.activeElement)
  })

  it('opens after a failure when it is tried again', () => {
    vi.useFakeTimers()
    show('error')
    expect(document.body.textContent).toContain('This diagram did not open')
    click(button('Try again'))
    expect(all('[aria-busy="true"]')).toHaveLength(1)
    act(() => void vi.advanceTimersByTime(1000))
    expect(onCanvas('Offer store credit')).toBeTruthy()
  })

  it('shows somebody who may only look what is there, and how to ask for more', () => {
    show('ready', true)
    expect(all('h1').map((element) => element.textContent)).toEqual(['Returns process'])
    expect(document.body.textContent).toContain('View only')
    expect(hasButton('Undo')).toBe(false)
    expect(hasButton('Share')).toBe(false)
    click(onCanvas('Offer store credit'))
    expect(all('dl')[0].textContent).toContain('Support')
    expect(hasButton('Delete')).toBe(false)
    key('Delete')
    expect(onCanvas('Offer store credit')).toBeTruthy()
    click(button('Ask to edit'))
    expect(button('Asked to edit').disabled).toBe(true)
  })

  it('lets somebody who may edit see it as a viewer, and come back', () => {
    show()
    click(button('More actions'))
    click(all('[role="menuitem"]').find((element) => element.textContent === 'See it as a viewer')!)
    expect(hasButton('Undo')).toBe(false)
    click(button('Back to editing'))
    expect(hasButton('Undo')).toBe(true)
  })

  it('opens the details beside the diagram when there is no room for a panel, and follows the selection', () => {
    windowIs(800)
    show()
    click(onCanvas('Offer store credit'))
    expect(field('Name').value).toBe('Offer store credit')
    click(onCanvas('Store credit added'))
    expect(all('[role="dialog"]')).toHaveLength(1)
    expect(field('Name').value).toBe('Store credit added')
    click(button('Close'))
    expect(document.activeElement).toBe(canvas())
  })

  it('lets a phone look and comment, and says so', () => {
    windowIs(390)
    show()
    expect(document.body.textContent).toContain('View and comment')
    expect(hasButton('Add a step')).toBe(false)
    expect(hasButton('Zoom in')).toBe(true)

    click(onCanvas('Item as described?'))
    const sheet = all('[role="dialog"]')[0]
    expect(sheet.textContent).toContain('Warehouse')
    expect(sheet.textContent).toContain('open the diagram in a wider window')
    type(sheet.querySelector<HTMLInputElement>('[aria-label="Add a comment"]')!, 'Two photos, please.')
    click(button('Send'))
    expect(sheet.textContent).toContain('Two photos, please.')
  })
})
