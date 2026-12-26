'use client'

import { useState } from 'react'
import { InlineEditor } from '@refraction-ui/react-inline-editor'
import { cast, Face } from '../cast'

interface InlineEditorExamplesProps { section: 'basic' }

export function InlineEditorExamples({ section }: InlineEditorExamplesProps) {
  const [notes, setNotes] = useState(
    'We meet in the lobby at noon and walk over together.\nPlease write to Grace by Wednesday if there is something you do not eat, so that the kitchen knows.',
  )
  const [saved, setSaved] = useState(false)

  if (section === 'basic') {
    return (
      <div className="rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-6 sm:p-8">
        <div className="mx-auto max-w-2xl">
          <div className="flex items-center gap-3">
            <Face who="grace" size="md" />
            <div className="min-w-0">
              <h3 className="text-base font-semibold text-foreground">Team lunch</h3>
              <p className="text-sm text-muted-foreground">Friday at noon, planned by {cast.grace}</p>
            </div>
          </div>
          <div className="mb-1.5 mt-6 flex items-baseline justify-between gap-3">
            <p className="text-sm font-medium text-foreground">Notes</p>
            <p role="status" className="text-xs text-muted-foreground">
              {saved ? 'Saved' : 'Click the text to change it'}
            </p>
          </div>
          <InlineEditor
            value={notes}
            onSave={(text) => {
              setNotes(text)
              setSaved(true)
            }}
          />
        </div>
      </div>
    )
  }
  return null
}
