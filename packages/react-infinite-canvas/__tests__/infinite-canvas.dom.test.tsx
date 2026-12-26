// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { act, useState } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { InfiniteCanvas, type InfiniteCanvasProps } from '../src/index.js'

// eslint-disable-next-line @typescript-eslint/no-explicit-any
;(globalThis as any).IS_REACT_ACT_ENVIRONMENT = true

let container: HTMLDivElement
let root: Root

beforeEach(() => {
  container = document.createElement('div')
  document.body.appendChild(container)
  root = createRoot(container)
  Element.prototype.setPointerCapture = vi.fn()
  // jsdom lays nothing out: every element is 400 × 300 in the corner.
  Object.defineProperty(HTMLElement.prototype, 'clientWidth', { configurable: true, value: 400 })
  Object.defineProperty(HTMLElement.prototype, 'clientHeight', { configurable: true, value: 300 })
})

afterEach(() => {
  act(() => root.unmount())
  container.remove()
})

const draw = (props: InfiniteCanvasProps = {}) => act(() => root.render(<InfiniteCanvas {...props} />))
const canvas = () => container.firstElementChild as HTMLElement
const shown = () => (canvas().firstElementChild as HTMLElement).style.transform
const button = (name: string) => container.querySelector<HTMLElement>(`[aria-label="${name}"]`)!
const pointer = (type: string, x: number, y: number, target: Element = canvas(), id = 1, pointerType = 'mouse') => {
  const event = new MouseEvent(type, { bubbles: true, cancelable: true, clientX: x, clientY: y })
  Object.defineProperties(event, { pointerId: { value: id }, pointerType: { value: pointerType } })
  act(() => void target.dispatchEvent(event))
}
const finger = (type: string, id: number, x: number, y: number) => pointer(type, x, y, canvas(), id, 'touch')
const wheel = (init: WheelEventInit) => {
  const event = new WheelEvent('wheel', { bubbles: true, cancelable: true, ...init })
  act(() => void canvas().dispatchEvent(event))
  return event
}

describe('InfiniteCanvas drag', () => {
  it('moves with the pointer, and tells its owner', () => {
    const onTransformChange = vi.fn()
    draw({ onTransformChange })
    pointer('pointerdown', 10, 10)
    pointer('pointermove', 60, 40)
    expect(shown()).toBe('translate(50px, 30px) scale(1)')
    expect(canvas().hasAttribute('data-panning')).toBe(true)
    pointer('pointerup', 60, 40)
    expect(canvas().hasAttribute('data-panning')).toBe(false)
    pointer('pointermove', 90, 90)
    expect(shown()).toBe('translate(50px, 30px) scale(1)')
    expect(onTransformChange).toHaveBeenCalledTimes(1)
    expect(onTransformChange).toHaveBeenCalledWith({ zoom: 1, x: 50, y: 30 })
  })

  it('leaves a press that does not move to what is under it', () => {
    draw({ children: <button type="button">Node</button> })
    const node = container.querySelector('button')!
    pointer('pointerdown', 10, 10, node)
    pointer('pointermove', 12, 11, node)
    expect(Element.prototype.setPointerCapture).not.toHaveBeenCalled()
    expect(shown()).toBe('translate(0px, 0px) scale(1)')
  })

  it('does not start in a field or on the zoom buttons', () => {
    draw({ showControls: true, children: <input /> })
    for (const target of [container.querySelector('input')!, button('Zoom in')]) {
      pointer('pointerdown', 10, 10, target)
      pointer('pointermove', 80, 80, target)
      expect(shown()).toBe('translate(0px, 0px) scale(1)')
    }
  })
})

describe('InfiniteCanvas pinch', () => {
  it('zooms around the middle between two fingers, and drags on with the one that stays', () => {
    draw()
    finger('pointerdown', 1, 100, 100)
    finger('pointerdown', 2, 200, 100)
    finger('pointermove', 2, 300, 100)
    // Twice as far apart, and the middle went from 150 to 200.
    expect(shown()).toBe('translate(-100px, -100px) scale(2)')
    finger('pointerup', 1, 100, 100)
    finger('pointermove', 2, 310, 120)
    expect(shown()).toBe('translate(-90px, -80px) scale(2)')
    finger('pointerup', 2, 310, 120)
    expect(canvas().hasAttribute('data-panning')).toBe(false)
  })

  it('leaves a finger out of a drag with the mouse', () => {
    draw()
    pointer('pointerdown', 100, 100)
    finger('pointerdown', 2, 200, 100)
    finger('pointermove', 2, 300, 100)
    expect(shown()).toBe('translate(0px, 0px) scale(1)')
  })
})

