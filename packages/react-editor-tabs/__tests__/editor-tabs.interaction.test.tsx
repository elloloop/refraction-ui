// @vitest-environment jsdom
import { describe, it, expect, beforeEach, afterEach, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { EditorTabs, type EditorTabItem } from '../src/editor-tabs.js'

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
})

const files: EditorTabItem[] = [
  { id: 'a', label: 'a.py', closable: true },
  { id: 'b', label: 'b.py', closable: true, dirty: true },
  { id: 'c', label: 'c.py' },
]

/** An editor that opens the first file left when the open one closes. */
function Editor({ onSelect, onClose }: { onSelect?: (id: string) => void; onClose?: (id: string) => void }) {
  const [tabs, setTabs] = React.useState(files)
  const [activeId, setActiveId] = React.useState('a')
  return (
    <EditorTabs
      tabs={tabs}
      activeId={activeId}
      onSelect={(id) => {
        onSelect?.(id)
        setActiveId(id)
      }}
      onClose={(id) => {
        onClose?.(id)
        const left = tabs.filter((tab) => tab.id !== id)
        setTabs(left)
        if (id === activeId) setActiveId(left[0].id)
      }}
    />
  )
}

const tab = (name: string) =>
  Array.from(container.querySelectorAll<HTMLButtonElement>('[role="tab"]')).find((el) => el.textContent === name)!
const press = (el: HTMLElement, key: string) =>
  act(() => {
    el.dispatchEvent(new KeyboardEvent('keydown', { key, bubbles: true, cancelable: true }))
  })

describe('EditorTabs (interaction)', () => {
  it('closes a tab without opening it, and leaves the focus where it was', () => {
    const onSelect = vi.fn()
    const onClose = vi.fn()
    act(() => root.render(<Editor onSelect={onSelect} onClose={onClose} />))
    act(() => tab('a.py').focus())

    const close = container.querySelector<HTMLButtonElement>('[aria-label="Close b.py"]')!
    const down = new MouseEvent('mousedown', { bubbles: true, cancelable: true })
    act(() => {
      close.dispatchEvent(down)
      close.click()
    })

    expect(down.defaultPrevented).toBe(true)
    expect(onClose).toHaveBeenCalledWith('b')
    expect(onSelect).not.toHaveBeenCalled()
    expect(tab('b.py')).toBeUndefined()
    expect(document.activeElement).toBe(tab('a.py'))
  })

  it('keeps the close button out of the tab, which may hold nothing to press', () => {
    act(() => root.render(<Editor />))
    expect(container.querySelector('[role="tab"] button, [role="tab"] [role="button"]')).toBeNull()
  })

  it('closes the open tab with Delete and moves the focus to the next open one', () => {
    act(() => root.render(<Editor />))
    act(() => tab('a.py').focus())
    press(tab('a.py'), 'Delete')
    expect(tab('a.py')).toBeUndefined()
    expect(document.activeElement).toBe(tab('b.py'))
  })

  it('leaves a tab that is not closable alone on Delete', () => {
    const onClose = vi.fn()
    act(() => root.render(<Editor onClose={onClose} />))
    act(() => tab('c.py').focus())
    press(tab('c.py'), 'Delete')
    expect(onClose).not.toHaveBeenCalled()
    expect(tab('c.py')).toBeDefined()
  })

  it('goes to the tab on the left with the left arrow where the text runs from right to left', () => {
    container.style.direction = 'rtl'
    act(() => root.render(<Editor />))
    // jsdom does not pass the direction on to what is inside.
    tab('a.py').style.direction = 'rtl'
    act(() => tab('a.py').focus())
    press(tab('a.py'), 'ArrowLeft')
    expect(document.activeElement).toBe(tab('b.py'))
  })

  it('draws any element as the icon', () => {
    act(() =>
      root.render(
        <EditorTabs tabs={[{ id: 'a', label: 'a.py', icon: <svg data-icon="py" /> }]} activeId="a" onSelect={() => {}} />,
      ),
    )
    expect(container.querySelector('[role="tab"] [aria-hidden="true"] [data-icon="py"]')).not.toBeNull()
  })
})
