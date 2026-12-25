'use client'

import { useState, type CSSProperties } from 'react'
import { Toast, Toaster, useToast, type ToastEntry } from '@refraction-ui/react-toast'
import { Button } from '@refraction-ui/react-button'

const INITIAL_DRAFTS = 3
// A toast that offers an action stays up longer, so there is time to reach it.
const ACTION_TOAST_DURATION = 6000

const frame = 'rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-6 sm:p-8'

/** A button for each kind of toast, and the Toaster they show in. */
export function ToastExamples() {
  const { toast } = useToast()

  return (
    <div className={`${frame} flex flex-wrap gap-3`}>
      <Button variant="outline" onClick={() => toast('Copied to the clipboard.')}>
        Default
      </Button>
      <Button variant="outline" onClick={() => toast('Operation completed successfully!', { variant: 'success' })}>
        Success
      </Button>
      <Button variant="outline" onClick={() => toast('Your browser is offline.', { variant: 'error', title: 'Not saved' })}>
        Error
      </Button>
      <Button variant="outline" onClick={() => toast('1.2 GB are left.', { variant: 'warning', title: 'Almost full' })}>
        Warning
      </Button>
      <Button variant="outline" onClick={() => toast('This one stays until dismissed.', { duration: 0 })}>
        Persistent
      </Button>
      <Toaster />
    </div>
  )
}

/** Title and action examples. Renders no Toaster: pair it with one (ToastExamples has it). */
export function ToastActionExamples() {
  const { toast } = useToast()
  const [drafts, setDrafts] = useState(INITIAL_DRAFTS)

  const deleteDraft = () => {
    if (drafts === 0) {
      toast('There are no drafts left to delete.', { variant: 'warning' })
      return
    }
    setDrafts((n) => n - 1)
    toast('It is no longer in your list.', {
      title: 'Draft deleted',
      duration: ACTION_TOAST_DURATION,
      action: { label: 'Undo', onClick: () => setDrafts((n) => n + 1) },
    })
  }

  return (
    <div className={`${frame} flex flex-wrap items-center gap-4`}>
      <Button variant="outline" onClick={deleteDraft}>
        Delete a draft
      </Button>
      <span className="text-sm text-muted-foreground">
        {drafts === 1 ? '1 draft' : `${drafts} drafts`} left
      </span>
    </div>
  )
}

const nothing = () => {}

const looks: (Pick<ToastEntry, 'variant' | 'message'> & Partial<ToastEntry>)[] = [
  { variant: 'default', title: 'Draft deleted', message: 'Kept for a week.', action: { label: 'Undo', onClick: nothing } },
  { variant: 'success', title: 'Published', message: 'Your changes are live.' },
  { variant: 'error', title: 'Card refused', message: 'It has expired.', action: { label: 'Retry', onClick: nothing } },
  { variant: 'warning', title: 'Almost full', message: '1.2 GB are left.' },
]

const brand = {
  '--rfr-toast-bg': 'hsl(var(--foreground))',
  '--rfr-toast-fg': 'hsl(var(--background))',
  '--rfr-toast-description-fg': 'hsl(var(--background) / 0.8)',
  '--rfr-toast-close-fg': 'hsl(var(--background))',
  '--rfr-toast-radius': '0',
  '--rfr-toast-border-width': '0px',
  '--rfr-toast-padding-x': '1.25rem',
} as CSSProperties

/** Toasts drawn in place: to be looked at, not news, so they announce nothing. */
export function ToastLooks({ section }: { section: 'variants' | 'branded' }) {
  const branded = section === 'branded'
  return (
    <div className={`${frame} grid items-start gap-3 sm:grid-cols-2`} style={branded ? brand : undefined}>
      {(branded ? looks.slice(0, 1) : looks).map((look, index) => (
        <Toast
          key={look.variant}
          entry={{ id: `${section}-${index}`, duration: 0, createdAt: 0, ...look }}
          onDismiss={nothing}
          role={undefined}
          aria-live={undefined}
          aria-atomic={undefined}
        />
      ))}
    </div>
  )
}
