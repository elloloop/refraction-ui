import * as React from 'react'
import {
  createPricingCard,
  pricingCardVariants,
  pricingCardHeadClass,
  pricingCardBadgeClass,
  pricingCardNameClass,
  pricingCardPriceRowClass,
  pricingCardPriceClass,
  pricingCardPeriodClass,
  pricingCardDescriptionClass,
  pricingCardFeatureListClass,
  pricingCardFeatureRowClass,
  pricingCardFeatureTickClass,
  pricingCardCtaRowClass,
  pricingCtaVariants,
  type PricingCtaVariant,
  type PricingCardNameLevel,
} from '@refraction-ui/pricing-card'
import { cn } from '@refraction-ui/shared'

export type { PricingCtaVariant, PricingCardNameLevel }

export interface PricingCardProps
  extends Omit<React.HTMLAttributes<HTMLDivElement>, 'content'> {
  /** Optional badge label shown beside the plan name (e.g. "Most popular"). */
  badge?: string
  /** Plan name (e.g. "Pro", "Starter"). */
  name: string
  /** Heading element of the name, the level that fits the page outline. Left out, it is a paragraph. */
  as?: PricingCardNameLevel
  /** Price string (e.g. "$29", "Free"). */
  price: string
  /** Billing period or qualifier (e.g. "/ month"). */
  period?: string
  /** Short marketing description. */
  description?: string
  /** List of included features to render as a checklist. */
  features: string[]
  /** CTA button/link label. Leave it out for a plan with nothing to press, such as the current one. */
  cta?: string
  /** Visual variant for the CTA. */
  ctaVariant?: PricingCtaVariant
  /** When provided, the CTA renders as an `<a>` tag. */
  ctaHref?: string
  /** Click handler for the CTA button (ignored when `ctaHref` is provided). */
  onCtaClick?: React.MouseEventHandler<HTMLButtonElement>
  /** Highlights the card with an outline in the primary colour. */
  featured?: boolean
}

/**
 * PricingCard — a self-contained pricing plan card.
 *
 * Renders an optional badge, the plan name, price + optional period, optional
 * description, a feature checklist, and an optional full-width CTA (anchor when
 * `ctaHref` is set, button otherwise). The `featured` prop outlines the
 * recommended plan in the primary colour. Logic and styles come from
 * the headless `@refraction-ui/pricing-card` core.
 */
export const PricingCard = React.forwardRef<HTMLDivElement, PricingCardProps>(
  function PricingCard(
    {
      badge,
      name,
      as,
      price,
      period,
      description,
      features,
      cta,
      ctaVariant = 'default',
      ctaHref,
      onCtaClick,
      featured = false,
      className,
      ...props
    },
    ref,
  ) {
    const { ariaProps, dataAttributes } = createPricingCard({ featured })
    const Name = as ?? 'p'

    return (
      <div
        ref={ref}
        aria-label={name}
        className={cn(pricingCardVariants({ featured: featured ? 'true' : 'false' }), className)}
        {...ariaProps}
        {...dataAttributes}
        {...props}
      >
        <div className={pricingCardHeadClass}>
          {badge != null && (
            <span className={pricingCardBadgeClass}>{badge}</span>
          )}
          <Name className={pricingCardNameClass}>{name}</Name>
        </div>

        <div className={pricingCardPriceRowClass}>
          <span className={pricingCardPriceClass}>{price}</span>
          {period != null && (
            <span className={pricingCardPeriodClass}>{period}</span>
          )}
        </div>

        {description != null && (
          <p className={`mt-2 ${pricingCardDescriptionClass}`}>{description}</p>
        )}

        {features.length > 0 && (
          <ul className={pricingCardFeatureListClass}>
            {features.map((feature, index) => (
              <li key={index} className={pricingCardFeatureRowClass}>
                <svg
                  className={pricingCardFeatureTickClass}
                  viewBox="0 0 16 16"
                  fill="none"
                  aria-hidden="true"
                >
                  <path
                    d="M3 8l3.5 3.5L13 4.5"
                    stroke="currentColor"
                    strokeWidth="1.75"
                    strokeLinecap="round"
                    strokeLinejoin="round"
                  />
                </svg>
                <span className="min-w-0">{feature}</span>
              </li>
            ))}
          </ul>
        )}

        {cta && (
          <div className={pricingCardCtaRowClass}>
            {ctaHref != null ? (
              <a
                href={ctaHref}
                className={pricingCtaVariants({ variant: ctaVariant })}
              >
                {cta}
              </a>
            ) : (
              <button
                type="button"
                className={pricingCtaVariants({ variant: ctaVariant })}
                onClick={onCtaClick}
              >
                {cta}
              </button>
            )}
          </div>
        )}
      </div>
    )
  },
)
