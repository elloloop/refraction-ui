// @vitest-environment jsdom
import { afterEach, describe, expect, it } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { Input, type InputProps } from '../src/input.js'

;(globalThis as { IS_REACT_ACT_ENVIRONMENT?: boolean }).IS_REACT_ACT_ENVIRONMENT = true

let root: Root | undefined
let host: HTMLElement | undefined

function draw(props: InputProps) {
  if (!host) {
    host = document.createElement('div')
    document.body.append(host)
    root = createRoot(host)
  }
  act(() => root!.render(<Input aria-label="Email" {...props} />))
  return host.querySelector('input')!
}

afterEach(() => {
  act(() => root?.unmount())
  host?.remove()
  root = undefined
  host = undefined
})

describe('Input (React) - the field stays the same element', () => {
  it('keeps the focus and the text when it becomes invalid and valid', () => {
    const field = draw({ validationState: undefined })
    field.focus()
    field.value = 'dana@'

    for (const validationState of ['invalid', 'valid', undefined] as const) {
      expect(draw({ validationState })).toBe(field)
      expect(document.activeElement).toBe(field)
      expect(field.value).toBe('dana@')
    }
  })

  it('keeps the focus when its icon comes and goes', () => {
    const field = draw({ leadingIcon: undefined })
    field.focus()
    expect(draw({ leadingIcon: <svg /> })).toBe(field)
    expect(draw({ leadingIcon: undefined })).toBe(field)
    expect(document.activeElement).toBe(field)
  })

  it('keeps the focus when the icon at its end comes and goes', () => {
    const field = draw({ trailingIcon: undefined })
    field.focus()
    expect(draw({ trailingIcon: <svg /> })).toBe(field)
    expect(draw({ trailingIcon: undefined })).toBe(field)
    expect(document.activeElement).toBe(field)
  })
})
