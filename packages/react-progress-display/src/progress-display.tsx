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
  progressRootVariants,
  progressLabelClass,
  progressCircleVariants,
  progressCircleTrackClass,
  progressCircleFillClass,
  type StatCardData,
  type BadgeData,
} from '@refraction-ui/progress-display'
import { cn } from '@refraction-ui/shared'

/* ------------------------------------------------------------------ */
/*  StatsGrid                                                          */
/* ------------------------------------------------------------------ */

/** A figure. Its icon is text or an element. */
export interface StatsGridItem extends Omit<StatCardData, 'icon'> {
  icon?: React.ReactNode
}

export interface StatsGridProps extends React.HTMLAttributes<HTMLDivElement> {
  stats: StatsGridItem[]
  /** @deprecated It is never drawn. Use `BadgeDisplay`. */
  badges?: BadgeDisplayItem[]
  /** The most that stand in a row; fewer do where a card would get too narrow. Defaults to 3. */
  columns?: 2 | 3 | 4
}

export const StatsGrid = React.forwardRef<HTMLDivElement, StatsGridProps>(
  function StatsGrid({ stats, badges: _badges, columns = 3, className, ...props }, ref) {
    const { ariaProps } = createProgressDisplay({ stats: [], badges: [] })

    return (
      <div
        ref={ref}
        className={cn(statsGridVariants({ columns: `${columns}` }), className)}
        {...ariaProps}
        {...props}
      >
        {stats.map((stat) => (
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
  /** Defaults to 100. */
  max?: number
  /** Defaults to `'md'`. */
  size?: 'sm' | 'md' | 'lg'
  /** A bar or a circle. Defaults to `'linear'`. */
  type?: 'linear' | 'circular'
  /**
   * What it is the progress of: above a bar, below a circle, and what a screen
   * reader calls it. Without one, give it an `aria-label`.
   */
  label?: React.ReactNode
}

export const ProgressBar = React.forwardRef<HTMLDivElement, ProgressBarProps>(
  function ProgressBar({ value, max, size, type = 'linear', label, className, ...props }, ref) {
    const labelId = React.useId()
    const { percent, circle, ariaProps } = createProgressBar({ value, max })
    const fill = <div className={progressBarFillClass} style={{ width: `${percent}%` }} />

    if (type === 'linear' && label == null) {
      return (
        <div ref={ref} className={cn(progressBarVariants({ size }), className)} {...ariaProps} {...props}>
          {fill}
        </div>
      )
    }

    const words = typeof label === 'string'
    const text = label != null && (
      <span id={words ? undefined : labelId} className={progressLabelClass}>
        {label}
      </span>
    )

    return (
      <div
        ref={ref}
        className={cn(progressRootVariants({ type }), className)}
        aria-label={words ? label : undefined}
        aria-labelledby={text && !words && !props['aria-label'] ? labelId : undefined}
        {...ariaProps}
        {...props}
      >
        {type === 'linear' ? (
          <>
            {text}
            <div className={progressBarVariants({ size })}>{fill}</div>
          </>
        ) : (
          <>
            <svg className={progressCircleVariants({ size })} aria-hidden="true" focusable="false">
              <circle cx="50%" cy="50%" className={progressCircleTrackClass} />
              <circle cx="50%" cy="50%" pathLength={100} className={progressCircleFillClass} {...circle} />
            </svg>
            {text}
          </>
        )}
      </div>
    )
  },
)

/* ------------------------------------------------------------------ */
/*  BadgeDisplay                                                       */
/* ------------------------------------------------------------------ */

/** A badge. Its icon is text or an element. */
export interface BadgeDisplayItem extends Omit<BadgeData, 'icon'> {
  icon: React.ReactNode
}

export interface BadgeDisplayProps extends React.HTMLAttributes<HTMLDivElement> {
  badges: BadgeDisplayItem[]
  /** The most that stand in a row; fewer do where a badge would get too narrow. Defaults to 4. */
  columns?: 3 | 4 | 5
  /** The word under a badge still to be earned. Defaults to `'Locked'`. */
  lockedLabel?: string
}

export const BadgeDisplay = React.forwardRef<HTMLDivElement, BadgeDisplayProps>(
  function BadgeDisplay({ badges, columns = 4, lockedLabel = 'Locked', className, ...props }, ref) {
    const { getBadgeAriaProps } = createProgressDisplay({ stats: [], badges: [], lockedLabel })

    return (
      <div
        ref={ref}
        className={cn(badgeGridVariants({ columns: `${columns}` }), className)}
        role="list"
        {...props}
      >
        {badges.map((badge) => {
          const state = badge.isUnlocked ? 'unlocked' : 'locked'
          return (
            <div
              key={badge.name}
              className={badgeItemVariants({ state })}
              role="listitem"
              {...getBadgeAriaProps(badge)}
            >
              <span className={badgeIconVariants({ state })} aria-hidden="true">
                {badge.icon}
              </span>
              <span className={badgeNameClass}>{badge.name}</span>
              {!badge.isUnlocked && <span className={badgeStatusClass}>{lockedLabel}</span>}
            </div>
          )
        })}
      </div>
    )
  },
)
