import { describe, it, expect } from 'vitest'
import { createBottomNav } from '../src/bottom-nav.js'
import { bottomNavCountVariants, bottomNavVariants, bottomNavTabVariants } from '../src/bottom-nav.styles.js'
import * as exported from '../src/bottom-nav.styles.js'

describe('createBottomNav', () => {
  it('provides navigation ARIA', () => {
    const api = createBottomNav()
    expect(api.ariaProps.role).toBe('navigation')
  })

  it('detects active tab', () => {
    const api = createBottomNav({ currentPath: '/search' })
    expect(api.isActive('/search')).toBe(true)
    expect(api.isActive('/home')).toBe(false)
  })

  it('returns aria-current for active tab', () => {
    const api = createBottomNav({ currentPath: '/search' })
    expect(api.tabAriaProps('/search')).toEqual({ 'aria-current': 'page' })
    expect(api.tabAriaProps('/other')).toEqual({})
  })
})

describe('bottomNavVariants', () => {
  it('is hidden on desktop', () => {
    expect(bottomNavVariants()).toContain('md:hidden')
  })

  it('is fixed at bottom', () => {
    expect(bottomNavVariants()).toContain('fixed')
    expect(bottomNavVariants()).toContain('bottom-0')
  })
})

// ── Additional tests ──

describe('createBottomNav - path matching', () => {
  it('multiple tabs: only the matching one is active', () => {
    const api = createBottomNav({ currentPath: '/search' })
    expect(api.isActive('/search')).toBe(true)
    expect(api.isActive('/home')).toBe(false)
    expect(api.isActive('/profile')).toBe(false)
    expect(api.isActive('/settings')).toBe(false)
  })

  it('root "/" only matches exact "/"', () => {
    const api = createBottomNav({ currentPath: '/' })
    expect(api.isActive('/')).toBe(true)
    expect(api.isActive('/home')).toBe(false)
    expect(api.isActive('/search')).toBe(false)
  })

  it('"/" is not active when currentPath is a nested path', () => {
    const api = createBottomNav({ currentPath: '/home' })
    expect(api.isActive('/')).toBe(false)
  })

  it('prefix matching works for nested paths', () => {
    const api = createBottomNav({ currentPath: '/search/results' })
    expect(api.isActive('/search')).toBe(true)
  })

  it('marks nothing without a current path', () => {
    expect(createBottomNav({}).isActive('/')).toBe(false)
  })

  it('tabAriaProps returns empty for all non-active tabs', () => {
    const api = createBottomNav({ currentPath: '/search' })
    expect(api.tabAriaProps('/home')).toEqual({})
    expect(api.tabAriaProps('/profile')).toEqual({})
    expect(api.tabAriaProps('/')).toEqual({})
  })

  it('provides aria-label in ariaProps', () => {
    const api = createBottomNav()
    expect(api.ariaProps['aria-label']).toBe('Main navigation')
  })

  it('tabs prop is accepted without affecting isActive', () => {
    const api = createBottomNav({
      tabs: [
        { label: 'Home', href: '/' },
        { label: 'Search', href: '/search' },
      ],
      currentPath: '/search',
    })
    expect(api.isActive('/search')).toBe(true)
    expect(api.isActive('/')).toBe(false)
  })
})

describe('bottomNavVariants - additional', () => {
  it('includes left-0 and right-0 for full width', () => {
    const classes = bottomNavVariants()
    expect(classes).toContain('left-0')
    expect(classes).toContain('right-0')
  })

  it('includes border-t', () => {
    expect(bottomNavVariants()).toContain('border-t')
  })

  it('includes bg-background', () => {
    expect(bottomNavVariants()).toContain('bg-[var(--rfr-bottom-nav-bg,hsl(var(--background)))]')
  })

  it('includes z-40 for stacking', () => {
    expect(bottomNavVariants()).toContain('z-40')
  })
})

