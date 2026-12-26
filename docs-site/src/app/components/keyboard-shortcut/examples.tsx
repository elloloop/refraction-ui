'use client'

import { useState, useSyncExternalStore, type ReactNode } from 'react'
import { Button } from '@refraction-ui/react-button'
import {
  KeyboardShortcut,
  ShortcutBadge,
  ShortcutHint,
  ShortcutProvider,
  useShortcut,
} from '@refraction-ui/react-keyboard-shortcut'
import { cast, Face, Glyph, type GlyphName } from '../cast'

interface KeyboardShortcutExamplesProps {
  section: 'basic' | 'listening' | 'hints'
}

function Panel({ children }: { children: ReactNode }) {
  return (
    <div className="rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 sm:p-6">
      <div className="mx-auto max-w-sm">{children}</div>
    </div>
  )
}

const subscribeToNothing = () => () => {}

/** ⌘ on a Mac and Ctrl elsewhere, the key a shortcut starts with. */
function useCommandKey() {
  return useSyncExternalStore(
    subscribeToNothing,
    () => (navigator.userAgent.includes('Mac') ? 'Meta' : 'Ctrl'),
    () => 'Ctrl',
  )
}

function CommandList() {
  const command = useCommandKey()
  const commands: { icon: GlyphName; label: string; keys: string[] }[] = [
    { icon: 'search', label: 'Search', keys: [command, 'K'] },
    { icon: 'file', label: 'New document', keys: [command, 'Shift', 'N'] },
    { icon: 'download', label: 'Save', keys: [command, 'S'] },
    { icon: 'trash', label: 'Move to trash', keys: [command, 'Backspace'] },
    { icon: 'settings', label: 'All shortcuts', keys: ['?'] },
  ]
  return (
    <Panel>
      <ul className="space-y-1 text-sm">
        {commands.map(({ icon, label, keys }) => (
          <li key={label} className="flex h-9 items-center gap-3 px-2 text-foreground">
            <Glyph name={icon} className="size-4 text-muted-foreground" />
            <span className="flex-1">{label}</span>
            <ShortcutBadge keys={keys} />
          </li>
        ))}
      </ul>
    </Panel>
  )
}

function Listening() {
  const [starred, setStarred] = useState(false)
  const [unread, setUnread] = useState(true)
  const [archived, setArchived] = useState(false)
  const actions: { icon: GlyphName; label: string; keys: string[]; run: () => void }[] = [
    { icon: 'star', label: starred ? 'Remove star' : 'Star', keys: ['S'], run: () => setStarred(!starred) },
    { icon: 'inbox', label: unread ? 'Mark as read' : 'Mark as unread', keys: ['U'], run: () => setUnread(!unread) },
    { icon: 'folder', label: archived ? 'Move to inbox' : 'Archive', keys: ['E'], run: () => setArchived(!archived) },
  ]
  return (
    <Panel>
      <div className="flex items-start gap-3 border-b border-border pb-4 text-sm">
        <Face who="katherine" size="sm" />
        <div className="min-w-0 flex-1">
          <p className={`text-foreground ${unread ? 'font-semibold' : 'font-medium'}`}>{cast.katherine}</p>
          <p className="text-muted-foreground">The numbers for Thursday are ready.</p>
        </div>
        <span className="flex items-center gap-2 text-xs text-muted-foreground" aria-live="polite">
          {archived ? 'Archived' : 'Inbox'}
          {starred && (
            <>
              <span className="sr-only">Starred</span>
              <Glyph name="star" className="size-4 text-foreground" />
            </>
          )}
        </span>
      </div>
      <div className="space-y-1 pt-3">
        {actions.map(({ icon, label, keys, run }) => (
          <div key={icon}>
            <KeyboardShortcut keys={keys} onTrigger={run} />
            <Button variant="ghost" className="w-full justify-start gap-3 px-2" onClick={run}>
              <Glyph name={icon} className="size-4 text-muted-foreground" />
              <span className="flex-1 text-left">{label}</span>
              <ShortcutBadge keys={keys} />
            </Button>
          </div>
        ))}
      </div>
    </Panel>
  )
}

function HintedAction({ icon, label, shortcut, onRun }: { icon: GlyphName; label: string; shortcut: string; onRun: () => void }) {
  useShortcut({ shortcut, onTrigger: onRun, description: label })
  return (
    <Button variant="outline" className="relative w-full justify-start gap-3" onClick={onRun}>
      <Glyph name={icon} className="size-4 text-muted-foreground" />
      {label}
      <ShortcutHint shortcut={shortcut} />
    </Button>
  )
}

function Hints() {
  const [done, setDone] = useState('')
  return (
    <ShortcutProvider>
      <Panel>
        <div className="space-y-2">
          <HintedAction icon="plus" label="New folder" shortcut="Alt+N" onRun={() => setDone('The folder is made.')} />
          <HintedAction icon="people" label="Share" shortcut="Alt+S" onRun={() => setDone('The link is copied.')} />
          <HintedAction icon="download" label="Export" shortcut="Alt+E" onRun={() => setDone('The export has started.')} />
        </div>
        <p className="mt-4 text-center text-xs text-muted-foreground" aria-live="polite">
          {done || 'Hold Alt, or Option on a Mac.'}
        </p>
      </Panel>
    </ShortcutProvider>
  )
}

export function KeyboardShortcutExamples({ section }: KeyboardShortcutExamplesProps) {
  if (section === 'basic') return <CommandList />
  if (section === 'listening') return <Listening />
  return <Hints />
}
