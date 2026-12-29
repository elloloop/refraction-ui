// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { HierarchyCanvas } from './hierarchy-canvas'

const items = [{ id: 'root' }, { id: 'child', parentId: 'root' }]
const sizes = ['scrollWidth', 'scrollHeight', 'clientWidth', 'clientHeight'] as const

describe('HierarchyCanvas as a tab stop', () => {
  let container: HTMLElement
  let root: Root
  // jsdom lays nothing out: the sizes are stood in for.
  let size: Record<(typeof sizes)[number], number>
  const observers = new Set<() => void>()

  beforeEach(() => {
    Object.assign(globalThis, { IS_REACT_ACT_ENVIRONMENT: true })
    size = { scrollWidth: 300, scrollHeight: 200, clientWidth: 300, clientHeight: 200 }
    for (const name of sizes) {
      Object.defineProperty(HTMLElement.prototype, name, { configurable: true, get: () => size[name] })
    }
    vi.stubGlobal(
      'ResizeObserver',
      class {
        constructor(private read: () => void) {}
        observe() {
          observers.add(this.read)
        }
        disconnect() {
          observers.delete(this.read)
        }
      },
    )
    container = document.body.appendChild(document.createElement('div'))
    root = createRoot(container)
  })

  afterEach(() => {
    act(() => root.unmount())
    container.remove()
    for (const name of sizes) Reflect.deleteProperty(HTMLElement.prototype, name)
    observers.clear()
    vi.unstubAllGlobals()
  })

  const show = (tabIndex?: number) =>
    act(() =>
      root.render(
        <HierarchyCanvas items={items} renderItem={(id) => id} {...(tabIndex === undefined ? {} : { tabIndex })} />,
      ),
    )
  const canvas = () => container.firstElementChild!
  const resize = (changes: Partial<typeof size>) =>
    act(() => {
      Object.assign(size, changes)
      for (const read of observers) read()
    })

  it('is one only while there is something to scroll to, either way', () => {
    show()
    expect(canvas().hasAttribute('tabindex')).toBe(false)
    resize({ clientWidth: 200 })
    expect(canvas().getAttribute('tabindex')).toBe('0')
    resize({ clientWidth: 300 })
    expect(canvas().hasAttribute('tabindex')).toBe(false)
    resize({ clientHeight: 100 })
    expect(canvas().getAttribute('tabindex')).toBe('0')
  })

  it('keeps the tab index of the caller', () => {
    show(-1)
    expect(canvas().getAttribute('tabindex')).toBe('-1')
  })

  it('stops watching its size when it is gone', () => {
    show()
    expect(observers.size).toBe(1)
    act(() => root.render(null))
    expect(observers.size).toBe(0)
  })
})
