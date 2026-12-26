import * as React from 'react'
import {
  createAudienceFeatureCard,
  audienceFeatureCardVariants,
  audienceFeatureCardKickerClass,
  audienceFeatureCardTitleClass,
  audienceFeatureCardBodyClass,
  audienceFeatureCardFooterClass,
} from '@refraction-ui/audience-feature-card'
import { cn, headingTag } from '@refraction-ui/shared'

export interface AudienceFeatureCardProps
  extends Omit<React.HTMLAttributes<HTMLDivElement>, 'title'> {
  /** Kicker text displayed above the title (e.g. "For teams"). */
  kicker?: React.ReactNode
  /** Main title — required. */
  title: React.ReactNode
  /** Level of the title as a heading, 1 to 6. Defaults to `3`. */
  headingLevel?: number
  /** Body copy. */
  body: React.ReactNode
  /** Footer slot — pushed to bottom of the card. */
  footer?: React.ReactNode
}

/**
 * AudienceFeatureCard — a marketing feature/audience card.
 *
 * Full-height flex-col layout so footers align across a row of cards.
 * Accepts kicker, title, body, and an optional footer slot.
 * It is a group named by its title, which is a heading.
 */
export const AudienceFeatureCard = React.forwardRef<
  HTMLDivElement,
  AudienceFeatureCardProps
>(function AudienceFeatureCard(
  { kicker, title, headingLevel = 3, body, footer, className, ...props },
  ref,
) {
  const titleId = React.useId()
  const Title = headingTag(headingLevel)
  const { ariaProps, dataAttributes } = createAudienceFeatureCard()

  return (
    <div
      ref={ref}
      className={cn(audienceFeatureCardVariants(), className)}
      aria-labelledby={props['aria-label'] ? undefined : titleId}
      {...ariaProps}
      {...dataAttributes}
      {...props}
    >
      {kicker != null && (
        <p className={audienceFeatureCardKickerClass}>{kicker}</p>
      )}
      <Title id={titleId} className={audienceFeatureCardTitleClass}>
        {title}
      </Title>
      <p className={audienceFeatureCardBodyClass}>{body}</p>
      {footer != null && (
        <div className={audienceFeatureCardFooterClass}>{footer}</div>
      )}
    </div>
  )
})
