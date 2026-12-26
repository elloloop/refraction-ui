import { SelectExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const selectProps = [
  { name: 'value', type: 'string', description: 'The chosen value, when your page keeps it. In Astro it is the value chosen at first.' },
  { name: 'defaultValue', type: 'string', description: 'The value chosen at first, when the select keeps it. React only.' },
  { name: 'onValueChange', type: '(value: string) => void', description: 'Called with the new value. In Astro, listen for `change` on the select: `event.detail.value`.' },
  { name: 'disabled', type: 'boolean', default: 'false', description: 'Nobody can open it.' },
  { name: 'placeholder', type: 'string', default: "'Select an option'", description: 'Shown by `SelectValue` while nothing is chosen.' },
  { name: 'name', type: 'string', description: 'Sends the value with a form, under this name. Astro only.' },
  { name: 'className', type: 'string', description: 'Class for the wrapper the list floats in.' },
  { name: 'SelectTrigger', type: "{ size?: 'sm' | 'default' | 'lg' } & ButtonHTMLAttributes", description: 'The field. Name it with a `label` for its `id`, or with `aria-label`. `aria-invalid` gives it the colour of an error. Your own `onClick` and `onKeyDown` are called first, and `preventDefault()` in them keeps the list as it is.' },
  { name: 'SelectValue', type: '{ placeholder?: ReactNode; children?: ReactNode }', description: 'Inside `SelectTrigger`: the label of the chosen item, or the placeholder.' },
  { name: 'SelectContent', type: 'HTMLAttributes<HTMLDivElement>', description: 'The list.' },
  { name: 'SelectItem', type: '{ value: string; disabled?: boolean }', description: 'One choice. What is inside it is its label. `preventDefault()` in your own `onClick` or `onKeyDown` keeps it from being chosen.' },
]

const usageCode = `import { useState } from 'react'
import { Select, SelectTrigger, SelectValue, SelectContent, SelectItem } from '@refraction-ui/react'

export function RoleField() {
  const [role, setRole] = useState('editor')
  return (
    <>
      <label htmlFor="role">Role</label>
      <Select value={role} onValueChange={setRole}>
        <SelectTrigger id="role">
          <SelectValue />
        </SelectTrigger>
        <SelectContent>
          <SelectItem value="viewer">Viewer</SelectItem>
          <SelectItem value="commenter">Commenter</SelectItem>
          <SelectItem value="editor">Editor</SelectItem>
          <SelectItem value="owner">Owner</SelectItem>
        </SelectContent>
      </Select>
    </>
  )
}`

const astroUsageCode = `---
import { Select, SelectTrigger, SelectValue, SelectContent, SelectItem } from '@refraction-ui/astro'
---

<label for="role">Role</label>
<Select data-role name="role" value="editor">
  <SelectTrigger id="role">
    <SelectValue />
  </SelectTrigger>
  <SelectContent>
    <SelectItem value="viewer">Viewer</SelectItem>
    <SelectItem value="commenter">Commenter</SelectItem>
    <SelectItem value="editor">Editor</SelectItem>
    <SelectItem value="owner">Owner</SelectItem>
  </SelectContent>
</Select>

<script>
  document.querySelector('[data-role]')?.addEventListener('change', (event) => {
    console.log((event as CustomEvent).detail.value)
  })
</script>`

const brandCode = `/* Once for the whole app, or on any element around it. */
:root {
  --rfr-select-radius: 0;
  --rfr-select-height: 3rem;
  --rfr-select-padding-x: 1rem;
  --rfr-select-border: hsl(var(--foreground));
  --rfr-select-ring: hsl(var(--primary));
  --rfr-select-shadow: none;

  /* The list looks like every other menu. */
  --rfr-menu-radius: 0;
  --rfr-menu-item-height: 2.5rem;
  --rfr-menu-item-bg-active: hsl(var(--primary));
  --rfr-menu-item-fg-active: hsl(var(--primary-foreground));
}`

export default function SelectPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Select</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A field that opens a list to choose one thing from, with the mouse, by touch or from the keyboard.
        </p>
      </div>

      {/* Live Example — first */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Basic</h2>
        <p className="text-sm text-muted-foreground">
          One with a choice made, and one that waits for it. The arrow keys open the list, the up arrow at its end, and go through it; Enter chooses.
        </p>
        <SelectExamples section="basic" />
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

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">The open list</h2>
        <p className="text-sm text-muted-foreground">
          A check marks the choice, and the highlight follows the pointer and the keys. A{' '}
          <code className="text-xs bg-muted px-1 rounded">disabled</code> item is passed by.
        </p>
        <SelectExamples section="open" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Sizes</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded">size</code> on the trigger. Each is as high as an input of that size.
        </p>
        <SelectExamples section="sizes" />
      </section>

      {/* States */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">States</h2>
        <p className="text-sm text-muted-foreground">
          One that still needs a choice, with <code className="text-xs bg-muted px-1 rounded">aria-invalid</code> on its
          trigger, and one that is disabled.
        </p>
        <SelectExamples section="states" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Fill, outline, corners, height, type and shadow of the field are custom properties, and so is the look of its list. Each one left out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded">selectTokens</code> lists those of the field, and{' '}
          <code className="text-xs bg-muted px-1 rounded">menuTokens</code> those of every list.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      {/* Props */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={selectProps} />
      </section>
    </div>
  )
}
