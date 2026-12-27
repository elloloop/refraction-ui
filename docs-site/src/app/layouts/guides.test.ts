import { describe, expect, it } from 'vitest'
import { components } from '../components/catalog'
import { componentLink, families, guides, layouts, placeOf, rules, screenHrefOf, searchGuides } from './guides'

describe('guides', () => {
  it('has every guide once, the layouts before the rules', () => {
    const ids = guides.map(({ id }) => id)
    expect(new Set(ids).size).toBe(ids.length)
    expect(guides).toEqual([...layouts, ...rules])
    expect(layouts.every(({ kind, states }) => kind === 'layout' && states.includes('ready'))).toBe(true)
    expect(rules.every(({ kind }) => kind === 'rule')).toBe(true)
  })

  it('leads from the first guide to the last', () => {
    expect(placeOf(guides[0].id)!.previous).toBeUndefined()
    expect(placeOf(guides[0].id)!.next).toBe(guides[1])
    expect(placeOf(guides.at(-1)!.id)!.next).toBeUndefined()
    expect(placeOf(rules[0].id)!.family).toBeUndefined()
    expect(placeOf(layouts[0].id)!.family).toBe(families[0])
    expect(placeOf('nothing')).toBeUndefined()
  })

  it('fills the rows of the widest gallery', () => {
    const cells = { plain: 1, phone: 1, wide: 2, lead: 4 }
    for (const family of families) {
      const taken = family.layouts.reduce((sum, { size }) => sum + cells[size], 0)
      expect([family.id, taken % 3]).toEqual([family.id, 0])
    }
  })

  it('asks for a state in the address only when it is not the usual one', () => {
    expect(screenHrefOf({ id: 'board' })).toBe('/layouts/board/view/')
    expect(screenHrefOf({ id: 'board' }, 'empty')).toBe('/layouts/board/view/?state=empty')
  })
})

describe('componentLink', () => {
  it.each([
    ['date-picker', '/components/date-picker/'],
    ['DatePicker', '/components/date-picker/'],
    ['sidebar', '/components/sidebar-component/'],
  ])('finds the page of %s', (name, href) => expect(componentLink(name)?.href).toBe(href))

  it('knows no page for a word of the code', () => {
    expect(componentLink('aria-invalid')).toBeUndefined()
    expect(componentLink('RefractionDataTable')).toBeUndefined()
  })

  it('leads to pages that are there', () => {
    const slugs = new Set(components.map(({ slug }) => `/components/${slug}/`))
    for (const guide of guides) {
      for (const link of guide.components.map(componentLink)) if (link) expect(slugs).toContain(link.href)
    }
  })
})

describe('searchGuides', () => {
  it('puts a title before another word for it, and that before the summary', () => {
    expect(searchGuides('dashboard')[0].id).toBe('dashboard')
    expect(searchGuides('kpi').map(({ id }) => id)).toContain('dashboard')
  })

  it('finds nothing for nothing', () => {
    expect(searchGuides('  ')).toEqual([])
    expect(searchGuides('xyzzy')).toEqual([])
  })
})
