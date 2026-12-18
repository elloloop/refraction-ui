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
import { Snackbar } from '@refraction-ui/react'

export function ArchiveButton({ archive, restore }: { archive: () => void; restore: () => void }) {
  const [open, setOpen] = useState(false)
  return (
    <>
      <button onClick={() => { archive(); setOpen(true) }}>Archive</button>
      <Snackbar open={open} message="Item archived" actionLabel="Undo" onAction={restore} onClose={() => setOpen(false)} />
    </>
  )
}`

export default function SnackbarPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-primary/10 px-2 py-0.5 text-xs font-medium text-primary">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Snackbar</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A short message about something that just happened, with at most one action, such as Undo. It closes by
          itself, and waits while a person points at it or has focus inside it.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">With an action</h2>
        <p className="text-sm text-muted-foreground">
          Taking the action closes it with the reason <code className="text-xs bg-muted px-1 rounded">action</code>.
          Use a Toast instead when several messages can be on screen at once.
        </p>
        <SnackbarExamples section="action" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Message only</h2>
        <p className="text-sm text-muted-foreground">Without an action it still has a dismiss button, and is announced politely.</p>
        <SnackbarExamples section="plain" />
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
        <PropsTable props={snackbarProps} />
      </section>
    </div>
  )
}
