'use client'

import * as React from 'react'
import { Snackbar, type SnackbarCloseReason } from '@refraction-ui/react-snackbar'

interface SnackbarExamplesProps {
  section: 'action' | 'plain'
}

export function SnackbarExamples({ section }: SnackbarExamplesProps) {
  const [open, setOpen] = React.useState(false)
  const [last, setLast] = React.useState<SnackbarCloseReason | 'undone' | null>(null)
  return (
    <div className="rounded-lg border border-border bg-card p-6 space-y-3">
      <button
        type="button"
        className="rounded-md bg-primary px-3 py-1.5 text-sm font-medium text-primary-foreground"
        onClick={() => {
          setLast(null)
          setOpen(true)
        }}
      >
        {section === 'action' ? 'Archive 3 items' : 'Send message'}
      </button>
      <p className="text-sm text-muted-foreground">{last ? `Closed: ${last}` : 'Nothing closed yet.'}</p>
      <Snackbar
        open={open}
        message={section === 'action' ? '3 items archived' : 'Message sent'}
        actionLabel={section === 'action' ? 'Undo' : undefined}
        onAction={section === 'action' ? () => setLast('undone') : undefined}
        onClose={(reason) => {
          setOpen(false)
          setLast((current) => current ?? reason)
        }}
      />
    </div>
  )
}
