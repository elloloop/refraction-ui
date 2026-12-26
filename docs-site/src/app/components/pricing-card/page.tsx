import { PricingCardExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const pricingCardProps = [
  {
    name: 'name',
    type: 'string',
    description: 'Name of the plan.',
  },
  {
    name: 'as',
    type: "'h1' | 'h2' | 'h3' | 'h4' | 'h5' | 'h6'",
    description: 'Heading element of the name, the level that fits the page. Left out, it is a paragraph. The look is the same.',
  },
  {
    name: 'price',
    type: 'string',
    description: 'The price in any words, such as `$29` or `Free`.',
  },
  {
    name: 'period',
    type: 'string',
    description: 'What stands after the price, such as `/ month`.',
  },
  {
    name: 'features',
    type: 'string[]',
    description: 'What the plan includes, one line each with a tick.',
  },
  {
    name: 'cta',
    type: 'string',
    description: 'Text of the button. Without it there is no button.',
  },
  {
    name: 'ctaVariant',
    type: "'default' | 'outline'",
    default: "'default'",
    description:
      'Look of the button. Use `default` (filled) on the featured plan and `outline` on the others.',
  },
  {
    name: 'ctaHref',
    type: 'string',
    description:
      'Where the button leads. It is then a link.',
  },
  {
    name: 'onCtaClick',
    type: 'React.MouseEventHandler<HTMLButtonElement>',
    description: 'Called when the button is pressed. Not used together with `ctaHref`.',
  },
  {
    name: 'badge',
    type: 'string',
    description:
      'A few words at the end of the name’s line, or above it when the name is long.',
  },
  {
    name: 'description',
    type: 'string',
    description: 'One sentence below the price.',
  },
  {
    name: 'featured',
    type: 'boolean',
    default: 'false',
    description: 'Outlines the card in the primary colour and gives it a deeper shadow.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes for the card.',
  },
]

const usageCode = `import { CardGrid, PricingCard } from '@refraction-ui/react'

export function Plans() {
  return (
    <CardGrid columns={3}>
      <PricingCard
        name="Starter"
        price="Free"
        description="For side projects and personal use."
        features={['5 projects', 'Community support', '1 GB storage']}
        cta="Get started"
        ctaVariant="outline"
        ctaHref="/signup"
      />
      <PricingCard
        featured
        badge="Most popular"
        name="Pro"
        price="$29"
        period="/ month"
        description="For a team that ships every week."
        features={['Unlimited projects', 'Priority support', '100 GB storage', 'Custom domains']}
        cta="Start free trial"
        ctaHref="/signup?plan=pro"
      />
      <PricingCard
        name="Pay-per-use"
        price="$0.001"
        period="/ request"
        description="Pay only for what you send."
        features={['Any number of people', 'A bill at the end of the month']}
        cta="Contact sales"
        ctaVariant="outline"
        ctaHref="/contact"
      />
    </CardGrid>
  )
}`

const astroCode = `---
import { CardGrid, PricingCard } from '@refraction-ui/astro'
---

<CardGrid columns={3}>
  <PricingCard
    name="Starter"
    price="Free"
    description="For side projects and personal use."
    features={['5 projects', 'Community support', '1 GB storage']}
    cta="Get started"
    ctaVariant="outline"
    ctaHref="/signup"
  />
  <PricingCard
    featured
    badge="Most popular"
    name="Pro"
    price="$29"
    period="/ month"
    description="For a team that ships every week."
    features={['Unlimited projects', 'Priority support', '100 GB storage', 'Custom domains']}
    cta="Start free trial"
    ctaHref="/signup?plan=pro"
  />
  <PricingCard
    name="Pay-per-use"
    price="$0.001"
    period="/ request"
    description="Pay only for what you send."
    features={['Any number of people', 'A bill at the end of the month']}
    cta="Contact sales"
    ctaVariant="outline"
    ctaHref="/contact"
  />
</CardGrid>`

const currentCode = `<PricingCard badge="Your plan" name="Starter" price="Free" features={['5 projects', '1 GB storage']} />`

const brandCode = `/* On :root for every pricing card, or on one element for the cards inside it. */
:root {
  --rfr-pricing-card-radius: 1.5rem;
  --rfr-pricing-card-bg: hsl(var(--secondary));
  --rfr-pricing-card-price-font-size: 3rem;
  --rfr-pricing-card-price-font-weight: 300;
  --rfr-pricing-card-featured-border: hsl(var(--foreground));

  /* The button follows Button, the corners and size of the badge follow Badge. */
  --rfr-button-radius: var(--radius-pill);
}`

export default function PricingCardPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Pricing Card</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          One plan: its name, its price, what it includes and a button to choose it. The plan you recommend stands out
          in the primary colour.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Basic</h2>
        <p className="text-sm text-muted-foreground">
          Side by side, names, prices and buttons line up, however many features a plan has.
        </p>
        <PricingCardExamples section="row" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroCode }} />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Featured plan</h2>
        <p className="text-sm text-muted-foreground">
          Set <code className="text-xs bg-muted px-1 rounded">featured</code> on the plan you recommend, and say why in
          a <code className="text-xs bg-muted px-1 rounded">badge</code>.
        </p>
        <PricingCardExamples section="featured" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Any kind of price</h2>
        <p className="text-sm text-muted-foreground">
          The <code className="text-xs bg-muted px-1 rounded">price</code> and{' '}
          <code className="text-xs bg-muted px-1 rounded">period</code> are plain text, so a price for each request
          reads as well as one for each month.
        </p>
        <PricingCardExamples section="payperuse" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Without a button</h2>
        <p className="text-sm text-muted-foreground">
          Leave <code className="text-xs bg-muted px-1 rounded">cta</code> out for a plan with nothing to press, such as
          the one somebody has already.
        </p>
        <CodeBlock code={currentCode} language="tsx" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Every colour, corner, line, shadow and size of a plan is a custom property. What you leave out follows the
          theme; <code className="text-xs bg-muted px-1 rounded">pricingCardTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={pricingCardProps} />
      </section>
    </div>
  )
}
