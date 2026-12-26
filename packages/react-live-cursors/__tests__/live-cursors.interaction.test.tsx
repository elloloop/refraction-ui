// @vitest-environment jsdom
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { afterEach, beforeEach, describe, expect, it } from 'vitest'
import { LiveCursors } from '../src/live-cursors.js'

;(globalThis as Record<string, unknown>).IS_REACT_ACT_ENVIRONMENT = true

let host: HTMLElement
let root: Root

beforeEach(() => {
  host = document.body.appendChild(document.createElement('div'))
  root = createRoot(host)
})

afterEach(() => {
  act(() => root.unmount())
  host.remove()
})

/** The color of each arrow, by name. */
function colorsOf(...names: string[]): Record<string, string> {
  act(() => root.render(<LiveCursors cursors={names.map((name) => ({ id: name, name, x: 0, y: 0 }))} />))
  return Object.fromEntries(
    [...host.querySelectorAll<HTMLElement>('[data-cursor-name]')].map((cursor) => [
      cursor.dataset.cursorName,
      cursor.querySelector('svg')!.style.fill,
    ]),
  )
}

describe('LiveCursors as people come and go', () => {
  it('lets everybody who stays keep their color, and gives somebody new another', () => {
    const before = colorsOf('Ana', 'Ben', 'Cleo')
    const after = colorsOf('Ben', 'Cleo', 'Dan')
    expect(after.Ben).toBe(before.Ben)
    expect(after.Cleo).toBe(before.Cleo)
    expect([before.Ben, before.Cleo]).not.toContain(after.Dan)
  })
})
