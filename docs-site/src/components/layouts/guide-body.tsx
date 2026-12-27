'use client'

import { useRef, type ReactNode } from 'react'
import { TableOfContents } from '@refraction-ui/react-table-of-contents'

/** The sections of a guide, with a list of them beside it where there is room. */
export function GuideBody({ children }: { children: ReactNode }) {
  const body = useRef<HTMLDivElement>(null)

  return (
    <div className="grid grid-cols-[minmax(0,1fr)] gap-16 xl:grid-cols-[minmax(0,1fr)_12rem]">
      <div ref={body} className="min-w-0 max-w-[60rem] space-y-12">
        {children}
      </div>
      {/* The column has its place before the list arrives, so that the text does not move. */}
      <aside className="invisible sticky top-14 hidden max-h-[calc(100dvh-3.5rem)] self-start overflow-y-auto pb-10 pt-1 has-[a]:visible xl:block [scrollbar-width:none]">
        <p className="mb-2 text-sm font-medium text-foreground">On this page</p>
        <TableOfContents containerRef={body} selectors="section > h2" aria-label="On this page" />
      </aside>
    </div>
  )
}
