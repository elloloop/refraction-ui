// @vitest-environment jsdom
import { describe, it, expect, vi, beforeEach, afterEach } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { renderToString } from 'react-dom/server'
import type { DiffFile } from '@refraction-ui/diff-viewer'
import { DiffViewer } from '../src/DiffViewer.js'

Object.assign(globalThis, { IS_REACT_ACT_ENVIRONMENT: true })

const defineTheme = vi.fn()
const editor = vi.fn()
const order: string[] = []
let disposed: (() => void) | undefined
const mounted = {
  getModel: () => ({
    original: { dispose: () => order.push('original') },
    modified: { dispose: () => order.push('modified') },
  }),
  onDidDispose: (listener: () => void) => {
    disposed = listener
  },
}
vi.mock('@monaco-editor/react', () => ({
  DiffEditor: (props: { beforeMount?: (monaco: unknown) => void }) => {
    editor(props)
    React.useEffect(() => props.beforeMount?.({ editor: { defineTheme } }), [])
    React.useEffect(() => (props as { onMount?: (e: unknown) => void }).onMount?.(mounted), [])
    return <div data-testid="editor" />
  },
}))

const files: DiffFile[] = [
  { path: 'src/alpha.ts', status: 'modified', additions: 3, deletions: 1 },
  { path: 'src/deep/beta.ts', status: 'added', additions: 2, deletions: 0 },
  { path: 'README.md', status: 'deleted', additions: 0, deletions: 4 },
]

let container: HTMLDivElement
let root: Root

// jsdom does not follow var(), so each custom property stands for one colour.
const painted: Record<string, string> = {
  '--rfr-diff-viewer-bg': 'rgb(16, 16, 16)',
  '--rfr-diff-viewer-syntax-keyword': 'rgb(255, 0, 128)',
  '--rfr-diff-viewer-added-bg': 'rgba(0, 255, 0, 0.1)',
}

beforeEach(() => {
  defineTheme.mockClear()
  editor.mockClear()
  container = document.createElement('div')
  document.body.append(container)
  root = createRoot(container)
  const real = window.getComputedStyle.bind(window)
  vi.spyOn(window, 'getComputedStyle').mockImplementation((element, pseudo) => {
    const style = real(element, pseudo)
    if (!(element instanceof HTMLSpanElement)) return style
    return new Proxy(style, {
      get: (target, key) => {
        if (key !== 'color') return Reflect.get(target, key)
        const source = element.style.color
        return Object.entries(painted).find(([name]) => source.includes(`(${name},`))?.[1] ?? 'rgb(200, 200, 200)'
      },
    })
  })
})

afterEach(() => {
  act(() => root.unmount())
  container.remove()
  vi.restoreAllMocks()
})

const render = async (props: Partial<React.ComponentProps<typeof DiffViewer>> = {}) => {
  await act(async () => root.render(<DiffViewer files={files} {...props} />))
}
const press = (key: string, init: KeyboardEventInit = {}, target: EventTarget = window) =>
  act(() => { target.dispatchEvent(new KeyboardEvent('keydown', { key, bubbles: true, ...init })) })
const current = () => [...container.querySelectorAll('[aria-current="true"]')].map((el) => el.textContent)

