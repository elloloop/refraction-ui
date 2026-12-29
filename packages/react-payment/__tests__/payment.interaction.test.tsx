// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot, type Root } from 'react-dom/client'
import { Payment, PaymentButton, PaymentMethods, PaymentSummary } from '../src/index.js'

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

describe('PaymentMethods', () => {
  const methods = [
    { id: 'card', title: 'Card', description: 'Ending in 4242' },
    { id: 'bank', title: 'Bank transfer' },
    { id: 'invoice', title: 'Invoice' },
  ]
  const radios = () => [...container.querySelectorAll<HTMLInputElement>('input[type=radio]')]
  const chosen = () => radios().filter((radio) => radio.checked).map((radio) => radio.value)
  const press = (key: string, more: KeyboardEventInit = {}) =>
    act(() => {
      document.activeElement!.dispatchEvent(new KeyboardEvent('keydown', { key, bubbles: true, cancelable: true, ...more }))
    })

  it('starts with the first method and tells about another', () => {
    const onValueChange = vi.fn()
    act(() => root.render(<PaymentMethods methods={methods} onValueChange={onValueChange} />))
    expect(container.querySelector('[role=radiogroup]')!.getAttribute('aria-label')).toBe('Payment Method')
    expect(chosen()).toEqual(['card'])
    expect(onValueChange).not.toHaveBeenCalled()
    act(() => container.querySelectorAll('label')[1].click())
    expect(chosen()).toEqual(['bank'])
    expect(onValueChange.mock.calls).toEqual([['bank']])
  })

  it('goes to the first and the last one with Home and End', () => {
    act(() => root.render(<PaymentMethods methods={methods} defaultValue="bank" />))
    act(() => radios()[1].focus())
    press('End', { ctrlKey: true })
    expect(chosen()).toEqual(['bank'])
    press('End')
    expect(chosen()).toEqual(['invoice'])
    expect(document.activeElement).toBe(radios()[2])
    press('Home')
    expect(chosen()).toEqual(['card'])
  })

  it('stays with the value it is given', () => {
    act(() => root.render(<PaymentMethods methods={methods} value="bank" />))
    act(() => radios()[2].click())
    expect(chosen()).toEqual(['bank'])
  })

  it('chooses the first one again when the chosen one is gone', () => {
    act(() => root.render(<PaymentMethods methods={methods} defaultValue="invoice" />))
    act(() => root.render(<PaymentMethods methods={methods.slice(0, 2)} defaultValue="invoice" />))
    expect(chosen()).toEqual(['card'])
  })
})

describe('PaymentSummary', () => {
  it('has a line for each item and each sum', () => {
    act(() =>
      root.render(
        <PaymentSummary items={[{ id: 'plan', name: 'Team plan', price: 12, quantity: 3 }]} taxAmount={3} />,
      ),
    )
    expect(container.querySelector('section')!.getAttribute('aria-label')).toBe('Order Summary')
    expect([...container.querySelectorAll('li, p')].map((line) => line.textContent)).toEqual([
      'Team plan3 × $12.00$36.00',
      'Subtotal$36.00',
      'Tax$3.00',
      'Total$39.00',
    ])
  })
})

describe('PaymentButton loading', () => {
  it('shows a spinner, keeps its name and the focus, and takes no press', () => {
    const press = vi.fn()
    act(() => root.render(<PaymentButton loading onClick={press}>Pay</PaymentButton>))
    const button = container.querySelector('button')!
    act(() => button.click())
    expect(press).not.toHaveBeenCalled()
    expect(button.disabled).toBe(false)
    expect(button.getAttribute('aria-busy')).toBe('true')
    expect(button.textContent).toBe('Pay')
    expect(button.querySelector('[data-button-spinner] svg')).not.toBeNull()
  })
})
