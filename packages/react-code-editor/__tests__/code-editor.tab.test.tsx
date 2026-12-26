// @vitest-environment jsdom
import { describe, it, expect, beforeEach, afterEach } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { CodeEditor } from '../src/CodeEditor.js'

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

function Editor({ readOnly }: { readOnly?: boolean }) {
  const [code, setCode] = React.useState('a\nb')
  return <CodeEditor value={code} onChange={setCode} readOnly={readOnly} />
}

function render(readOnly = false): HTMLTextAreaElement {
  act(() => root.render(<Editor readOnly={readOnly} />))
  const field = container.querySelector('textarea')!
  field.focus()
  field.setSelectionRange(2, 2)
  return field
}

/** Whether the browser would still act on the key itself, which for Tab moves the focus. */
function press(field: HTMLTextAreaElement, key: string, shiftKey = false): boolean {
  let left = false
  act(() => {
    left = field.dispatchEvent(new KeyboardEvent('keydown', { key, shiftKey, bubbles: true, cancelable: true }))
  })
  return left
}

describe('the code of a CodeEditor', () => {
  it('is its own without a value, and starts as the default one', () => {
    const heard: string[] = []
    act(() => root.render(<CodeEditor defaultValue="a" onChange={(code) => heard.push(code)} />))
    const field = container.querySelector('textarea')!
    expect(field.value).toBe('a')
    field.focus()
    field.setSelectionRange(1, 1)
    press(field, 'Tab')
    expect(field.value).toBe('a  ')
    expect(heard).toEqual(['a  '])
  })

  it('stays what it is given', () => {
    act(() => root.render(<CodeEditor value="a" />))
    const field = container.querySelector('textarea')!
    field.focus()
    press(field, 'Tab')
    expect(field.value).toBe('a')
  })
})

describe('Tab in a CodeEditor', () => {
  it('indents where the caret is, and leaves it behind the indent', () => {
    const field = render()
    expect(press(field, 'Tab')).toBe(false)
    expect(field.value).toBe('a\n  b')
    expect(field.selectionStart).toBe(4)
  })

  it('moves on after Escape, and with Shift', () => {
    const field = render()
    press(field, 'Escape')
    expect(press(field, 'Tab')).toBe(true)
    expect(press(field, 'Tab', true)).toBe(true)
    expect(field.value).toBe('a\nb')
  })

  it('moves on from code that cannot be changed', () => {
    const field = render(true)
    expect(press(field, 'Tab')).toBe(true)
    expect(field.value).toBe('a\nb')
  })
})
