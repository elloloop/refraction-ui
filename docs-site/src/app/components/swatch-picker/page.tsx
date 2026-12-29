import { SwatchPickerExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const swatchPickerProps = [
  { name: 'label', type: 'string', description: 'Name of the group, read out by a screen reader. Required.' },
  {
    name: 'options',
    type: 'SwatchOption[]',
    description: 'The colours on offer. Each has a `value`, a `label` that is read out and shown in a tooltip over the swatch, and what paints it: a `swatchClassName`, such as `bg-category-5`, or a `color`, such as `#0d9488`.',
  },
  { name: 'value', type: 'string', description: 'The chosen colour. When no option has it, the first is shown as chosen.' },
  { name: 'onChange', type: '(value: string) => void', description: 'Called with the value of the colour a person chose.' },
  { name: 'name', type: 'string', description: 'Name the radios share, under which a form sends the choice. One is made when left out.' },
  { name: 'disabled', type: 'boolean', default: 'false', description: 'Takes no choice and looks faded. The chosen colour still shows.' },
  { name: 'className', type: 'string', description: 'Additional CSS classes for the row of swatches.' },
]

const usageCode = `import { useState } from 'react'
import { SwatchPicker } from '@refraction-ui/react'

const colours = [
  { value: 'grey', label: 'Grey', swatchClassName: 'bg-muted-foreground' },
  { value: 'blue', label: 'Blue', swatchClassName: 'bg-category-5' },
  { value: 'green', label: 'Green', swatchClassName: 'bg-category-6' },
]

export function LabelColour() {
  const [colour, setColour] = useState('blue')
  return <SwatchPicker label="Label colour" options={colours} value={colour} onChange={setColour} />
}`

const brandCode = `/* Once for the whole app, or on any element around some of them. */
:root {
  --rfr-swatch-picker-size: 2.5rem;
  --rfr-swatch-picker-radius: 0.5rem;
  --rfr-swatch-picker-gap: 1rem;
  --rfr-swatch-picker-border-checked: hsl(var(--primary));
}`

export default function SwatchPickerPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Swatch Picker</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          One colour from a few, as round swatches. It is a group of native radios, so the arrow keys move between
          the colours and a screen reader says the name of each.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Choosing a colour</h2>
        <p className="text-sm text-muted-foreground">
          The chosen swatch is ringed and ticked. Paint each one with a colour of the theme, such as{' '}
          <code className="text-xs bg-muted px-1 rounded">bg-category-5</code>, and it is right in light and dark. Give a{' '}
          <code className="text-xs bg-muted px-1 rounded">color</code> in place of the class for one that is only known while the
          app runs. The arrow keys, Home and End move the choice.
        </p>
        <SwatchPickerExamples section="basic" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode }} />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Disabled</h2>
        <p className="text-sm text-muted-foreground">A disabled picker still shows the chosen colour.</p>
        <SwatchPickerExamples section="disabled" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Size, corners, gap, rings and tick are custom properties. Each one left out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded">swatchPickerTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={swatchPickerProps} />
      </section>
    </div>
  )
}
