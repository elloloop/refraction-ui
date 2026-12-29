import { describe, it, expect } from 'vitest'
import { experimental_AstroContainer as AstroContainer } from 'astro/container'
import SegmentedControl from '../dist/astro-segmented-control/SegmentedControl.astro'
import SegmentedControlItem from '../dist/astro-segmented-control/SegmentedControlItem.astro'

/** The Astro SegmentedControl as consumers install it, server-rendered. */
async function render(props: Record<string, unknown>): Promise<string> {
  const container = await AstroContainer.create()
  const item = (value: string) =>
    container.renderToString(SegmentedControlItem as Parameters<AstroContainer['renderToString']>[0], {
      props: { value },
      slots: { default: value },
    })
  return container.renderToString(SegmentedControl as Parameters<AstroContainer['renderToString']>[0], {
    props,
    slots: { default: (await item('day')) + (await item('week')) },
  })
}

describe('Astro SegmentedControl with tabs', () => {
  it('is a tab list with one tab selected', async () => {
    const html = await render({ tabs: true, value: 'week' })
    expect(html).toContain('role="tablist"')
    expect(html.match(/role="tab"/g)).toHaveLength(2)
    expect([...html.matchAll(/aria-selected="(true|false)"/g)].map(([, is]) => is)).toEqual(['false', 'true'])
    expect(html).not.toContain('aria-checked')
  })

  it('is a choice of radios without', async () => {
    const html = await render({ value: 'week' })
    expect(html).toContain('role="radiogroup"')
    expect(html.match(/role="radio"/g)).toHaveLength(2)
    expect(html).not.toContain('aria-selected')
  })
})
