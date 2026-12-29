import { describe, it, expect } from 'vitest'
import { createProgressBar, createProgressDisplay, statCardColor } from '../src/progress-display.js'
import {
  statsGridVariants,
  statCardVariants,
  badgeGridVariants,
  badgeItemVariants,
  progressBarVariants,
  progressBarFillClass,
  progressCircleFillClass,
  progressCircleTrackClass,
  progressCircleVariants,
  progressLabelClass,
  progressRootVariants,
  progressDisplayTokens,
  statCardIconClass,
  statCardLabelClass,
  statCardValueClass,
  badgeIconVariants,
  badgeNameClass,
  badgeStatusClass,
} from '../src/progress-display.styles.js'

describe('createProgressDisplay', () => {
  const sampleStats = [
    { label: 'Score', value: 95 },
    { label: 'Streak', value: 7, icon: 'fire', color: 'warning' },
    { label: 'Rank', value: 12 },
  ]

  const sampleBadges = [
    { name: 'First Win', description: 'Win your first game', icon: 'trophy', isUnlocked: true, unlockedAt: '2024-01-01' },
    { name: 'Perfectionist', description: 'Get a perfect score', icon: 'star', isUnlocked: false },
  ]

  it('returns the provided stats', () => {
    const api = createProgressDisplay({ stats: sampleStats, badges: [] })
    expect(api.stats).toEqual(sampleStats)
    expect(api.stats).toHaveLength(3)
  })

  it('returns the provided badges', () => {
    const api = createProgressDisplay({ stats: [], badges: sampleBadges })
    expect(api.badges).toEqual(sampleBadges)
    expect(api.badges).toHaveLength(2)
  })

  it('provides aria props for stats region', () => {
    const api = createProgressDisplay({ stats: sampleStats, badges: sampleBadges })
    expect(api.ariaProps.role).toBe('region')
    expect(api.ariaProps['aria-label']).toBe('Progress statistics')
  })

  it('returns badge aria props for unlocked badge', () => {
    const api = createProgressDisplay({ stats: [], badges: sampleBadges })
    const badgeAria = api.getBadgeAriaProps(sampleBadges[0])
    expect(badgeAria['aria-label']).toBe('First Win: Win your first game')
  })

  it('returns badge aria props for locked badge with locked indicator', () => {
    const api = createProgressDisplay({ stats: [], badges: sampleBadges })
    const badgeAria = api.getBadgeAriaProps(sampleBadges[1])
    expect(badgeAria['aria-label']).toBe('Perfectionist: Get a perfect score (locked)')
  })

  it('handles empty stats and badges', () => {
    const api = createProgressDisplay({ stats: [], badges: [] })
    expect(api.stats).toEqual([])
    expect(api.badges).toEqual([])
  })

  it('preserves stat card data including optional fields', () => {
    const api = createProgressDisplay({ stats: sampleStats, badges: [] })
    expect(api.stats[1].icon).toBe('fire')
    expect(api.stats[1].color).toBe('warning')
    expect(api.stats[0].icon).toBeUndefined()
  })
})

describe('progress-display styles', () => {
  it('statsGridVariants returns grid classes', () => {
    const classes = statsGridVariants()
    expect(classes).toContain('grid')
    expect(classes).toContain('--rfr-progress-display-gap')
  })

  it('statCardVariants returns default color classes', () => {
    const classes = statCardVariants()
    expect(classes).toContain('--rfr-progress-display-stat-bg')
    expect(classes).toContain('--rfr-progress-display-stat-radius')
  })

  it('statCardVariants returns success color classes', () => {
    const classes = statCardVariants({ color: 'success' })
    expect(classes).toContain('--rfr-progress-display-stat-success-bg')
  })

  it('badgeGridVariants returns grid classes', () => {
    const classes = badgeGridVariants()
    expect(classes).toContain('grid')
  })

  it('badgeItemVariants returns unlocked state classes', () => {
    const classes = badgeItemVariants({ state: 'unlocked' })
    expect(classes).toContain('--rfr-progress-display-badge-bg')
  })

  it('badgeItemVariants returns locked state classes', () => {
    expect(badgeItemVariants({ state: 'locked' })).toContain('--rfr-progress-display-badge-locked-bg')
    const classes = badgeIconVariants({ state: 'locked' })
    expect(classes).toContain('--rfr-progress-display-badge-locked-icon-opacity')
    expect(classes).toContain('grayscale')
    expect(badgeIconVariants({ state: 'unlocked' })).not.toContain('grayscale')
  })

  it('progressBarVariants returns default classes', () => {
    const classes = progressBarVariants()
    expect(classes).toContain('--rfr-progress-display-bar-radius')
    expect(classes).toContain('--rfr-progress-display-bar-height,')
  })

  it('progressBarVariants returns lg size', () => {
    const classes = progressBarVariants({ size: 'lg' })
    expect(classes).toContain('--rfr-progress-display-bar-height-lg')
  })
})