describe('DiffViewer files', () => {
  it('lets the keyboard reach and choose a file, in the sidebar and the tabs', async () => {
    const onFileSelect = vi.fn()
    await render({ onFileSelect })
    const buttons = [...container.querySelectorAll('button')]
    expect(buttons).toHaveLength(6)
    expect(current()).toEqual(['alpha.ts+3-1src', 'alpha.ts'])
    act(() => buttons[1].click())
    expect(onFileSelect).toHaveBeenLastCalledWith(1)
    expect(current()).toEqual(['beta.ts+2src/deep', 'beta.ts'])
  })

  it('counts no added lines in a file that only lost some', async () => {
    await render()
    expect([...container.querySelectorAll('button')].slice(0, 3).map((item) => item.textContent)).toEqual([
      'alpha.ts+3-1src',
      'beta.ts+2src/deep',
      'README.md-4',
    ])
  })

  it('says the status of a file in words', async () => {
    await render()
    expect([...container.querySelectorAll('svg')].slice(0, 3).map((mark) => mark.getAttribute('aria-label'))).toEqual(['Modified', 'Added', 'Deleted'])
  })

  it('moves with j and k, stops at both ends, and hides the sidebar with b', async () => {
    const onFileSelect = vi.fn()
    await render({ onFileSelect })
    press('k')
    expect(onFileSelect).not.toHaveBeenCalled()
    press('j')
    press('j')
    press('j')
    expect(onFileSelect.mock.calls).toEqual([[1], [2]])
    press('b')
    expect(container.textContent).not.toContain('Files (3)')
  })

  it('turns two columns into one with v, and back', async () => {
    const onViewModeChange = vi.fn()
    await render({ onViewModeChange })
    press('v')
    expect(editor.mock.lastCall![0].options.renderSideBySide).toBe(false)
    press('v')
    expect(editor.mock.lastCall![0].options.renderSideBySide).toBe(true)
    expect(onViewModeChange.mock.calls).toEqual([['inline'], ['side-by-side']])
  })

  it('shows the texts of the chosen file, unless it is given others', async () => {
    const own = files.map((file) => ({ ...file, original: `${file.path} before`, modified: `${file.path} after` }))
    await render({ files: own })
    expect(editor.mock.lastCall![0]).toMatchObject({ original: 'src/alpha.ts before', modified: 'src/alpha.ts after' })
    press('j')
    expect(editor.mock.lastCall![0]).toMatchObject({ original: 'src/deep/beta.ts before', modified: 'src/deep/beta.ts after' })
    await render({ files: own, original: '', modified: 'other' })
    expect(editor.mock.lastCall![0]).toMatchObject({ original: '', modified: 'other' })
  })

  it('has no list and no status bar without files', async () => {
    await render({ files: undefined, original: 'a', modified: 'b' })
    expect(container.textContent).toBe('')
    await render({ files: [], statusBarTitle: 'free-shipping' })
    expect(container.textContent).toContain('free-shipping')
  })

  it('leaves shortcuts with a modifier, and typing, alone', async () => {
    const onFileSelect = vi.fn()
    await render({ onFileSelect })
    press('b', { metaKey: true })
    press('j', { ctrlKey: true })
    const field = document.createElement('input')
    document.body.append(field)
    press('j', {}, field)
    field.remove()
    expect(onFileSelect).not.toHaveBeenCalled()
    expect(container.textContent).toContain('Files (3)')
  })

  it('follows showSidebar', async () => {
    await render()
    await render({ showSidebar: false })
    expect(container.textContent).not.toContain('Files (3)')
  })
})

describe('DiffViewer editor', () => {
  it('paints the code in the colours of the viewer', async () => {
    await render()
    const [name, look] = defineTheme.mock.calls.at(-1)!
    expect(editor.mock.lastCall![0].theme).toBe(name)
    expect(look.base).toBe('vs-dark')
    expect(look.colors['editor.background']).toBe('#101010ff')
    expect(look.colors['diffEditor.insertedLineBackground']).toBe('#00ff001a')
    expect(look.rules).toContainEqual({ token: 'keyword', foreground: 'ff0080' })
  })

  it('paints it again when the page changes its theme', async () => {
    await render()
    painted['--rfr-diff-viewer-bg'] = 'rgb(255, 255, 255)'
    await act(async () => {
      document.documentElement.classList.add('other-theme')
      await Promise.resolve()
    })
    expect(defineTheme.mock.calls.at(-1)![1].base).toBe('vs')
    painted['--rfr-diff-viewer-bg'] = 'rgb(16, 16, 16)'
    await act(async () => document.documentElement.classList.remove('other-theme'))
  })

  it('leaves the editor to the browser, where its colours are known', async () => {
    await render()
    editor.mockClear()
    expect(renderToString(<DiffViewer files={files} />)).toContain('Loading editor...')
    expect(editor).not.toHaveBeenCalled()
  })

  it('keeps two columns beside a sidebar', async () => {
    await render()
    expect(editor.mock.lastCall![0].options).toMatchObject({ renderSideBySide: true, renderSideBySideInlineBreakpoint: 560 })
    await render({ viewMode: 'inline' })
    expect(editor.mock.lastCall![0].options.renderSideBySide).toBe(false)
  })

  it('leaves a named Monaco theme alone', async () => {
    await render({ monacoTheme: 'hc-black' })
    expect(editor.mock.lastCall![0].theme).toBe('hc-black')
  })

  it('lets editorOptions win', async () => {
    await render({ editorOptions: { fontSize: 20 } })
    expect(editor.mock.lastCall![0].options.fontSize).toBe(20)
  })

  it('hands its root to the ref', async () => {
    const ref = React.createRef<HTMLDivElement>()
    await render({ ref } as never)
    expect(ref.current?.getAttribute('role')).toBe('region')
  })
})

describe('DiffViewer models', () => {
  it('outlive the editor, which would otherwise throw, and then go', async () => {
    await render({ original: 'a', modified: 'b' })
    expect(editor.mock.calls.at(-1)?.[0]).toMatchObject({
      keepCurrentOriginalModel: true,
      keepCurrentModifiedModel: true,
    })
    expect(order).toEqual([])
    disposed?.()
    expect(order).toEqual(['original', 'modified'])
  })
})
