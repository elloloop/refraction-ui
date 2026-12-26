import { describe, it, expect } from 'vitest'
import * as React from 'react'
import { renderToString } from 'react-dom/server'
import { AudienceFeatureCard } from '../src/audience-feature-card.js'

const render = (props: Record<string, unknown>) =>
  renderToString(React.createElement(AudienceFeatureCard, props as never))

describe('AudienceFeatureCard (SSR)', () => {
  it('renders a group with the title', () => {
    const html = render({ title: 'For developers', body: 'Build faster.' })
    expect(html).toContain('role="group"')
    expect(html).toContain('For developers')
  })

  it('renders kicker and body when provided', () => {
    const html = render({
      kicker: 'For teams',
      title: 'Collaborate',
      body: 'Work together in real time.',
    })
    expect(html).toContain('For teams')
    expect(html).toContain('--rfr-audience-feature-card-kicker-fg')
    expect(html).toContain('Work together in real time.')
  })

  it('renders footer node when provided', () => {
    const html = render({
      title: 'Enterprise',
      body: 'Scale with confidence.',
      footer: 'Contact sales →',
    })
    expect(html).toContain('Contact sales →')
  })

  it('omits kicker when absent', () => {
    const html = render({ title: 'Solo', body: 'Just you.' })
    expect(html).not.toContain('--rfr-audience-feature-card-kicker-fg')
  })

  it('omits footer when absent', () => {
    const html = render({ title: 'Solo', body: 'Just you.' })
    expect(html).not.toContain('mt-auto')
  })
})

describe('AudienceFeatureCard for a screen reader (SSR)', () => {
  it('is a group named by its title, a heading', () => {
    const html = render({ title: 'For developers', body: 'Build faster.' })
    const id = /<h3 id="([^"]+)"/.exec(html)?.[1]
    expect(id).toBeTruthy()
    expect(html).toContain(`aria-labelledby="${id}"`)
  })

  it('takes the level of its heading and a name of its own', () => {
    const html = render({ title: 'A', body: 'B', headingLevel: 4, 'aria-label': 'Named' })
    expect(html).toContain('<h4')
    expect(html).toContain('aria-label="Named"')
    expect(html).not.toContain('aria-labelledby')
  })
})
