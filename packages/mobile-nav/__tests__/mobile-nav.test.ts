import { describe, it, expect, vi, beforeEach } from 'vitest'
import { resetIdCounter } from '@refraction-ui/shared'
import { createMobileNav, getNextMenuItemIndex } from '../src/mobile-nav.js'
import { mobileNavContentVariants, mobileNavTriggerVariants } from '../src/mobile-nav.styles.js'
import * as exported from '../src/mobile-nav.styles.js'

beforeEach(() => {
  resetIdCounter()
})

describe('createMobileNav', () => {
  it('defaults to closed state', () => {
    const api = createMobileNav()
    expect(api.state.open).toBe(false)
  })

  it('accepts open=true', () => {
    const api = createMobileNav({ open: true })
    expect(api.state.open).toBe(true)
  })

  it('triggerProps has correct aria attributes', () => {
    const api = createMobileNav()
    expect(api.triggerProps['aria-expanded']).toBe(false)
    expect(api.triggerProps['aria-controls']).toMatch(/content$/)
    expect(api.triggerProps['aria-label']).toBe('Toggle menu')
  })

  it('triggerProps aria-expanded reflects open state', () => {
    const api = createMobileNav({ open: true })
    expect(api.triggerProps['aria-expanded']).toBe(true)
  })

  it('contentProps has role=menu and data-state', () => {
    const api = createMobileNav()
    expect(api.contentProps.role).toBe('menu')
    expect(api.contentProps['data-state']).toBe('closed')
  })

  it('contentProps data-state is open when open', () => {
    const api = createMobileNav({ open: true })
    expect(api.contentProps['data-state']).toBe('open')
  })

  it('contentProps id matches triggerProps aria-controls', () => {
    const api = createMobileNav()
    expect(api.contentProps.id).toBe(api.triggerProps['aria-controls'])
  })

  it('toggle calls onOpenChange', () => {
    const handler = vi.fn()
    const api = createMobileNav({ open: false, onOpenChange: handler })
    api.toggle()
    expect(handler).toHaveBeenCalledWith(true)
  })

  it('open calls onOpenChange(true)', () => {
    const handler = vi.fn()
    const api = createMobileNav({ onOpenChange: handler })
    api.open()
    expect(handler).toHaveBeenCalledWith(true)
  })

  it('close calls onOpenChange(false)', () => {
    const handler = vi.fn()
    const api = createMobileNav({ open: true, onOpenChange: handler })
    api.close()
    expect(handler).toHaveBeenCalledWith(false)
  })

  it('Escape key handler calls close', () => {
    const handler = vi.fn()
    const api = createMobileNav({ open: true, onOpenChange: handler })
    const escapeHandler = api.keyboardHandlers['Escape']
    expect(escapeHandler).toBeDefined()
    escapeHandler!({ key: 'Escape' } as unknown as KeyboardEvent)
    expect(handler).toHaveBeenCalledWith(false)
  })
})

describe('mobileNavContentVariants', () => {
  it('returns open state classes', () => {
    const classes = mobileNavContentVariants({ state: 'open' })
    expect(classes).toContain('opacity-100')
  })

  it('returns closed state classes', () => {
    const classes = mobileNavContentVariants({ state: 'closed' })
    expect(classes).toContain('opacity-0')
    expect(classes).toContain('pointer-events-none')
  })
})

describe('getNextMenuItemIndex', () => {
  it('walks the items and wraps around at both ends', () => {
    expect(getNextMenuItemIndex(0, 'ArrowDown', 3)).toBe(1)
    expect(getNextMenuItemIndex(2, 'ArrowDown', 3)).toBe(0)
    expect(getNextMenuItemIndex(0, 'ArrowUp', 3)).toBe(2)
    expect(getNextMenuItemIndex(2, 'ArrowUp', 3)).toBe(1)
    expect(getNextMenuItemIndex(1, 'Home', 3)).toBe(0)
    expect(getNextMenuItemIndex(1, 'End', 3)).toBe(2)
  })

  it('enters the menu from the button above it', () => {
    expect(getNextMenuItemIndex(-1, 'ArrowDown', 3)).toBe(0)
    expect(getNextMenuItemIndex(-1, 'ArrowUp', 3)).toBe(2)
  })

  it('leaves every other key alone, and an empty menu', () => {
    expect(getNextMenuItemIndex(0, 'Tab', 3)).toBeNull()
    expect(getNextMenuItemIndex(-1, 'ArrowDown', 0)).toBeNull()
  })
})

describe('mobileNavTriggerVariants', () => {
  it('returns trigger classes', () => {
    const classes = mobileNavTriggerVariants()
    expect(classes).toContain('inline-flex')
  })
})

describe('mobileNavTokens', () => {
  it('reads every custom property it declares, with the fallback it declares', () => {
    const classes = [
      ...Object.values(exported).filter((value) => typeof value === 'string'),
      exported.mobileNavContentVariants({ state: 'open' }),
      exported.mobileNavTriggerVariants(),
      ...(['true', 'false'] as const).map((current) => exported.mobileNavLinkVariants({ current })),
    ].join(' ')
    for (const { variable, fallback } of Object.values(exported.mobileNavTokens.tokens)) {
      // A class writes a space of the value as an underscore.
      expect(classes).toContain(`var(${variable},${fallback.replaceAll(' ', '_')})`)
    }
  })
})

describe('mobileNavTokens', () => {
  it('reads every custom property it declares, with the fallback it declares', () => {
    const classes = [
      mobileNavContentVariants({ state: 'open' }),
      mobileNavTriggerVariants(),
      ...(['true', 'false'] as const).map((current) => exported.mobileNavLinkVariants({ current })),
    ].join(' ')
    for (const { variable, fallback } of Object.values(exported.mobileNavTokens.tokens)) {
      // A class writes a space of the value as an underscore.
      expect(classes).toContain(`var(${variable},${fallback.replaceAll(' ', '_')})`)
    }
  })
})
