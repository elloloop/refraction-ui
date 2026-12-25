import { describe, it, expect } from 'vitest'
import * as React from 'react'
import { renderToString } from 'react-dom/server'
import {
  Payment,
  PaymentButton,
  PaymentContent,
  PaymentDescription,
  PaymentFooter,
  PaymentHeader,
  PaymentTitle,
} from '../src/index.js'

describe('Payment (SSR)', () => {
  it('renders the root with data-slot, composed className, and children', () => {
    const html = renderToString(
      React.createElement(Payment, { className: 'custom-class' }, 'Pay now'),
    )
    expect(html).toContain('<div')
    expect(html).toContain('data-slot="payment"')
    expect(html).toContain('custom-class')
    expect(html).toContain('Pay now')
  })

  it('applies disabled styling when disabled', () => {
    const html = renderToString(React.createElement(Payment, { disabled: true }))
    expect(html).toContain('opacity-[var(--rfr-payment-disabled-opacity,')
    expect(html).toContain('pointer-events-none')
  })

  it('is not dimmed otherwise', () => {
    const html = renderToString(React.createElement(Payment))
    expect(html).not.toContain('--rfr-payment-disabled-opacity')
  })

  it.each([
    ['PaymentHeader', PaymentHeader, '<div', '--rfr-payment-header-gap'],
    ['PaymentTitle', PaymentTitle, '<h3', '--rfr-payment-title-font-size'],
    ['PaymentDescription', PaymentDescription, '<p', '--rfr-payment-description-fg'],
    ['PaymentContent', PaymentContent, '<div', '--rfr-payment-content-gap'],
    ['PaymentFooter', PaymentFooter, '<div', '--rfr-payment-footer-gap'],
    ['PaymentButton', PaymentButton, '<button', '--rfr-button-bg'],
  ] as const)('%s has its look, and takes a class of its own', (_, Part, tag, token) => {
    const html = renderToString(
      React.createElement(Part as React.ElementType, { className: 'custom-class' }, 'Words'),
    )
    expect(html).toContain(tag)
    expect(html).toContain(`var(${token},`)
    expect(html).toContain('custom-class')
    expect(html).toContain('Words')
  })
})
