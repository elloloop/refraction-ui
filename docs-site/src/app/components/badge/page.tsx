import { BadgeExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const badgeProps = [
  { name: 'variant', type: "'default' | 'primary' | 'secondary' | 'destructive' | 'outline' | 'success' | 'warning' | 'tertiary' | 'positive' | 'caution' | 'done'", default: "'default'", description: 'What the badge means. `primary` is another name for `default`. The status variants, `success`, `warning`, `destructive`, `positive`, `caution` and `done`, have `role="status"`.' },
  { name: 'size', type: "'sm' | 'md'", default: "'md'", description: '`sm` fits beside a line of text.' },
  { name: 'asChild', type: 'boolean', default: 'false', description: 'React only. Gives the look to its one child, such as a link, which keeps its own role.' },
  { name: 'className', type: 'string', description: 'Added to the classes of the badge. It is `class` in Astro.' },
]

const usageCode = `import { Badge } from '@refraction-ui/react'

export function Invoice() {
  return (
    <p className="flex items-center gap-2">
      INV-1042
      <Badge variant="success">Paid</Badge>
      <Badge variant="outline" asChild>
        <a href="/invoices/1042">Receipt</a>
      </Badge>
    </p>
  )
}`

const astroUsageCode = `---
import { Badge } from '@refraction-ui/astro'
---

<p class="flex items-center gap-2">
  INV-1042
  <Badge variant="success">Paid</Badge>
  <a href="/invoices/1042"><Badge variant="outline">Receipt</Badge></a>
</p>`

const brandCode = `/* Once for the whole app, or on any element around some of them. */
:root {
  --rfr-badge-radius: 2px;
  --rfr-badge-bg: hsl(var(--foreground));
  --rfr-badge-fg: hsl(var(--background));
  --rfr-badge-success-bg: hsl(var(--muted));
  --rfr-badge-success-fg: hsl(var(--success-text));
  --rfr-badge-font-weight: 700;
  --rfr-badge-padding-x: 0.5rem;
}`

export default function BadgePage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Badge</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A short label for a state, a category or a count, in ten variants and two sizes.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Variants</h2>
        <p className="text-sm text-muted-foreground">One variant for each meaning. A status is a step heavier than the rest, so that it is not told by its colour alone.</p>
        <BadgeExamples section="variants" />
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
        <h2 className="text-xl font-semibold tracking-tight text-foreground">More roles</h2>
        <p className="text-sm text-muted-foreground">
          A second accent, and three more states that a theme can colour apart from success, warning and info.
        </p>
        <BadgeExamples section="semantic" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Icon, count and link</h2>
        <p className="text-sm text-muted-foreground">
          An icon goes before the text. A badge answers the pointer only when it is a link or a button, through{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">asChild</code>.
        </p>
        <BadgeExamples section="content" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Sizes</h2>
        <p className="text-sm text-muted-foreground">The small one is for beside a line of text.</p>
        <BadgeExamples section="sizes" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Fills, text, outline, corners, room and type are custom properties, each variant its own. Each one left out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">badgeTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={badgeProps} />
      </section>
    </div>
  )
}
