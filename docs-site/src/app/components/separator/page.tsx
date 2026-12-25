import { SeparatorExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const separatorProps = [
  {
    name: 'orientation',
    type: "'horizontal' | 'vertical'",
    default: "'horizontal'",
    description: 'Which way the line runs.',
  },
  {
    name: 'label',
    type: 'React.ReactNode',
    description:
      'Words in the middle of the line. A vertical separator has none.',
  },
  {
    name: 'tone',
    type: "'default' | 'subtle'",
    default: "'default'",
    description:
      'How strong the line is.',
  },
  {
    name: 'decorative',
    type: 'boolean',
    default: 'true',
    description:
      'A screen reader passes it by. With `false` it is announced as a separator: `role="separator"`.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes to apply.',
  },
]

const usageCode = `import { Separator } from '@refraction-ui/react'

export function HarbourNotes() {
  return (
    <>
      <p>The pier opened again on Thursday at seven.</p>
      <Separator className="my-4" />
      <p>The east light has a new lamp.</p>

      {/* With words in the middle */}
      <Separator label="or" />

      {/* Between things in a row */}
      <div className="flex items-center gap-4">
        <span>12 October</span>
        <Separator orientation="vertical" />
        <span>4 min read</span>
      </div>
    </>
  )
}`

const astroUsageCode = `---
import { Separator } from '@refraction-ui/astro'
---

<p>The pier opened again on Thursday at seven.</p>
<Separator class="my-4" />
<p>The east light has a new lamp.</p>

<!-- With words in the middle -->
<Separator label="or" />

<!-- Between things in a row -->
<div class="flex items-center gap-4">
  <span>12 October</span>
  <Separator orientation="vertical" />
  <span>4 min read</span>
</div>`

const brandCode = `/* Once for the whole app, or on any element around some of them. */
:root {
  --rfr-separator-bg: hsl(var(--foreground));
  --rfr-separator-size: 2px;
  --rfr-separator-label-fg: hsl(var(--foreground));
  --rfr-separator-label-font-weight: 700;
  --rfr-separator-label-padding-x: 1rem;
}`

export default function SeparatorPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Separator</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A thin line between two things, across or upright, with a label in the middle if you like.
        </p>
      </div>

      {/* Basic */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Basic</h2>
        <p className="text-sm text-muted-foreground">
          As wide as what it is in. The room around it is yours to give.
        </p>
        <SeparatorExamples section="basic" />
      </section>

      {/* Install */}
      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      {/* Code */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroUsageCode }} />
      </section>

      <div className="h-px bg-border" />

      {/* Labeled */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Labeled</h2>
        <p className="text-sm text-muted-foreground">
          A <code className="text-xs bg-muted px-1 rounded">label</code> stands in the middle, with a line on each side.
        </p>
        <SeparatorExamples section="labeled" />
      </section>

      {/* Vertical */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Vertical</h2>
        <p className="text-sm text-muted-foreground">
          Set <code className="text-xs bg-muted px-1 rounded">orientation=&quot;vertical&quot;</code>{' '}
          goes between things in a row. A row with a height of its own makes it that high.
        </p>
        <SeparatorExamples section="vertical" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Subtle</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded">tone=&quot;subtle&quot;</code> is lighter, for lists where a
          line of full strength would be too much. Its colour is the theme’s{' '}
          <code className="text-xs bg-muted px-1 rounded">--border-subtle</code>.
        </p>
        <SeparatorExamples section="subtle" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The line, its thickness and the label are custom properties. Each one left out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">separatorTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      {/* Props */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={separatorProps} />
      </section>
    </div>
  )
}
