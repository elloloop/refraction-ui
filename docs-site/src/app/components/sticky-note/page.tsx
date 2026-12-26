import { StickyNoteExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const stickyNoteProps = [
  {
    name: 'color',
    type: "'yellow' | 'pink' | 'blue' | 'green' | 'purple' | 'orange'",
    default: "'yellow'",
    description: 'Colour of the paper, and of the text on it.',
  },
  {
    name: 'text',
    type: 'string',
    description: 'Words on the note. Without it, the note shows its children.',
  },
  {
    name: 'onTextChange',
    type: '(value: string) => void',
    description: 'Called with the new text at each key. With it, the text can be edited in place.',
  },
  {
    name: 'author',
    type: 'string',
    description: 'Name at the foot of the note.',
  },
  {
    name: 'x',
    type: 'number',
    description: 'Pixels from the left of the board. Takes effect together with `y`.',
  },
  {
    name: 'y',
    type: 'number',
    description: 'Pixels from the top of the board. Takes effect together with `x`.',
  },
  {
    name: 'draggable',
    type: 'boolean',
    default: 'false',
    description: 'Lets the note be dragged. Needs `onMove`, which keeps its new place.',
  },
  {
    name: 'onMove',
    type: '(position: { x: number; y: number }) => void',
    description: 'Called with the new position on every step of a drag.',
  },
  {
    name: 'aria-label',
    type: 'string',
    description: 'What the note is, for a screen reader. It names the note and its text field, which is “Note” without it.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Additional CSS classes to apply.',
  },
]

const usageCode = `import * as React from 'react'
import { StickyNote } from '@refraction-ui/react'

export function RetroNote() {
  const [text, setText] = React.useState('Ask support what comes up most')

  return (
    <StickyNote
      color="yellow"
      text={text}
      onTextChange={setText}
      author="Maya"
    />
  )
}`

const astroUsageCode = `---
import { StickyNote } from '@refraction-ui/astro'
---

<StickyNote color="yellow" text="Ask support what comes up most" author="Maya" />

<!-- Placed on a board: the element around it is position: relative. -->
<div style="position: relative; height: 15rem">
  <StickyNote color="blue" text="Tell the first ten customers" x={20} y={20} />
</div>`

const boardCode = `import * as React from 'react'
import { StickyNote } from '@refraction-ui/react'

export function Board() {
  const [position, setPosition] = React.useState({ x: 20, y: 20 })

  return (
    <div style={{ position: 'relative', height: 240 }}>
      <StickyNote text="Design the layout" {...position} draggable onMove={setPosition} />
    </div>
  )
}`

const brandCode = `/* Once for the whole app, or on any element around some notes. */
:root {
  --rfr-sticky-note-yellow-bg: hsl(var(--card));
  --rfr-sticky-note-yellow-fg: hsl(var(--card-foreground));
  --rfr-sticky-note-border: hsl(var(--foreground));
  --rfr-sticky-note-radius: 0px;
  --rfr-sticky-note-shadow: 4px 4px 0 hsl(var(--foreground));
}`

export default function StickyNotePage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Sticky Note</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          A coloured note for a whiteboard, a retrospective or any other board. It comes in six
          colours, can be written on and dragged about, and says whose it is.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Colours</h2>
        <p className="text-sm text-muted-foreground">
          Six of them, each a soft tint with text of the same hue that reads on it, in light and
          dark alike.
        </p>
        <StickyNoteExamples section="colors" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <p className="text-sm text-muted-foreground">
          The Astro note is for reading: it has the colours, the author and a place on a board, not
          the editing and dragging.
        </p>
        <CodeBlock frameworks={{ react: usageCode, astro: astroUsageCode }} />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Editable</h2>
        <p className="text-sm text-muted-foreground">
          With <code className="text-xs bg-muted px-1 rounded-sm">onTextChange</code> the words can
          be edited on the note itself. An empty one asks for a note.
        </p>
        <StickyNoteExamples section="editable" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Positioned on a board</h2>
        <p className="text-sm text-muted-foreground">
          <code className="text-xs bg-muted px-1 rounded-sm">x</code> and{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">y</code> place a note on the board
          around it; <code className="text-xs bg-muted px-1 rounded-sm">draggable</code> and{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">onMove</code> let a mouse, a pen or a
          finger move it. <code className="text-xs bg-muted px-1 rounded-sm">nextStickyColor</code>{' '}
          gives each new note the next colour. A note on a board is 15rem wide at most, unless{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">--rfr-sticky-note-max-width</code> says otherwise.
        </p>
        <StickyNoteExamples section="board" />
        <CodeBlock frameworks={{ react: boardCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The paper and ink of each colour, the outline, corners, shadow, room and type are custom properties. Each one
          left out follows the theme; <code className="text-xs bg-muted px-1 rounded-sm">stickyNoteTokens</code> lists
          them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={stickyNoteProps} />
      </section>
    </div>
  )
}
