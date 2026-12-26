// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { Payment, PaymentButton } from '../src/index.js'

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

const card = () => container.querySelector<HTMLElement>('[data-slot=payment]')!

describe('Payment (React) interaction', () => {
  it('keeps the keyboard out while disabled, and lets it back in after', () => {
    const show = (disabled: boolean) =>
      act(() =>
        root.render(
          <Payment disabled={disabled}>
            <PaymentButton>Pay $49.00</PaymentButton>
          </Payment>,
        ),
      )
    show(false)
    expect(card().hasAttribute('inert')).toBe(false)
    show(true)
    expect(card().hasAttribute('inert')).toBe(true)
    show(false)
    expect(card().hasAttribute('inert')).toBe(false)
  })

  it('hands its element to the ref', () => {
    const ref = React.createRef<HTMLDivElement>()
    act(() => root.render(<Payment ref={ref}>Pay now</Payment>))
    expect(ref.current).toBe(card())
  })
})
