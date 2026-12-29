import { StatGridExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const statGridProps = [
  {
    name: 'items',
    type: '{ value: ReactNode; label: ReactNode; id?: string; description?: ReactNode; tone?: "default" | "positive" | "negative" | "caution"; props?: HTMLAttributes<HTMLDivElement> }[]',
    description:
      'The stats, in order. `description` is a line of detail under the figure, `tone` colours its value, and `props` are attributes for the element around it.',
  },
  {
    name: 'columns',
    type: "1 | 2 | 3 | 4 | 'auto'",
    description:
      'The most columns there are; a narrow grid has fewer, so that each stays at least 12rem wide (`--rfr-stat-grid-item-width`). `auto` makes as many as fit. Without it, one or two stats get a column each and more share three.',
  },
  {
    name: 'variant',
    type: "'plain' | 'card'",
    default: "'plain'",
    description: '`plain` is large figures on the page, `card` a bordered card for each figure.',
  },
  {
    name: 'layout',
    type: "'value-first' | 'label-first'",
    default: "'value-first'",
    description: 'Which comes first in a stat. `label-first` puts the label above the value, the usual order on a dashboard.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes to apply to the grid container.',
  },
]

const usageCode = `import { StatGrid } from '@refraction-ui/react'

export function HeroStats() {
  return (
    <StatGrid
      items={[
        { value: '10k+', label: 'Active users worldwide' },
        { value: '$4.2M', label: 'Revenue generated for customers' },
        { value: '99.9%', label: 'Uptime SLA across all regions' },
      ]}
    />
  )
}`

const astroCode = `---
import { StatGrid } from '@refraction-ui/astro'
---

<StatGrid
  items={[
    { value: '10k+', label: 'Active users worldwide' },
    { value: '$4.2M', label: 'Revenue generated for customers' },
    { value: '99.9%', label: 'Uptime SLA across all regions' },
  ]}
/>`

const brandCode = `/* On the grid or on anything around it. */
.figures {
  --rfr-stat-grid-value-fg: hsl(262 60% 55%);
  --rfr-stat-grid-value-font-size: 3rem;
  --rfr-stat-grid-value-font-weight: 300;
  --rfr-stat-grid-gap: 3rem;
  --rfr-stat-grid-card-radius: 0;
  --rfr-stat-grid-card-shadow: none;
}`

export default function StatGridPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Stat Grid</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          Key figures side by side: large numbers on a landing page, or a row of cards on a
          dashboard. The number of columns follows the number of stats, up to three, unless
          you set it.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Three stats</h2>
        <p className="text-sm text-muted-foreground">
          Three stats make three equal columns. On a phone they stand under each other.
        </p>
        <StatGridExamples section="three-stats" />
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
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Two stats</h2>
        <p className="text-sm text-muted-foreground">
          Two stats make two columns, without a setting.
        </p>
        <StatGridExamples section="two-stats" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Custom columns</h2>
        <p className="text-sm text-muted-foreground">
          Set <code className="text-xs bg-muted px-1 rounded">columns</code> yourself where the
          count should not follow the stats: here four of them stand two by two.
        </p>
        <StatGridExamples section="custom-columns" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">KPI cards</h2>
        <p className="text-sm text-muted-foreground">
          For a dashboard, <code className="text-xs bg-muted px-1 rounded">variant=&quot;card&quot;</code> gives each figure a
          card and <code className="text-xs bg-muted px-1 rounded">layout=&quot;label-first&quot;</code> puts its name on top. A{' '}
          <code className="text-xs bg-muted px-1 rounded">tone</code> says whether a figure is good or bad news, and a{' '}
          <code className="text-xs bg-muted px-1 rounded">description</code> what it is measured against. Where the number of cards
          changes, <code className="text-xs bg-muted px-1 rounded">columns=&quot;auto&quot;</code> fits as many in a row as there is
          room for.
        </p>
        <StatGridExamples section="kpi-cards" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Set custom properties on the grid or on anything around it. Whatever you leave out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">statGridTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={statGridProps} />
      </section>
    </div>
  )
}
