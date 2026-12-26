'use client'

import type { ReactNode } from 'react'
import { SkipToContent } from '@refraction-ui/react-skip-to-content'

interface SkipToContentExamplesProps {
  section: 'default' | 'try' | 'custom-target'
}

/** A small page with the link at its start; `translate` makes it the window the link is fixed to. */
export function SkipToContentPageDemo({ children, targetId }: { children: ReactNode; targetId: string }) {
  return (
    <div className="overflow-hidden rounded-lg border border-border bg-background [transform:translateZ(0)]">
      {children}
      <div className="flex h-18 items-center justify-end gap-5 border-b border-border px-5 text-sm text-muted-foreground">
        <span>Timetable</span>
        <span className="max-sm:hidden">Prices</span>
        <span className="max-sm:hidden">Help</span>
      </div>
      <div
        id={targetId}
        tabIndex={-1}
        className="space-y-1 p-5 text-sm outline-none focus-visible:bg-muted"
      >
        <p className="font-medium text-foreground">The ferry leaves earlier in May</p>
        <p className="text-muted-foreground">
          From the first of the month it goes at 7:40, and again at noon. The last one back is at 21:15.
        </p>
      </div>
    </div>
  )
}

/** Shows the link without the focus it waits for. */
const shown = 'translate-y-0!'

const Key = ({ children }: { children: ReactNode }) => (
  <kbd className="rounded-sm border border-border bg-muted px-1.5 py-0.5 font-mono text-xs text-foreground">{children}</kbd>
)

export function SkipToContentExamples({ section }: SkipToContentExamplesProps) {
  return (
    <div className="space-y-4 rounded-xl border border-border bg-card p-4 sm:p-8">
      {section === 'default' && (
        <SkipToContentPageDemo targetId="skip-shown">
          <SkipToContent targetId="skip-shown" className={shown} />
        </SkipToContentPageDemo>
      )}
      {section === 'try' && (
        <>
          <p className="text-sm text-muted-foreground">
            Click on this line, then press <Key>Tab</Key> for the link and <Key>Enter</Key> to follow it.
          </p>
          <SkipToContentPageDemo targetId="skip-try">
            <SkipToContent targetId="skip-try" />
          </SkipToContentPageDemo>
        </>
      )}
      {section === 'custom-target' && (
        <SkipToContentPageDemo targetId="timetable-news">
          <SkipToContent targetId="timetable-news" className={shown}>
            Skip to the news
          </SkipToContent>
        </SkipToContentPageDemo>
      )}
    </div>
  )
}
