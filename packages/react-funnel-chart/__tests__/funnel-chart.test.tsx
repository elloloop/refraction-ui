import { describe, it, expect } from 'vitest'
import * as React from 'react'
import { renderToString } from 'react-dom/server'
import { FunnelChart, type FunnelChartProps } from '../src/funnel-chart.js'

const steps = [
  { id: 'visit', label: 'Visitors', description: 'Landing page', value: 1000 },
  { id: 'signup', label: 'Sign-ups', value: 250 },
  { id: 'buy', label: 'Purchases', value: 20 },
]

const render = (props: Partial<FunnelChartProps> = {}) =>
  renderToString(React.createElement(FunnelChart, { steps, ...props }))

describe('FunnelChart (SSR)', () => {
  it('renders one list item per step with its label and value', () => {
    const html = render({ 'aria-label': 'Checkout funnel' })
    expect(html).toMatch(/^<ol/)
    expect(html).toContain('aria-label="Checkout funnel"')
    expect((html.match(/<li>/g) ?? []).length).toBe(3)
    expect(html).toContain('Visitors')
    expect(html).toContain('Landing page')
    expect(html).toContain('1,000')
  })

  it('names the list, unless a page does', () => {
    expect(render()).toContain('aria-label="Funnel"')
    expect(render({ 'aria-label': 'Signups' })).toContain('aria-label="Signups"')
  })

  it('numbers the steps, and shows no arrow that looks as if a step could be opened', () => {
    const html = render()
    expect(html).not.toContain('<svg')
    expect([...html.matchAll(/aria-hidden="true">(\d+)<\/span>/g)].map(([, number]) => number)).toEqual(['1', '2', '3'])
  })

  it('draws bars at their share, clamped to the minimum width', () => {
    const html = render({ minBarPercent: 5 })
    expect(html).toContain('width:100%')
    expect(html).toContain('width:25%')
    expect(html).toContain('width:5%')
  })

  it('renders transitions between steps using the copy props', () => {
    const html = render({
      conversionLabel: (p) => `${p} moved on`,
      droppedLabel: (n) => `${n} left`,
      formatPercent: (p) => `${Math.round(p)}%`,
    })
    expect(html).toContain('25% moved on')
    expect(html).toContain('750 left')
    expect((html.match(/moved on/g) ?? []).length).toBe(2)
  })

  it('says what a step gained, and does not colour it as a loss', () => {
    const grown = [
      { id: 'a', label: 'A', value: 10 },
      { id: 'b', label: 'B', value: 15 },
      { id: 'c', label: 'C', value: 15 },
    ]
    const html = render({ steps: grown })
    expect(html).toContain('+5 added')
    expect(html).toContain('0 dropped')
    expect(html).not.toContain('−')
    expect(html).not.toContain('--rfr-funnel-chart-dropped-fg')
    expect(render({ steps: grown, gainedLabel: (n) => `${n} more` })).toContain('5 more')
    expect(render()).toContain('--rfr-funnel-chart-dropped-fg')
  })
})
