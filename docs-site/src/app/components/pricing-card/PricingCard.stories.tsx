import type * as React from 'react'
import { CardGrid } from '@refraction-ui/react-card-grid'
import { PricingCard, type PricingCardProps } from '@refraction-ui/react-pricing-card'
import { PricingCardExamples } from './examples'

const meta = { title: 'Marketing/PricingCard' }
export default meta

export const Basic = { render: () => <PricingCardExamples section="basic" /> }
export const Featured = {
  render: () => <PricingCardExamples section="featured" />,
}
export const PayPerUse = {
  render: () => <PricingCardExamples section="payperuse" />,
}

const plans = [
  {
    name: 'Starter',
    price: 'Free',
    description: 'For side projects and personal use.',
    features: ['5 projects', 'Community support', '1 GB storage'],
    cta: 'Get started',
    ctaVariant: 'outline',
    ctaHref: '#starter',
  },
  {
    badge: 'Most popular',
    name: 'Pro',
    price: '$29',
    period: '/ month',
    description: 'Everything you need to grow your team.',
    features: ['Unlimited projects', 'Priority support', '100 GB storage', 'Custom domains'],
    cta: 'Start free trial',
    featured: true,
    ctaHref: '#pro',
  },
  {
    name: 'Pay-per-use',
    price: '$0.001',
    period: '/ request',
    description: 'Scale as you go, with no upfront commitment.',
    features: ['No seat limits', 'Usage-based billing'],
    cta: 'Contact sales',
    ctaVariant: 'outline',
    ctaHref: '#contact',
  },
] satisfies PricingCardProps[]

/** A row of plans, a plan with only what is required, and one where everything is long. */
export const Everything = {
  render: () => (
    <div className="space-y-6">
      <CardGrid columns={3}>
        {plans.map((plan) => (
          <PricingCard key={plan.name} {...plan} />
        ))}
      </CardGrid>
      <CardGrid columns={3}>
        <PricingCard name="Plain" price="$9" features={[]} cta="Choose" />
        <PricingCard name="With a badge" badge="New" price="$19" features={['One feature']} cta="Choose" ctaVariant="outline" />
        <PricingCard
          badge="Best value this year"
          name="Business for larger teams"
          price="$1,249.50"
          period="/ workspace and month, billed yearly"
          description="A plan with a long name, a long price and a long description, in a card that is not wide."
          features={[
            'Single sign-on with every identity provider your company already uses',
            'billing-export-with-a-very-long-name-that-does-not-break.csv',
          ]}
          cta="Talk to somebody about a yearly contract"
          featured
        />
      </CardGrid>
    </div>
  ),
}

/** A brand's own plans, from custom properties alone. */
export const Branded = {
  render: () => (
    <CardGrid
      columns={3}
      style={{
        '--rfr-pricing-card-radius': '1.5rem',
        '--rfr-pricing-card-border-width': '0px',
        '--rfr-pricing-card-bg': 'hsl(var(--secondary))',
        '--rfr-pricing-card-fg': 'hsl(var(--foreground))',
        '--rfr-pricing-card-description-fg': 'hsl(var(--foreground))',
        '--rfr-pricing-card-tick-fg': 'hsl(var(--foreground))',
        '--rfr-pricing-card-shadow': 'none',
        '--rfr-pricing-card-padding': '1.75rem',
        '--rfr-pricing-card-price-font-size': '3rem',
        '--rfr-pricing-card-price-font-weight': '300',
        '--rfr-pricing-card-featured-border': 'hsl(var(--foreground))',
        '--rfr-pricing-card-featured-bg': 'hsl(var(--background))',
        '--rfr-pricing-card-featured-shadow': 'none',
        '--rfr-pricing-card-badge-bg': 'hsl(var(--foreground))',
        '--rfr-pricing-card-badge-fg': 'hsl(var(--background))',
        '--rfr-button-radius': '9999px',
        '--rfr-button-bg': 'hsl(var(--foreground))',
        '--rfr-button-bg-hover': 'hsl(var(--foreground)/0.9)',
        '--rfr-button-fg': 'hsl(var(--background))',
        '--rfr-button-ring': 'hsl(var(--foreground))',
        '--rfr-button-outline-bg': 'transparent',
        '--rfr-button-outline-bg-hover': 'hsl(var(--background))',
        '--rfr-button-outline-fg-hover': 'hsl(var(--foreground))',
        '--rfr-button-border': 'hsl(var(--foreground))',
      } as React.CSSProperties}
    >
      {plans.map((plan) => (
        <PricingCard key={plan.name} {...plan} />
      ))}
    </CardGrid>
  ),
}
