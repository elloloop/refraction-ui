import { describe, it, expect } from 'vitest'
import { createAvatar, getInitials } from '../src/avatar.js'
import {
  avatarVariants,
  avatarImageVariants,
  avatarFallbackVariants,
  avatarPresenceVariants,
  avatarTokens,
} from '../src/avatar.styles.js'

describe('getInitials', () => {
  it('returns single initial for one-word name', () => {
    expect(getInitials('Alice')).toBe('A')
  })

  it('returns two initials for two-word name', () => {
    expect(getInitials('John Doe')).toBe('JD')
  })

  it('returns first and last initial for multi-word name', () => {
    expect(getInitials('John Michael Doe')).toBe('JD')
  })

  it('uppercases initials', () => {
    expect(getInitials('john doe')).toBe('JD')
  })

  it('returns empty string for empty input', () => {
    expect(getInitials('')).toBe('')
  })

  it('handles extra whitespace', () => {
    expect(getInitials('  John   Doe  ')).toBe('JD')
  })

  it('handles single character', () => {
    expect(getInitials('A')).toBe('A')
  })

  it('keeps a character of several code units whole', () => {
    expect(getInitials('👩🏽‍🚀 Ada')).toBe('👩🏽‍🚀A')
    expect(getInitials('𝒜lice E\u0301douard')).toBe('𝒜E\u0301')
  })

  it('reads names in any script', () => {
    expect(getInitials('李雷')).toBe('李')
    expect(getInitials('анна каренина')).toBe('АК')
  })

  it('keeps initials that are given as such', () => {
    expect(getInitials('JD')).toBe('JD')
    expect(getInitials('Al')).toBe('A')
  })
})

describe('createAvatar', () => {
  it('has no role without alt (children stay exposed)', () => {
    expect(createAvatar().ariaProps.role).toBeUndefined()
  })

  it('returns role img with a label when alt is given', () => {
    const api = createAvatar({ alt: 'Ada' })
    expect(api.ariaProps.role).toBe('img')
    expect(api.ariaProps['aria-label']).toBe('Ada')
  })

  it('sets aria-label from alt', () => {
    const api = createAvatar({ alt: 'User avatar' })
    expect(api.ariaProps['aria-label']).toBe('User avatar')
  })

  it('does not set aria-label when alt is empty', () => {
    const api = createAvatar()
    expect(api.ariaProps['aria-label']).toBeUndefined()
  })

  it('defaults to md size', () => {
    const api = createAvatar()
    expect(api.state.size).toBe('md')
  })

  it('reflects provided size', () => {
    const api = createAvatar({ size: 'xl' })
    expect(api.state.size).toBe('xl')
  })

  it('hasSrc is true when src provided', () => {
    const api = createAvatar({ src: 'https://example.com/avatar.jpg' })
    expect(api.state.hasSrc).toBe(true)
  })

  it('hasSrc is false when no src', () => {
    const api = createAvatar()
    expect(api.state.hasSrc).toBe(false)
  })

  it('generates fallback text from fallback prop', () => {
    const api = createAvatar({ fallback: 'John Doe' })
    expect(api.fallbackText).toBe('JD')
  })

  it('generates fallback text from alt when no fallback', () => {
    const api = createAvatar({ alt: 'Alice Smith' })
    expect(api.fallbackText).toBe('AS')
  })

  it('prefers fallback over alt for initials', () => {
    const api = createAvatar({ alt: 'User Photo', fallback: 'Jane Doe' })
    expect(api.fallbackText).toBe('JD')
  })

  it('returns empty fallback text when no alt or fallback', () => {
    const api = createAvatar()
    expect(api.fallbackText).toBe('')
  })

  it('sets data-slot to avatar', () => {
    const api = createAvatar()
    expect(api.dataAttributes['data-slot']).toBe('avatar')
  })

  it('imageProps has correct alt and role', () => {
    const api = createAvatar({ alt: 'Test' })
    expect(api.imageProps.alt).toBe('Test')
    expect(api.imageProps.role).toBe('img')
  })
})

