import { SwitchExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const switchProps = [
  { name: 'checked', type: 'boolean', default: 'false', description: 'Whether the switch is on.' },
  { name: 'onCheckedChange', type: '(checked: boolean) => void', description: 'Called with the new state when a person presses the switch.' },
  { name: 'disabled', type: 'boolean', default: 'false', description: 'Takes no press and looks faded. Its state still shows.' },
  { name: 'size', type: "'sm' | 'default' | 'lg'", default: "'default'", description: 'Small is 16 px high, default 20 px and large 24 px.' },
  { name: 'className', type: 'string', description: 'Additional CSS classes to apply.' },
]

const usageCode = `import { useState } from 'react'
import { Switch } from '@refraction-ui/react'

export function WeeklySummary() {
  const [on, setOn] = useState(true)

  return (
    <label>
      Weekly summary
      <Switch checked={on} onCheckedChange={setOn} />
    </label>
  )
}`

const astroCode = `---
import { Switch } from '@refraction-ui/astro'
---

<!-- With a name, a form sends "true" or "false". -->
<label>
  Weekly summary
  <Switch name="summary" checked />
</label>`

const brandCode = `/* Once for the whole app, or on any element around some of them. */
:root {
  --rfr-switch-width: 3rem;
  --rfr-switch-height: 1.75rem;
  --rfr-switch-gap: 4px;
  --rfr-switch-radius: 0.5rem;
  --rfr-switch-bg-checked: hsl(var(--success));
}`

export default function SwitchPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Switch</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          Turns one setting on or off, and takes effect at once. For a choice that waits for a Save
          button, use a Checkbox.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">A list of settings</h2>
        <p className="text-sm text-muted-foreground">
          Each switch is named by its title and described by the line under it. One that cannot be
          changed is disabled, and the line says why.
        </p>
        <SwitchExamples section="settings" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <p className="text-sm text-muted-foreground">
          A switch needs a name: a <code className="text-xs bg-muted px-1 rounded">{'<label>'}</code> around it, or{' '}
          <code className="text-xs bg-muted px-1 rounded">aria-label</code> where no words are shown.
        </p>
        <CodeBlock frameworks={{ react: usageCode, astro: astroCode }} />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Sizes</h2>
        <p className="text-sm text-muted-foreground">
          Small for a dense table or toolbar, large for a touch screen. To a finger every size is at
          least 44 px each way, without being drawn larger. Leave that much between the middles of two
          switches.
        </p>
        <SwitchExamples section="sizes" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">States</h2>
        <p className="text-sm text-muted-foreground">On and off, and both of them disabled.</p>
        <SwitchExamples section="states" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Track, thumb, corners and size are custom properties. Each one left out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded">switchTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={switchProps} />
      </section>
    </div>
  )
}
