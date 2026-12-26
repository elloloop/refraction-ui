'use client'

import { useState } from 'react'
import { RichEditor } from '@refraction-ui/react-rich-editor'

interface RichEditorExamplesProps {
  section: 'basic' | 'value' | 'readOnly'
}

const letter =
  '<h2>Moving to the new studio</h2>' +
  '<p>We have the keys from <strong>Thursday</strong>. The van comes at nine, so please have your desk packed the evening before.</p>' +
  '<ul><li>Label every box with your name</li><li>Leave the plants until last</li></ul>' +
  '<blockquote>Coffee is on the house all week.</blockquote>'

const terms = '<p>You may cancel at any time. <strong>Nothing</strong> is charged after that, and your files stay with you.</p>'

/** Keeps the text itself, to show it and to empty it. */
function Note() {
  const [note, setNote] = useState('<p>Call the <em>florist</em> before noon.</p>')
  return (
    <div className="space-y-3">
      <RichEditor aria-label="Note" value={note} onValueChange={setNote} className="[--rfr-rich-editor-height:5rem]" />
      <div className="flex items-start gap-3">
        <code className="min-w-0 flex-1 text-xs text-muted-foreground [overflow-wrap:anywhere]">{note}</code>
        <button
          type="button"
          className="rounded-md border border-border px-3 py-1.5 text-sm hover:bg-accent hover:text-accent-foreground"
          onClick={() => setNote('')}
        >
          Clear
        </button>
      </div>
    </div>
  )
}

export function RichEditorExamples({ section }: RichEditorExamplesProps) {
  return (
    <div className="rounded-xl border border-border bg-card p-4 sm:p-8">
      <div className="mx-auto max-w-2xl">
        {section === 'basic' && (
          <RichEditor aria-label="Message to the team" placeholder="Write to the team" defaultValue={letter} showCount />
        )}
        {section === 'value' && <Note />}
        {section === 'readOnly' && (
          <RichEditor aria-label="Terms" defaultValue={terms} readOnly className="[--rfr-rich-editor-height:0px]" />
        )}
      </div>
    </div>
  )
}
