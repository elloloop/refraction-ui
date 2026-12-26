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

describe('panes in px that collapse', () => {
  /** Panes are drawn as long as their style says, in a layout of 1000px. */
  const draw = () => {
    vi.spyOn(Element.prototype, 'getBoundingClientRect').mockImplementation(function (this: Element) {
      const panes = [...host.querySelectorAll<HTMLElement>('[data-pane-index]')]
      if (!panes.includes(this as HTMLElement)) return { width: 1000, height: 400 } as DOMRect
      const px = panes.map((pane) => (pane.style.flexGrow === '0' ? Number.parseFloat(pane.style.flexBasis) : 0))
      const own = px[panes.indexOf(this as HTMLElement)]
      return { width: own || 1000 - px.reduce((total, one) => total + one, 0), height: 400 } as DOMRect
    })
  }
  afterEach(() => vi.restoreAllMocks())

  const pane = (index: number) => host.querySelector<HTMLElement>(`[data-pane-index="${index}"]`)!
  const divider = () => host.querySelector<HTMLElement>('[role="separator"]')!
  const panes = [{ defaultSize: '280px', minSize: '200px', collapsible: true, collapsedSize: '48px' } as const, {}]
  const parts = (
    <>
      <ResizablePane index={0}>List</ResizablePane>
      <ResizableDivider index={0} />
      <ResizablePane index={1}>Message</ResizablePane>
    </>
  )
  const drag = (type: string, clientX: number) =>
    act(() => void divider().dispatchEvent(new MouseEvent(type, { bubbles: true, cancelable: true, clientX })))

  it('says where the divider stands in percent, and is dragged in px', () => {
    draw()
    const onSizesChange = vi.fn()
    act(() => root.render(<ResizableLayout panes={panes} onSizesChange={onSizesChange}>{parts}</ResizableLayout>))
    expect(divider().getAttribute('aria-valuenow')).toBe('28')
    expect([pane(0).style.flexBasis, pane(0).style.minWidth, pane(1).style.flexGrow]).toEqual(['280px', '200px', '100'])
    divider().setPointerCapture = vi.fn()
    drag('pointerdown', 280)
    drag('pointermove', 300)
    expect(onSizesChange).toHaveBeenLastCalledWith([300, 100])
    expect(pane(0).style.flexBasis).toBe('300px')
  })

  it('closes when it is dragged far enough, and opens with the Enter key', () => {
    draw()
    const onCollapsedChange = vi.fn()
    act(() => root.render(<ResizableLayout panes={panes} onCollapsedChange={onCollapsedChange}>{parts}</ResizableLayout>))
    divider().setPointerCapture = vi.fn()
    drag('pointerdown', 280)
    drag('pointermove', 200)
    expect(onCollapsedChange).not.toHaveBeenCalled()
    drag('pointermove', 100)
    drag('pointermove', 90)
    drag('pointerup', 90)
    expect(onCollapsedChange.mock.calls).toEqual([[[true, false]]])
    expect(pane(0).dataset.collapsed).toBe('true')
    expect([pane(0).style.flexBasis, pane(0).style.minWidth]).toEqual(['48px', ''])

    expect(press(divider(), 'Enter')).toBe(true)
    expect(onCollapsedChange).toHaveBeenLastCalledWith([false, false])
    expect(pane(0).dataset.collapsed).toBeUndefined()
    expect(pane(0).style.flexBasis).toBe('280px')
  })

  it('follows the page that keeps track of it', () => {
    const show = (closed: boolean) =>
      act(() =>
        root.render(
          <ResizableLayout defaultSizes={[30, 70]} panes={[{ collapsible: true }]} collapsed={[closed, false]}>
            {parts}
          </ResizableLayout>,
        ),
      )
    show(true)
    expect(pane(0).style.visibility).toBe('hidden')
    // The page says nothing to this, so the pane stays closed.
    press(divider(), 'Enter')
    expect(pane(0).style.visibility).toBe('hidden')
    show(false)
    expect([pane(0).style.visibility, pane(0).style.flexBasis]).toEqual(['', '30%'])
  })

  it('gives a layout ref to the page without calling it on every render', () => {
    const ref = vi.fn()
    const show = (label: string) =>
      act(() => root.render(<ResizableLayout ref={ref} aria-label={label}>{parts}</ResizableLayout>))
    show('Mail')
    show('Post')
    expect(ref).toHaveBeenCalledTimes(1)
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
