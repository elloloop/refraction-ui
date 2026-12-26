import { CheckboxExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const checkboxProps = [
  { name: 'checked', type: "boolean | 'indeterminate'", default: 'false', description: 'Whether the box is ticked. `indeterminate` draws a dash, for a box that stands for several others.' },
  { name: 'onCheckedChange', type: "(checked: CheckedState) => void", description: 'Called on a click and on the space bar, with the state the box would have next. A mixed box becomes ticked.' },
  { name: 'disabled', type: 'boolean', default: 'false', description: 'The box is dimmed, and cannot be clicked or focused.' },
  { name: 'aria-invalid', type: 'boolean', description: 'The choice is wrong, such as terms nobody agreed to: the outline takes the colour of an error, and a screen reader says so. A `Field` with an error sets it.' },
  { name: 'size', type: "'sm' | 'default' | 'lg'", default: "'default'", description: 'Size of the box: 14, 16 or 20 pixels.' },
  { name: 'className', type: 'string', description: 'Additional CSS classes.' },
]

const usageCode = `import { useState } from 'react'
import { Checkbox, type CheckedState } from '@refraction-ui/react'

export function Terms() {
  const [accepted, setAccepted] = useState<CheckedState>(false)
  return (
    <label className="flex items-center gap-2.5 text-sm">
      <Checkbox checked={accepted} onCheckedChange={setAccepted} />
      I accept the terms
    </label>
  )
}`

const astroCode = `---
import { Checkbox } from '@refraction-ui/astro'
---

<label class="flex items-center gap-2.5 text-sm">
  <Checkbox name="terms" />
  I accept the terms
</label>`

const brandCode = `/* Once for the whole app, or on any element around some of them. */
:root {
  --rfr-checkbox-size: 1.25rem;
  --rfr-checkbox-radius: var(--radius-pill);
  --rfr-checkbox-border: hsl(var(--foreground));
  --rfr-checkbox-bg-checked: hsl(var(--foreground));
  --rfr-checkbox-fg: hsl(var(--background));
}`

export default function CheckboxPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Checkbox</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A box to tick, for one choice or for several of a list. It can also show that only some of a group are ticked.
        </p>
      </div>

      {/* Live Example — first */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">States</h2>
        <p className="text-sm text-muted-foreground">A label around the box makes its words part of the target.</p>
        <CheckboxExamples section="states" />
      </section>

      {/* Install */}
      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      {/* Code */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroCode }} />
      </section>

      <div className="h-px bg-border" />

      {/* Group */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">One box for all</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded">indeterminate</code> shows that only some of the boxes under it
          are ticked. A click then ticks them all.
        </p>
        <CheckboxExamples section="group" />
      </section>

      {/* Sizes */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Sizes</h2>
        <p className="text-sm text-muted-foreground">
          Three sizes: small, default, and large. A finger presses an area of at least 44 pixels around each.
        </p>
        <CheckboxExamples section="sizes" />
      </section>

      <div className="h-px bg-border" />

      {/* Branding */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Fill, tick, outline, corners and size are custom properties. Each one left out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded">checkboxTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      {/* Props */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={checkboxProps} />
      </section>
    </div>
  )
}