describe('bottomNavTabVariants', () => {
  it('active tab has text-foreground', () => {
    expect(bottomNavTabVariants({ active: 'true' })).toContain('text-[color:var(--rfr-nav-fg-current,hsl(var(--accent-foreground)))]')
  })

  it('inactive tab has text-muted-foreground', () => {
    expect(bottomNavTabVariants({ active: 'false' })).toContain('text-[color:var(--rfr-nav-fg,hsl(var(--muted-foreground)))]')
  })

  it('default is inactive', () => {
    expect(bottomNavTabVariants()).toContain('text-[color:var(--rfr-nav-fg,hsl(var(--muted-foreground)))]')
  })

  it('base includes flex and items-center', () => {
    const classes = bottomNavTabVariants()
    expect(classes).toContain('flex')
    expect(classes).toContain('items-center')
  })

  it('base includes flex-col for vertical layout', () => {
    expect(bottomNavTabVariants()).toContain('flex-col')
  })

  it('includes transition-colors', () => {
    expect(bottomNavTabVariants()).toContain('transition-[color,background-color]')
  })

  it('includes text-xs for small text', () => {
    expect(bottomNavTabVariants()).toContain('text-[length:var(--rfr-bottom-nav-font-size,var(--font-size-xs,0.75rem))]')
  })
})

describe('bottomNavTokens', () => {
  it('reads every custom property it declares, with the fallback it declares', () => {
    const classes = [
      ...Object.values(exported).filter((value) => typeof value === 'string'),
      bottomNavVariants(),
      ...(['true', 'false'] as const).map((active) => bottomNavTabVariants({ active })),
    ].join(' ')
    for (const { variable, fallback } of Object.values(exported.bottomNavTokens.tokens)) {
      // A class writes a space of the value as an underscore.
      expect(classes).toContain(`var(${variable},${fallback.replaceAll(' ', '_')})`)
    }
  })
})

describe('the count of a tab', () => {
  const inbox = { label: 'Inbox', href: '/inbox', count: 3 }

  it('is part of its name', () => {
    const api = createBottomNav({ currentPath: '/inbox/today' })
    expect(api.countText(inbox)).toBe('3')
    expect(api.tabAttributes(inbox)).toEqual({
      'data-state': 'active',
      'aria-current': 'page',
      'aria-label': 'Inbox, 3 unread',
    })
  })

  it('can be said in other words, and stops at 99+', () => {
    const api = createBottomNav()
    const tab = { ...inbox, count: 120, countLabel: (_: number, display: string) => `${display} neue` }
    expect(api.countText(tab)).toBe('99+')
    expect(api.tabAttributes(tab)['aria-label']).toBe('Inbox, 99+ neue')
  })

  it('is not there at zero, where the words of the tab are its name', () => {
    const api = createBottomNav()
    expect(api.countText({ count: 0 })).toBeNull()
    expect(api.tabAttributes({ ...inbox, count: 0 })).toEqual({ 'data-state': 'inactive' })
  })

  it('lies on the corner of the icon, which holds it, or stands in the place of one', () => {
    expect(bottomNavCountVariants()).toContain('absolute')
    expect(exported.bottomNavIconClass.split(' ')).toContain('relative')
    expect(bottomNavCountVariants({ icon: 'false' })).not.toContain('absolute')
  })
})

describe('the position of the bar', () => {
  it('is over the end of the screen, or in its place on the page', () => {
    expect(bottomNavVariants().split(' ')).toContain('fixed')
    const inPlace = bottomNavVariants({ position: 'static' }).split(' ')
    expect(inPlace).not.toContain('fixed')
    expect(inPlace).not.toContain('bottom-0')
  })

  it('is left to an AppShell around it, in React and in Astro', () => {
    const classes = bottomNavVariants().split(' ')
    for (const marker of ['data-shell-mobile-nav', 'data-rfr-shell-mobile-nav']) {
      expect(classes).toContain(`[[${marker}]_&]:static`)
      expect(classes).toContain(`[[${marker}]_&]:block`)
    }
  })
})

describe('bottomNavVariants by position', () => {
  it('hides only the fixed bar in a wide window', () => {
    expect(bottomNavVariants({ position: 'fixed' }).split(' ')).toContain('md:hidden')
    expect(bottomNavVariants({ position: 'static' }).split(' ')).not.toContain('md:hidden')
  })
})
