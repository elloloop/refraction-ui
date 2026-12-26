import { describe, it, expect } from 'vitest'
import { experimental_AstroContainer as AstroContainer } from 'astro/container'
import LinkCard from '../dist/astro-link-card/LinkCard.astro'

/** LinkCard rendered from the meta's dist, as consumers get it. */
async function render(props: Record<string, unknown>, slots: Record<string, string> = {}): Promise<string> {
  const container = await AstroContainer.create()
  return container.renderToString(LinkCard as Parameters<AstroContainer['renderToString']>[0], { props, slots })
}

describe('astro-link-card', () => {
  it('draws a title, a description, an address and an icon', async () => {
    const html = await render(
      { href: '/docs', title: 'Documentation', description: 'How to start.', url: 'docs.example.com' },
      { icon: '<svg data-icon></svg>' },
    )
    expect(html).toContain('href="/docs"')
    expect(html).toMatch(/--rfr-link-card-title-font-size[^>]*>Documentation</)
    expect(html).toMatch(/--rfr-link-card-description-fg[^>]*>How to start\.</)
    expect(html).toContain('>docs.example.com<')
    expect(html).toContain('data-icon')
    expect(html).not.toContain(' title=')
  })

  it('takes content of its own, and the title as its tooltip', async () => {
    const html = await render({ href: '/docs', title: 'Opens the documentation' }, { default: 'Read more' })
    expect(html).toContain('title="Opens the documentation"')
    expect(html).toContain('Read more')
    expect(html).not.toContain('--rfr-link-card-title-font-size')
  })

  it('leads nowhere when it is disabled', async () => {
    const html = await render({ href: '/billing', title: 'Billing', disabled: true })
    expect(html).not.toContain('href=')
    expect(html).toContain('aria-disabled="true"')
  })
})
