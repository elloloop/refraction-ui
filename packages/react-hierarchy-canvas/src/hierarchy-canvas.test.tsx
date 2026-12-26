import { describe, expect, it } from 'vitest'
import { renderToString } from 'react-dom/server'
import { HierarchyCanvas } from './hierarchy-canvas'
const items = [{ id: 'root' }, { id: 'child', parentId: 'root' }]

describe('HierarchyCanvas', () => {
  for (const orientation of ['vertical', 'horizontal'] as const) {
    it(`renders real content and decorative connectors in ${orientation}`, () => {
      const html = renderToString(<HierarchyCanvas items={items} orientation={orientation}
        role="group" aria-label="Organization" className="custom-canvas" style={{ height: 400 }}
        renderItem={(id) => <button>{id}</button>} />)
      expect(html).toContain('aria-label="Organization"')
      expect(html).toContain('custom-canvas')
      expect(html).toContain('height:400px')
      expect(html).toContain('<button>root</button>')
      expect(html).toContain('<button>child</button>')
      expect(html).toContain('aria-hidden="true"')
      expect(html.match(/<path /g)).toHaveLength(1)
    })
  }
  it('is a tab stop with a ring, unless the caller says otherwise', () => {
    const draw = (tabIndex?: number) =>
      renderToString(<HierarchyCanvas items={items} orientation="vertical" renderItem={(id) => id}
        {...(tabIndex === undefined ? {} : { tabIndex })} />)
    expect(draw()).toContain('tabindex="0"')
    expect(draw()).toContain('focus-visible:[outline:2px')
    expect(draw(-1)).toContain('tabindex="-1"')
  })
  it('says the level after each card, in the words it is given', () => {
    const draw = (levelLabel?: (level: number) => string) =>
      renderToString(<HierarchyCanvas items={items} renderItem={(id) => id} levelLabel={levelLabel} />)
    expect(draw()).toContain('root<span class="sr-only">Level 1</span>')
    expect(draw()).toContain('child<span class="sr-only">Level 2</span>')
    expect(draw((level) => `Ebene ${level}`)).toContain('Ebene 2')
  })
  it('places its cards from the side where a line starts, lines and scale with them', () => {
    const html = renderToString(<HierarchyCanvas items={items} orientation="horizontal" scale={2} renderItem={(id) => id} />)
    expect(html).toContain('inset-inline-start:24px')
    expect(html).not.toMatch(/[;"]left:/)
    expect(html).toContain('rtl:-scale-x-100')
    expect(html).toContain('rtl:origin-top-right')
  })
  it('accepts empty forests and rejects invalid scale', () => {
    expect(renderToString(<HierarchyCanvas items={[]} orientation="vertical" renderItem={() => null} />)).not.toContain('<path ')
    for (const scale of [0, -1, Infinity, NaN]) {
      expect(() => renderToString(<HierarchyCanvas items={items} orientation="vertical" scale={scale} renderItem={() => null} />)).toThrow('scale')
    }
  })
})
