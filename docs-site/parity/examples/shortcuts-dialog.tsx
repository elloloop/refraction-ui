import * as React from 'react'
import { Button } from '@refraction-ui/react-button'
import { ShortcutsDialog } from '@refraction-ui/react-shortcuts-dialog'
import type { Examples } from '../main'

const list = [
  { keys: ['Mod', 'K'], description: 'Search', group: 'General' },
  { keys: ['Mod', 'S'], description: 'Save', group: 'General' },
  { keys: ['Mod', 'Z'], description: 'Undo', group: 'Editing' },
  { keys: ['Mod', 'Y'], description: 'Redo', group: 'Editing' },
  { keys: ['Mod', 'Shift', 'Z'], description: 'Redo', group: 'Editing' },
  { keys: ['Escape'], description: 'Close' },
]

const many = [
  { keys: ['Mod', 'Alt', 'Shift', 'P'], description: 'Open the notes on the analytical engine, with every table and the whole of the second pass', group: 'Zeta' },
  { keys: ['Mod', '1'], description: 'Item 10', group: 'Order' },
  { keys: ['Mod', '2'], description: 'Item 2', group: 'Order' },
  { keys: ['Mod', '3'], description: 'Éclair', group: 'Order' },
  { keys: ['Mod', '4'], description: 'apple', group: 'Order' },
  { keys: ['Mod', '5'], description: 'Zebra', group: 'Order' },
  ...Array.from({ length: 12 }, (_, i) => ({ keys: ['Alt', `F${i + 1}`], description: `Panel ${i + 1}`, group: 'Panels' })),
]

const trigger = <Button variant="outline">Shortcuts</Button>

const examples: Examples = {
  list: () => <ShortcutsDialog shortcuts={list} trigger={trigger} />,
  many: () => <ShortcutsDialog shortcuts={many} trigger={trigger} />,
  empty: () => <ShortcutsDialog openShortcut={false} trigger={trigger} />,
}

export default examples
