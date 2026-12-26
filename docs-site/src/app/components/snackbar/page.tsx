import { SnackbarExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const snackbarProps = [
  { name: 'open', type: 'boolean', description: 'Whether it shows. Opening it again, or giving it a new `message`, restarts its time.' },
  { name: 'message', type: 'React.ReactNode', description: 'What happened, in a few words.' },
  { name: 'actionLabel', type: 'string', description: 'The one action it offers, such as "Undo". None when left out.' },
  { name: 'onAction', type: '() => void', description: 'Takes the action. The snackbar then closes with the reason `action`.' },
  { name: 'onClose', type: "(reason: 'timeout' | 'action' | 'dismiss') => void", description: 'Called once when it closes, with why.' },
  { name: 'duration', type: 'number', default: '6000', description: 'Milliseconds it stays while not pointed at or focused. 0 keeps it until it is acted on.' },
  { name: 'dismissLabel', type: 'string', default: "'Dismiss'", description: 'The accessible name of the dismiss button.' },
  { name: 'container', type: 'Element | null', description: 'Where it renders. `document.body` by default, so that no scrolling parent holds it.' },
  { name: 'className', type: 'string', description: 'Additional CSS classes for the bar.' },
]

const usageCode = `import { useState } from 'react'
import { Button, Snackbar } from '@refraction-ui/react'

export function ArchiveButton({ archive, restore }: { archive: () => void; restore: () => void }) {
  const [open, setOpen] = useState(false)

  function handleArchive() {
    archive()
    setOpen(true)
  }

  return (
    <>
      <Button onClick={handleArchive}>Archive</Button>
      <Snackbar
        open={open}
        message="Message archived"
        actionLabel="Undo"
        onAction={restore}
        onClose={() => setOpen(false)}
      />
    </>
  )
}`

const dockCode = `.has-player {
  --snackbar-dock-height: 4rem;
}`

const brandCode = `/* Once for the whole app. */
:root {
  --rfr-snackbar-bg: hsl(var(--foreground));
  --rfr-snackbar-fg: hsl(var(--background));
  --rfr-snackbar-action-fg: hsl(var(--background));
  --rfr-snackbar-dismiss-fg: hsl(var(--background) / 0.7);
  --rfr-snackbar-radius: var(--radius-pill);
  --rfr-snackbar-border-width: 0px;
}`

export default function SnackbarPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Snackbar</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A short message about something that just happened, with at most one action, such as Undo. It closes by
          itself, and waits while a person points at it or has focus inside it, where Escape dismisses it.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Example</h2>
        <p className="text-sm text-muted-foreground">
          Archive a message, and take it back with Undo. On your page the bar sits at the bottom of the window. When several
          messages can be on screen at once, use a Toast.
        </p>
        <SnackbarExamples section="action" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode }} />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Message only</h2>
        <p className="text-sm text-muted-foreground">Without an action it still has its dismiss button. A screen reader reads it once it has finished what it was saying.</p>
        <SnackbarExamples section="plain" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Above a bar at the bottom</h2>
        <p className="text-sm text-muted-foreground">
          On a phone it stands above a Bottom Nav or an Adaptive Tab Nav that is docked there. When your page has another
          bar at the bottom, say how tall it is.
        </p>
        <CodeBlock code={dockCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Fill, outline, corners, room, type, shadow and motion are custom properties. Each one left out follows the
          theme; <code className="text-xs bg-muted px-1 rounded">snackbarTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={snackbarProps} />
      </section>
    </div>
  )
}
