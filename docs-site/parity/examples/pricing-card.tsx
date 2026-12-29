import { PricingCard } from '@refraction-ui/react-pricing-card'
import { CardGrid } from '@refraction-ui/react-card-grid'
import type { Examples } from '../main'

const nothing = () => {}

const pro = () => (
  <PricingCard
    featured
    badge="Most popular"
    name="Pro"
    as="h3"
    price="$29"
    period="/ month"
    description="For teams that ship every week."
    features={['Unlimited projects', 'Priority support', 'Audit log for every change']}
    cta="Start free trial"
    onCtaClick={nothing}
  />
)

const examples: Examples = {
  plans: () => (
    <CardGrid columns={2}>
      <PricingCard
        name="Starter"
        as="h3"
        price="$9"
        period="/ month"
        description="For one person."
        features={['3 projects', 'Email support']}
        cta="Choose Starter"
        ctaVariant="outline"
        onCtaClick={nothing}
      />
      {pro()}
    </CardGrid>
  ),
  bare: () => (
    <div className="w-80">
      <PricingCard name="Free" price="Free" period="forever" features={[]} />
    </div>
  ),
  single: () => <div className="w-80">{pro()}</div>,
  long: () => (
    <div className="w-72">
      <PricingCard
        featured
        badge="Best value for large teams"
        name="Enterprise with everything included"
        price="$12,499.00"
        period="per organisation per year, billed annually"
        description="Everything in Pro, and the controls that a large organisation asks for before it signs."
        features={['Single sign-on with your own identity provider and automatic provisioning of accounts', 'A named contact']}
        cta="Talk to us about a plan that fits your organisation"
        onCtaClick={nothing}
      />
    </div>
  ),
  rtl: () => (
    <div dir="rtl" className="w-80">{pro()}</div>
  ),
}
export default examples
