import * as React from 'react'
import {
  createProgressDisplay,
  createProgressBar,
  statCardColor,
  statsGridVariants,
  statCardVariants,
  statCardIconClass,
  statCardValueClass,
  statCardLabelClass,
  badgeGridVariants,
  badgeItemVariants,
  badgeIconVariants,
  badgeNameClass,
  badgeStatusClass,
  progressBarVariants,
  progressBarFillClass,
  type StatCardData,
  type BadgeData,
} from '@refraction-ui/progress-display'
import { cn } from '@refraction-ui/shared'

/* ------------------------------------------------------------------ */
/*  StatsGrid                                                          */
/* ------------------------------------------------------------------ */

export interface StatsGridProps extends React.HTMLAttributes<HTMLDivElement> {
  stats: StatCardData[]
  badges?: BadgeData[]
}

export const StatsGrid = React.forwardRef<HTMLDivElement, StatsGridProps>(
  function StatsGrid({ stats, badges = [], className, ...props }, ref) {
    const api = createProgressDisplay({ stats, badges })

    return (
      <div
        ref={ref}
        className={cn(statsGridVariants(), className)}
        {...api.ariaProps}
        {...props}
      >
        {api.stats.map((stat) => (
          <div
            key={stat.label}
            className={statCardVariants({ color: statCardColor(stat.color) })}
          >
            {stat.icon && (
              <span className={statCardIconClass} aria-hidden="true">
                {stat.icon}
              </span>
            )}
            <div className={statCardValueClass}>{stat.value}</div>
            <div className={statCardLabelClass}>{stat.label}</div>
          </div>
        ))}
      </div>
    )
  },
)

/* ------------------------------------------------------------------ */
/*  ProgressBar                                                        */
/* ------------------------------------------------------------------ */

export interface ProgressBarProps extends React.HTMLAttributes<HTMLDivElement> {
  value: number
  max?: number
  size?: 'sm' | 'md' | 'lg'
}

export const ProgressBar = React.forwardRef<HTMLDivElement, ProgressBarProps>(
  function ProgressBar({ value, max, size, className, ...props }, ref) {
    const { percent, ariaProps } = createProgressBar({ value, max })

    return (
      <div
        ref={ref}
        className={cn(progressBarVariants({ size }), className)}
        {...ariaProps}
        {...props}
      >
        <div className={progressBarFillClass} style={{ width: `${percent}%` }} />
      </div>
    )
  },
)

/* ------------------------------------------------------------------ */
/*  BadgeDisplay                                                       */
/* ------------------------------------------------------------------ */

export interface BadgeDisplayProps extends React.HTMLAttributes<HTMLDivElement> {
  badges: BadgeData[]
}

export const BadgeDisplay = React.forwardRef<HTMLDivElement, BadgeDisplayProps>(
  function BadgeDisplay({ badges, className, ...props }, ref) {
    const api = createProgressDisplay({ stats: [], badges })

    return (
      <div
        ref={ref}
        className={cn(badgeGridVariants(), className)}
        role="list"
        {...props}
      >
        {api.badges.map((badge) => {
          const state = badge.isUnlocked ? 'unlocked' : 'locked'
          return (
            <div
              key={badge.name}
              className={badgeItemVariants({ state })}
              role="listitem"
              {...api.getBadgeAriaProps(badge)}
            >
              <span className={badgeIconVariants({ state })} aria-hidden="true">
                {badge.icon}
              </span>
              <span className={badgeNameClass}>{badge.name}</span>
              {!badge.isUnlocked && <span className={badgeStatusClass}>Locked</span>}
            </div>
          )
        })}
      </div>
    )
  },
)
