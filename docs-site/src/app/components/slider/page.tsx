import { SliderExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const sliderProps = [
  {
    name: 'value',
    type: 'number',
    description: 'The current value of the slider (controlled).',
  },
  {
    name: 'defaultValue',
    type: 'number',
    default: 'min',
    description: 'Initial value when uncontrolled.',
  },
  {
    name: 'min',
    type: 'number',
    default: '0',
    description: 'Minimum selectable value.',
  },
  {
    name: 'max',
    type: 'number',
    default: '100',
    description: 'Maximum selectable value.',
  },
  {
    name: 'step',
    type: 'number',
    default: '1',
    description: 'Granularity between selectable values.',
  },
  {
    name: 'onChange',
    type: '(value: number) => void',
    description: 'Called with the new value as the user drags the thumb.',
  },
  {
    name: 'onValueChange',
    type: '(value: number) => void',
    description: 'The same as `onChange`, under the name the other components use.',
  },
  {
    name: 'disabled',
    type: 'boolean',
    default: 'false',
    description: 'Disables the slider.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes, such as a width.',
  },
]

const usageCode = `import { useState } from 'react'
import { Slider } from '@refraction-ui/react'

export function BrightnessControl() {
  const [value, setValue] = useState(40)

  return <Slider aria-label="Brightness" value={value} onValueChange={setValue} />
}`

const astroCode = `---
import { Slider } from '@refraction-ui/astro'
---

<Slider defaultValue={40} aria-label="Brightness" />

<script>
  document.addEventListener('rfr-value-change', (event) => {
    console.log((event as CustomEvent).detail.value)
  })
</script>`

const brandCode = `/* Once for the whole app, or on any element around some of them. */
:root {
  --rfr-slider-track-height: 1rem;
  --rfr-slider-track-radius: 0.25rem;
  --rfr-slider-track-bg-filled: hsl(var(--success));
  --rfr-slider-thumb-size: 1.5rem;
  --rfr-slider-thumb-radius: 0.25rem;
  --rfr-slider-thumb-border: hsl(var(--foreground));
}`

export default function SliderPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Slider</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          Picks a number from a range. It is a native range input, so the keyboard, touch and screen readers
          work as people expect.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Example</h2>
        <p className="text-sm text-muted-foreground">
          Drag the thumb, press anywhere on the track, or use the arrow keys, Page Up, Page Down, Home and End. On a touch
          screen it is 2.5rem tall, so that a finger finds it.
        </p>
        <SliderExamples section="default" />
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
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Steps and limits</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded">step</code> is how far it moves at a time,{' '}
          <code className="text-xs bg-muted px-1 rounded">min</code> and{' '}
          <code className="text-xs bg-muted px-1 rounded">max</code> are its two ends. The volume goes by 5, the temperature by
          half a degree from 10 to 28.
        </p>
        <SliderExamples section="range" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Disabled</h2>
        <p className="text-sm text-muted-foreground">It shows its value, and nobody can move it.</p>
        <SliderExamples section="disabled" />
      </section>

      <div className="h-px bg-border" />

      {/* Branding */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Track, thumb, halo and size are custom properties. Each one left out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded">sliderTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={sliderProps} />
      </section>
    </div>
  )
}
