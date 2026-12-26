'use client'

import { useState } from 'react'
import { ResizableDivider, ResizableLayout, ResizablePane } from '@refraction-ui/react-resizable-layout'
import { Glyph } from '../cast'
import { Scenery } from '../scenery'

interface ResizableLayoutExamplesProps {
  section: 'horizontal' | 'vertical' | 'persisted' | 'collapsible'
}

const box = 'rounded-xl border border-border bg-card p-4 sm:p-8'
const frame = 'overflow-hidden rounded-lg border border-border bg-background'

const notes = ['Welcome', 'The long way', 'Packing list', 'Tides', 'Where to eat']

function Notes() {
  return (
    <ul className="h-full space-y-0.5 bg-muted/40 p-2 text-sm">
      {notes.map((name, index) => (
        <li
          key={name}
          className={`flex items-center gap-2 rounded-md px-2 py-1.5 ${index === 1 ? 'bg-accent font-medium text-accent-foreground' : 'text-muted-foreground'}`}
        >
          <Glyph name="file" className="size-4 shrink-0" />
          <span className="truncate">{name}</span>
        </li>
      ))}
    </ul>
  )
}

function Note() {
  return (
    <div className="p-4 sm:p-5">
      <p className="font-semibold text-foreground">The long way</p>
      <p className="mt-2 text-sm leading-6 text-muted-foreground">
        Leave the road at the lighthouse and follow the wall down to the water. At low tide the sand carries you all the
        way to the harbour.
      </p>
    </div>
  )
}

function Picture() {
  return (
    <div className="h-full bg-muted/40 p-3">
      <div className="h-28 overflow-hidden rounded-md">
        <Scenery scene="sea" />
      </div>
      <p className="mt-2 truncate text-sm font-medium text-foreground">The bay at noon</p>
      <p className="truncate text-xs text-muted-foreground">Low tide 12:40</p>
    </div>
  )
}

/** The list as a strip of icons when it is closed. */
function CollapsingList() {
  const [collapsed, setCollapsed] = useState([false, false])
  const [closed] = collapsed
  return (
    <ResizableLayout
      panes={[{ defaultSize: '220px', minSize: '160px', maxSize: '50%', collapsible: true, collapsedSize: '56px' }, {}]}
      collapsed={collapsed}
      onCollapsedChange={setCollapsed}
      className={`h-56 ${frame}`}
    >
      <ResizablePane index={0}>
        {closed ? (
          <ul className="h-full space-y-0.5 bg-muted/40 p-2">
            {notes.map((name, index) => (
              <li
                key={name}
                className={`flex justify-center rounded-md py-2 ${index === 1 ? 'bg-accent text-accent-foreground' : 'text-muted-foreground'}`}
              >
                <Glyph name="file" className="size-4" />
                <span className="sr-only">{name}</span>
              </li>
            ))}
          </ul>
        ) : (
          <Notes />
        )}
      </ResizablePane>
      <ResizableDivider index={0} aria-label="Width of the list" />
      <ResizablePane index={1}>
        <div className="border-b border-border px-4 py-2">
          <button
            type="button"
            aria-expanded={!closed}
            onClick={() => setCollapsed([!closed, false])}
            className="rounded-md text-sm font-medium text-primary-text focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-ring [@media(pointer:coarse)]:min-h-11"
          >
            {closed ? 'Show the list' : 'Hide the list'}
          </button>
        </div>
        <Note />
      </ResizablePane>
    </ResizableLayout>
  )
}

const source = `export function isPassable(tide: number) {
  // The sand is dry below 0.8 metres.
  return tide < 0.8
}`

const output = ['$ pnpm test', '✓ is passable at low tide', '✓ is closed at high tide', '2 tests passed in 0.4 s']

export function ResizableLayoutExamples({ section }: ResizableLayoutExamplesProps) {
  if (section === 'horizontal') {
    return (
      <div className={box}>
        <ResizableLayout defaultSizes={[35, 65]} minSizes={[20, 40]} className={`h-56 ${frame}`}>
          <ResizablePane index={0}>
            <Notes />
          </ResizablePane>
          <ResizableDivider index={0} aria-label="Width of the list" />
          <ResizablePane index={1}>
            <Note />
          </ResizablePane>
        </ResizableLayout>
      </div>
    )
  }

  if (section === 'vertical') {
    return (
      <div className={box}>
        <ResizableLayout orientation="vertical" defaultSizes={[52, 48]} minSizes={[25, 25]} className={`h-72 ${frame}`}>
          <ResizablePane index={0}>
            <pre className="p-4 font-mono text-sm leading-6 text-foreground">{source}</pre>
          </ResizablePane>
          <ResizableDivider index={0} aria-label="Height of the editor" />
          <ResizablePane index={1} className="bg-muted/40">
            <div className="p-4 font-mono text-xs leading-6 text-muted-foreground">
              {output.map((line) => (
                <p key={line}>{line}</p>
              ))}
            </div>
          </ResizablePane>
        </ResizableLayout>
      </div>
    )
  }

  if (section === 'collapsible') {
    return (
      <div className={box}>
        <CollapsingList />
      </div>
    )
  }

  if (section === 'persisted') {
    return (
      <div className={box}>
        <ResizableLayout
          persistKey="docs-resizable-demo"
          defaultSizes={[28, 42, 30]}
          minSizes={[15, 25, 15]}
          className={`h-56 ${frame}`}
        >
          <ResizablePane index={0}>
            <Notes />
          </ResizablePane>
          <ResizableDivider index={0} aria-label="Width of the list" />
          <ResizablePane index={1}>
            <Note />
          </ResizablePane>
          <ResizableDivider index={1} aria-label="Width of the note" />
          <ResizablePane index={2}>
            <Picture />
          </ResizablePane>
        </ResizableLayout>
      </div>
    )
  }

  return null
}
