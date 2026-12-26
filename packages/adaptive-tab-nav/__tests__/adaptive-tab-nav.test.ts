import { describe, it, expect } from 'vitest'
import {
  ADAPTIVE_TAB_NAV_DOCK_MEDIA_QUERY,
  activeTabNavIndex,
  adaptiveTabNavItemVariants,
  adaptiveTabNavVariants,
  createAdaptiveTabNav,
  duplicateTabNavIds,
} from '../src/index.js'
import * as exported from '../src/index.js'

const ITEMS = [
  { id: 'home', label: 'Home' },
  { id: 'inbox', label: 'Inbox' },
  { id: 'settings', label: 'Settings' },
] as const

const classes = (value: string) => value.split(/\s+/).filter(Boolean)
const DOCKED = '[@media(max-width:767px)]:'
const FILL_CURRENT = 'bg-[var(--rfr-nav-bg-current,hsl(var(--accent)))]'
const FONT_DOCKED = 'text-[length:var(--rfr-adaptive-tab-nav-font-size-docked,var(--font-size-xs,0.75rem))]'

describe('activeTabNavIndex', () => {
  it('finds the active tab by id', () => {
    expect(activeTabNavIndex(ITEMS, 'home')).toBe(0)
    expect(activeTabNavIndex(ITEMS, 'settings')).toBe(2)
  })

  it('lights no tab on a page outside every section, or for an unknown id', () => {
    expect(activeTabNavIndex(ITEMS, null)).toBe(-1)
    expect(activeTabNavIndex(ITEMS as readonly { id: string; label: string }[], 'missing')).toBe(-1)
    expect(activeTabNavIndex([], null)).toBe(-1)
  })
})

describe('duplicateTabNavIds', () => {
  it('reports each repeated id once, in first-seen order', () => {
    expect(duplicateTabNavIds(ITEMS)).toEqual([])
    expect(
      duplicateTabNavIds([
        { id: 'b', label: 'B' },
        { id: 'a', label: 'A' },
        { id: 'b', label: 'B again' },
        { id: 'a', label: 'A again' },
        { id: 'b', label: 'B third' },
      ]),
    ).toEqual(['b', 'a'])
  })
})

describe('createAdaptiveTabNav', () => {
  it('marks only the active tab as the current page', () => {
    const api = createAdaptiveTabNav(ITEMS, 'inbox')
    expect(api.activeIndex).toBe(1)
    expect(api.itemAttributes(1)).toEqual({
      'data-slot': 'adaptive-tab-nav-item',
      'data-tab': 'inbox',
      'data-state': 'active',
      'aria-current': 'page',
    })
    expect(api.itemAttributes(0)).toEqual({
      'data-slot': 'adaptive-tab-nav-item',
      'data-tab': 'home',
      'data-state': 'inactive',
    })
    expect('aria-current' in api.itemAttributes(2)).toBe(false)
  })

  it('marks none on a page outside every section', () => {
    const api = createAdaptiveTabNav(ITEMS, null)
    expect(api.activeIndex).toBe(-1)
    expect(ITEMS.map((_, index) => api.itemAttributes(index)['data-state'])).toEqual([
      'inactive',
      'inactive',
      'inactive',
    ])
  })

  it('exposes repeated ids', () => {
    expect(createAdaptiveTabNav([...ITEMS, { id: 'home', label: 'Home' }], 'home').duplicateIds).toEqual([
      'home',
    ])
  })
})

describe('adaptiveTabNavVariants', () => {
  it('docks only through the query it exports', () => {
    expect(ADAPTIVE_TAB_NAV_DOCK_MEDIA_QUERY).toBe('(max-width: 767px)')
    const variant = `[@media${ADAPTIVE_TAB_NAV_DOCK_MEDIA_QUERY.replace(/\s/g, '')}]:`
    expect(variant).toBe(DOCKED)
    const all = [...classes(adaptiveTabNavVariants()), ...classes(adaptiveTabNavItemVariants({ active: 'true' }))]
    for (const value of all.filter((c) => c.startsWith('[@media'))) expect(value.startsWith(DOCKED)).toBe(true)
  })

  it('pins the nav to the bottom only when docked', () => {
    const nav = classes(adaptiveTabNavVariants())
    for (const rule of ['fixed', 'inset-x-0', 'bottom-0', 'z-40', 'border-t', 'bg-[var(--rfr-adaptive-tab-nav-bg,hsl(var(--card)))]']) {
      expect(nav).toContain(`${DOCKED}${rule}`)
      expect(nav).not.toContain(rule)
    }
    expect(nav).toContain('flex')
  })

  it('keeps the docked bar clear of a phone’s home indicator', () => {
    expect(classes(adaptiveTabNavVariants())).toContain(
      `${DOCKED}pb-[max(0.75rem,env(safe-area-inset-bottom))]`,
    )
  })

  it('shrinks in a crowded bar instead of widening the page', () => {
    // A flex item does not shrink below its content without this, and the
    // labels (which truncate) would push the bar past the viewport.
    expect(classes(adaptiveTabNavVariants())).toContain('min-w-0')
    const item = classes(adaptiveTabNavItemVariants())
    expect(item).toContain('min-w-0')
  })

  it('appends the caller’s classes', () => {
    expect(adaptiveTabNavVariants({ className: 'my-nav' })).toMatch(/ my-nav$/)
  })
})

