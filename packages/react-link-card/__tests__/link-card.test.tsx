import { describe, it, expect } from 'vitest'
import * as React from 'react'
import { renderToString } from 'react-dom/server'
import { LinkCard } from '../src/link-card.js'

describe('LinkCard (React SSR)', () => {
  it('renders an anchor element with the link-card data-slot', () => {
    const html = renderToString(React.createElement(LinkCard, { href: 'https://example.com' }))
    expect(html).toContain('<a')
    expect(html).toContain('data-slot="link-card"')
  })

  it('passes href through to the anchor', () => {
    const html = renderToString(React.createElement(LinkCard, { href: 'https://example.com/docs' }))
    expect(html).toContain('href="https://example.com/docs"')
  })

  it('renders children inside the anchor', () => {
    const html = renderToString(
      React.createElement(LinkCard, { href: 'https://example.com' }, 'Read the docs'),
    )
    expect(html).toContain('Read the docs')
  })

  it('passes through standard anchor attributes', () => {
    const html = renderToString(
      React.createElement(LinkCard, {
        href: 'https://example.com',
        target: '_blank',
        rel: 'noreferrer',
        'aria-label': 'External docs',
      }),
    )
    expect(html).toContain('target="_blank"')
    expect(html).toContain('rel="noreferrer"')
    expect(html).toContain('aria-label="External docs"')
  })

  it('applies a custom className', () => {
    const html = renderToString(
      React.createElement(LinkCard, { href: 'https://example.com', className: 'my-card' }),
    )
    expect(html).toMatch(/class="[^"]* my-card"/)
  })
})

describe('LinkCard look', () => {
  it('is a card out of the box, as an anchor and around a child', () => {
    const own = renderToString(React.createElement(LinkCard, { href: '/docs' }, 'Docs'))
    const child = renderToString(
      React.createElement(LinkCard, { asChild: true }, React.createElement('a', { href: '/docs' }, 'Docs')),
    )
    for (const html of [own, child]) {
      expect(html).toContain('--rfr-link-card-bg')
      expect(html).toContain('focus-visible:')
    }
  })
})

describe('LinkCard asChild (React SSR)', () => {
  it('renders the child element with the link-card data-slot and merged classes', () => {
    const html = renderToString(
      React.createElement(
        LinkCard,
        { asChild: true, className: 'my-card' },
        React.createElement('a', { href: '/docs', className: 'router-link' }, 'Read the docs'),
      ),
    )
    expect(html).toContain('<a')
    expect(html).toContain('href="/docs"')
    expect(html).toContain('Read the docs')
    expect(html).toContain('data-slot="link-card"')
    expect(html).toContain('my-card')
    expect(html).toContain('router-link')
  })

  it('forwards remaining props onto the child', () => {
    const html = renderToString(
      React.createElement(
        LinkCard,
        { asChild: true, 'aria-label': 'Docs' } as React.ComponentProps<typeof LinkCard>,
        React.createElement('a', { href: '/docs' }, 'Docs'),
      ),
    )
    expect(html).toContain('aria-label="Docs"')
  })

  it('keeps the default anchor render when asChild is absent', () => {
    const html = renderToString(React.createElement(LinkCard, { href: 'https://example.com' }))
    expect(html).toContain('<a')
    expect(html).toContain('data-slot="link-card"')
  })
})

describe('LinkCard parts (React SSR)', () => {
  it('draws a title, a description, an address and an icon', () => {
    const html = renderToString(
      <LinkCard
        href="/docs"
        title="Documentation"
        description="How to add the components."
        url="docs.example.com"
        icon={<svg data-icon="" />}
      />,
    )
    expect(html).toMatch(/--rfr-link-card-title-font-size[^>]*>Documentation</)
    expect(html).toMatch(/--rfr-link-card-description-fg[^>]*>How to add the components\.</)
    expect(html).toContain('>docs.example.com<')
    expect(html).toMatch(/<span[^>]*--rfr-link-card-icon-size[^>]*aria-hidden="true"><svg data-icon=""/)
    expect(html).not.toContain('title="')
  })

  it('draws only what it is given', () => {
    const html = renderToString(<LinkCard href="/docs" title="Documentation" />)
    expect(html).not.toContain('--rfr-link-card-icon-size')
    expect(html).not.toContain('--rfr-link-card-description-fg')
    expect(html).not.toContain('--rfr-link-card-url-fg')
  })

  it('takes the title as the tooltip of a card with content of its own', () => {
    const html = renderToString(
      <LinkCard href="/docs" title="Opens the documentation">
        Read more
      </LinkCard>,
    )
    expect(html).toContain('title="Opens the documentation"')
    expect(html).not.toContain('--rfr-link-card-title-font-size')
  })
})

describe('a disabled LinkCard (React SSR)', () => {
  it('leads nowhere and says so', () => {
    const html = renderToString(<LinkCard href="/billing" title="Billing" disabled />)
    expect(html).not.toContain('href=')
    expect(html).toContain('role="link"')
    expect(html).toContain('aria-disabled="true"')
    expect(html).toContain('--rfr-link-card-disabled-opacity')
  })
})
