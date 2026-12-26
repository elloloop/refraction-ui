import { FunnelChartExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const props = [
  {
    name: "steps",
    type: "{ id: string; label: string; description?: string; value: number }[]",
    description: "The steps, first one on top. The first is the whole that every other bar is measured against.",
  },
  {
    name: "formatValue",
    type: "(value: number) => string",
    default: "value.toLocaleString('en-US')",
    description: "Writes a count.",
  },
  {
    name: "formatPercent",
    type: "(percent: number) => string",
    default: "'25.0%'",
    description: "Writes a percentage. It gets a number from 0 to 100.",
  },
  {
    name: "minBarPercent",
    type: "number",
    default: "6",
    description: "Width in percent that no bar goes below, so that a tiny step stays visible.",
  },
  {
    name: "shareLabel",
    type: "(share: string) => string",
    default: "'… of top'",
    description: "Words for a step’s share of the first one.",
  },
  {
    name: "conversionLabel",
    type: "(percent: string) => string",
    default: "'… continue'",
    description: "Words for the share that goes on to the next step.",
  },
  {
    name: "droppedLabel",
    type: "(count: string) => string",
    default: "'−… dropped'",
    description: "Words for the count that is lost before the next step.",
  },
  {
    name: "gainedLabel",
    type: "(count: string) => string",
    default: "'+… added'",
    description: "Words for the count that is added where the next step is larger.",
  },
  {
    name: "className",
    type: "string",
    description: "Classes for the list.",
  },
]

const usageCode = `import { FunnelChart } from '@refraction-ui/react'

export function SignUpFunnel() {
  return (
    <FunnelChart
      aria-label="From visit to purchase"
      steps={[
        { id: 'visit', label: 'Visitors', description: 'Landed on the site', value: 12400 },
        { id: 'signup', label: 'Sign-ups', description: 'Created an account', value: 3100 },
        { id: 'buy', label: 'Purchases', description: 'Paid for a plan', value: 420 },
      ]}
    />
  )
}`

const astroUsageCode = `---
import { FunnelChart } from '@refraction-ui/astro'
---

<FunnelChart
  aria-label="From visit to purchase"
  steps={[
    { id: 'visit', label: 'Visitors', description: 'Landed on the site', value: 12400 },
    { id: 'signup', label: 'Sign-ups', description: 'Created an account', value: 3100 },
    { id: 'buy', label: 'Purchases', description: 'Paid for a plan', value: 420 },
  ]}
/>`

const brandCode = `/* On the funnel or on anything around it. */
.sign-ups {
  --rfr-funnel-chart-radius: 0px;
  --rfr-funnel-chart-bar-bg: hsl(262 60% 55% / 0.14);
  --rfr-funnel-chart-icon-fg: hsl(262 60% 55%);
  --rfr-funnel-chart-value-font-size: 1.25rem;
}`

export default function FunnelChartPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Funnel Chart</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          Shows how many people get through each step, and where they leave. One numbered bar for each step, filled to its share of the first, with what went on and what was lost in between. Every figure is text in a list, so screen readers read it too.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">From visit to purchase</h2>
        <p className="text-sm text-muted-foreground">Give each step a label and a count, and a few words about it if you like. The shares are worked out for you.</p>
        <FunnelChartExamples section="basic" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Your words, your numbers</h2>
        <p className="text-sm text-muted-foreground">Every word and every number format is a prop, so the chart speaks any language.</p>
        <FunnelChartExamples section="copy" />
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
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Set custom properties on the funnel or on anything around it. Whatever you leave out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">funnelChartTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={props} />
      </section>
    </div>
  )
}
