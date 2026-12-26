'use client'

import * as React from 'react'
import { TableOfContents } from '@refraction-ui/react-table-of-contents'

interface TableOfContentsExamplesProps {
  section: 'default' | 'items'
}

export interface TableOfContentsDemoProps {
  /** Starts the ids, so that two of them may stand on one page. */
  id: string
  className?: string
}

/** An article that scrolls, with its contents beside it. */
export function TableOfContentsDemo({ id, className }: TableOfContentsDemoProps) {
  const containerRef = React.useRef<HTMLDivElement | null>(null)

  return (
    <div className={`grid gap-8 sm:grid-cols-[minmax(0,1fr)_12rem] ${className ?? ''}`}>
      <div
        ref={containerRef}
        // The room at the end lets the last heading reach the top. A region that scrolls takes focus, so that the arrow keys move it.
        tabIndex={0}
        role="region"
        aria-label="Article"
        className="max-h-80 space-y-3 overflow-y-auto pb-52 pe-4 text-sm leading-relaxed text-muted-foreground [&_h2]:pt-2 [&_h2]:text-lg [&_h2]:font-semibold [&_h2]:text-foreground [&_h3]:pt-1 [&_h3]:text-base [&_h3]:font-semibold [&_h3]:text-foreground"
      >
        <h2 id={`${id}-introduction`}>Introduction</h2>
        <p>
          The entries beside this text are the headings inside this box, in the order they stand here. Scroll, and the
          entry of the part you are reading is marked.
        </p>
        <h2 id={`${id}-getting-started`}>Getting started</h2>
        <p>
          Give every heading an id and hand over the element that holds them. The entries are plain links, so they work
          with the back button and can be shared.
        </p>
        <h3 id={`${id}-installation`}>Installation</h3>
        <p>Add the package to your dependencies and import the theme once.</p>
        <h3 id={`${id}-configuration`}>Configuration</h3>
        <p>Choose which levels to list. The third level moves in by one step, and everything below it by two.</p>
        <h2 id={`${id}-reference`}>API reference</h2>
        <p>Every prop and every custom property, with the value it has when it is left out.</p>
      </div>

      <TableOfContents containerRef={containerRef} className="self-start" />
    </div>
  )
}

export function TableOfContentsExamples({ section }: TableOfContentsExamplesProps) {
  if (section === 'default') {
    return (
      <div className="rounded-xl border border-border bg-card p-8">
        <TableOfContentsDemo id="example" />
      </div>
    )
  }

  if (section === 'items') {
    return (
      <div className="rounded-xl border border-border bg-card p-8">
        <TableOfContents
          aria-label="Chapters"
          activeId="chapter-2"
          items={[
            { id: 'chapter-1', text: 'Before you begin' },
            { id: 'chapter-2', text: 'Your first project' },
            { id: 'chapter-2-files', text: 'Where the files go', level: 3 },
            { id: 'chapter-3', text: 'Going live' },
          ]}
          className="w-60"
        />
      </div>
    )
  }

  return null
}
