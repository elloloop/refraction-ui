import type { CSSProperties } from 'react'
import { PricingCard } from '@refraction-ui/react-pricing-card'

const small = {
  '--rfr-pricing-card-padding': '1.25rem',
  '--rfr-pricing-card-gap': '0.875rem',
  '--rfr-pricing-card-price-font-size': '2rem',
} as CSSProperties

/** What the components page shows for PricingCard: two plans side by side, or the best one alone. */
export default function Preview() {
  return (
    <div className="grid w-full items-center gap-4 @md:grid-cols-[1fr_1.12fr]" style={small}>
      <PricingCard
        name="Starter"
        price="$0"
        period="/ month"
        description="For trying it out."
        features={['3 projects', '1 GB of files', 'Help from the community']}
        cta="Start for free"
        ctaVariant="outline"
        ctaHref="#pricing-card"
        className="stage-lift hidden @md:flex"
      />
      <PricingCard
        badge="Most popular"
        name="Pro"
        price="$29"
        period="/ month"
        description="For a team that ships."
        features={['Unlimited projects', '100 GB of files', 'Your own domain', 'Priority support']}
        cta="Try it for 14 days"
        ctaHref="#pricing-card"
        featured
        className="stage-lift hidden @md:flex"
      />
      <PricingCard
        badge="Most popular"
        name="Pro"
        price="$29"
        period="/ month"
        features={['Unlimited projects', 'Priority support']}
        cta="Try it for 14 days"
        ctaHref="#pricing-card"
        featured
        className="stage-lift @md:hidden"
      />
    </div>
  )
}
