'use client'

import * as React from 'react'
import { ShortcutsDialog, type ShortcutsDialogShortcut } from '@refraction-ui/react-shortcuts-dialog'
import { useShortcut } from '@refraction-ui/react-keyboard-shortcut'
import { Button } from '@refraction-ui/react-button'
import { Keycap } from '@refraction-ui/react-keycap'
import { ShortcutsInPlace } from './in-place'

export type ShortcutsDialogExampleSection = 'basic' | 'defaults' | 'static' | 'localised'

interface ShortcutsDialogExamplesProps {
  section: ShortcutsDialogExampleSection
}

/** Shortcuts the inbox demo registers with useShortcut, so the dialog lists them live. */
const INBOX_SHORTCUTS = [
  { shortcut: 'Alt+J', description: 'Next conversation', group: 'Navigation' },
  { shortcut: 'Alt+K', description: 'Previous conversation', group: 'Navigation' },
  { shortcut: 'Alt+E', description: 'Archive', group: 'Messages' },
  { shortcut: 'Alt+R', description: 'Reply', group: 'Messages' },
] as const

/** The rows the dialog of the inbox has, with the one it adds for itself. */
const INBOX_ROWS: ShortcutsDialogShortcut[] = [
  { keys: ['Mod', '/'], description: 'Show keyboard shortcuts' },
  { keys: ['?'], description: 'Show keyboard shortcuts' },
  ...INBOX_SHORTCUTS.map(({ shortcut, ...item }) => ({ ...item, keys: shortcut.split('+') })),
]

/** Shortcuts handled outside useShortcut (e.g. by an editor), passed in directly. */
const EDITOR_SHORTCUTS: ShortcutsDialogShortcut[] = [
  { keys: ['Mod', 'B'], description: 'Bold', group: 'Formatting' },
  { keys: ['Mod', 'I'], description: 'Italic', group: 'Formatting' },
  { keys: ['Mod', 'Shift', 'X'], description: 'Strikethrough', group: 'Formatting' },
  { keys: ['Mod', 'Enter'], description: 'Send message', group: 'Composer' },
  { keys: ['Shift', 'Enter'], description: 'New line', group: 'Composer' },
  { keys: ['ArrowUp'], description: 'Edit last message', group: 'Composer' },
]

const GERMAN_LABELS = {
  title: 'Tastenkürzel',
  description: 'Drücken Sie eine Kombination außerhalb eines Textfelds.',
  searchLabel: 'Tastenkürzel durchsuchen',
  searchPlaceholder: 'Nach Aktion oder Taste suchen…',
  empty: 'Keine Tastenkürzel gefunden.',
  close: 'Schließen',
  openShortcut: 'Tastenkürzel anzeigen',
  alternative: 'oder',
  resultCount: (count: number) => (count === 1 ? '1 Tastenkürzel' : `${count} Tastenkürzel`),
}

function Panel({ children }: { children: React.ReactNode }) {
  return <div className="space-y-4 rounded-xl border border-border bg-card p-4 sm:p-8">{children}</div>
}

function RegisteredShortcut({
  shortcut,
  description,
  group,
  onRun,
}: (typeof INBOX_SHORTCUTS)[number] & { onRun: (description: string) => void }) {
  const onTrigger = React.useCallback(() => onRun(description), [onRun, description])
  useShortcut({ shortcut, description, group, onTrigger })
  return null
}

/** The live demo: the only example that listens for ⌘/ / Ctrl+/ and ?, so one dialog opens. */
function InboxExample() {
  const [lastAction, setLastAction] = React.useState<string>()
  return (
    <Panel>
      {INBOX_SHORTCUTS.map((item) => (
        <RegisteredShortcut key={item.shortcut} {...item} onRun={setLastAction} />
      ))}
      {/* A picture of the open dialog: the real one lies over the page and takes the focus. */}
      <div inert className="mx-auto max-w-lg">
        <ShortcutsInPlace shortcuts={INBOX_ROWS} className="w-full!" />
      </div>
      <div className="flex flex-col items-center gap-3 text-center text-sm text-muted-foreground">
        <ShortcutsDialog trigger={<Button>Open the real one</Button>} />
        <p>
          Or press <Keycap legend="?" size="sm" />, or <Keycap legend="Mod" size="sm" />{' '}
          <Keycap legend="/" size="sm" />.
        </p>
        <p aria-live="polite">
          {lastAction ? (
            <>
              You pressed the keys for <span className="font-medium text-foreground">{lastAction}</span>.
            </>
          ) : (
            'The four of the inbox work too. Try one.'
          )}
        </p>
      </div>
    </Panel>
  )
}

export function ShortcutsDialogExamples({ section }: ShortcutsDialogExamplesProps) {
  if (section === 'basic') return <InboxExample />

  if (section === 'defaults') {
    return (
      <Panel>
        <ShortcutsDialog
          includeDefaults
          openShortcut={false}
          trigger={<Button variant="outline">Show default shortcuts</Button>}
        />
      </Panel>
    )
  }

  if (section === 'static') {
    return (
      <Panel>
        <ShortcutsDialog
          shortcuts={EDITOR_SHORTCUTS}
          groupOrder={['Composer', 'Formatting']}
          openShortcut={false}
          trigger={<Button variant="outline">Editor shortcuts</Button>}
        />
      </Panel>
    )
  }

  if (section === 'localised') {
    return (
      <Panel>
        <ShortcutsDialog
          shortcuts={EDITOR_SHORTCUTS.slice(0, 2)}
          labels={GERMAN_LABELS}
          openShortcut={false}
          trigger={<Button variant="outline">Tastenkürzel</Button>}
        />
      </Panel>
    )
  }

  return null
}
