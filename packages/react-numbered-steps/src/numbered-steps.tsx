import * as React from 'react'
import {
  createNumberedSteps,
  padOrdinal,
  stepColumns,
  fewerStepColumns,
  numberedStepsVariants,
  numberedStepsItemClass,
  numberedStepsOrdinalClass,
  numberedStepsTitleClass,
  numberedStepsBodyClass,
  type NumberedStepsTitleLevel,
} from '@refraction-ui/numbered-steps'
import { cn } from '@refraction-ui/shared'

export type { NumberedStepsTitleLevel }

/** A single step of the grid. */
export interface NumberedStepItem {
  /** The title below the number. */
  title: React.ReactNode
  /** The text below the title. */
  body: React.ReactNode
}

export interface NumberedStepsProps
  extends Omit<React.HTMLAttributes<HTMLDivElement>, 'color' | 'content'> {
  /** The step items to display (3–5 recommended). */
  items: NumberedStepItem[]
  /** Heading element of the titles, the level that fits the page outline. Left out, they are paragraphs. */
  as?: NumberedStepsTitleLevel
  /**
   * Override the number of grid columns. Defaults to clamping item count to
   * 2–5 via `stepColumns`. A narrow container gets fewer, and as even rows as
   * the items allow.
   */
  columns?: number
}

/**
 * NumberedSteps — a static how-it-works step grid.
 *
 * Renders a CSS grid of step cards, each with a zero-padded ordinal badge
 * (01, 02…), a title, and body copy. Not a stateful stepper — use the `Steps`
 * component for that. Exposes `role="list"` semantics with each card as
 * `role="listitem"`.
 */
export const NumberedSteps = React.forwardRef<
  HTMLDivElement,
  NumberedStepsProps
>(function NumberedSteps({ items, as, columns, className, style, ...props }, ref) {
  const Title = as ?? 'p'
  const cols = columns ?? stepColumns(items.length)
  const { ariaProps, dataAttributes } = createNumberedSteps()

  return (
    <div
      ref={ref}
      className={cn(numberedStepsVariants(), className)}
      style={
        {
          '--numbered-steps-columns': cols,
          '--numbered-steps-fewer-columns': fewerStepColumns(items.length, cols),
          ...style,
        } as React.CSSProperties
      }
      {...ariaProps}
      {...dataAttributes}
      {...props}
    >
      {items.map((item, index) => (
        <div key={index} role="listitem" className={numberedStepsItemClass}>
          <span className={numberedStepsOrdinalClass}>
            {padOrdinal(index + 1)}
          </span>
          <Title className={numberedStepsTitleClass}>{item.title}</Title>
          <p className={numberedStepsBodyClass}>{item.body}</p>
        </div>
      ))}
    </div>
  )
})
