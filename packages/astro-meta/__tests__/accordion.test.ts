import { describe, it, expect } from 'vitest'
import { experimental_AstroContainer as AstroContainer } from 'astro/container'
import Accordion from '../dist/astro-accordion/Accordion.astro'
import AccordionTrigger from '../dist/astro-accordion/AccordionTrigger.astro'

type Component = Parameters<AstroContainer['renderToString']>[0]

/** A component rendered from the meta's dist, as consumers get it. */
async function render(component: unknown, props: Record<string, unknown>, content: string): Promise<string> {
  const container = await AstroContainer.create()
  return container.renderToString(component as Component, { props, slots: { default: content } })
}

describe('astro-accordion', () => {
  it('draws the headings at the level it is given', async () => {
    const trigger = await render(AccordionTrigger, {}, 'Question')
    expect(await render(Accordion, {}, trigger)).toMatch(/<h3[^>]*>\s*<button[\s\S]*<\/h3>/)
    const html = await render(Accordion, { headingLevel: 2 }, trigger)
    expect(html).toMatch(/<h2[^>]*>\s*<button[\s\S]*<\/h2>/)
    expect(html).not.toContain('<h3')
  })

  it('can be closed again unless it is not collapsible', async () => {
    expect(await render(Accordion, {}, '')).toContain('data-rfr-accordion-collapsible')
    expect(await render(Accordion, { collapsible: false }, '')).not.toContain('data-rfr-accordion-collapsible')
  })
})
