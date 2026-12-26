import { describe, it, expect } from 'vitest'
import { experimental_AstroContainer as AstroContainer } from 'astro/container'
import Carousel from '../dist/astro-carousel/Carousel.astro'
import { closedTags } from './tags'

const pages = '<p>One</p><p>Two</p>'

/** Carousel rendered from the meta's dist, as consumers get it. */
async function render(props: Record<string, unknown> = {}): Promise<string> {
  const container = await AstroContainer.create()
  const html = await container.renderToString(Carousel as Parameters<AstroContainer['renderToString']>[0], {
    props: { type: 'slides', ...props },
    slots: { default: pages },
  })
  return closedTags(html)
}

// `astro-carousel/__tests__` checks what the script does with this.
describe('astro-carousel of slides', () => {
  it('puts its pages in a track, and hides what needs the script', async () => {
    const html = await render({ 'aria-label': 'Tour' })
    expect(html).toMatch(/role="group" aria-roledescription="carousel"[^>]*aria-label="Tour"/)
    expect(html).toMatch(/<div data-rfr-carousel-track tabindex="0" role="group" aria-label="Page 1"[^>]*>\s*<p>One<\/p><p>Two<\/p>/)
    expect(html).toMatch(/hidden data-rfr-carousel-arrow="previous" aria-label="Previous"/)
    expect(html).toMatch(/hidden data-rfr-carousel-arrow="next" aria-label="Next"/)
    expect(html).toMatch(/hidden data-rfr-carousel-indicators[^>]*items-end justify-center/)
    expect(html).toContain('data-rfr-carousel-slides="0"')
    expect(html).not.toContain('auto-play')
  })

  it('tells the script what it was given', async () => {
    const html = await render({ defaultPage: 1, autoPlay: true, autoPlayInterval: 6000, pageLabel: 'Seite {page}', nextLabel: 'Weiter', indicatorAlignment: 'top-end' })
    expect(html).toContain('data-rfr-carousel-slides="1"')
    expect(html).toContain('data-rfr-carousel-auto-play="6000"')
    expect(html).toContain('data-rfr-carousel-page-label="Seite {page}"')
    expect(html).toContain('aria-label="Weiter"')
    expect(html).toContain('items-start justify-end')
  })

  it('does without buttons and dots', async () => {
    const html = await render({ showArrows: false, showIndicators: false })
    expect(html).not.toContain('<button')
  })

  it('lets an open panel be closed again', async () => {
    expect(await render({ type: 'single' })).toContain('data-rfr-carousel-collapsible')
    expect(await render({ type: 'single', collapsible: false })).not.toContain('data-rfr-carousel-collapsible')
  })
})
