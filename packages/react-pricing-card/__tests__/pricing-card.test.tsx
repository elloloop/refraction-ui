import { describe, it, expect } from 'vitest'
import * as React from 'react'
import { renderToString } from 'react-dom/server'
import { PricingCard } from '../src/pricing-card.js'

const defaultProps = {
  name: 'Pro',
  price: '$29',
  features: ['Unlimited projects', 'Priority support'],
  cta: 'Get started',
}

const render = (props: Partial<React.ComponentProps<typeof PricingCard>> = {}) =>
  renderToString(React.createElement(PricingCard, { ...defaultProps, ...props }))

describe('PricingCard (SSR)', () => {
  it('renders the plan name and price', () => {
    const html = render()
    expect(html).toContain('Pro')
    expect(html).toContain('$29')
  })

  it('has a name of the level the page needs, with the look it has as a paragraph', () => {
    const heading = render({ as: 'h3' }).match(/<h3 class="[^"]*">Pro<\/h3>/)![0]
    expect(render()).toContain(heading.replaceAll('h3', 'p'))
  })

  it('renders each feature in the list', () => {
    const html = render()
    expect(html).toContain('Unlimited projects')
    expect(html).toContain('Priority support')
  })

  it('renders the badge when provided', () => {
    const html = render({ badge: 'Most popular' })
    expect(html).toContain('Most popular')
  })

  it('renders the CTA label', () => {
    const html = render()
    expect(html).toContain('Get started')
  })

  it('has no button, and no room for one, without a label', () => {
    for (const html of [render({ cta: undefined }), render({ cta: undefined, ctaHref: '/pro' })]) {
      expect(html).not.toMatch(/<(button|a)\b/)
      expect(html).not.toContain('mt-auto')
      expect(html).toContain('Priority support')
    }
  })

  it('has no list, and no room for one, without features', () => {
    expect(render({ features: [] })).not.toContain('<ul')
    expect(render({ features: ['Twice', 'Twice'] }).match(/<li/g)).toHaveLength(2)
  })

  it('outlines the card in the primary colour when featured', () => {
    const html = render({ featured: true })
    expect(html).toContain('[outline:1px_solid_var(--rfr-pricing-card-featured-border,hsl(var(--primary)))]')
    expect(html).toContain('data-featured="true"')
  })

  it('does not outline the card in the primary colour when not featured', () => {
    const html = render({ featured: false })
    expect(html).toContain('data-featured="false"')
    expect(html).not.toContain('--rfr-pricing-card-featured')
  })

  it('names the group after the plan, unless the caller names it', () => {
    expect(render()).toContain('aria-label="Pro"')
    expect(render({ 'aria-label': 'Pro, billed yearly' })).toContain('aria-label="Pro, billed yearly"')
  })

  it('renders an anchor element when ctaHref is given', () => {
    const html = render({ ctaHref: 'https://example.com/pro' })
    expect(html).toContain('<a')
    expect(html).toContain('href="https://example.com/pro"')
  })

  it('renders a button element when ctaHref is not given', () => {
    const html = render()
    expect(html).toContain('<button')
  })

  it('renders the period when provided', () => {
    const html = render({ period: '/ month' })
    expect(html).toContain('/ month')
  })

  it('renders role="group" from the headless core', () => {
    const html = render()
    expect(html).toContain('role="group"')
  })
})
