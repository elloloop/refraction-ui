import { describe, it, expect } from 'vitest'
import * as React from 'react'
import { renderToString } from 'react-dom/server'
import { ActionList, ActionListItem } from '../src/action-list.js'

const h = React.createElement

describe('ActionList (SSR)', () => {
  it('renders a list of native button rows', () => {
    const html = renderToString(
      h(ActionList, { 'aria-label': 'Reports' },
        h(ActionListItem, { title: 'Quarterly report' }),
        h(ActionListItem, { title: 'Annual summary' }),
      ),
    )
    expect(html).toMatch(/^<ul/)
    expect(html).toContain('aria-label="Reports"')
    expect((html.match(/<li><button type="button"/g) ?? []).length).toBe(2)
  })

  it('renders description, meta and trailing only when given', () => {
    const bare = renderToString(h(ActionListItem, { title: 'Report' }))
    expect(bare).not.toContain('tabular-nums')
    const html = renderToString(
      h(ActionListItem, {
        title: 'Report',
        description: 'Revenue by region',
        meta: 'Finance',
        trailing: 'Updated 2h ago',
      }),
    )
    expect(html).toContain('Revenue by region')
    expect(html).toContain('Finance')
    expect(html).toContain('Updated 2h ago')
    expect(html).toContain('tabular-nums')
  })

  it('disables the button and marks it', () => {
    const html = renderToString(h(ActionListItem, { title: 'Report', disabled: true }))
    expect(html).toContain('disabled=""')
    expect(html).toContain('aria-disabled="true"')
    expect(html).toContain('data-disabled=""')
  })

  it('is a link with href', () => {
    const html = renderToString(
      h(ActionListItem, { title: 'Report', href: '/reports/1', target: '_blank', rel: 'noopener', id: 'one' }),
    )
    const link = html.match(/^<li>(<a[^>]*>)/)?.[1]
    expect(link).toContain('href="/reports/1"')
    expect(link).toContain('target="_blank"')
    expect(link).toContain('rel="noopener"')
    expect(link).toContain('id="one"')
    expect(link).toContain('data-slot="action-list-item"')
    expect(link).not.toContain('type=')
    expect(html).not.toContain('<button')
  })

  it('draws the link of a router', () => {
    const html = renderToString(
      h(ActionListItem, {
        title: 'Report',
        href: '/reports/1',
        renderLink: ({ href, ...props }) => h('a', { ...props, href: `/en${href}` }),
      }),
    )
    expect(html).toMatch(/<a [^>]*href="\/en\/reports\/1"/)
    expect(html).toContain('Report')
  })

  it('leads nowhere while it is disabled', () => {
    const html = renderToString(h(ActionListItem, { title: 'Report', href: '/reports/1', disabled: true }))
    expect(html).not.toContain('href')
    expect(html).toContain('<button type="button" disabled=""')
  })

  it('applies compact density', () => {
    const html = renderToString(h(ActionListItem, { title: 'Report', density: 'compact' }))
    expect(html).toContain('data-density="compact"')
    expect(html).toContain('py-[var(--rfr-action-list-padding-y-compact,0.5rem)]')
  })
})
