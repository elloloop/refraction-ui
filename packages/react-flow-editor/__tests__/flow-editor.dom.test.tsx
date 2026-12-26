// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { act, useState } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { FlowEditor, type FlowEditorProps } from '../src/index.js'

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

const nodes = [
  { id: 'a', x: 100, y: 100, label: 'First' },
  { id: 'b', x: 400, y: 100, label: 'Second' },
]
const draw = (props: Partial<FlowEditorProps> = {}) =>
  act(() => root.render(<FlowEditor nodes={nodes} edges={[]} {...props} />))
const named = (name: string) => container.querySelector<HTMLElement>(`[aria-label="${name}"]`)!
/** The first node, which has no name of its own while it is only text. */
const first = () => [...container.querySelectorAll<HTMLElement>('[style*=left]')].find((box) => box.textContent === 'First')!
const canvasTransform = () => first().parentElement!.style.transform
const pointer = (type: string, x: number, y: number) => {
  const event = new MouseEvent(type, {
    bubbles: true,
    cancelable: true,
    clientX: x,
    clientY: y,
    buttons: type === 'pointerup' ? 0 : 1,
  })
  Object.defineProperty(event, 'pointerId', { value: 1 })
  act(() => void first().dispatchEvent(event))
}
const key = (name: string) => {
  const event = new KeyboardEvent('keydown', { key: name, bubbles: true, cancelable: true })
  act(() => void first().dispatchEvent(event))
  return event
}
const click = (name: string) => act(() => named(name).click())

describe('FlowEditor drag', () => {
  it('moves the node under the pointer, and not the canvas', () => {
    const onNodeMove = vi.fn()
    draw({ onNodeMove })
    const before = canvasTransform()
    pointer('pointerdown', 10, 10)
    pointer('pointermove', 60, 30)
    expect(onNodeMove).toHaveBeenCalledWith('a', 150, 120)
    expect(named('First').hasAttribute('data-dragging')).toBe(true)
    pointer('pointerup', 60, 30)
    expect(named('First').hasAttribute('data-dragging')).toBe(false)
    expect(canvasTransform()).toBe(before)
  })

  it('stays under the pointer when the canvas is zoomed', () => {
    const onNodeMove = vi.fn()
    draw({ onNodeMove })
    click('Zoom in')
    pointer('pointerdown', 10, 10)
    pointer('pointermove', 60, 10)
    expect(onNodeMove).toHaveBeenCalledWith('a', 140, 100)
  })

  it('is no click, but a press that hardly moves is one', () => {
    const onNodeClick = vi.fn()
    draw({ onNodeMove: vi.fn(), onNodeClick })
    pointer('pointerdown', 10, 10)
    pointer('pointermove', 60, 30)
    pointer('pointerup', 60, 30)
    click('First')
    expect(onNodeClick).not.toHaveBeenCalled()

    pointer('pointerdown', 10, 10)
    pointer('pointermove', 12, 11)
    pointer('pointerup', 12, 11)
    click('First')
    expect(onNodeClick).toHaveBeenCalledExactlyOnceWith('a')
  })
})

describe('FlowEditor viewport', () => {
  it('tells where the reader is', () => {
    const onTransformChange = vi.fn()
    draw({ onTransformChange })
    click('Zoom in')
    expect(onTransformChange).toHaveBeenCalledTimes(1)
    expect(onTransformChange.mock.calls[0]![0].zoom).toBe(1.25)
  })

  it('shows what its owner says, and moves with it', () => {
    function Owner() {
      const [view, setView] = useState({ zoom: 0.5, x: 20, y: 10 })
      return <FlowEditor nodes={nodes} edges={[]} {...view} onTransformChange={setView} />
    }
    act(() => root.render(<Owner />))
    expect(canvasTransform()).toBe('translate(20px, 10px) scale(0.5)')
    pointer('pointerdown', 10, 10)
    pointer('pointermove', 60, 30)
    expect(canvasTransform()).toBe('translate(70px, 30px) scale(0.5)')
  })

  it('keeps a node under the pointer at the zoom of its owner', () => {
    const onNodeMove = vi.fn()
    draw({ onNodeMove, zoom: 0.5, x: 0, y: 0 })
    pointer('pointerdown', 10, 10)
    pointer('pointermove', 60, 10)
    expect(onNodeMove).toHaveBeenCalledWith('a', 200, 100)
  })

  it('is a still picture when nobody listens', () => {
    draw({ zoom: 0.5 })
    const event = new WheelEvent('wheel', { bubbles: true, cancelable: true, deltaY: 100 })
    act(() => void first().dispatchEvent(event))
    expect(event.defaultPrevented).toBe(false)
    expect(canvasTransform()).toBe('translate(0px, 0px) scale(0.5)')
  })
})

describe('FlowEditor words', () => {
  it('names the zoom buttons as the caller says', () => {
    draw({ labels: { zoomIn: 'Vergrößern' } })
    expect(named('Vergrößern').tagName).toBe('BUTTON')
    expect(named('Zoom out').tagName).toBe('BUTTON')
  })
})

describe('FlowEditor keys', () => {
  it('chooses a node with Enter and moves it with the arrows', () => {
    const onNodeClick = vi.fn()
    const onNodeMove = vi.fn()
    draw({ onNodeClick, onNodeMove })
    key('Enter')
    expect(onNodeClick).toHaveBeenCalledExactlyOnceWith('a')
    expect(key('ArrowRight').defaultPrevented).toBe(true)
    expect(onNodeMove).toHaveBeenLastCalledWith('a', 108, 100)
    key('ArrowUp')
    expect(onNodeMove).toHaveBeenLastCalledWith('a', 100, 92)
  })

  it('leaves the arrows to the page when nodes cannot be moved', () => {
    draw({ onNodeClick: vi.fn() })
    expect(key('ArrowRight').defaultPrevented).toBe(false)
  })
})