describe('adaptiveTabNavItemVariants', () => {
  it('never draws a tab below the touch target, which a surface can raise', () => {
    expect(classes(adaptiveTabNavItemVariants())).toContain('min-h-[var(--rfr-tab-nav-target,2.75rem)]')
  })

  it('shares the docked bar’s width and stacks icon over label when docked', () => {
    const item = classes(adaptiveTabNavItemVariants())
    for (const rule of ['flex-1', 'flex-col', FONT_DOCKED]) expect(item).toContain(`${DOCKED}${rule}`)
  })

  it('lights only the active tab, from theme tokens', () => {
    const active = classes(adaptiveTabNavItemVariants({ active: 'true' }))
    const idle = classes(adaptiveTabNavItemVariants({ active: 'false' }))
    expect(active).toEqual(expect.arrayContaining([FILL_CURRENT, 'text-[color:var(--rfr-nav-fg-current,hsl(var(--accent-foreground)))]']))
    expect(idle).not.toContain(FILL_CURRENT)
    expect(idle).toEqual(expect.arrayContaining(['text-[color:var(--rfr-nav-fg,hsl(var(--muted-foreground)))]', 'hover:bg-[var(--rfr-nav-bg-hover,hsl(var(--muted)))]']))
    expect(classes(adaptiveTabNavItemVariants())).toEqual(idle)
    // Colours come from tokens and sizes are in rem; px is left to lines, rings, corners and the breakpoint.
    const styling = `${active.join(' ')} ${adaptiveTabNavVariants()}`.replaceAll(DOCKED, '')
    expect(styling).not.toMatch(/#[0-9a-f]{3,8}\b|rgb\(|hsl\((?!var\()/i)
    const sizes = styling.split(/\s+/).filter((c) => !/^(rounded-|border-|focus-visible:\[outline)/.test(c))
    expect(sizes.join(' ')).not.toMatch(/\d+px/)
  })

  it('draws a focus ring for keyboard focus and respects reduced motion', () => {
    const item = classes(adaptiveTabNavItemVariants())
    expect(item).toEqual(
      expect.arrayContaining([
        'focus-visible:[outline:var(--rfr-nav-ring-width,2px)_solid_var(--rfr-nav-ring,hsl(var(--ring)))]',
        'motion-reduce:transition-none',
      ]),
    )
  })
})

describe('docked by the caller', () => {
  const variants = [
    ['the bar', adaptiveTabNavVariants],
    ['a tab', adaptiveTabNavItemVariants],
  ] as const
  const undocked = (list: string[]) => list.filter((name) => !name.startsWith(DOCKED))

  it.each(variants)('%s has in any window what it has below 768px', (_, look) => {
    const docked = classes(look({ docked: 'true' }))
    for (const name of classes(look()).filter((name) => name.startsWith(DOCKED))) {
      expect(docked).toContain(name.slice(DOCKED.length))
    }
    expect(docked.join(' ')).not.toContain('@media')
  })

  it.each(variants)('%s is a row in any window when it is not', (_, look) => {
    expect(classes(look({ docked: 'false' })).sort()).toEqual(undocked(classes(look())).sort())
  })

  it('draws one count, in the place for it', () => {
    const slot = exported.adaptiveTabNavCountSlotVariants
    const shown = (docked: 'true' | 'false', icon: 'true' | 'false') =>
      (['corner', 'inline'] as const).filter((placement) => !classes(slot({ placement, icon, docked })).includes('hidden'))
    expect(shown('true', 'true')).toEqual(['corner'])
    expect(shown('false', 'true')).toEqual(['inline'])
    expect(classes(slot({ placement: 'inline', icon: 'false', docked: 'true' }))).toContain('[&>*]:order-first')
  })
})

describe('adaptiveTabNavTokens', () => {
  it('reads every custom property it declares, with the fallback it declares', () => {
    const classes = [
      ...Object.values(exported).filter((value) => typeof value === 'string'),
      adaptiveTabNavVariants(),
      ...(['true', 'false'] as const).map((active) => adaptiveTabNavItemVariants({ active })),
    ].join(' ')
    for (const { variable, fallback } of Object.values(exported.adaptiveTabNavTokens.tokens)) {
      // A class writes a space of the value as an underscore.
      expect(classes).toContain(`var(${variable},${fallback.replaceAll(' ', '_')})`)
    }
  })
})

describe('the count of a tab', () => {
  const items = [
    { id: 'home', label: 'Home' },
    { id: 'inbox', label: 'Inbox', count: 120 },
    { id: 'files', label: 'Files', count: 0 },
  ]

  it('is part of the name of its tab, and of no other', () => {
    const api = createAdaptiveTabNav(items, 'home')
    expect([0, 1, 2].map(api.countText)).toEqual([null, '99+', null])
    expect(api.itemAttributes(1)['aria-label']).toBe('Inbox, 99+ unread')
    expect(api.itemAttributes(0)).not.toHaveProperty('aria-label')
    expect(api.itemAttributes(2)).not.toHaveProperty('aria-label')
  })

  it('can be said in other words', () => {
    const api = createAdaptiveTabNav([{ ...items[1], countLabel: (count) => `${count} neue` }], null)
    expect(api.itemAttributes(0)['aria-label']).toBe('Inbox, 120 neue')
  })

  it('shows once: after the name in a top bar, on the icon when docked', () => {
    const slot = exported.adaptiveTabNavCountSlotVariants
    expect(classes(slot({ placement: 'corner' }))).toEqual(['hidden', `${DOCKED}contents`])
    expect(classes(slot({ placement: 'inline' }))).toContain(`${DOCKED}hidden`)
    expect(classes(slot({ placement: 'inline', icon: 'false' }))).not.toContain(`${DOCKED}hidden`)
  })
})