describe('InfiniteCanvas with a viewport of its owner', () => {
  const Owner = ({ pan }: { pan?: boolean }) => {
    const [view, setView] = useState({ zoom: 1, x: 5, y: 0 })
    return <InfiniteCanvas {...view} pan={pan} onTransformChange={setView} />
  }

  it('is dragged, pinched and moved with the arrow keys', () => {
    act(() => root.render(<Owner />))
    expect(canvas().tabIndex).toBe(0)
    pointer('pointerdown', 10, 10)
    pointer('pointermove', 60, 40)
    pointer('pointerup', 60, 40)
    expect(shown()).toBe('translate(55px, 30px) scale(1)')
    act(() => void canvas().dispatchEvent(new KeyboardEvent('keydown', { key: 'ArrowLeft', bubbles: true })))
    expect(shown()).toBe('translate(95px, 30px) scale(1)')
    finger('pointerdown', 1, 95, 30)
    finger('pointerdown', 2, 195, 30)
    finger('pointermove', 1, 145, 30)
    expect(shown()).toMatch(/scale\(0\.5\)$/)
  })

  it('stays where it is without pan, or when nobody listens', () => {
    act(() => root.render(<Owner pan={false} />))
    pointer('pointerdown', 10, 10)
    pointer('pointermove', 60, 40)
    expect(shown()).toBe('translate(5px, 0px) scale(1)')
    draw({ zoom: 1, x: 5, y: 0 })
    expect(canvas().hasAttribute('tabindex')).toBe(false)
    pointer('pointerdown', 10, 10)
    pointer('pointermove', 60, 40)
    expect(shown()).toBe('translate(5px, 0px) scale(1)')
  })
})

describe('InfiniteCanvas keyboard', () => {
  it('moves with the arrow keys', () => {
    draw()
    expect(canvas().tabIndex).toBe(0)
    act(() => void canvas().dispatchEvent(new KeyboardEvent('keydown', { key: 'ArrowRight', bubbles: true })))
    act(() => void canvas().dispatchEvent(new KeyboardEvent('keydown', { key: 'ArrowDown', bubbles: true })))
    expect(shown()).toBe('translate(-40px, -40px) scale(1)')
  })
})

describe('InfiniteCanvas zoom', () => {
  it('zooms around the middle with a button and stops at the end of its range', () => {
    draw({ showControls: true, maxZoom: 1.25 })
    act(() => button('Zoom in').click())
    expect(shown()).toBe('translate(-50px, -37.5px) scale(1.25)')
    expect(button('Zoom in').getAttribute('aria-disabled')).toBe('true')
    act(() => button('Zoom in').click())
    expect(shown()).toBe('translate(-50px, -37.5px) scale(1.25)')
    act(() => button('Zoom out').click())
    expect(shown()).toBe('translate(0px, 0px) scale(1)')
  })

  it('zooms around the pointer with the wheel', () => {
    draw()
    expect(wheel({ deltaY: -100, clientX: 0, clientY: 0 }).defaultPrevented).toBe(true)
    expect(shown()).toMatch(/^translate\(0px, 0px\) scale\(1\.105/)
  })

  it('starts from the owner’s zoom when it is controlled, and leaves the moving to the owner', () => {
    const onTransformChange = vi.fn()
    draw({ zoom: 2, x: 0, y: 0, onTransformChange })
    wheel({ deltaY: 100 })
    expect(onTransformChange.mock.calls[0]![0].zoom).toBeCloseTo(2 * Math.exp(-0.1))
    expect(shown()).toBe('translate(0px, 0px) scale(2)')
  })

  it('leaves the wheel to the page when nobody listens to a controlled canvas', () => {
    draw({ zoom: 2 })
    expect(wheel({ deltaY: 100 }).defaultPrevented).toBe(false)
  })

  it('fits what its owner says is there', () => {
    draw({ showControls: true, contentBounds: { minX: 100, minY: 0, maxX: 268, maxY: 118 } })
    act(() => button('Fit to content').click())
    expect(shown()).toBe('translate(-168px, 32px) scale(2)')
  })
})
