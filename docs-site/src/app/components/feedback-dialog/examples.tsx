'use client'

import { useState } from 'react'
import { FeedbackDialog, FeedbackButton, type FeedbackData } from '@refraction-ui/react-feedback-dialog'
import { Scenery } from '../scenery'

interface FeedbackDialogExamplesProps {
  section: 'basic' | 'type'
}

const FRAME = 'rounded-xl border border-border bg-card p-4 sm:p-8'

/** As long as a server would take. */
const send = () => new Promise<void>((sent) => setTimeout(sent, 600))

export function FeedbackDialogExamples({ section }: FeedbackDialogExamplesProps) {
  if (section === 'basic') return <BasicExample />
  if (section === 'type') return <TypeExample />
  return null
}

/** What `onSubmit` was called with, so that a reader of the page sees it without a console. */
function Received({ feedback }: { feedback: FeedbackData }) {
  return (
    <dl className="grid w-full max-w-sm grid-cols-[auto_1fr] gap-x-4 gap-y-1 rounded-lg bg-muted px-4 py-3 text-start text-sm">
      {(['type', 'comment', 'email'] as const).map(
        (name) =>
          feedback[name] && (
            <div key={name} className="contents">
              <dt className="font-mono text-xs leading-5 text-muted-foreground">{name}</dt>
              <dd className="min-w-0 break-words text-foreground">{feedback[name]}</dd>
            </div>
          ),
      )}
    </dl>
  )
}

function BasicExample() {
  const [received, setReceived] = useState<FeedbackData>()

  return (
    <div className={`${FRAME} flex min-h-52 flex-col items-center justify-center gap-4`}>
      <p className="max-w-xs text-pretty text-center text-sm text-muted-foreground">
        Is something missing, or in the way? We read every message.
      </p>
      <FeedbackDialog
        onSubmit={async (feedback) => {
          await send()
          setReceived(feedback)
        }}
      >
        <FeedbackButton>Send feedback</FeedbackButton>
      </FeedbackDialog>
      {received && <Received feedback={received} />}
    </div>
  )
}

function TypeExample() {
  return (
    <div className={FRAME}>
      <figure className="mx-auto max-w-md">
        <Scenery scene="sea" className="aspect-video w-full rounded-lg" />
        <figcaption className="mt-3 flex flex-wrap items-center justify-between gap-3">
          <span>
            <span className="block text-sm font-medium text-foreground">Reading the tide</span>
            <span className="block text-sm text-muted-foreground">Lesson 3, 8 minutes</span>
          </span>
          <FeedbackDialog type="video" onSubmit={send}>
            <FeedbackButton className="border border-input bg-background text-foreground hover:bg-muted">
              Report a problem
            </FeedbackButton>
          </FeedbackDialog>
        </figcaption>
      </figure>
    </div>
  )
}
