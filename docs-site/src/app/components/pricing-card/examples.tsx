'use client'

import { CardGrid } from '@refraction-ui/react-card-grid'
import { PricingCard, type PricingCardProps } from '@refraction-ui/react-pricing-card'

interface PricingCardExamplesProps {
  section: 'basic' | 'featured' | 'payperuse' | 'row'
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
    description: 'For a team that ships every week.',
    features: ['Unlimited projects', 'Priority support', '100 GB storage', 'Custom domains'],
    cta: 'Start free trial',
    featured: true,
    ctaHref: '#pro',
  },
  {
    name: 'Pay-per-use',
    price: '$0.001',
    period: '/ request',
    description: 'Pay only for what you send.',
    features: ['Any number of people', 'A bill at the end of the month'],
    cta: 'Contact sales',
    ctaVariant: 'outline',
    ctaHref: '#contact',
  },
] satisfies PricingCardProps[]

const single = { basic: plans[0], featured: plans[1], payperuse: plans[2] }

export function PricingCardExamples({ section }: PricingCardExamplesProps) {
  return (
    <div className="rounded-xl border border-border bg-background p-4 sm:p-8">
      {section === 'row' ? (
        <CardGrid columns={3}>
          {plans.map((plan) => (
            <PricingCard key={plan.name} {...plan} />
          ))}
        </CardGrid>
      ) : (
        <PricingCard {...single[section]} className="mx-auto max-w-xs" />
      )}
    </div>
  )
}
