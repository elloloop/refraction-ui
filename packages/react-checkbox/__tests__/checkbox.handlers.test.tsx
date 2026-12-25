// @vitest-environment jsdom
import { describe, it, expect, beforeEach, afterEach, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { Checkbox, type CheckboxProps } from '../src/checkbox.js'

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

function render(props: CheckboxProps): HTMLButtonElement {
  act(() => root.render(<Checkbox {...props} />))
  return container.querySelector('button')!
}

const space = (repeat = false) => new KeyboardEvent('keydown', { key: ' ', repeat, bubbles: true, cancelable: true })

describe('Checkbox with handlers of its own', () => {
  it('still toggles on a click and on the space bar', () => {
    const onCheckedChange = vi.fn()
    const onClick = vi.fn()
    const onKeyDown = vi.fn()
    const box = render({ onCheckedChange, onClick, onKeyDown })
    act(() => box.click())
    act(() => void box.dispatchEvent(space()))
    expect(onClick).toHaveBeenCalledTimes(1)
    expect(onKeyDown).toHaveBeenCalledTimes(1)
    expect(onCheckedChange.mock.calls).toEqual([[true], [true]])
  })

  it('changes once while the space bar is held down', () => {
    const onCheckedChange = vi.fn()
    const box = render({ onCheckedChange })
    for (const repeat of [false, true, true]) act(() => void box.dispatchEvent(space(repeat)))
    expect(onCheckedChange).toHaveBeenCalledTimes(1)
  })

  it('stays as it is after preventDefault()', () => {
    const onCheckedChange = vi.fn()
    const box = render({ onCheckedChange, onClick: (e) => e.preventDefault(), onKeyDown: (e) => e.preventDefault() })
    act(() => box.click())
    act(() => void box.dispatchEvent(space()))
    expect(onCheckedChange).not.toHaveBeenCalled()
  })

  it('ticks a mixed box', () => {
    const onCheckedChange = vi.fn()
    const box = render({ checked: 'indeterminate', onCheckedChange })
    act(() => box.click())
    expect(onCheckedChange).toHaveBeenCalledWith(true)
  })
})
