// @vitest-environment jsdom
import { describe, it, expect, vi } from 'vitest'
import * as React from 'react'
import { act } from 'react'
import { createRoot } from 'react-dom/client'
import { renderToString } from 'react-dom/server'
import { BrandNetworkCell } from '../src/brand-network-cell.js'

const render = (props: Partial<React.ComponentProps<typeof BrandNetworkCell>>) =>
  renderToString(
    React.createElement(BrandNetworkCell, {
      glyph: 'A',
      domain: 'acme.io',
      body: 'The Acme product suite.',
      ...props,
    }),
  )

describe('BrandNetworkCell (SSR)', () => {
  it('renders the glyph monogram', () => {
    const html = render({})
    expect(html).toContain('>A<')
  })

  it('renders the domain', () => {
    const html = render({ domain: 'example.com' })
    expect(html).toContain('example.com')
  })

  it('renders the body text', () => {
    const html = render({ body: 'A great product.' })
    expect(html).toContain('A great product.')
  })

  it('does NOT render "You are here" when current is false (default)', () => {
    const html = render({})
    expect(html).not.toContain('You are here')
  })

  it('renders "You are here" badge only when current is true', () => {
    const html = render({ current: true })
    expect(html).toContain('You are here')
  })

  it('sets data-current="true" when current', () => {
    const html = render({ current: true })
    expect(html).toContain('data-current="true"')
  })

  it('sets data-current="false" by default', () => {
    const html = render({})
    expect(html).toContain('data-current="false"')
  })

  it('outlines the cell in the primary colour when current', () => {
    const html = render({ current: true })
    expect(html).toContain('[outline:1px_solid_var(--rfr-brand-network-cell-current-border,hsl(var(--primary)))]')
  })

  it('does NOT outline the cell in the primary colour when not current', () => {
    const html = render({ current: false })
    expect(html).not.toContain('--rfr-brand-network-cell-current-border')
  })

  it('renders a link with href when provided', () => {
    const html = render({ href: 'https://example.com' })
    expect(html).toContain('href="https://example.com"')
    expect(html).toContain('Visit →')
  })

  it('uses linkLabel over the default when provided', () => {
    const html = render({ href: 'https://example.com', linkLabel: 'Go there' })
    expect(html).toContain('Go there')
    expect(html).not.toContain('Visit →')
  })

  it('names the product in the link, for a list of links', () => {
    const html = render({ href: 'https://example.com', domain: 'studio.example' })
    expect(html).toMatch(/Visit →<span class="sr-only"> studio\.example<\/span><\/a>/)
  })

  it('does NOT render a link when href is omitted', () => {
    const html = render({})
    expect(html).not.toContain('<a ')
  })

  it('exposes role="group"', () => {
    const html = render({})
    expect(html).toContain('role="group"')
  })

  it('applies glyphBg and glyphColor via inline style', () => {
    const html = render({ glyphBg: '#6366f1', glyphColor: '#ffffff' })
    expect(html).toContain('background:#6366f1')
    expect(html).toContain('color:#ffffff')
    expect(html).toContain('data-brand-colour')
  })

  it('leaves the glyph in the colours of the theme when the caller names none', () => {
    const html = render({})
    expect(html).toContain('--rfr-brand-network-cell-glyph-bg')
    expect(html).not.toContain('data-brand-colour')
    expect(html).not.toContain('style="background')
  })

  it('names the group after the domain', () => {
    expect(render({ domain: 'example.com' })).toContain('aria-label="example.com"')
  })
})

describe('BrandNetworkCell glyph', () => {
  it('is drawn smaller when it is wider than its box', async () => {
    Object.assign(globalThis, { IS_REACT_ACT_ENVIRONMENT: true })
    const width = vi.spyOn(HTMLElement.prototype, 'offsetWidth', 'get').mockReturnValue(64)
    const room = vi.spyOn(Element.prototype, 'clientWidth', 'get').mockReturnValue(32)
    const container = document.createElement('div')
    document.body.append(container)
    const root = createRoot(container)
    await act(async () => root.render(<BrandNetworkCell glyph="ENGINE" domain="a.example" body="b" />))
    expect(container.querySelector<HTMLElement>('[aria-hidden="true"] span')?.style.transform).toBe('scale(0.5)')
    await act(async () => root.unmount())
    container.remove()
    width.mockRestore()
    room.mockRestore()
  })
})
