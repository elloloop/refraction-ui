import * as React from 'react'
import { LiveCursors, type CursorData } from '@refraction-ui/react-live-cursors'
import type { Examples } from '../main'

const Board = ({ cursors }: { cursors: CursorData[] }) => (
  <div style={{ position: 'relative', height: 300, background: 'rgba(136,136,136,0.13)' }}>
    <LiveCursors cursors={cursors} />
  </div>
)

const team: CursorData[] = [
  { id: 'ada', name: 'Ada Lovelace', x: 20, y: 30 },
  { id: 'grace', name: 'Grace Hopper', x: 160, y: 90 },
  { id: 'alan', name: 'Alan Turing', x: 60, y: 180 },
]
const edges: CursorData[] = [
  { id: 'a', name: 'Near the end', x: 300, y: 20 },
  { id: 'b', name: 'Near the bottom', x: 40, y: 285 },
  { id: 'c', name: 'Before the start', x: -8, y: 120 },
]
const colors: CursorData[] = [
  { id: 'a', name: 'Yellow', x: 20, y: 20, color: '#fde047' },
  { id: 'b', name: 'Black', x: 20, y: 80, color: '#000000' },
  { id: 'c', name: 'White', x: 20, y: 140, color: '#ffffff' },
  { id: 'd', name: 'Teal', x: 20, y: 200, color: '#0f766e' },
]
const names: CursorData[] = [
  { id: 'a', name: 'Augusta Ada King, Countess of Lovelace', x: 20, y: 20 },
  { id: 'b', name: 'أدا', x: 20, y: 90 },
  { id: 'c', name: '', x: 20, y: 160 },
]

const examples: Examples = {
  team: () => <Board cursors={team} />,
  edges: () => <Board cursors={edges} />,
  colors: () => <Board cursors={colors} />,
  names: () => <Board cursors={names} />,
  rtl: () => (
    <div dir="rtl">
      <Board cursors={team} />
    </div>
  ),
}
export default examples
