// @vitest-environment jsdom
import { afterEach, describe, expect, it, vi } from 'vitest'
import { dragToClose, type SheetSide } from '../src/index.js'

/** A sheet of 400 by 400, and its handle. */
function sheet(side: SheetSide) {
  const panel = document.body.appendChild(document.createElement('div'))
  const handle = panel.appendChild(document.createElement('div'))
  panel.getBoundingClientRect = () => ({ width: 400, height: 400 }) as DOMRect
  const close = vi.fn()
  return { panel, handle, close, release: dragToClose(handle, panel, side, close) }
}

/** jsdom has no pointer events, and the time of an event is its own. */
function point(handle: HTMLElement, type: string, x: number, y: number, time: number, pointerId = 1) {
  const event = new MouseEvent(type, { bubbles: true, cancelable: true, clientX: x, clientY: y })
  Object.defineProperties(event, { pointerId: { value: pointerId }, timeStamp: { value: time } })
  handle.dispatchEvent(event)
  return event
}

afterEach(() => document.body.replaceChildren())

/** A step towards the edge of each side. */
const steps = { top: [0, -1], right: [1, 0], bottom: [0, 1], left: [-1, 0] } as const

describe.each(Object.entries(steps) as [SheetSide, readonly [number, number]][])('a sheet from the %s', (side, [x, y]) => {
  it('follows the pointer to its edge and closes when it is let go far out', () => {
    const { panel, handle, close } = sheet(side)
    expect(point(handle, 'pointerdown', 100, 100, 0).defaultPrevented).toBe(true)
    point(handle, 'pointermove', 100 + 130 * x, 100 + 130 * y, 1000)
    expect(panel.style.translate.replace(/^0(px)? /, '')).toBe(`${130 * (x || y)}px`)
    expect(panel.style.transition).toBe('none')
    point(handle, 'pointerup', 100 + 130 * x, 100 + 130 * y, 2000)
    expect(close).toHaveBeenCalledOnce()
    expect(panel.style.length).toBe(0)
  })

  it('glides back when it is let go early, and never leaves its edge', () => {
    const { panel, handle, close } = sheet(side)
    point(handle, 'pointerdown', 100, 100, 0)
    point(handle, 'pointermove', 100 - 50 * x, 100 - 50 * y, 1000)
    expect(panel.style.translate).toMatch(/^(0(px)? )?-?0px$/)
    point(handle, 'pointermove', 100 + 50 * x, 100 + 50 * y, 2000)
    point(handle, 'pointerup', 100 + 50 * x, 100 + 50 * y, 2010)
    expect(close).not.toHaveBeenCalled()
    expect(panel.style.length).toBe(0)
  })

  it('closes on a fling, but not when the pointer rested before it let go', () => {
    const { handle, close } = sheet(side)
    const fling = (rest: number) => {
      point(handle, 'pointerdown', 100, 100, 0)
      point(handle, 'pointermove', 100 + 50 * x, 100 + 50 * y, 50)
      point(handle, 'pointerup', 100 + 50 * x, 100 + 50 * y, 50 + rest)
    }
    fling(500)
    expect(close).not.toHaveBeenCalled()
    fling(5)
    expect(close).toHaveBeenCalledOnce()
  })
})

it('is not moved by a second finger, by a drag the browser takes over, or once it is released', () => {
  const { panel, handle, close, release } = sheet('bottom')
  point(handle, 'pointerdown', 0, 0, 0)
  point(handle, 'pointermove', 0, 300, 10, 2)
  expect(panel.style.translate).toBe('')
  point(handle, 'pointermove', 0, 300, 1000)
  point(handle, 'pointercancel', 0, 300, 1010)
  expect(panel.style.length).toBe(0)
  release()
  point(handle, 'pointerdown', 0, 0, 2000)
  point(handle, 'pointermove', 0, 300, 3000)
  point(handle, 'pointerup', 0, 300, 4000)
  expect(close).not.toHaveBeenCalled()
})
