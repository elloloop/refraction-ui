import { MasteryBarExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const masteryBarProps = [
  {
    name: 'value',
    type: 'number',
    description: 'How far, from 0 to 100. A value outside that is taken as the nearest end.',
  },
  {
    name: 'label',
    type: 'string',
    description: 'Text at the end of the row above the bar: how far, as a percentage or in words.',
  },
  {
    name: 'leadingLabel',
    type: 'string',
    description: 'Text at the start of that row: what is being learned. It also names the bar for a screen reader, unless you pass `aria-label`.',
  },
  {
    name: 'size',
    type: "'sm' | 'md' | 'lg'",
    default: "'md'",
    description: 'Height of the bar.',
  },
  {
    name: 'muted',
    type: 'boolean',
    default: 'false',
    description: 'A paler fill, for something set aside or not counted.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes to apply to the wrapper.',
  },
]

const usageCode = `import { MasteryBar } from '@refraction-ui/react'

export function SkillProgress() {
  return (
    <div className="space-y-4">
      <MasteryBar value={90} leadingLabel="Fractions" label="90%" />
      <MasteryBar value={65} leadingLabel="Decimals" label="65%" />
      <MasteryBar value={30} leadingLabel="Percentages" label="30%" />
    </div>
  )
}`

const astroCode = `---
import { MasteryBar } from '@refraction-ui/astro'
---

<div class="space-y-4">
  <MasteryBar value={90} leadingLabel="Fractions" label="90%" />
  <MasteryBar value={65} leadingLabel="Decimals" label="65%" />
  <MasteryBar value={30} leadingLabel="Percentages" label="30%" />
</div>`

const brandCode = `/* On the bar or on anything around it. */
.skills {
  --rfr-mastery-bar-bg: hsl(262 60% 55%);
  --rfr-mastery-bar-track-bg: hsl(262 60% 55% / 0.15);
  --rfr-mastery-bar-height: 0.625rem;
  --rfr-mastery-bar-radius: 3px;
  --rfr-mastery-bar-label-font-weight: 600;
}`

export default function MasteryBarPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Mastery Bar</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          Shows how far someone has come with a skill or a topic. The bar stays on the page as a
          record; for something that is loading, use a progress bar or a spinner.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Basic</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded">leadingLabel</code> says what is being learned and{' '}
          <code className="text-xs bg-muted px-1 rounded">label</code> how far;{' '}
          <code className="text-xs bg-muted px-1 rounded">value</code> fills the bar, from 0 to 100.
        </p>
        <MasteryBarExamples section="labeled" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">The bar alone</h2>
        <p className="text-sm text-muted-foreground">
          Leave both labels out where the name is already beside the bar, and point to it with{' '}
          <code className="text-xs bg-muted px-1 rounded">aria-labelledby</code>, or give a name with{' '}
          <code className="text-xs bg-muted px-1 rounded">aria-label</code>.
        </p>
        <MasteryBarExamples section="basic" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Muted</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded">muted</code> makes the fill paler, for a topic that is
          paused or does not count now.
        </p>
        <MasteryBarExamples section="muted" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Sizes</h2>
        <p className="text-sm text-muted-foreground">
          Three heights: <code className="text-xs bg-muted px-1 rounded">sm</code>,{' '}
          <code className="text-xs bg-muted px-1 rounded">md</code> (default), and{' '}
          <code className="text-xs bg-muted px-1 rounded">lg</code>.
        </p>
        <MasteryBarExamples section="sizes" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Set custom properties on the bar or on anything around it. Whatever you leave out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">masteryBarTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={masteryBarProps} />
      </section>
    </div>
  )
}
