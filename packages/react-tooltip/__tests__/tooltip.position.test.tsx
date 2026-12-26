// @vitest-environment jsdom
import { describe, it, expect, beforeEach, afterEach, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { Tooltip, TooltipTrigger, TooltipContent } from '../src/tooltip.js'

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
})

const content = () => document.querySelector<HTMLElement>('[role="tooltip"]')!

function render(props: Partial<React.ComponentProps<typeof Tooltip>>, contentProps: React.ComponentProps<typeof TooltipContent> = {}) {
  act(() => {
    root.render(
      <Tooltip defaultOpen {...props}>
        <TooltipTrigger>
          <button data-box="">Save</button>
        </TooltipTrigger>
        <TooltipContent {...contentProps}>Tip</TooltipContent>
      </Tooltip>,
    )
  })
}

describe('TooltipContent placement', () => {
  it('is fixed over the element in its trigger, centred on it', () => {
    render({})
    expect(content().style).toMatchObject({ position: 'fixed', top: '214px', left: '350px' })
    expect(content().dataset.side).toBe('top')
  })

  it('takes the side from the content before the one from the root', () => {
    render({ placement: 'bottom' })
    expect(content().style.top).toBe('346px')
    render({ placement: 'bottom' }, { side: 'right' })
    expect(content().dataset.side).toBe('right')
    expect(content().style.left).toBe('506px')
  })

  it('stands as far away as it is told to', () => {
    render({}, { sideOffset: 16 })
    expect(content().style.top).toBe('204px')
  })

  it('goes under a trigger at the top of the window', () => {
    trigger = box(400, 10, 100, 40)
    render({})
    expect(content().dataset.side).toBe('bottom')
  })

  it('follows its trigger when the page scrolls', () => {
    render({})
    trigger = box(400, 200, 100, 40)
    act(() => void window.dispatchEvent(new Event('scroll')))
    expect(content().style.top).toBe('114px')
  })

  it('leaves the last word to the caller', () => {
    render({}, { style: { top: 12, left: 30 } })
    expect(content().style).toMatchObject({ top: '12px', left: '30px' })
  })
})
