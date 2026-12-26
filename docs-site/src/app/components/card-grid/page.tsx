import { CardGridExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const cardGridProps = [
  {
    name: 'columns',
    type: 'number',
    default: '3',
    description:
      'How many cards stand side by side at most. Where the grid has less room, fewer do, so a card never gets narrower than `--rfr-card-grid-min-width` (14rem).',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes to apply. Your own grid classes win over the ones here.',
  },
]

const usageCode = `import { Card, CardDescription, CardGrid, CardHeader, CardTitle } from '@refraction-ui/react'

const features = [
  { title: 'Analytics', body: 'See what people use, and what they skip.' },
  { title: 'Automation', body: 'Wire up workflows without writing glue code.' },
  { title: 'Integrations', body: 'Connect the tools your team already uses.' },
]

export function Features() {
  return (
    <CardGrid columns={3}>
      {features.map((feature) => (
        <Card key={feature.title}>
          <CardHeader>
            <CardTitle>{feature.title}</CardTitle>
            <CardDescription>{feature.body}</CardDescription>
          </CardHeader>
        </Card>
      ))}
    </CardGrid>
  )
}`

const astroCode = `---
import { Card, CardDescription, CardGrid, CardHeader, CardTitle } from '@refraction-ui/astro'

const features = [
  { title: 'Analytics', body: 'See what people use, and what they skip.' },
  { title: 'Automation', body: 'Wire up workflows without writing glue code.' },
  { title: 'Integrations', body: 'Connect the tools your team already uses.' },
]
---

<CardGrid columns={3}>
  {features.map((feature) => (
    <Card>
      <CardHeader>
        <CardTitle>{feature.title}</CardTitle>
        <CardDescription>{feature.body}</CardDescription>
      </CardHeader>
    </Card>
  ))}
</CardGrid>`

const brandCode = `/* On :root for every grid, or on one of them. */
:root {
  --rfr-card-grid-gap: 1.5rem;
  --rfr-card-grid-min-width: 18rem;
}

/* cardGridTokens, exported beside CardGrid, lists every property and its fallback. */`

export default function CardGridPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Card Grid</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          Lays cards out side by side, as many as there is room for.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Three columns</h2>
        <p className="text-sm text-muted-foreground">
          Three side by side where there is room for them, two or one where there is not. The grid looks at
          its own width, not at the window, so it also works in a sidebar.
        </p>
        <CardGridExamples section="columns-three" />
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
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Two columns</h2>
        <p className="text-sm text-muted-foreground">
          Set <code className="text-xs bg-muted px-1 rounded">columns={'{2}'}</code> for wider cards.
        </p>
        <CardGridExamples section="columns-two" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The room between the cards and the least width of one are custom properties.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={cardGridProps} />
      </section>
    </div>
  )
}