describe('statCardColor', () => {
  it('keeps the colours it knows and draws any other as default', () => {
    expect(statCardColor('success')).toBe('success')
    expect(statCardColor('tomato')).toBe('default')
    expect(statCardColor()).toBe('default')
  })
})

describe('getBadgeAriaProps', () => {
  it('names a badge without a description by its name alone', () => {
    const { getBadgeAriaProps } = createProgressDisplay({ stats: [], badges: [] })
    const badge = { name: 'Pioneer', icon: '*' }
    expect(getBadgeAriaProps({ ...badge, isUnlocked: true })['aria-label']).toBe('Pioneer')
    expect(getBadgeAriaProps({ ...badge, isUnlocked: false })['aria-label']).toBe('Pioneer (locked)')
  })
})

describe('createProgressBar', () => {
  it.each([
    [{ value: 30 }, 30, 30],
    [{ value: 3, max: 12 }, 25, 3],
    [{ value: 150 }, 100, 100],
    [{ value: -5 }, 0, 0],
    [{ value: Number.NaN }, 0, 0],
    [{ value: 0, max: 0 }, 0, 0],
  ])('%o fills %d%% and says %d', (options, percent, now) => {
    const bar = createProgressBar(options)
    expect(bar.percent).toBe(percent)
    expect(bar.ariaProps).toEqual({
      role: 'progressbar',
      'aria-valuenow': now,
      'aria-valuemin': 0,
      'aria-valuemax': options.max ?? 100,
    })
  })
})

describe('the circle of createProgressBar', () => {
  it('draws the part that is done, without a dot where nothing is', () => {
    expect(createProgressBar({ value: 45 }).circle).toEqual({ strokeDasharray: '45 100', strokeLinecap: 'round' })
    expect(createProgressBar({ value: 0 }).circle).toEqual({ strokeDasharray: '0 100', strokeLinecap: 'butt' })
  })

  it('closes only when all is done', () => {
    expect(createProgressBar({ value: 99 }).circle.strokeDasharray).toBe('96 100')
    expect(createProgressBar({ value: 100 }).circle.strokeDasharray).toBe('100 100')
  })
})

describe('progressDisplayTokens', () => {
  const classes = [
    statsGridVariants(),
    ...(['default', 'primary', 'success', 'warning', 'destructive'] as const).map((color) =>
      statCardVariants({ color }),
    ),
    statCardIconClass,
    statCardValueClass,
    statCardLabelClass,
    badgeGridVariants(),
    ...(['unlocked', 'locked'] as const).flatMap((state) => [
      badgeItemVariants({ state }),
      badgeIconVariants({ state }),
    ]),
    badgeNameClass,
    badgeStatusClass,
    ...(['sm', 'md', 'lg'] as const).map((size) => progressBarVariants({ size })),
    progressBarFillClass,
    ...(['linear', 'circular'] as const).map((type) => progressRootVariants({ type })),
    progressLabelClass,
    ...(['sm', 'md', 'lg'] as const).map((size) => progressCircleVariants({ size })),
    progressCircleTrackClass,
    progressCircleFillClass,
  ].join(' ')

  it.each(Object.entries(progressDisplayTokens.tokens))('%s is read with the fallback it declares', (_, token) => {
    expect(token.variable).toMatch(/^--rfr-progress-display-/)
    expect(token.description).toBeTruthy()
    expect(classes).toContain(`var(${token.variable},${token.fallback.replaceAll(' ', '_')})`)
  })
})

describe('a circle and its label', () => {
  it('centres a label of two lines', () => {
    expect(progressRootVariants({ type: 'circular' })).toContain('text-center')
  })
})
