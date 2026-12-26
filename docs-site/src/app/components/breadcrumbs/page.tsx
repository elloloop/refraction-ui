import { BreadcrumbsExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const breadcrumbsProps = [
  { name: 'items', type: 'BreadcrumbItem[]', description: 'The steps, from the top to the current page: each a `label`, and an `href` unless it is not a link. Used instead of `pathname`.' },
  { name: 'pathname', type: 'string', description: 'Makes the steps from a path, after a step called Home. `team-members` becomes “Team Members”.' },
  { name: 'labels', type: 'Record<string, string>', description: 'Your own words for parts of the path, by the part, such as `team-members`, or by the whole path to it.' },
  { name: 'maxItems', type: 'number', description: 'Shortens a longer trail: the first step and the last ones stay, with “...” between them.' },
  { name: 'separator', type: 'string', default: "'/'", description: 'Stands between two steps. A screen reader skips it.' },
  { name: 'className', type: 'string', description: 'Added to the classes of the trail. It is `class` in Astro.' },
]

const usageCode = `import { Breadcrumbs } from '@refraction-ui/react'

export function ProductTrail() {
  return (
    <Breadcrumbs
      items={[
        { label: 'Home', href: '/' },
        { label: 'Furniture', href: '/furniture' },
        { label: 'Folding table' },
      ]}
    />
  )
}`

const astroUsageCode = `---
import { Breadcrumbs } from '@refraction-ui/astro'
---

<Breadcrumbs
  items={[
    { label: 'Home', href: '/' },
    { label: 'Furniture', href: '/furniture' },
    { label: 'Folding table' },
  ]}
/>`

const pathCode = `import { usePathname } from 'next/navigation'
import { Breadcrumbs } from '@refraction-ui/react'

export function PageTrail() {
  return <Breadcrumbs pathname={usePathname()} labels={{ 'team-members': 'People' }} />
}`

const astroPathCode = `---
import { Breadcrumbs } from '@refraction-ui/astro'
---

<Breadcrumbs pathname={Astro.url.pathname} labels={{ 'team-members': 'People' }} />`

const brandCode = `/* Once for the whole app, or on any element around some of them. */
:root {
  --rfr-breadcrumbs-font-size: 0.75rem;
  --rfr-breadcrumbs-gap: 0.75rem;
  --rfr-breadcrumbs-current-fg: hsl(var(--primary-text));
  --rfr-breadcrumbs-current-font-weight: 700;
}`

export default function BreadcrumbsPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Breadcrumbs</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          Where a page is, as links to each step above it, from your own list or made from the path.
        </p>
      </div>
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Above a page</h2>
        <p className="text-sm text-muted-foreground">Every step but the last is a link; the last is the page you are on.</p>
        <BreadcrumbsExamples section="basic" />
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
        <h2 className="text-xl font-semibold tracking-tight text-foreground">From the path</h2>
        <p className="text-sm text-muted-foreground">
          Give it the path of the page, and the words for the parts that read badly.
        </p>
        <BreadcrumbsExamples section="path" />
        <CodeBlock frameworks={{ react: pathCode, astro: astroPathCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Long trails</h2>
        <p className="text-sm text-muted-foreground">
          A trail wraps where there is too little room. Shorten it with{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">maxItems</code>.
        </p>
        <BreadcrumbsExamples section="long" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Colours, text sizes and the room between the steps are custom properties. Each one left out follows the
          theme; <code className="text-xs bg-muted px-1 rounded-sm">breadcrumbsTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={breadcrumbsProps} />
      </section>
    </div>
  )
}
