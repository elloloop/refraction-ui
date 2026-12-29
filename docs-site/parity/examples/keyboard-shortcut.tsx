import * as React from 'react'
import { Button } from '@refraction-ui/react-button'
import { ShortcutBadge, ShortcutHint, ShortcutProvider } from '@refraction-ui/react-keyboard-shortcut'
import type { Examples } from '../main'

const shortcuts = [['Mod', 'K'], ['Shift', 'Alt', 'P'], ['Escape'], ['ArrowUp'], ['Mod', 'Enter'], ['?'], ['Mod', 'Shift', 'Backspace']]
const names = [['Tab'], ['Space'], ['Delete'], ['PageUp'], ['Home'], ['F1'], ['Meta', 'ArrowDown'], ['ctrl', 'option', 'n'], ['G', 'H']]

const List = ({ lists, platform }: { lists: string[][]; platform?: 'apple' | 'other' }) => (
  <div className="flex w-64 flex-col items-start gap-2">
    {lists.map((keys) => <ShortcutBadge key={keys.join(' ')} keys={keys} platform={platform} />)}
  </div>
)

const examples: Examples = {
  keys: () => <List lists={shortcuts} platform="other" />,
  apple: () => <List lists={shortcuts} platform="apple" />,
  detected: () => <List lists={[['Mod', 'S']]} />,
  names: () => <List lists={names} platform="other" />,
  'in-button': () => (
    <ShortcutProvider>
      <div className="flex w-64 flex-col items-start gap-4">
        <Button variant="outline">
          Search
          <ShortcutBadge keys={['Mod', 'K']} platform="other" />
        </Button>
        <div className="relative w-full">
          <Button variant="outline" className="w-full">New folder</Button>
          <ShortcutHint shortcut="Alt+N" platform="other" />
        </div>
      </div>
    </ShortcutProvider>
  ),
  narrow: () => (
    <div className="flex w-32 flex-wrap items-start">
      <ShortcutBadge keys={['Ctrl', 'Alt', 'Shift', 'Meta', 'K']} platform="other" />
    </div>
  ),
  rtl: () => (
    <div dir="rtl" className="flex w-64 flex-col items-start gap-2">
      <ShortcutBadge keys={['Mod', 'Shift', 'K']} platform="other" />
      <ShortcutBadge keys={['Mod', 'Shift', 'K']} platform="apple" />
      <ShortcutBadge keys={['ArrowLeft']} platform="other" />
    </div>
  ),
}

export default examples
