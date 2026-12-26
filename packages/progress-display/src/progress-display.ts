import type { AccessibilityProps } from '@refraction-ui/shared'

const statCardColors = ['default', 'primary', 'success', 'warning', 'destructive'] as const

export type StatCardColor = (typeof statCardColors)[number]

export interface StatCardData {
  label: string
  /** The figure, or the words it is written in (`'$12.4k'`). */
  value: number | string
  icon?: string
  /** One of the `StatCardColor`s; any other is drawn as `default`. */
  color?: string
}

export interface BadgeData {
  name: string
  /** What the badge is for, read out after its name. */
  description?: string
  icon: string
  unlockedAt?: string
  isUnlocked: boolean
}

export interface ProgressDisplayProps {
  stats: StatCardData[]
  badges: BadgeData[]
  level?: number
  accuracy?: number
}

export interface ProgressDisplayAPI {
  /** The computed stats array */
  stats: StatCardData[]
  /** The badges array */
  badges: BadgeData[]
  /** ARIA props for the stats region */
  ariaProps: Partial<AccessibilityProps>
  /** Get ARIA props for a specific badge */
  getBadgeAriaProps: (badge: BadgeData) => Partial<AccessibilityProps>
}

/** The look a stat card gets for `color`. */
export function statCardColor(color?: string): StatCardColor {
  return statCardColors.find((known) => known === color) ?? 'default'
}

export function createProgressDisplay(props: ProgressDisplayProps): ProgressDisplayAPI {
  const { stats, badges } = props

  const ariaProps: Partial<AccessibilityProps> = {
    role: 'region',
    'aria-label': 'Progress statistics',
  }

  function getBadgeAriaProps(badge: BadgeData): Partial<AccessibilityProps> {
    const label = badge.description ? `${badge.name}: ${badge.description}` : badge.name

    return {
      'aria-label': badge.isUnlocked ? label : `${label} (locked)`,
    }
  }

  return {
    stats,
    badges,
    ariaProps,
    getBadgeAriaProps,
  }
}

export interface ProgressBarOptions {
  value: number
  /** Defaults to 100. */
  max?: number
}

export interface ProgressBarAPI {
  /** How much of the bar is filled, 0 to 100. */
  percent: number
  /** ARIA props for the bar */
  ariaProps: {
    role: 'progressbar'
    'aria-valuenow': number
    'aria-valuemin': number
    'aria-valuemax': number
  }
}

export function createProgressBar({ value, max = 100 }: ProgressBarOptions): ProgressBarAPI {
  const now = Math.min(max, Math.max(0, value)) || 0

  return {
    percent: max > 0 ? (now / max) * 100 : 0,
    ariaProps: {
      role: 'progressbar',
      'aria-valuenow': now,
      'aria-valuemin': 0,
      'aria-valuemax': max,
    },
  }
}
