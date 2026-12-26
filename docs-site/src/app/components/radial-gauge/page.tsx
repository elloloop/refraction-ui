import { RadialGaugeExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const radialGaugeProps = [
  {
    name: 'value',
    type: 'number',
    description: 'The value to show.',
  },
  {
    name: 'min',
    type: 'number',
    default: '0',
    description: 'The lowest value, where the ring is empty.',
  },
  {
    name: 'max',
    type: 'number',
    default: '100',
    description: 'The highest value, where the ring is full.',
  },
  {
    name: 'size',
    type: "'sm' | 'md' | 'lg'",
    default: "'md'",
    description: 'Diameter: 80, 120 or 160 pixels.',
  },
  {
    name: 'thickness',
    type: 'number',
    default: '8',
    description: 'How thick the ring is, in pixels.',
  },
  {
    name: 'label',
    type: 'React.ReactNode',
    description:
      'What stands in the middle, in place of the value. A text too long for the ring shrinks to fit.',
  },
  {
    name: 'sublabel',
    type: 'React.ReactNode',
    description: 'A smaller line below it.',
  },
  {
    name: 'zones',
    type: 'GaugeZone[]',
    description:
      'Colours by value, each `{ upTo, tone }`. The first zone the value does not go past gives the tone: `default`, `success`, `warning` or `danger`.',
  },
  {
    name: 'showValue',
    type: 'boolean',
    default: 'true',
    description:
      'Shows the value in the middle when there is no `label`.',
  },
  {
    name: 'aria-label',
    type: 'string',
    description: 'What the gauge measures, for a screen reader. It reads the value and the labels itself.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes.',
  },
]

const usageCode = `import { RadialGauge } from '@refraction-ui/react'

export function Storage({ used }) {
  return (
    <RadialGauge
      value={used}
      label={\`\${used}%\`}
      sublabel="Storage"
      aria-label="Storage used"
    />
  )
}`

const astroCode = `---
import { RadialGauge } from '@refraction-ui/astro'

const { used } = Astro.props
---

<RadialGauge
  value={used}
  label={\`\${used}%\`}
  sublabel="Storage"
  aria-label="Storage used"
/>`

const zonesCode = `<RadialGauge
  value={92}
  sublabel="Quality"
  zones={[
    { upTo: 33, tone: 'danger' },
    { upTo: 66, tone: 'warning' },
    { upTo: 100, tone: 'success' },
  ]}
  aria-label="Quality"
/>`

const brandCode = `/* On the gauge or on anything around it. */
.score {
  --rfr-radial-gauge-size: 6rem;
  --rfr-radial-gauge-bg: hsl(262 60% 55%);
  --rfr-radial-gauge-track-bg: hsl(262 60% 55% / 0.15);
  --rfr-radial-gauge-label-font-weight: 400;
  --rfr-radial-gauge-label-font-size: 28px;
}`

export default function RadialGaugePage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Radial Gauge</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A ring that fills as far as a value has come, with the figure in the middle. For a score, a share or anything
          that has a lowest and a highest value.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Basic</h2>
        <p className="text-sm text-muted-foreground">
          The ring runs from <code className="text-xs bg-muted px-1 rounded">min</code> to{' '}
          <code className="text-xs bg-muted px-1 rounded">max</code>, 0 to 100 unless you say otherwise. The middle
          shows the value, or your own{' '}
          <code className="text-xs bg-muted px-1 rounded">label</code>, with a{' '}
          <code className="text-xs bg-muted px-1 rounded">sublabel</code> below it.
        </p>
        <RadialGaugeExamples section="basic" />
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
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Zones</h2>
        <p className="text-sm text-muted-foreground">
          Pass <code className="text-xs bg-muted px-1 rounded">zones</code> to colour the ring by its value. Move the
          slider to see it change.
        </p>
        <RadialGaugeExamples section="zones" />
        <CodeBlock code={zonesCode} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Sizes</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded">sm</code> is 80 pixels wide,{' '}
          <code className="text-xs bg-muted px-1 rounded">md</code> 120 and{' '}
          <code className="text-xs bg-muted px-1 rounded">lg</code> 160. The text grows with the ring.
        </p>
        <RadialGaugeExamples section="sizes" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Set custom properties on the gauge or on anything around it. What you leave out follows the theme. Text sizes
          are in units of the drawing, which scales as a whole;{' '}
          <code className="text-xs bg-muted px-1 rounded">radialGaugeTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={radialGaugeProps} />
      </section>
    </div>
  )
}
