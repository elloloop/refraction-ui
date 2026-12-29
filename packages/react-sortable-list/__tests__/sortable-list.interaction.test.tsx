// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { SortableList, type SortableListProps } from '../src/sortable-list.js'

;(globalThis as { IS_REACT_ACT_ENVIRONMENT?: boolean }).IS_REACT_ACT_ENVIRONMENT = true

let host: HTMLElement
let root: Root

beforeEach(() => {
  host = document.body.appendChild(document.createElement('div'))
  root = createRoot(host)
})

afterEach(() => {
  act(() => root.unmount())
  host.remove()
})

const orders = vi.fn()
beforeEach(() => orders.mockClear())

function Host(props: Partial<SortableListProps<string>>) {
  const [items, setItems] = React.useState(['One', 'Two', 'Three'])
  return (
    <SortableList
      items={items}
      getKey={(item) => item}
      renderItem={(item) => item}
      onReorder={(next) => {
        orders(next)
        setItems(next)
      }}
      {...props}
    />
  )
}

const show = (props?: Partial<SortableListProps<string>>) => act(() => root.render(<Host {...props} />))
const rows = () => [...host.querySelectorAll<HTMLElement>('[role="listitem"]')]
const texts = () => rows().map((row) => row.textContent)
const grip = (index: number) => rows()[index].querySelector('button')!
const said = () => document.querySelector('[role="status"]')?.textContent

function press(key: string, init: KeyboardEventInit = {}) {
  const event = new KeyboardEvent('keydown', { key, bubbles: true, cancelable: true, ...init })
  act(() => void document.activeElement!.dispatchEvent(event))
  return event
}

describe('SortableList, with the keyboard', () => {
  it('moves the row, keeps the focus on its grip and says its place', () => {
    show()
    grip(0).focus()
    press('ArrowDown')
    expect(texts()).toEqual(['Two', 'One', 'Three'])
    expect(document.activeElement).toBe(grip(1))
    expect(said()).toBe('Moved to 2 of 3')
    press('End')
    expect(texts()).toEqual(['Two', 'Three', 'One'])
    expect(said()).toBe('Moved to 3 of 3')
  })

  it('does not scroll the page at either end, and says nothing there', () => {
    show()
    grip(0).focus()
    expect(press('ArrowUp').defaultPrevented).toBe(true)
    expect(orders).not.toHaveBeenCalled()
    expect(said()).toBeFalsy()
  })

  it('leaves the shortcuts of the browser alone', () => {
    show()
    grip(1).focus()
    expect(press('ArrowLeft', { altKey: true }).defaultPrevented).toBe(false)
    expect(orders).not.toHaveBeenCalled()
  })

  it('says the place in words of yours', () => {
    show({ movedLabel: (position, count) => `Platz ${position} von ${count}` })
    grip(2).focus()
    press('Home')
    expect(said()).toBe('Platz 1 von 3')
  })

  it('takes its words from the page when it goes', () => {
    show()
    grip(0).focus()
    press('ArrowDown')
    act(() => root.render(null))
    expect(document.querySelector('[role="status"]')).toBeNull()
  })
})

describe('SortableList, with a finger', () => {
  // Rows of 40 pixels, one below the other.
  beforeEach(() => {
    vi.spyOn(Element.prototype, 'getBoundingClientRect').mockImplementation(function (this: Element) {
      const top = rows().indexOf(this as HTMLElement) * 40
      return { top, bottom: top + 40 } as DOMRect
    })
  })
  afterEach(() => {
    vi.restoreAllMocks()
  })

  function finger(type: string, target: EventTarget, clientY: number, init: PointerEventInit = {}) {
    act(() => {
      target.dispatchEvent(
        new PointerEvent(type, { pointerId: 7, pointerType: 'touch', clientY, bubbles: true, cancelable: true, ...init }),
      )
    })
  }

  it('drags the row by its grip, at once', () => {
    show()
    finger('pointerdown', grip(0), 20)
    expect(rows()[0].className).toContain('border-dashed')
    finger('pointermove', document, 55)
    expect(texts()).toEqual(['One', 'Two', 'Three'])
    finger('pointermove', document, 65)
    expect(texts()).toEqual(['Two', 'One', 'Three'])
    finger('pointermove', document, 119)
    expect(texts()).toEqual(['Two', 'Three', 'One'])
    expect(said()).toBeFalsy()
    finger('pointerup', document, 119)
    expect(said()).toBe('Moved to 3 of 3')
    expect(rows().some((row) => row.className.includes('border-dashed'))).toBe(false)
    finger('pointermove', document, 5)
    expect(texts()).toEqual(['Two', 'Three', 'One'])
  })

  it('tells the new order once, when the row is let go', () => {
    show()
    finger('pointerdown', grip(0), 20)
    finger('pointermove', document, 65)
    finger('pointermove', document, 119)
    expect(orders).not.toHaveBeenCalled()
    finger('pointerup', document, 119)
    expect(orders.mock.calls).toEqual([[['Two', 'Three', 'One']]])
  })

  it('says nothing for a row put back where it was', () => {
    show()
    finger('pointerdown', grip(0), 20)
    finger('pointermove', document, 65)
    finger('pointermove', document, 10)
    finger('pointerup', document, 10)
    expect(texts()).toEqual(['One', 'Two', 'Three'])
    expect(said()).toBeFalsy()
    expect(orders).not.toHaveBeenCalled()
  })

  it('takes no second finger, and leaves the mouse to the browser', () => {
    show()
    finger('pointerdown', grip(0), 20, { pointerType: 'mouse' })
    finger('pointermove', document, 119, { pointerType: 'mouse' })
    expect(orders).not.toHaveBeenCalled()
    finger('pointerdown', grip(0), 20)
    finger('pointerdown', grip(2), 100, { pointerId: 8 })
    finger('pointermove', document, 5, { pointerId: 8 })
    expect(orders).not.toHaveBeenCalled()
    finger('pointerup', document, 20)
  })

  it('does not drag in a disabled list', () => {
    show({ disabled: true })
    finger('pointerdown', grip(0), 20)
    finger('pointermove', document, 119)
    expect(orders).not.toHaveBeenCalled()
  })
})