describe('createAvatar presence', () => {
  it('has no presence dot unless asked', () => {
    const api = createAvatar({ alt: 'Ada Lovelace' })
    expect(api.presence).toBeNull()
    expect(api.dataAttributes['data-presence']).toBeUndefined()
    expect(api.ariaProps['aria-label']).toBe('Ada Lovelace')
  })

  it('adds the status to a named avatar and hides the dot', () => {
    const api = createAvatar({ alt: 'Ada Lovelace', presence: 'away' })
    expect(api.ariaProps.role).toBe('img')
    expect(api.ariaProps['aria-label']).toBe('Ada Lovelace (Away)')
    expect(api.presence?.ariaProps).toEqual({ 'aria-hidden': 'true' })
  })

  it('names the dot itself when the avatar has no name', () => {
    const api = createAvatar({ presence: 'online' })
    expect(api.ariaProps.role).toBeUndefined()
    expect(api.presence?.ariaProps).toEqual({ role: 'img', 'aria-label': 'Online' })
  })

  it('words every status the way the presence indicator does', () => {
    const labels = (['online', 'offline', 'away', 'busy', 'dnd'] as const).map(
      (presence) => createAvatar({ presence }).presence?.label,
    )
    expect(labels).toEqual(['Online', 'Offline', 'Away', 'Busy', 'Do Not Disturb'])
  })

  it('takes the status words from presenceLabel', () => {
    const api = createAvatar({ alt: 'Ada', presence: 'away', presenceLabel: 'Absente' })
    expect(api.ariaProps['aria-label']).toBe('Ada (Absente)')
    expect(api.presence?.label).toBe('Absente')
  })

  it('falls back to the default words for an empty presenceLabel', () => {
    const api = createAvatar({ presence: 'busy', presenceLabel: '' })
    expect(api.presence?.ariaProps['aria-label']).toBe('Busy')
  })

  it('exposes the status as styling hooks on the root and the dot', () => {
    const api = createAvatar({ presence: 'dnd' })
    expect(api.dataAttributes['data-presence']).toBe('dnd')
    expect(api.presence?.status).toBe('dnd')
    expect(api.presence?.dataAttributes).toEqual({
      'data-slot': 'avatar-presence',
      'data-status': 'dnd',
    })
  })
})

describe('avatarVariants', () => {
  it('returns base classes', () => {
    const classes = avatarVariants()
    expect(classes).toContain('relative')
    expect(classes).toContain('rounded-[var(--rfr-avatar-radius,var(--avatar-radius,9999px))]')
  })

  it('does not clip, so a presence dot can sit over the edge', () => {
    expect(avatarVariants()).not.toContain('overflow-hidden')
  })

  it('xs size is 1.5rem', () => {
    expect(avatarVariants({ size: 'xs' })).toContain('size-[var(--rfr-avatar-size-xs,1.5rem)]')
  })

  it('sm size is 2rem', () => {
    expect(avatarVariants({ size: 'sm' })).toContain('size-[var(--rfr-avatar-size-sm,2rem)]')
  })

  it('md size is 2.5rem', () => {
    expect(avatarVariants({ size: 'md' })).toContain('size-[var(--rfr-avatar-size,2.5rem)]')
  })

  it('lg size is 3rem', () => {
    expect(avatarVariants({ size: 'lg' })).toContain('size-[var(--rfr-avatar-size-lg,3rem)]')
  })

  it('xl size is 4rem', () => {
    expect(avatarVariants({ size: 'xl' })).toContain('size-[var(--rfr-avatar-size-xl,4rem)]')
  })

  it('all 5 sizes produce different class strings', () => {
    const sizes = ['xs', 'sm', 'md', 'lg', 'xl'] as const
    const classSet = new Set(sizes.map((s) => avatarVariants({ size: s })))
    expect(classSet.size).toBe(5)
  })
})

describe('avatarImageVariants', () => {
  it('returns image classes', () => {
    const classes = avatarImageVariants()
    expect(classes).toContain('object-cover')
    expect(classes).toContain('aspect-square')
  })

  it('rounds itself and lies over the fallback, which shows while it loads', () => {
    const classes = avatarImageVariants()
    expect(classes).toContain('rounded-[inherit]')
    expect(classes).toContain('absolute')
    expect(classes).toContain('inset-0')
  })
})

