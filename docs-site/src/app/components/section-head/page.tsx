import { SectionHeadExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const sectionHeadProps = [
  {
    name: 'title',
    type: 'React.ReactNode',
    description: 'Primary heading content (required).',
  },
  {
    name: 'kicker',
    type: 'React.ReactNode',
    description: 'Optional small-caps eyebrow rendered above the title.',
  },
  {
    name: 'lede',
    type: 'React.ReactNode',
    description: 'Optional lede paragraph rendered below the title.',
  },
  {
    name: 'align',
    type: "'center' | 'left'",
    default: "'center'",
    description: 'In the middle, or at the start of the line: the left, or the right in a language read from there.',
  },
  {
    name: 'headingLevel',
    type: 'number',
    default: '2',
    description: 'The level of the title as a heading, 1 to 6.',
  },
  {
    name: 'as',
    type: "'h1' | 'h2' | 'h3'",
    description: 'Deprecated: the heading element. Use `headingLevel`.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes to apply to the wrapper.',
  },
]

const usageCode = `import { SectionHead } from '@refraction-ui/react'

export function WhyTeamsStay() {
  return (
    <SectionHead
      kicker="Why teams stay"
      title="One home for all your work"
      lede="Plans, files and people, side by side. Nobody asks where anything is."
    />
  )
}`

const astroUsageCode = `---
import { SectionHead } from '@refraction-ui/astro'
---

<SectionHead
  kicker="Why teams stay"
  title="One home for all your work"
  lede="Plans, files and people, side by side. Nobody asks where anything is."
/>`

const brandCode = `:root {
  --rfr-section-head-kicker-fg: hsl(var(--muted-foreground));
  --rfr-section-head-title-font-size: 2rem;
  --rfr-section-head-title-font-size-wide: 3rem;
  --rfr-section-head-width: 48rem;
}`

export default function SectionHeadPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Section Head</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A marketing section heading cluster — small-caps kicker, h2 title, and
          optional lede paragraph — with center or left alignment. Drop it at the
          top of any landing page section.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Centered</h2>
        <p className="text-sm text-muted-foreground">
          Centered is the default, in a column narrow enough to read easily.
        </p>
        <SectionHeadExamples section="centered" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroUsageCode }} />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Left-aligned</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded">align=&quot;left&quot;</code> suits a list of features, or a
          picture beside the text.
        </p>
        <SectionHeadExamples section="left" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Title alone</h2>
        <p className="text-sm text-muted-foreground">
          The kicker and the lede are optional. <code className="text-xs bg-muted px-1 rounded">headingLevel</code> sets the level of
          the heading, and its look stays the same.
        </p>
        <SectionHeadExamples section="title" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Text sizes, weights, colours and the room between the parts are custom properties. Each one left out
          follows the theme; <code className="text-xs bg-muted px-1 rounded-sm">sectionHeadTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={sectionHeadProps} />
      </section>
    </div>
  )
}
