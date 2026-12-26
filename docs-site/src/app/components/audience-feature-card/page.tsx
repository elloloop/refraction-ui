import { AudienceFeatureCardExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const audienceFeatureCardProps = [
  {
    name: 'title',
    type: 'React.ReactNode',
    description: 'Required. In Astro it is a string; for markup, leave it out and write the title between the tags.',
  },
  {
    name: 'headingLevel',
    type: 'number',
    default: '3',
    description: 'The level of the title as a heading, 1 to 6, to fit the headings around the card.',
  },
  {
    name: 'body',
    type: 'React.ReactNode',
    description: 'The text below the title. Required in React; a string in Astro.',
  },
  {
    name: 'kicker',
    type: 'React.ReactNode',
    description: 'A few words above the title that say who it is for, such as `For teams`. A string in Astro.',
  },
  {
    name: 'footer',
    type: 'React.ReactNode',
    description: 'Stands at the bottom of the card, however short the text. In Astro, a string or the slot `footer`.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Added to the classes of the card. It is `class` in Astro.',
  },
]

const usageCode = `import { AudienceFeatureCard, CardGrid } from '@refraction-ui/react'

export function Audiences() {
  return (
    <CardGrid columns={3}>
      <AudienceFeatureCard
        kicker="For you"
        title="Move fast"
        body="Write down an idea and share it the same day."
        footer={<a href="/start">Start for free →</a>}
      />
      <AudienceFeatureCard
        kicker="For teams"
        title="Plan together"
        body="One board for everybody, from the first sketch to the last check."
        footer={<a href="/teams">See team plans →</a>}
      />
      <AudienceFeatureCard
        kicker="For companies"
        title="Stay in control"
        body="Single sign-on, an audit log and a person who answers."
        footer={<a href="/sales">Contact sales →</a>}
      />
    </CardGrid>
  )
}`

const astroUsageCode = `---
import { AudienceFeatureCard, CardGrid } from '@refraction-ui/astro'
---

<CardGrid columns={3}>
  <AudienceFeatureCard
    kicker="For you"
    title="Move fast"
    body="Write down an idea and share it the same day."
  >
    <a slot="footer" href="/start">Start for free →</a>
  </AudienceFeatureCard>
  <AudienceFeatureCard
    kicker="For teams"
    title="Plan together"
    body="One board for everybody, from the first sketch to the last check."
  >
    <a slot="footer" href="/teams">See team plans →</a>
  </AudienceFeatureCard>
  <AudienceFeatureCard
    kicker="For companies"
    title="Stay in control"
    body="Single sign-on, an audit log and a person who answers."
  >
    <a slot="footer" href="/sales">Contact sales →</a>
  </AudienceFeatureCard>
</CardGrid>`

const brandCode = `:root {
  --rfr-audience-feature-card-radius: 0px;
  --rfr-audience-feature-card-border-width: 3px 0px 0px;
  --rfr-audience-feature-card-border: hsl(var(--foreground));
  --rfr-audience-feature-card-bg: transparent;
  --rfr-audience-feature-card-shadow: none;
  --rfr-audience-feature-card-padding: 1.25rem 0px;
  --rfr-audience-feature-card-title-font-size: 1.75rem;
  --rfr-audience-feature-card-title-font-weight: 300;
}`

export default function AudienceFeatureCardPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Audience Feature Card</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          Says in a few words what a product does for one kind of reader: individuals, teams, companies.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">In a row</h2>
        <p className="text-sm text-muted-foreground">
          Each card is as tall as its row, so the footers line up although the texts differ in length.
        </p>
        <AudienceFeatureCardExamples section="row" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroUsageCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Footer</h2>
        <p className="text-sm text-muted-foreground">
          A link, a badge, a button or a price can stand in the footer. It and the words above the title may be left
          out.
        </p>
        <AudienceFeatureCardExamples section="footer" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Every colour, corner, line, shadow and size of the card is a custom property. Each one left out follows the
          theme; <code className="text-xs bg-muted px-1 rounded-sm">audienceFeatureCardTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={audienceFeatureCardProps} />
      </section>
    </div>
  )
}
