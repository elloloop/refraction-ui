// @vitest-environment jsdom
import { describe, it, expect, beforeEach, afterEach, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { Slot } from '../src/slot.js'

// React 19 expects this flag when running outside a browser bundler.
// eslint-disable-next-line @typescript-eslint/no-explicit-any
;(globalThis as any).IS_REACT_ACT_ENVIRONMENT = true

let container: HTMLDivElement
let root: Root

beforeEach(() => {
  container = document.createElement('div')
  document.body.appendChild(container)
  root = createRoot(container)
})

afterEach(() => {
  act(() => root.unmount())
  container.remove()
  vi.restoreAllMocks()
})

const render = (ui: React.ReactNode) => act(() => root.render(ui))

describe('Slot — events', () => {
  it('runs the child’s handler first, then its own', () => {
    const calls: string[] = []
    render(
      <Slot onClick={() => calls.push('slot')}>
        <button onClick={() => calls.push('child')}>Go</button>
      </Slot>,
    )
    act(() => container.querySelector('button')!.click())
    expect(calls).toEqual(['child', 'slot'])
  })

  it('merges styles, and the child’s win', () => {
    render(
      <Slot style={{ color: 'red', margin: 4 }}>
        <span style={{ color: 'blue' }}>Text</span>
      </Slot>,
    )
    const span = container.querySelector('span')!
    expect(span.style.color).toBe('blue')
    expect(span.style.margin).toBe('4px')
  })
})

describe('Slot — refs', () => {
  it('fills its own ref and the child’s', () => {
    const own = React.createRef<HTMLElement>()
    const child = vi.fn()
    render(
      <Slot ref={own}>
        <a ref={child}>Link</a>
      </Slot>,
    )
    const link = container.querySelector('a')
    expect(own.current).toBe(link)
    expect(child).toHaveBeenCalledWith(link)

    render(null)
    expect(own.current).toBeNull()
    expect(child).toHaveBeenLastCalledWith(null)
  })

  it('attaches once, however often it renders', () => {
    const own = vi.fn()
    const child = vi.fn()
    const ui = (label: string) => (
      <Slot ref={own}>
        <a ref={child}>{label}</a>
      </Slot>
    )
    render(ui('One'))
    render(ui('Two'))
    render(ui('Three'))
    expect(container.textContent).toBe('Three')
    expect(own).toHaveBeenCalledTimes(1)
    expect(child).toHaveBeenCalledTimes(1)
  })

  it('runs the cleanup a callback ref returns, and still clears the other ref', () => {
    const own = React.createRef<HTMLElement>()
    const cleanup = vi.fn()
    const child = vi.fn(() => cleanup)
    render(
      <Slot ref={own}>
        <a ref={child}>Link</a>
      </Slot>,
    )
    expect(own.current).not.toBeNull()
    expect(cleanup).not.toHaveBeenCalled()

    render(null)
    expect(cleanup).toHaveBeenCalledTimes(1)
    expect(own.current).toBeNull()
    // Cleaned up by its own function, so never called with `null` as well.
    expect(child).toHaveBeenCalledTimes(1)
  })

  it('gives the child no ref when nobody asked for one', () => {
    let received: unknown = 'not rendered'
    function Child(props: { ref?: React.Ref<HTMLElement> }) {
      received = props.ref
      return null
    }
    render(
      <Slot>
        <Child />
      </Slot>,
    )
    expect(received ?? null).toBeNull()
  })

  it('survives a child that comes and goes', () => {
    const own = React.createRef<HTMLElement>()
    render(<Slot ref={own}>plain text</Slot>)
    expect(own.current).toBeNull()
    render(
      <Slot ref={own}>
        <a>Link</a>
      </Slot>,
    )
    expect(own.current).toBe(container.querySelector('a'))
  })
})
