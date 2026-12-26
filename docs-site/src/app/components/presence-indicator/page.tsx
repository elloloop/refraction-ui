import { PresenceIndicatorExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const presenceProps = [
  { name: 'status', type: "'online' | 'away' | 'busy' | 'dnd' | 'offline'", description: 'What the person is doing now.' },
  { name: 'showLabel', type: 'boolean', default: 'false', description: 'Shows the status in words beside the dot. Without it, only a screen reader says them.' },
  { name: 'label', type: 'string', description: 'Your own words for the status, such as “In a meeting”.' },
  { name: 'size', type: "'sm' | 'md' | 'lg'", default: "'md'", description: 'Size of the dot.' },
  { name: 'className', type: 'string', description: 'Additional CSS classes. The other attributes of a `span` are passed on too.' },
]

const usageCode = `import { PresenceIndicator } from '@refraction-ui/react'

export function Person({ name, status }) {
  return (
    <li className="flex items-center gap-3">
      <span className="flex-1 font-medium">{name}</span>
      <PresenceIndicator status={status} showLabel />
    </li>
  )
}`

const astroUsageCode = `---
import { PresenceIndicator } from '@refraction-ui/astro'

const { name, status } = Astro.props
---

<li class="flex items-center gap-3">
  <span class="flex-1 font-medium">{name}</span>
  <PresenceIndicator status={status} showLabel />
</li>`

const labelCode = `<PresenceIndicator status="busy" label="In a meeting" showLabel />`

const brandCode = `/* Once for the whole app, or on any element around some of them. */
:root {
  --rfr-presence-indicator-online-bg: hsl(var(--primary));
  --rfr-presence-indicator-size: 0.5rem;
  --rfr-presence-indicator-radius: 1px;
  --rfr-presence-indicator-fg: hsl(var(--foreground));
  --rfr-presence-indicator-font-weight: 600;
}`

export default function PresenceIndicatorPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Presence Indicator</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A coloured dot that says who is online, away, busy or offline, with or without the words beside it.
        </p>
      </div>
      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Basic</h2>
        <p className="text-sm text-muted-foreground">A status beside each name, one of them in its own words.</p>
        <PresenceIndicatorExamples section="basic" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroUsageCode }} />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Statuses</h2>
        <p className="text-sm text-muted-foreground">
          Five statuses, each with its usual words. Pass{' '}
          <code className="text-xs bg-muted px-1 rounded">label</code> to say it in your own.
        </p>
        <PresenceIndicatorExamples section="statuses" />
        <CodeBlock code={labelCode} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Sizes</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded">size</code> changes the dot:{' '}
          <code className="text-xs bg-muted px-1 rounded">sm</code>,{' '}
          <code className="text-xs bg-muted px-1 rounded">md</code> and{' '}
          <code className="text-xs bg-muted px-1 rounded">lg</code>. The words keep their size.
        </p>
        <PresenceIndicatorExamples section="sizes" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The colour of each status, the size and shape of the dot and the words are custom properties. The dots
          of Avatar and AvatarGroup take the same colours. What you leave out follows the theme;{' '}
          <code className="text-xs bg-muted px-1 rounded">presenceIndicatorTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={presenceProps} />
      </section>
    </div>
  )
}