describe('avatarFallbackVariants', () => {
  it('an icon is half as large as the avatar, unless it has a width of its own', () => {
    expect(avatarFallbackVariants()).toContain('[:where(&>svg:not([width]))]:size-1/2')
  })

  it('returns fallback base classes', () => {
    const classes = avatarFallbackVariants()
    expect(classes).toContain('flex')
    expect(classes).toContain('items-center')
    expect(classes).toContain('justify-center')
    expect(classes).toContain('bg-[var(--rfr-avatar-bg,hsl(var(--muted)))]')
  })

  it('md size uses the sm step of the type scale', () => {
    expect(avatarFallbackVariants({ size: 'md' })).toContain('text-[length:var(--rfr-avatar-font-size,var(--font-size-sm,0.875rem))]')
  })

  it('xl size uses the xl step of the type scale', () => {
    expect(avatarFallbackVariants({ size: 'xl' })).toContain('text-[length:var(--rfr-avatar-font-size-xl,var(--font-size-xl,1.25rem))]')
  })

  it('rounds and clips itself, as the root no longer does', () => {
    const classes = avatarFallbackVariants()
    expect(classes).toContain('rounded-[inherit]')
    expect(classes).toContain('overflow-hidden')
  })
})

describe('avatarPresenceVariants', () => {
  it('pins the dot to the bottom end corner with a ring', () => {
    const classes = avatarPresenceVariants()
    expect(classes).toContain('absolute')
    expect(classes).toContain('bottom-0')
    expect(classes).toContain('end-0')
    expect(classes).toContain('[box-shadow:0_0_0_var(--rfr-avatar-presence-border-width,2px)_var(--rfr-avatar-presence-border,hsl(var(--background)))]')
  })

  it('fills the dot with the presence colour for each status', () => {
    expect(avatarPresenceVariants({ status: 'online' })).toContain('bg-[var(--rfr-presence-indicator-online-bg,hsl(var(--success)))]')
    expect(avatarPresenceVariants({ status: 'away' })).toContain('bg-[var(--rfr-presence-indicator-away-bg,hsl(var(--warning)))]')
    expect(avatarPresenceVariants({ status: 'busy' })).toContain('bg-[var(--rfr-presence-indicator-busy-bg,hsl(var(--destructive-text,var(--destructive))))]')
    expect(avatarPresenceVariants({ status: 'dnd' })).toContain('bg-[var(--rfr-presence-indicator-dnd-bg,hsl(var(--destructive-text,var(--destructive))))]')
    expect(avatarPresenceVariants({ status: 'offline' })).toContain('bg-[var(--rfr-presence-indicator-offline-bg,hsl(var(--neutral)))]')
  })

  it('grows with the avatar', () => {
    expect(avatarPresenceVariants({ size: 'xs' })).toContain('size-[var(--rfr-avatar-presence-size-xs,0.4375rem)]')
    expect(avatarPresenceVariants({ size: 'md' })).toContain('size-[var(--rfr-avatar-presence-size,0.625rem)]')
    expect(avatarPresenceVariants({ size: 'xl' })).toContain('size-[var(--rfr-avatar-presence-size-xl,1rem)]')
  })

  it('sits just outside the corner of a square avatar', () => {
    const classes = avatarPresenceVariants({ shape: 'square' })
    expect(classes).toContain('-bottom-0.5')
    expect(classes).toContain('-end-0.5')
    expect(classes).not.toContain(' end-0')
  })
})

describe('avatarTokens', () => {
  it('every custom property is read, with the declared fallback', () => {
    const sizes = ['xs', 'sm', 'md', 'lg', 'xl'] as const
    const all = [
      avatarImageVariants(),
      avatarVariants({ shape: 'square' }),
      ...sizes.flatMap((size) => [
        avatarVariants({ size }),
        avatarFallbackVariants({ size }),
        avatarPresenceVariants({ size }),
      ]),
    ].join(' ')
    for (const { variable, fallback } of Object.values(avatarTokens.tokens)) {
      expect(all).toContain(`var(${variable},${fallback})`)
    }
  })
})
