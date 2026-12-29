import { describe, it, expect } from 'vitest'
import * as React from 'react'
import { renderToString } from 'react-dom/server'
import { Footer } from '../src/footer.js'

describe('Footer (React)', () => {
  it('renders a footer element', () => {
    const html = renderToString(React.createElement(Footer))
    expect(html).toContain('<footer')
  })

  it('applies contentinfo role', () => {
    const html = renderToString(React.createElement(Footer))
    expect(html).toContain('role="contentinfo"')
  })

  it('renders default copyright text with current year', () => {
    const html = renderToString(React.createElement(Footer))
    const year = new Date().getFullYear()
    expect(html).toContain(`${year}`)
    expect(html).toContain('All rights reserved')
  })

  it('renders custom copyright text', () => {
    const html = renderToString(
      React.createElement(Footer, { copyright: 'Copyright Acme Inc.' }),
    )
    expect(html).toContain('Copyright Acme Inc.')
  })

  it('renders social links', () => {
    const socialLinks = [
      { label: 'GitHub', href: 'https://github.com' },
      { label: 'Twitter', href: 'https://twitter.com' },
    ]
    const html = renderToString(React.createElement(Footer, { socialLinks }))
    expect(html).toContain('GitHub')
    expect(html).toContain('Twitter')
    expect(html).toContain('aria-label="GitHub"')
  })

  it('renders columns with links', () => {
    const columns = [
      {
        title: 'Product',
        links: [
          { label: 'Features', href: '/features' },
          { label: 'Pricing', href: '/pricing' },
        ],
      },
    ]
    const html = renderToString(React.createElement(Footer, { columns }))
    expect(html).toContain('Product')
    expect(html).toContain('Features')
    expect(html).toContain('Pricing')
  })

  it('applies base footer styles', () => {
    const html = renderToString(React.createElement(Footer))
    expect(html).toContain('border-t-[length:var(--rfr-footer-border-width')
  })

  it('applies custom className', () => {
    const html = renderToString(
      React.createElement(Footer, { className: 'my-footer' }),
    )
    expect(html).toContain('my-footer')
  })

  it('takes the year of the default copyright text', () => {
    const html = renderToString(React.createElement(Footer, { year: 2031 }))
    expect(html).toContain('© 2031 All rights reserved.')
  })

  it('draws an icon in place of the words and keeps their name', () => {
    const html = renderToString(
      React.createElement(Footer, {
        socialLinks: [{ label: 'Code', href: '/code', icon: React.createElement('svg') }],
      }),
    )
    expect(html).toMatch(/aria-label="Code"><svg><\/svg><\/a>/)
  })

  it('shows the keyboard focus on every link', () => {
    const html = renderToString(
      React.createElement(Footer, {
        columns: [{ title: 'Product', links: [{ label: 'Pricing', href: '/pricing' }] }],
        socialLinks: [{ label: 'Code', href: '/code' }],
      }),
    )
    const links = html.match(/<a [^>]*>/g) ?? []
    expect(links).toHaveLength(2)
    for (const link of links) expect(link).toContain('focus-visible:[outline:2px_solid_var(--rfr-footer-ring,')
  })
})

describe('Footer (React) links', () => {
  it('names the footer for a screen reader', () => {
    expect(renderToString(React.createElement(Footer))).toContain('aria-label="Footer"')
  })

  it('gives only an icon link a tooltip', () => {
    const html = renderToString(
      React.createElement(Footer, {
        socialLinks: [
          { label: 'Code', href: '/code', icon: React.createElement('svg') },
          { label: 'Forum', href: '/forum' },
        ],
      }),
    )
    // As high as the link: a wrapper in the line would make the row higher.
    expect(html).toMatch(/<span[^>]*class="inline-flex"[^>]*><a href="\/code"/)
    expect(html).not.toMatch(/<span[^>]*><a href="\/forum"/)
    // The tooltip repeats the name, so it does not describe the link as well.
    expect(html).not.toContain('aria-describedby')
  })
})
