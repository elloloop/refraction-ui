import type * as React from 'react'
import { ShortcutsInPlace } from './in-place'

const SHORTCUTS = [
  { keys: ['Mod', 'K'], description: 'Search', group: 'Navigation' },
  { keys: ['Alt', 'ArrowDown'], description: 'Next conversation', group: 'Navigation' },
  { keys: ['Mod', 'Enter'], description: 'Send', group: 'Navigation' },
]

/** What the components page shows for ShortcutsDialog: its parts in place, so nothing covers the page. */
export default function Preview() {
  return (
    <ShortcutsInPlace
      shortcuts={SHORTCUTS}
      className="w-72! max-w-full!"
      style={
        {
          '--rfr-dialog-padding-x': '1.25rem',
          '--rfr-dialog-padding-y': '1rem',
          '--rfr-dialog-gap': '0.875rem',
          '--rfr-shortcuts-dialog-search-height': '2.25rem',
          '--rfr-shortcuts-dialog-row-padding-y': '0.375rem',
        } as React.CSSProperties
      }
    />
  )
}
