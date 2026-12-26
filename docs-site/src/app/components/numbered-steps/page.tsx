import { NumberedStepsExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const code = 'text-xs bg-muted px-1 rounded-sm'

const numberedStepsProps = [
  {
    name: 'items',
    type: 'NumberedStepItem[]',
    description: 'The steps in their order, each with a `title` and a `body`: text, or in React any element.',
  },
  {
    name: 'as',
    type: "'h1' | 'h2' | 'h3' | 'h4' | 'h5' | 'h6'",
    description: 'Heading element of the titles, the level that fits the page. Left out, they are paragraphs. The look is the same.',
  },
  {
    name: 'columns',
    type: 'number',
    description: 'The most columns the grid gets. Left out, it is the number of steps, from 2 to 5. A narrow place gets fewer, in rows as even as they can be.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Classes for the grid. `class` in Astro.',
  },
]

const usageCode = `import { NumberedSteps } from '@refraction-ui/react'

const steps = [
  { title: 'Book a time', body: 'Pick a day and an hour. We confirm by message.' },
  { title: 'Bring the bike', body: 'We look it over with you and agree on a price.' },
  { title: 'Ride home', body: 'Most repairs are done the same day.' },
]

export function HowItWorks() {
  return <NumberedSteps items={steps} as="h3" />
}`

const astroUsageCode = `---
import { NumberedSteps } from '@refraction-ui/astro'

const steps = [
  { title: 'Book a time', body: 'Pick a day and an hour. We confirm by message.' },
  { title: 'Bring the bike', body: 'We look it over with you and agree on a price.' },
  { title: 'Ride home', body: 'Most repairs are done the same day.' },
]
---

<NumberedSteps items={steps} as="h3" />`

const brandCode = `/* Once for the whole app, or on any element around some of them. */
:root {
  --rfr-numbered-steps-bg: transparent;
  --rfr-numbered-steps-border: transparent;
  --rfr-numbered-steps-padding: 0px;
  --rfr-numbered-steps-gap: 2.5rem;
  --rfr-numbered-steps-ordinal-font-family: Georgia, serif;
  --rfr-numbered-steps-ordinal-font-size: 2rem;
  --rfr-numbered-steps-ordinal-fg: hsl(var(--muted-foreground));
}`

export default function NumberedStepsPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Numbered Steps</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          How something works, told in a few numbered cards. The steps only
          explain; to show how far someone has got, use Steps.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Three steps</h2>
        <p className="text-sm text-muted-foreground">
          Each step gets a column, and the numbers come from the order.
        </p>
        <NumberedStepsExamples section="three-steps" />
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
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Four steps</h2>
        <p className="text-sm text-muted-foreground">
          A card is at least 12rem wide. Where four do not fit side by side they make two rows of two, so that no step is
          left on its own. This place is a little narrow for four, so{' '}
          <code className={code}>--rfr-numbered-steps-min-width</code> is lower here, 10rem.
        </p>
        <NumberedStepsExamples section="four-steps" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Custom columns</h2>
        <p className="text-sm text-muted-foreground">
          <code className={code}>columns</code> sets the number yourself: with 2, four steps make two even rows.
        </p>
        <NumberedStepsExamples section="custom-columns" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The card, the number and the type are custom properties. Each one left out follows the theme;{' '}
          <code className={code}>numberedStepsTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={numberedStepsProps} />
      </section>
    </div>
  )
}
