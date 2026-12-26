import { StatusIndicatorExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const statusProps = [
  {
    name: 'type',
    type: "'success' | 'error' | 'warning' | 'info' | 'pending' | 'neutral'",
    description: 'What the status is. Sets the colour of the dot, and the label when you give none: `Success`, `Error` and so on.',
  },
  {
    name: 'label',
    type: 'string',
    description: 'The status in words. It is shown beside the dot and read out by a screen reader, and wins over `children`.',
  },
  {
    name: 'children',
    type: 'ReactNode',
    description:
      'The label, when it needs more than plain text. In Astro it is the default slot. Plain text also becomes the `aria-label`; with markup that is the name of the type.',
  },
  {
    name: 'pulse',
    type: 'boolean',
    default: "type === 'pending'",
    description: 'Fades the dot in and out. It stays still for people who asked for less motion.',
  },
  {
    name: 'showLabel',
    type: 'boolean',
    default: 'true',
    description:
      'Shows the label. With `false` only the dot is seen; the label stays its `aria-label`.',
  },
  { name: 'className', type: 'string', description: 'Additional CSS classes on the wrapper. The other attributes of a `span` go there too.' },
]

const usageCode = `import { StatusIndicator } from '@refraction-ui/react'

export function Connections() {
  return (
    <div className="flex flex-col gap-2">
      <StatusIndicator type="success" label="Operational" />

      {/* A label with markup in it */}
      <StatusIndicator type="warning">
        <strong>Search</strong> is slower than usual
      </StatusIndicator>

      {/* A dot alone; the label is still read out */}
      <StatusIndicator type="error" label="Webhooks are not delivering" showLabel={false} />
    </div>
  )
}`

const astroUsageCode = `---
import { StatusIndicator } from '@refraction-ui/astro'
---

<StatusIndicator type="success" label="Operational" />

<!-- A label with markup in it -->
<StatusIndicator type="warning">
  <strong>Search</strong> is slower than usual
</StatusIndicator>

<!-- A dot alone; the label is still read out -->
<StatusIndicator type="error" label="Webhooks are not delivering" showLabel={false} />`

const brandCode = `/* Once for the whole app, or on any element around some of them. */
:root {
  --rfr-status-indicator-size: 0.75rem;
  --rfr-status-indicator-radius: 3px;
  --rfr-status-indicator-gap: 0.625rem;
  --rfr-status-indicator-fg: hsl(var(--foreground));
  --rfr-status-indicator-font-weight: 600;
  --rfr-status-indicator-success-bg: hsl(var(--primary));
}`

export default function StatusIndicatorPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Status Indicator</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A coloured dot with the status in words beside it: whether a service is up, a device
          is ready or a connection is coming back. The dot can pulse while something is going on.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Types</h2>
        <p className="text-sm text-muted-foreground">
          There are six, each with its own colour. A{' '}
          <code className="text-xs bg-muted px-1 rounded">pending</code> dot pulses by itself; the
          others do with <code className="text-xs bg-muted px-1 rounded">pulse</code>.
        </p>
        <StatusIndicatorExamples section="basic" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock
          frameworks={{ react: usageCode, astro: astroUsageCode }}
        />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">A label with markup</h2>
        <p className="text-sm text-muted-foreground">
          Without a <code className="text-xs bg-muted px-1 rounded">label</code>, whatever is
          between the tags is the label. Plain text is read out with the status as well.
        </p>
        <StatusIndicatorExamples section="children" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Dot only</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded">showLabel={'{false}'}</code> hides the
          words where a table has no room for them. The label is still read out, so give every
          dot one.
        </p>
        <StatusIndicatorExamples section="show-label" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The colour of each status, the size and shape of the dot, the words and the pulse are custom properties. Each one left out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">statusIndicatorTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={statusProps} />
      </section>
    </div>
  )
}
