import type * as React from 'react'
import { ShortcutsDialogExamples } from './examples'
import { ShortcutsInPlace } from './in-place'

// Curated from the docs-site examples (real props/content).
const meta = { title: 'Overlays/ShortcutsDialog' }
export default meta

export const RegisteredShortcuts = { render: () => <ShortcutsDialogExamples section="basic" /> }
export const SaneDefaults = { render: () => <ShortcutsDialogExamples section="defaults" /> }
export const PassedShortcuts = { render: () => <ShortcutsDialogExamples section="static" /> }
export const Localised = { render: () => <ShortcutsDialogExamples section="localised" /> }

const SHORTCUTS = [
  { keys: ['Mod', '/'], description: 'Show keyboard shortcuts' },
  { keys: ['?'], description: 'Show keyboard shortcuts' },
  { keys: ['Mod', 'K'], description: 'Search', group: 'Navigation' },
  { keys: ['Alt', 'ArrowDown'], description: 'Next conversation', group: 'Navigation' },
  { keys: ['Alt', 'ArrowUp'], description: 'Previous conversation', group: 'Navigation' },
  { keys: ['Mod', 'Z'], description: 'Undo', group: 'Editing' },
  { keys: ['Mod', 'Shift', 'Z'], description: 'Redo', group: 'Editing' },
  {
    keys: ['Mod', 'Shift', 'Alt', 'Enter'],
    description: 'Paste what was copied last without any of its formatting',
    group: 'Editing',
  },
]

/** The whole list, one that scrolls, a search, nothing found, and a narrow screen. */
export const Everything = {
  render: () => (
    <div className="space-y-8">
      <ShortcutsInPlace
        shortcuts={SHORTCUTS}
        description="Press a combination with focus outside a text field."
        className="w-full!"
      />
      <div className="flex flex-wrap items-start gap-8">
        <ShortcutsInPlace shortcuts={SHORTCUTS} className="h-80 w-96!" />
        <div className="w-96 max-w-full space-y-8">
          <ShortcutsInPlace shortcuts={SHORTCUTS} query="undo" className="w-full!" />
          <ShortcutsInPlace shortcuts={SHORTCUTS} query="xyz" className="w-full!" />
        </div>
      </div>
      <div className="w-72">
        <ShortcutsInPlace shortcuts={SHORTCUTS.slice(0, 5)} className="w-full!" />
      </div>
    </div>
  ),
}

/** A brand's own list, from custom properties alone. */
export const Branded = {
  render: () => (
    <ShortcutsInPlace
      shortcuts={SHORTCUTS.slice(0, 5)}
      style={
        {
          '--rfr-shortcuts-dialog-width': '30rem',
          '--rfr-shortcuts-dialog-search-height': '3rem',
          '--rfr-shortcuts-dialog-section-gap': '2rem',
          '--rfr-shortcuts-dialog-heading-fg': 'hsl(var(--popover-foreground))',
          '--rfr-shortcuts-dialog-heading-font-size': '0.875rem',
          '--rfr-shortcuts-dialog-row-padding-y': '0.75rem',
          '--rfr-shortcuts-dialog-row-border': 'hsl(var(--primary)/0.25)',
          '--rfr-shortcuts-dialog-close-fg': 'hsl(var(--primary))',
          '--rfr-dialog-radius': '0px',
          '--rfr-dialog-border': 'hsl(var(--primary))',
          '--rfr-dialog-border-width': '2px',
          '--rfr-input-radius': '0px',
        } as React.CSSProperties
      }
    />
  ),
}
