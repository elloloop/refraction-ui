import { RatingScaleExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const ratingScaleProps = [
  {
    name: 'value',
    type: 'number',
    description: 'The chosen value, when you keep it yourself. In Astro, the value chosen at first.',
  },
  {
    name: 'defaultValue',
    type: 'number',
    description: 'The value chosen at first, when the scale keeps it. React only.',
  },
  {
    name: 'onValueChange',
    type: '(value: number) => void',
    description: 'Called with the new value. In Astro, listen for `rfr-value-change` and read `event.detail.value`.',
  },
  {
    name: 'count',
    type: 'number',
    default: '5',
    description: 'How many points there are, counted from 1. Not used with `points`.',
  },
  {
    name: 'points',
    type: 'RatingScalePoint[]',
    description: 'Your own points, each with a `value` and a `label` to show in its place.',
  },
  {
    name: 'minLabel',
    type: 'React.ReactNode',
    description: 'What the low end means, before the scale.',
  },
  {
    name: 'maxLabel',
    type: 'React.ReactNode',
    description: 'What the high end means, after the scale.',
  },
  {
    name: 'size',
    type: "'sm' | 'md'",
    default: "'md'",
    description: 'Points of 32 or 40 pixels.',
  },
  {
    name: 'disabled',
    type: 'boolean',
    default: 'false',
    description: 'Turns the scale off.',
  },
  {
    name: 'aria-label',
    type: 'string',
    description: 'What is rated, for a screen reader. In a Field the label of that is its name.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes.',
  },
]

const usageCode = `import { useState } from 'react'
import { RatingScale } from '@refraction-ui/react'

export function Stay() {
  const [rating, setRating] = useState<number>()

  return (
    <RatingScale
      value={rating}
      onValueChange={setRating}
      minLabel="Poor"
      maxLabel="Excellent"
      aria-label="How was your stay?"
    />
  )
}`

const astroCode = `---
import { RatingScale } from '@refraction-ui/astro'
---

<RatingScale id="stay" minLabel="Poor" maxLabel="Excellent" aria-label="How was your stay?" />
<p id="rating"></p>

<script>
  document.getElementById('stay')?.addEventListener('rfr-value-change', (event) => {
    document.getElementById('rating')!.textContent =
      (event as CustomEvent).detail.value + ' of 5'
  })
</script>`

const wordsCode = `<RatingScale
  points={[
    { value: 1, label: 'Strongly disagree' },
    { value: 2, label: 'Disagree' },
    { value: 3, label: 'Neutral' },
    { value: 4, label: 'Agree' },
    { value: 5, label: 'Strongly agree' },
  ]}
  aria-label="I know what is expected of me at work."
/>`

const brandCode = `/* Once for the whole app, or on any element around some of them. */
:root {
  --rfr-rating-scale-item-size: 3rem;
  --rfr-rating-scale-item-radius: var(--radius-pill);
  --rfr-rating-scale-item-border: hsl(var(--foreground));
  --rfr-rating-scale-item-bg-checked: hsl(var(--foreground));
  --rfr-rating-scale-item-fg-checked: hsl(var(--background));
}`

export default function RatingScalePage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Rating Scale</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A row of points from low to high, of which a person chooses one. For the questions of a survey: how good, how
          likely, how sure.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Basic</h2>
        <p className="text-sm text-muted-foreground">
          Five points, and what each end means in <code className="text-xs bg-muted px-1 rounded">minLabel</code> and{' '}
          <code className="text-xs bg-muted px-1 rounded">maxLabel</code>. The arrow keys move the choice and stop at the ends; Home
          and End go straight there. Where text runs right to left the scale does too, and an arrow still moves the way it points.
        </p>
        <RatingScaleExamples section="basic" />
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
        <h2 className="text-xl font-semibold tracking-tight text-foreground">More points</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded">count</code> sets how many there are. Where they do not fit in one row,
          they go on in the next.
        </p>
        <RatingScaleExamples section="labeled" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Words in place of numbers</h2>
        <p className="text-sm text-muted-foreground">
          Give each of your <code className="text-xs bg-muted px-1 rounded">points</code> a label. You still get its value.
        </p>
        <RatingScaleExamples section="controlled" />
        <CodeBlock code={wordsCode} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Sizes and states</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded">size=&quot;sm&quot;</code> for a tight place. With nothing chosen, Tab goes
          to the first point.
        </p>
        <RatingScaleExamples section="states" />
      </section>

      {/* Branding */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Fill, outline, corners, size and type are custom properties. What you leave out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded">ratingScaleTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={ratingScaleProps} />
      </section>
    </div>
  )
}
