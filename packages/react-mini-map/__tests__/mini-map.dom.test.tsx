// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { MiniMap, type MiniMapProps } from '../src/index.js'

// eslint-disable-next-line @typescript-eslint/no-explicit-any
;(globalThis as any).IS_REACT_ACT_ENVIRONMENT = true

let container: HTMLDivElement
let root: Root

beforeEach(() => {
  container = document.createElement('div')
  document.body.appendChild(container)
  root = createRoot(container)
  Element.prototype.setPointerCapture = vi.fn()
})

afterEach(() => {
  act(() => root.unmount())
  container.remove()
})

const items = [{ id: 'a', x: 0, y: 0, width: 100, height: 100 }]
const viewport = { x: 20, y: 20, width: 40, height: 40 }
const draw = (props: Partial<MiniMapProps> = {}) =>
  act(() => root.render(<MiniMap items={items} width={300} height={200} padding={0} {...props} />))
const map = () => container.querySelector<HTMLElement>('[data-component="mini-map"]')!
const pointer = (type: string, x: number, y: number) => {
  const event = new MouseEvent(type, { bubbles: true, cancelable: true, clientX: x, clientY: y })
  Object.defineProperty(event, 'pointerId', { value: 1 })
  act(() => void map().dispatchEvent(event))
}

describe('MiniMap', () => {
  it('has its content in the middle', () => {
    draw()
    const dot = map().querySelector('span')!
    expect(dot.style.left).toBe('50px')
    expect(dot.style.width).toBe('200px')
  })

  it('moves the viewport to the pointer', () => {
    const onViewportChange = vi.fn()
    draw({ viewport, onViewportChange })
    pointer('pointermove', 60, 10)
    expect(onViewportChange).not.toHaveBeenCalled()
    pointer('pointerdown', 150, 100)
    expect(onViewportChange).toHaveBeenLastCalledWith({ x: 50, y: 50 })
    pointer('pointermove', 170, 120)
    expect(onViewportChange).toHaveBeenLastCalledWith({ x: 60, y: 60 })
    pointer('pointerup', 170, 120)
    pointer('pointermove', 0, 0)
    expect(onViewportChange).toHaveBeenCalledTimes(2)
  })

  it('moves the viewport with the arrow keys', () => {
    const onViewportChange = vi.fn()
    draw({ viewport, onViewportChange })
    expect(map().tabIndex).toBe(0)
    act(() => {
      map().dispatchEvent(new KeyboardEvent('keydown', { key: 'ArrowRight', bubbles: true }))
    })
    expect(onViewportChange).toHaveBeenCalledWith({ x: 44, y: 40 })
  })

  it('is a picture, which cannot be focused, without a handler', () => {
    draw({ viewport })
    expect(map().getAttribute('role')).toBe('img')
    expect(map().hasAttribute('tabindex')).toBe(false)
  })

  it('keeps its size when it is given a style', () => {
    draw({ style: { opacity: 0.5 } })
    expect(map().style.width).toBe('300px')
    expect(map().style.opacity).toBe('0.5')
  })
})
