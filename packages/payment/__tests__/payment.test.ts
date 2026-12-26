import { describe, it, expect } from 'vitest'
import { createPayment, createPaymentSummary } from '../src/index.js'

describe('payment core — data-slot contract', () => {
  it('exposes the payment data-slot on the returned props', () => {
    expect(createPayment()).toEqual({
      props: { 'data-slot': 'payment' },
    })
  })
})

describe('the summary of an order', () => {
  const items = [
    { id: 'plan', name: 'Team plan', description: 'Billed every month', price: 12, quantity: 3 },
    { id: 'setup', name: 'Setup', price: 5 },
  ]

  it('adds up what is bought, the tax and the shipping', () => {
    const summary = createPaymentSummary({ items, taxAmount: 3.28, shippingAmount: 4 })
    expect(summary.items).toEqual([
      { id: 'plan', label: 'Team plan', details: ['Billed every month', '3 × $12.00'], amount: '$36.00' },
      { id: 'setup', label: 'Setup', details: [], amount: '$5.00' },
    ])
    expect(summary.sums.map(({ label, amount }) => [label, amount])).toEqual([
      ['Subtotal', '$41.00'],
      ['Tax', '$3.28'],
      ['Shipping', '$4.00'],
    ])
    expect(summary.total.amount).toBe('$48.28')
  })

  it('has no line for a tax or a shipping of nothing', () => {
    expect(createPaymentSummary({ items }).sums.map(({ id }) => id)).toEqual(['subtotal'])
  })

  it('writes amounts in the currency and the language, or in your own way', () => {
    const euro = createPaymentSummary({ items, currency: 'EUR', locale: 'de-DE' }).total.amount
    expect(euro.replace(/\s/g, ' ')).toBe('41,00 €')
    expect(createPaymentSummary({ items, formatAmount: (amount) => `${amount} points` }).total.amount).toBe('41 points')
  })

  it('takes your words', () => {
    const summary = createPaymentSummary({ items, labels: { orderSummary: 'Your order', total: 'To pay' } })
    expect([summary.title, summary.total.label, summary.sums[0].label]).toEqual(['Your order', 'To pay', 'Subtotal'])
  })
})
