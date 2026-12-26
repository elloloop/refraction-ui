// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it } from 'vitest'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { FileTree, type FileTreeNode } from '../src/index.js'

// eslint-disable-next-line @typescript-eslint/no-explicit-any
;(globalThis as any).IS_REACT_ACT_ENVIRONMENT = true

const nodes: FileTreeNode[] = [
  { id: 'src', label: 'src', children: [{ id: 'index', label: 'index.ts' }] },
  { id: 'env', label: '.env' },
  { id: 'readme', label: 'README.md' },
]

let container: HTMLDivElement
let root: Root

beforeEach(() => {
  container = document.createElement('div')
  document.body.appendChild(container)
  root = createRoot(container)
  act(() => root.render(<FileTree nodes={nodes} aria-label="Files" />))
})

afterEach(() => {
  act(() => root.unmount())
  container.remove()
})

const rows = () => [...container.querySelectorAll<HTMLElement>('[role="treeitem"]')]
const press = (key: string, init: KeyboardEventInit = {}) => {
  const event = new KeyboardEvent('keydown', { key, bubbles: true, cancelable: true, ...init })
  act(() => void document.activeElement!.dispatchEvent(event))
  return event
}
const focused = () => document.activeElement!.textContent

describe('FileTree keyboard', () => {
  it('moves the real focus, so that the ring and the page follow it', () => {
    act(() => rows()[0]!.focus())
    press('ArrowDown')
    expect(focused()).toBe('.env')
    press('End')
    expect(focused()).toBe('README.md')
    press('Home')
    expect(focused()).toBe('src')
    press('ArrowRight')
    expect(rows()).toHaveLength(4)
    expect(focused()).toBe('src')
    press('ArrowRight')
    expect(focused()).toBe('index.ts')
    press('ArrowLeft')
    expect(focused()).toBe('src')
  })

  it('has one row Tab stops at, also after its folder closed', () => {
    const stops = () => rows().filter((row) => row.tabIndex === 0).map((row) => row.textContent)
    expect(stops()).toEqual(['src'])
    act(() => rows()[0]!.focus())
    press('ArrowRight')
    press('ArrowRight')
    expect(stops()).toEqual(['index.ts'])
    act(() => rows()[0]!.click())
    expect(stops()).toEqual(['src'])
  })

  it('leaves shortcuts to the browser', () => {
    act(() => rows()[0]!.focus())
    expect(press('ArrowRight', { altKey: true }).defaultPrevented).toBe(false)
    expect(focused()).toBe('src')
    expect(rows()).toHaveLength(3)
  })
})

describe('FileTree from right to left', () => {
  it('opens a folder with the arrow key its chevron points to', () => {
    container.style.direction = 'rtl'
    act(() => rows()[0]!.focus())
    press('ArrowRight')
    expect(rows()).toHaveLength(3)
    press('ArrowLeft')
    expect(rows()).toHaveLength(4)
  })
})

describe('FileTree rows', () => {
  it('draws the icon of a node in place of a file or folder', () => {
    act(() =>
      root.render(
        <FileTree
          nodes={[
            { id: 'env', label: '.env', icon: <svg data-own="" /> },
            { id: 'empty', label: 'empty', children: [], icon: <svg data-own="" /> },
          ]}
        />,
      ),
    )
    expect(rows().map((row) => row.querySelectorAll('svg').length)).toEqual([1, 2])
    expect(container.querySelectorAll('span[aria-hidden="true"] > svg[data-own]')).toHaveLength(2)
  })

  it('opens an empty folder without a list in it', () => {
    act(() => root.render(<FileTree nodes={[{ id: 'empty', label: 'empty', children: [] }]} />))
    act(() => rows()[0]!.click())
    expect(rows()[0]!.getAttribute('aria-expanded')).toBe('true')
    expect(container.querySelector('[role="group"]')).toBeNull()
  })

  it('shows an empty tree without nodes', () => {
    act(() => root.render(<FileTree />))
    expect(rows()).toHaveLength(0)
  })

  it('draws a folder, an open folder and a file, and only a folder has a chevron', () => {
    const icons = () => rows().map((row) => row.querySelectorAll('svg').length)
    expect(icons()).toEqual([2, 1, 1])
    const closed = rows()[0]!.innerHTML
    act(() => rows()[0]!.click())
    expect(rows()[0]!.innerHTML).not.toBe(closed)
  })
})
