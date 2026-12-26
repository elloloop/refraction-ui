// @vitest-environment jsdom
import { describe, it, expect, beforeEach, afterEach, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { Popover, PopoverTrigger, PopoverContent } from '../src/popover.js'

// eslint-disable-next-line @typescript-eslint/no-explicit-any
;(globalThis as any).IS_REACT_ACT_ENVIRONMENT = true

const box = (left: number, top: number, width: number, height: number) =>
  ({ left, top, width, height, right: left + width, bottom: top + height, x: left, y: top, toJSON() {} }) as DOMRect

let container: HTMLDivElement
let root: Root
let trigger: DOMRect

beforeEach(() => {
  trigger = box(400, 300, 100, 40)
  container = document.createElement('div')
  document.body.appendChild(container)
  root = createRoot(container)
  vi.spyOn(HTMLElement.prototype, 'getBoundingClientRect').mockImplementation(function (this: HTMLElement) {
    return this.hasAttribute('data-box') ? trigger : box(0, 0, 0, 0)
  })
  vi.spyOn(HTMLElement.prototype, 'offsetWidth', 'get').mockReturnValue(200)
  vi.spyOn(HTMLElement.prototype, 'offsetHeight', 'get').mockReturnValue(80)
})

afterEach(() => {
  act(() => root.unmount())
  container.remove()
  vi.restoreAllMocks()
  vi.unstubAllGlobals()
})

const content = () => document.querySelector<HTMLElement>('[role="dialog"]')!

function render(props: Partial<React.ComponentProps<typeof Popover>>, contentProps: React.ComponentProps<typeof PopoverContent> = {}) {
  act(() => {
    root.render(
      <Popover defaultOpen {...props}>
        <PopoverTrigger data-box="">Open</PopoverTrigger>
        <PopoverContent {...contentProps}>Content</PopoverContent>
      </Popover>,
    )
  })
}

describe('PopoverContent placement', () => {
  it('is fixed under its trigger, centred on it', () => {
    render({})
    expect(content().style).toMatchObject({ position: 'fixed', top: '348px', left: '350px' })
    expect(content().dataset.side).toBe('bottom')
  })

  it('lines up with an edge of its trigger, which is the right one at the start of right-to-left text', () => {
    render({}, { align: 'start', sideOffset: 20 })
    expect(content().style).toMatchObject({ top: '360px', left: '400px' })
    render({}, { align: 'end' })
    expect(content().style.left).toBe('300px')
    act(() => root.unmount())
    root = createRoot(container)
    container.style.direction = 'rtl'
    render({}, { align: 'start' })
    expect(content().style.left).toBe('300px')
  })

  it('takes the side from the content before the one from the root', () => {
    render({ placement: 'top' })
    expect(content().dataset.side).toBe('top')
    render({ placement: 'top' }, { side: 'right' })
    expect(content().dataset.side).toBe('right')
    expect(content().style.left).toBe('508px')
  })

  it('follows its trigger when the page scrolls', () => {
    render({})
    trigger = box(400, 200, 100, 40)
    act(() => void window.dispatchEvent(new Event('scroll')))
    expect(content().style.top).toBe('248px')
  })

  it('leaves the last word to the caller', () => {
    render({}, { style: { top: 12 } })
    expect(content().style.top).toBe('12px')
    expect(content().style.left).toBe('350px')
  })

  it('is a sheet on a phone if asked to be, and beside its trigger once there is room', () => {
    let isNarrow = true
    vi.stubGlobal('matchMedia', () => ({ matches: isNarrow }))
    render({}, { sheetOnPhone: true })
    expect(content().getAttribute('style') ?? '').toBe('')
    expect(content().className).toContain('max-sm:bottom-0')
    isNarrow = false
    act(() => void window.dispatchEvent(new Event('resize')))
    expect(content().style).toMatchObject({ position: 'fixed', top: '348px', left: '350px' })
    isNarrow = true
    render({}, {})
    act(() => void window.dispatchEvent(new Event('resize')))
    expect(content().style.top).toBe('348px')
    expect(content().className).not.toContain('max-sm:')
  })

  it('is not placed without a trigger', () => {
    act(() => {
      root.render(
        <Popover defaultOpen>
          <PopoverContent className="fixed bottom-4 right-4">Content</PopoverContent>
        </Popover>,
      )
    })
    expect(content().style.position).toBe('')
  })
})
