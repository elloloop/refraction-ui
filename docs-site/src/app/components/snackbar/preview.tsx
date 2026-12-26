'use client'

import * as React from 'react'
import { Snackbar } from '@refraction-ui/react-snackbar'
import { Letter } from '../cast'

const nothing = () => {}

/** What the components page shows for Snackbar: a list, and the bar that takes the last step back. */
export default function Preview() {
  const [page, setPage] = React.useState<HTMLDivElement | null>(null)
  return (
    <div
      ref={setPage}
      className="relative h-44 w-full overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border bg-background [transform:translateZ(0)]"
    >
      <div className="divide-y divide-border px-4 py-1.5">
        <Letter who="grace" line="The parts have arrived" meta="09:41" />
        <Letter who="alan" line="A table for six on Friday" meta="09:12" />
      </div>
      {page && (
        <Snackbar
          open
          duration={0}
          container={page}
          message="Archived"
          actionLabel="Undo"
          className="sm:!end-4"
          onAction={nothing}
          onClose={nothing}
        />
      )}
    </div>
  )
}
