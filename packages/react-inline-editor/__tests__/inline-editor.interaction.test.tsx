// @vitest-environment jsdom
import { describe, it, expect, beforeEach, afterEach, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { InlineEditor } from '../src/InlineEditor.js'

// React 19 expects this flag when running outside a browser bundler.
;(globalThis as { IS_REACT_ACT_ENVIRONMENT?: boolean }).IS_REACT_ACT_ENVIRONMENT = true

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

const render = (ui: React.ReactElement) => act(() => root.render(ui))
const view = () => container.querySelector<HTMLElement>('[role="button"]')!
const textarea = () => container.querySelector('textarea')!
const click = (target: HTMLElement) => act(() => target.click())
const press = (name: string) =>
  click([...container.querySelectorAll('button')].find((button) => button.textContent === name || button.getAttribute('aria-label') === name)!)

function type(value: string) {
  act(() => {
    Object.getOwnPropertyDescriptor(HTMLTextAreaElement.prototype, 'value')!.set!.call(textarea(), value)
    textarea().dispatchEvent(new Event('input', { bubbles: true }))
  })
}

describe('InlineEditor in use', () => {
  it('puts the caret at the end of the text when editing starts, and the focus back when it ends', () => {
    render(<InlineEditor value="Hello" />)
    click(view())
    expect(document.activeElement).toBe(textarea())
    expect(textarea().selectionStart).toBe(5)
    press('Cancel')
    expect(document.activeElement).toBe(view())
  })

  it('does not take the focus when it is first shown', () => {
    render(<InlineEditor value="Hello" />)
    expect(document.activeElement).toBe(document.body)
  })

  it('starts editing from the keyboard', () => {
    render(<InlineEditor value="Hello" />)
    act(() => {
      view().dispatchEvent(new KeyboardEvent('keydown', { key: 'Enter', bubbles: true }))
    })
    expect(textarea().value).toBe('Hello')
  })

  it('inserts at the caret and keeps what is selected', () => {
    render(<InlineEditor value="one two" />)
    click(view())
    textarea().setSelectionRange(4, 7)
    press('bold')
    expect(textarea().value).toBe('one **two')
    expect(document.activeElement).toBe(textarea())
    expect([textarea().selectionStart, textarea().selectionEnd]).toEqual([6, 6])
  })

  it('previews what is typed', () => {
    render(<InlineEditor value="one" />)
    click(view())
    type('one\ntwo')
    expect(container.querySelector('[aria-label="Preview"]')!.textContent).toBe('one\ntwo')
  })

  it('saves the text, shows it, and edits it again from there', () => {
    const onSave = vi.fn()
    render(<InlineEditor value="old" onSave={onSave} />)
    click(view())
    type('new')
    press('Save')
    expect(onSave).toHaveBeenCalledExactlyOnceWith('new')
    expect(view().textContent).toBe('new')
    click(view())
    expect(textarea().value).toBe('new')
  })

  it('shows an emptied text as empty', () => {
    render(<InlineEditor value="old" />)
    click(view())
    type('')
    press('Save')
    expect(view().textContent).toBe('')
  })

  it('says what a press on an empty text does, or what it is told to', () => {
    const shown = () => view().firstElementChild!
    render(<InlineEditor value="" />)
    expect(shown().getAttribute('data-placeholder')).toBe('Click to edit...')
    // The name says it already.
    expect(view().hasAttribute('aria-describedby')).toBe(false)

    render(<InlineEditor value="" placeholder="Add notes" />)
    expect(shown().getAttribute('data-placeholder')).toBe('Add notes')
    expect(view().getAttribute('aria-describedby')).toBe(shown().id)
  })

  it('speaks another language', () => {
    render(
      <InlineEditor
        value="Hallo"
        labels={{ edit: 'Bearbeiten', bold: 'fett', text: 'Text', preview: 'Vorschau', cancel: 'Abbrechen', save: 'Sichern' }}
      />,
    )
    expect(view().getAttribute('aria-label')).toBe('Bearbeiten')
    click(view())
    expect(container.querySelector('[data-action="bold"]')!.getAttribute('aria-label')).toBe('fett')
    expect(container.querySelector('[data-action="bold"]')!.getAttribute('title')).toBe('Fett')
    // What is left out stays in English.
    expect(container.querySelector('[data-action="list"]')!.getAttribute('aria-label')).toBe('list')
    expect(textarea().getAttribute('aria-label')).toBe('Text')
    expect(container.querySelector('[role="region"]')!.getAttribute('aria-label')).toBe('Vorschau')
    press('Abbrechen')
    click(view())
    press('Sichern')
    expect(view().textContent).toBe('Hallo')
  })

  it('goes back to the text on Cancel', () => {
    const onCancel = vi.fn()
    render(<InlineEditor value="old" onCancel={onCancel} />)
    click(view())
    type('new')
    press('Cancel')
    expect(onCancel).toHaveBeenCalledOnce()
    expect(view().textContent).toBe('old')
  })

  it('follows a value that changes from outside', () => {
    render(<InlineEditor value="old" />)
    render(<InlineEditor value="new" />)
    expect(view().textContent).toBe('new')
  })

  it('reads the text out with its button, and gives its element to the ref', () => {
    const ref = React.createRef<HTMLDivElement>()
    render(<InlineEditor ref={ref} value="Hello" />)
    expect(document.getElementById(view().getAttribute('aria-describedby')!)!.textContent).toBe('Hello')
    expect(ref.current).toBe(view())
    click(view())
    expect(ref.current!.contains(textarea())).toBe(true)
  })
})
