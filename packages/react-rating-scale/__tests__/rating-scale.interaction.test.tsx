// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { RatingScale } from '../src/rating-scale.js'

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

const draw = (node: React.ReactElement) => act(() => root.render(node))
const point = (name: string) => container.querySelector<HTMLButtonElement>(`[role="radio"][aria-label="${name}"]`)!

/** Presses a key on the point with `name`, and says whether the browser may still act on it. */
function press(name: string, key: string, modifiers: KeyboardEventInit = {}) {
  let left = true
  act(() => {
    left = point(name).dispatchEvent(new KeyboardEvent('keydown', { key, bubbles: true, cancelable: true, ...modifiers }))
  })
  return left
}

describe('RatingScale keys', () => {
  it('goes the way an arrow points, also from right to left', () => {
    const onValueChange = vi.fn()
    draw(<RatingScale defaultValue={3} onValueChange={onValueChange} aria-label="Stay" />)
    press('3', 'ArrowRight')
    expect(onValueChange).toHaveBeenLastCalledWith(4)
    expect(document.activeElement).toBe(point('4'))

    draw(<RatingScale key="rtl" defaultValue={3} onValueChange={onValueChange} aria-label="Stay" style={{ direction: 'rtl' }} />)
    press('3', 'ArrowRight')
    expect(onValueChange).toHaveBeenLastCalledWith(2)
    press('2', 'ArrowUp')
    expect(onValueChange).toHaveBeenLastCalledWith(3)
  })

  it('stays at an end without scrolling the page, and leaves a shortcut to the browser', () => {
    const onValueChange = vi.fn()
    draw(<RatingScale defaultValue={5} onValueChange={onValueChange} aria-label="Stay" />)
    expect(press('5', 'ArrowUp')).toBe(false)
    expect(press('5', 'ArrowLeft', { altKey: true })).toBe(true)
    expect(press('5', 'a')).toBe(true)
    expect(onValueChange).not.toHaveBeenCalled()
  })

  it('fades its labels with its points', () => {
    draw(<RatingScale disabled minLabel="Poor" aria-label="Stay" />)
    const label = container.querySelector('span')!
    expect(label.parentElement!.getAttribute('aria-disabled')).toBe('true')
    expect(label.className).toContain('[[aria-disabled=true]>&]:opacity-')
  })
})
