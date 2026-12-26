import { ChecklistExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const checklistProps = [
  {
    name: 'items',
    type: 'ChecklistItemData[]',
    description: 'The items, when your own state holds them. Change them in `onChange`.',
  },
  {
    name: 'defaultItems',
    type: 'ChecklistItemData[]',
    description: 'The items to start with, when the checklist keeps its own state.',
  },
  {
    name: 'onChange',
    type: '(items: ChecklistItemData[]) => void',
    description: 'Called with all the items after one is ticked or cleared.',
  },
  {
    name: 'onItemToggle',
    type: '(id: string) => void',
    description: 'Called with the `id` of the item that was ticked or cleared.',
  },
  {
    name: 'showProgress',
    type: 'boolean',
    default: 'false',
    description: 'Shows how many items are done below the list, such as `2/4 completed`.',
  },
  {
    name: 'disabled',
    type: 'boolean',
    default: 'false',
    description: 'Turns every item off. They take no press and look faded, and still show what is done.',
  },
  {
    name: 'aria-label',
    type: 'string',
    description: 'Names the list for screen readers, or `aria-labelledby` with the `id` of a title on the page.',
  },
]

const itemProps = [
  {
    name: 'id',
    type: 'string',
    description: 'Tells the items apart. No two may be the same.',
  },
  {
    name: 'label',
    type: 'string',
    description: 'What is to be done.',
  },
  {
    name: 'checked',
    type: 'boolean',
    default: 'false',
    description: 'Whether it is done.',
  },
  {
    name: 'description',
    type: 'string',
    description: 'A line of detail below the label.',
  },
  {
    name: 'disabled',
    type: 'boolean',
    default: 'false',
    description: 'Turns this item off, such as one that waits for another.',
  },
]

const usageCode = `import { useState } from 'react'
import { Checklist, type ChecklistItemData } from '@refraction-ui/react'

const beforeTheTrip: ChecklistItemData[] = [
  { id: 'passport', label: 'Renew the passport', checked: true },
  { id: 'insurance', label: 'Buy travel insurance' },
  { id: 'seats', label: 'Choose seats' },
]

export function TripChecklist() {
  const [items, setItems] = useState(beforeTheTrip)
  return <Checklist items={items} onChange={setItems} />
}`

const astroCode = `---
import { Checklist } from '@refraction-ui/astro'

const beforeTheTrip = [
  { id: 'passport', label: 'Renew the passport', checked: true },
  { id: 'insurance', label: 'Buy travel insurance' },
  { id: 'seats', label: 'Choose seats' },
]
---

<Checklist items={beforeTheTrip} />

<script>
  document.addEventListener('rfr-checklist-change', (event) => {
    const { id, checked } = (event as CustomEvent).detail
    // Save it.
  })
</script>`

const brandCode = `/* Once for the whole app, or on any element around some of them. */
:root {
  --rfr-checklist-item-padding-y: 0.75rem;
  --rfr-checklist-font-size: 1rem;
  --rfr-checklist-box-size: 1.25rem;
  --rfr-checklist-box-radius: var(--radius-pill);
  --rfr-checklist-box-bg-checked: hsl(var(--success));
  --rfr-checklist-box-fg: hsl(var(--success-foreground));
}`

export default function ChecklistPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Checklist</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A list of things to do. Press an item to tick it: its label is struck through and steps back, so that what is
          left stands out.
        </p>
      </div>

      <section className="space-y-4">
        <ChecklistExamples section="basic" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <p className="text-sm text-muted-foreground">
          Keep the items in your own state with <code className="text-xs bg-muted px-1 rounded">items</code> and{' '}
          <code className="text-xs bg-muted px-1 rounded">onChange</code>, or give{' '}
          <code className="text-xs bg-muted px-1 rounded">defaultItems</code> and let the checklist keep them. In Astro it
          always keeps them, and sends an event for each change.
        </p>
        <CodeBlock frameworks={{ react: usageCode, astro: astroCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Progress</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded">showProgress</code> counts what is done below the list.
        </p>
        <ChecklistExamples section="progress" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Descriptions</h2>
        <p className="text-sm text-muted-foreground">
          An item with a <code className="text-xs bg-muted px-1 rounded">description</code> shows it below its label.
        </p>
        <ChecklistExamples section="descriptions" />
      </section>

      <div className="h-px bg-border" />

      {/* Branding */}
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Boxes, rows, text and the room between them are custom properties. Each one left out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded">checklistTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={checklistProps} />
        <h3 className="pt-2 text-base font-semibold tracking-tight text-foreground">ChecklistItemData</h3>
        <PropsTable props={itemProps} />
      </section>
    </div>
  )
}
