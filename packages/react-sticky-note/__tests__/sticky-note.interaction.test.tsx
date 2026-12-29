// @vitest-environment jsdom
import { describe, it, expect, beforeEach, afterEach, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { StickyNote, type StickyNoteProps } from '../src/sticky-note.js'

// React 19 expects this flag when running outside a browser bundler.
;(globalThis as { IS_REACT_ACT_ENVIRONMENT?: boolean }).IS_REACT_ACT_ENVIRONMENT = true

let container: HTMLDivElement
let root: Root

beforeEach(() => {
  container = document.createElement('div')
  document.body.appendChild(container)
  root = createRoot(container)
  // jsdom has no pointer capture.
  HTMLElement.prototype.setPointerCapture = vi.fn()
})

afterEach(() => {
  act(() => root.unmount())
  container.remove()
})

const show = (props: StickyNoteProps) => {
  act(() => root.render(<StickyNote {...props} />))
  return container.querySelector<HTMLElement>('[role="group"]')!
}

const pointer = (target: Element, type: string, clientX: number, clientY: number) =>
  act(() => {
    target.dispatchEvent(new MouseEvent(type, { bubbles: true, button: 0, clientX, clientY }))
  })

describe('StickyNote dragging', () => {
  it('reports the new position while the note is dragged', () => {
    const onMove = vi.fn()
    const note = show({ text: 'Drag me', x: 10, y: 20, draggable: true, onMove })
    pointer(note.querySelector('p')!, 'pointerdown', 100, 100)
    pointer(note, 'pointermove', 130, 95)
    expect(onMove).toHaveBeenLastCalledWith({ x: 40, y: 15 })
  })

  it('leaves a press in the text field to the text field', () => {
    const onMove = vi.fn()
    const note = show({ text: 'Edit me', onTextChange: () => {}, x: 10, y: 20, draggable: true, onMove })
    pointer(note.querySelector('textarea')!, 'pointerdown', 100, 100)
    pointer(note, 'pointermove', 130, 95)
    expect(onMove).not.toHaveBeenCalled()
  })

  it('stops when the system takes the pointer away', () => {
    const onMove = vi.fn()
    const note = show({ text: 'Drag me', x: 0, y: 0, draggable: true, onMove })
    pointer(note, 'pointerdown', 0, 0)
    pointer(note, 'pointercancel', 0, 0)
    pointer(note, 'pointermove', 50, 50)
    expect(onMove).not.toHaveBeenCalled()
  })
})

describe('StickyNote text field', () => {
  it('has a name, which the note can replace', () => {
    const field = () => container.querySelector('textarea')!.getAttribute('aria-label')
    show({ onTextChange: () => {} })
    expect(field()).toBe('Note')
    show({ onTextChange: () => {}, 'aria-label': 'Risks' })
    expect(field()).toBe('Risks')
  })
})

describe('StickyNote field height', () => {
  it('is as high as what is written in it', () => {
    const scroll = vi.spyOn(Element.prototype, 'scrollHeight', 'get').mockReturnValue(96)
    show({ text: 'Two\nlines', onTextChange: () => {} })
    expect(container.querySelector('textarea')!.style.height).toBe('96px')
    scroll.mockRestore()
  })
})
