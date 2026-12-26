'use client'

import * as React from 'react'
import { Button } from '@refraction-ui/react-button'
import { StickyNote, nextStickyColor, type StickyNoteColor } from '@refraction-ui/react-sticky-note'

const retro: Array<{ color: StickyNoteColor; text: string; author: string }> = [
  { color: 'yellow', text: 'Demo on Fridays, not Mondays', author: 'Maya' },
  { color: 'pink', text: 'Search is slow on long lists', author: 'Alex' },
  { color: 'blue', text: 'Ask support what comes up most', author: 'Priya' },
  { color: 'green', text: 'The new sign-up works well', author: 'Sam' },
  { color: 'purple', text: 'Try the dark theme on the map', author: 'Maya' },
  { color: 'orange', text: 'Two releases slipped in May', author: 'Alex' },
]

interface StickyNoteExamplesProps {
  section: 'colors' | 'editable' | 'board'
}

export function StickyNoteExamples({ section }: StickyNoteExamplesProps) {
  if (section === 'colors') {
    return (
      <div className="rounded-xl border border-border bg-card p-8">
        <div className="grid grid-cols-[repeat(auto-fill,minmax(12rem,1fr))] gap-4">
          {retro.map((note) => (
            <StickyNote key={note.color} color={note.color} text={note.text} author={note.author} />
          ))}
        </div>
      </div>
    )
  }

  if (section === 'editable') {
    return <EditableExample />
  }

  if (section === 'board') {
    return <BoardExample />
  }

  return null
}

function EditableExample() {
  const [first, setFirst] = React.useState('Ask support what comes up most')
  const [second, setSecond] = React.useState('')
  return (
    <div className="flex flex-wrap gap-4 rounded-xl border border-border bg-card p-8">
      <StickyNote color="yellow" text={first} onTextChange={setFirst} author="Maya" />
      <StickyNote color="green" text={second} onTextChange={setSecond} author="Alex" />
    </div>
  )
}

function BoardExample() {
  const initialNotes: Array<{ id: number; color: StickyNoteColor; text: string; x: number; y: number }> = [
    { id: 1, color: 'yellow', text: 'Design the layout', x: 20, y: 20 },
    { id: 2, color: 'pink', text: 'Review with team', x: 200, y: 60 },
    { id: 3, color: 'blue', text: 'Tell the first ten customers', x: 380, y: 30 },
  ]
  const [notes, setNotes] = React.useState(initialNotes)

  const addNote = () => {
    setNotes((prev) => {
      const last = prev[prev.length - 1]
      const step = (prev.length - 3) % 6
      return [
        ...prev,
        { id: last.id + 1, color: nextStickyColor(last.color), text: 'New note', x: 560 - step * 88, y: 72 + (step % 2) * 28 },
      ]
    })
  }

  const moveNote = (id: number, position: { x: number; y: number }) => {
    setNotes((prev) =>
      prev.map((n) => (n.id === id ? { ...n, ...position } : n)),
    )
  }

  return (
    <div className="rounded-xl border border-border bg-card overflow-hidden">
      <div className="relative h-60 overflow-auto bg-muted/30">
        {notes.map((note) => (
          <StickyNote
            key={note.id}
            color={note.color}
            text={note.text}
            x={note.x}
            y={note.y}
            draggable
            onMove={(pos) => moveNote(note.id, pos)}
          />
        ))}
      </div>
      <div className="flex items-center justify-between gap-4 border-t border-border px-4 py-2">
        <p className="text-xs text-muted-foreground">Drag a note to move it.</p>
        <Button size="sm" variant="outline" onClick={addNote}>
          Add a note
        </Button>
      </div>
    </div>
  )
}
