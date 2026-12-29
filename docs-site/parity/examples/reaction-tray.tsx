import * as React from 'react'
import { ReactionTray } from '@refraction-ui/react-reaction-tray'
import type { Examples } from '../main'

const options = [
  ['👍', 'Thumbs up'], ['❤️', 'Heart'], ['😂', 'Laugh'], ['😮', 'Surprised'], ['😢', 'Sad'],
  ['🙏', 'Thanks'], ['🎉', 'Party'], ['🔥', 'Fire'], ['👀', 'Looking'], ['✅', 'Done'],
].map(([glyph, label]) => ({ id: label, glyph, label }))
const active = options.map((o, i) => ({ ...o, isActive: i === 1 || i === 7 }))
const nothing = () => {}

const examples: Examples = {
  collapsed: () => <ReactionTray options={options} onSelected={nothing} />,
  expanded: () => <ReactionTray options={options} initiallyExpanded onSelected={nothing} />,
  active: () => <ReactionTray options={active} initiallyExpanded onSelected={nothing} />,
  few: () => <ReactionTray options={options.slice(0, 3)} onSelected={nothing} />,
  narrow: () => (
    <div style={{ width: 180 }}>
      <ReactionTray options={options} initiallyExpanded onSelected={nothing} />
    </div>
  ),
  sizes: () => <ReactionTray options={options} inlineCount={4} cellSize={56} glyphSize={32} onSelected={nothing} />,
  rtl: () => (
    <div dir="rtl">
      <ReactionTray options={options} onSelected={nothing} />
    </div>
  ),
}
export default examples
