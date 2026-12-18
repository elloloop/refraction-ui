import { SwatchPickerExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const swatchPickerProps = [
  { name: 'label', type: 'string', description: 'The accessible name of the group, such as "Colour".' },
  {
    name: 'options',
    type: 'SwatchOption[]',
    description: 'The colours on offer. Each has a `value`, a `label` that is read out, and a `swatchClassName` token class that paints it.',
  },
  { name: 'value', type: 'string', description: 'The chosen colour. When no option has it, the first is shown as chosen.' },
  { name: 'onChange', type: '(value) => void', description: 'Called with the colour a person chose.' },
  { name: 'name', type: 'string', description: 'The name the radios share. One is made when left out.' },
  { name: 'disabled', type: 'boolean', default: 'false', description: 'Offers nothing to choose.' },
  { name: 'className', type: 'string', description: 'Additional CSS classes for the row of swatches.' },
]

const usageCode = `import { useState } from 'react'
import { SwatchPicker } from '@refraction-ui/react'

const colours = [
  { value: 'neutral', label: 'Neutral', swatchClassName: 'bg-muted-foreground' },
  { value: 'primary', label: 'Primary', swatchClassName: 'bg-primary' },
  { value: 'destructive', label: 'Destructive', swatchClassName: 'bg-destructive' },
]

export function LabelColour() {
  const [colour, setColour] = useState('primary')
  return <SwatchPicker label="Label colour" options={colours} value={colour} onChange={setColour} />
}`

export default function SwatchPickerPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-primary/10 px-2 py-0.5 text-xs font-medium text-primary">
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
          The chosen swatch is ringed and ticked. Paint each swatch with a token class, so that it follows the theme.
        </p>
        <SwatchPickerExamples section="basic" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Disabled</h2>
        <p className="text-sm text-muted-foreground">A disabled picker still shows the chosen colour.</p>
        <SwatchPickerExamples section="disabled" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: '<!-- Astro implementation pending -->' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={swatchPickerProps} />
      </section>
    </div>
  )
}
