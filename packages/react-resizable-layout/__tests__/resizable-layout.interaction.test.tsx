// @vitest-environment jsdom
import * as React from 'react'
import { act } from 'react'
import { createRoot, hydrateRoot, type Root } from 'react-dom/client'
import { renderToString } from 'react-dom/server'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { ResizableDivider, ResizableLayout, ResizablePane } from '../src/index.js'

;(globalThis as Record<string, unknown>).IS_REACT_ACT_ENVIRONMENT = true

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

const press = (element: Element, key: string) => {
  const event = new KeyboardEvent('keydown', { key, bubbles: true, cancelable: true })
  act(() => void element.dispatchEvent(event))
  return event.defaultPrevented
}

describe('ResizableDivider with the keyboard', () => {
  it('moves with the arrow keys, Home and End, and says where it stands', () => {
    const onSizesChange = vi.fn()
    act(() =>
      root.render(
        <ResizableLayout defaultSizes={[40, 60]} minSizes={[20, 30]} onSizesChange={onSizesChange}>
          <ResizablePane index={0}>List</ResizablePane>
          <ResizableDivider index={0}>
            <button type="button">Hide the list</button>
          </ResizableDivider>
          <ResizablePane index={1}>Message</ResizablePane>
        </ResizableLayout>,
      ),
    )
    const divider = host.querySelector('[role="separator"]')!
    const stands = () => ['now', 'min', 'max'].map((name) => Number(divider.getAttribute(`aria-value${name}`)))
    expect(divider.getAttribute('aria-orientation')).toBe('vertical')
    expect(stands()).toEqual([40, 20, 70])

    expect(press(divider, 'ArrowRight')).toBe(true)
    expect(stands()).toEqual([45, 20, 70])
    expect(host.querySelector<HTMLElement>('[data-pane-index="0"]')!.style.flexBasis).toBe('45%')
    expect(onSizesChange).toHaveBeenLastCalledWith([45, 55])
    press(divider, 'End')
    expect(stands()[0]).toBe(70)
    press(divider, 'Home')
    expect(stands()[0]).toBe(20)

    onSizesChange.mockClear()
    expect(press(divider, 'Tab')).toBe(false)
    expect(press(host.querySelector('button')!, 'ArrowRight')).toBe(false)
    expect(onSizesChange).not.toHaveBeenCalled()
  })
})

describe('ResizableDivider with the pointer', () => {
  const drag = (divider: Element, type: string, at: { x?: number; y?: number } = {}) =>
    act(
      () =>
        void divider.dispatchEvent(
          new MouseEvent(type, { bubbles: true, cancelable: true, clientX: at.x ?? 0, clientY: at.y ?? 0 }),
        ),
    )

  const show = (props: Partial<React.ComponentProps<typeof ResizableLayout>>, direction?: 'rtl') => {
    act(() =>
      root.render(
        <ResizableLayout defaultSizes={[40, 60]} {...props}>
          <ResizablePane index={0}>List</ResizablePane>
          <ResizableDivider index={0} style={{ direction }} />
          <ResizablePane index={1}>Message</ResizablePane>
        </ResizableLayout>,
      ),
    )
    const divider = host.querySelector<HTMLElement>('[role="separator"]')!
    divider.setPointerCapture = vi.fn()
    divider.parentElement!.getBoundingClientRect = () => ({ width: 200, height: 100 }) as DOMRect
    return divider
  }
  const first = () => host.querySelector<HTMLElement>('[data-pane-index="0"]')!.style.flexBasis

  it('makes the first pane larger when it is dragged to the right', () => {
    const divider = show({})
    drag(divider, 'pointerdown', { x: 100 })
    drag(divider, 'pointermove', { x: 120 })
    expect(first()).toBe('50%')
  })

  it('makes the first pane smaller when it is dragged to the right in a right-to-left page', () => {
    const divider = show({}, 'rtl')
    drag(divider, 'pointerdown', { x: 100 })
    drag(divider, 'pointermove', { x: 120 })
    expect(first()).toBe('30%')
    drag(divider, 'pointermove', { x: 80 })
    expect(first()).toBe('50%')
  })

  it('goes down with the pointer in a right-to-left page too', () => {
    const divider = show({ orientation: 'vertical' }, 'rtl')
    drag(divider, 'pointerdown', { y: 40 })
    drag(divider, 'pointermove', { y: 50 })
    expect(first()).toBe('50%')
  })

  it.each(['pointerup', 'pointercancel'])('stays where it is after %s', (type) => {
    const divider = show({})
    drag(divider, 'pointerdown', { x: 100 })
    drag(divider, type, { x: 100 })
    drag(divider, 'pointermove', { x: 160 })
    expect(first()).toBe('40%')
  })
})

describe('persistKey', () => {
  const stored = new Map<string, string>()
  const layout = (
    <ResizableLayout persistKey="layout-test" defaultSizes={[40, 60]}>
      <ResizablePane index={0}>List</ResizablePane>
      <ResizableDivider index={0} />
      <ResizablePane index={1}>Message</ResizablePane>
    </ResizableLayout>
  )

  beforeEach(() => {
    stored.clear()
    vi.stubGlobal('localStorage', {
      getItem: (key: string) => stored.get(key) ?? null,
      setItem: (key: string, value: string) => void stored.set(key, value),
    })
  })
  afterEach(() => vi.unstubAllGlobals())

  it('brings the sizes back on a page that came from the server', () => {
    const errors = vi.spyOn(console, 'error').mockImplementation(() => {})
    const recoverable: unknown[] = []
    act(() => root.unmount())
    // The server has nothing stored; this browser does.
    host.innerHTML = renderToString(layout)
    stored.set('layout-test', '[70,30]')
    act(() => {
      root = hydrateRoot(host, layout, { onRecoverableError: (error) => recoverable.push(error) })
    })
    expect(errors.mock.calls).toEqual([])
    expect(recoverable).toEqual([])
    errors.mockRestore()

    const divider = host.querySelector('[role="separator"]')!
    expect(host.querySelector<HTMLElement>('[data-pane-index="0"]')!.style.flexBasis).toBe('70%')
    expect(divider.getAttribute('aria-valuenow')).toBe('70')
    press(divider, 'ArrowLeft')
    expect(stored.get('layout-test')).toBe('[65,35]')
  })
})
