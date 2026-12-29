import { describe, it, expect } from 'vitest'
import * as React from 'react'
import { renderToString } from 'react-dom/server'
import { StatGrid } from '../src/stat-grid.js'

const render = (props: Record<string, unknown>) =>
  renderToString(React.createElement(StatGrid, props as never))

const threeItems = [
  { value: '10k+', label: 'Active users' },
  { value: '$4.2M', label: 'Revenue generated' },
  { value: '99.9%', label: 'Uptime SLA' },
]

describe('StatGrid (SSR)', () => {
  it('renders the correct number of listitem elements', () => {
    const html = render({ items: threeItems })
    expect((html.match(/role="listitem"/g) ?? []).length).toBe(3)
  })

  it('renders a role="list" container', () => {
    const html = render({ items: threeItems })
    expect(html).toContain('role="list"')
  })

  it('renders each item value and label', () => {
    const html = render({ items: threeItems })
    expect(html).toContain('10k+')
    expect(html).toContain('Active users')
    expect(html).toContain('$4.2M')
    expect(html).toContain('Revenue generated')
    expect(html).toContain('99.9%')
    expect(html).toContain('Uptime SLA')
  })

  /** The share of the grid one column takes, by the most columns there are. */
  const share = (columns: 2 | 3) =>
    `calc((100%_-_${columns === 2 ? '' : '2*'}var(--stat-grid-gap))/${columns})`

  it('has three columns for 3 items, as narrow as 12rem', () => {
    const html = render({ items: threeItems })
    expect(html).toContain(share(3))
    expect(html).toContain('max(var(--rfr-stat-grid-item-width,12rem)')
  })

  it('follows the width of the grid, not of the window', () => {
    const html = render({ items: threeItems })
    expect(html).not.toContain('sm:grid-cols')
    expect(html).not.toContain('lg:grid-cols')
  })

  it('has two columns for 2 items and one for 1', () => {
    expect(render({ items: [threeItems[0], threeItems[1]] })).toContain(share(2))
    const one = render({ items: [threeItems[0]] })
    expect(one).toContain('grid-cols-1')
    expect(one).not.toContain('auto-fill')
  })

  it('respects an explicit columns override', () => {
    const html = render({ items: threeItems, columns: 2 })
    expect(html).toContain(share(2))
    expect(html).not.toContain(share(3))
  })

  it('caps at 3 columns for 5 items by default', () => {
    const fiveItems = [
      ...threeItems,
      { value: '50+', label: 'Integrations' },
      { value: '24/7', label: 'Support' },
    ]
    const html = render({ items: fiveItems })
    expect(html).toContain(share(3))
    expect((html.match(/role="listitem"/g) ?? []).length).toBe(5)
  })

  it('never sets an inline grid template (so the grid reflows)', () => {
    expect(render({ items: threeItems })).not.toContain('grid-template-columns')
  })

  it('supports auto columns, card variant, label-first layout, tone, description and item props', () => {
    const html = render({
      items: [
        { id: 'rev', value: '$12k', label: 'Revenue', tone: 'positive', description: 'Last 30 days', props: { 'data-stat': 'revenue' } },
        { value: '3', label: 'Refunds', tone: 'negative' },
      ],
      columns: 'auto',
      variant: 'card',
      layout: 'label-first',
    })
    expect(html).toContain('auto-fill')
    expect(html).toContain('--rfr-stat-grid-card-radius')
    expect(html).toContain('--rfr-stat-grid-value-positive-fg')
    expect(html).toContain('--rfr-stat-grid-value-negative-fg')
    expect(html).toContain('Last 30 days')
    expect(html).toContain('data-stat="revenue"')
    expect(html.indexOf('Revenue')).toBeLessThan(html.indexOf('$12k'))
  })
})
