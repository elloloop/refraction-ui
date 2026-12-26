'use client'

import * as React from 'react'
import { Button } from '@refraction-ui/react-button'
import { FileCard } from '@refraction-ui/react-file-card'

export type FileCardExampleSection = 'basic' | 'states' | 'upload' | 'link' | 'media' | 'localised'

interface FileCardExamplesProps {
  section: FileCardExampleSection
}

const KB = 1024
const MB = KB * KB
const UPLOAD_TICK_MS = 400
const UPLOAD_STEP_PERCENT = 8
const UPLOAD_DONE_PERCENT = 100

function Frame({ children }: { children: React.ReactNode }) {
  return <div className="grid gap-3 sm:grid-cols-[repeat(2,minmax(0,24rem))]">{children}</div>
}

function useLastAction(first: string) {
  const [last, setLast] = React.useState(first)
  return { last, log: (text: string) => () => setLast(text) }
}

function LastAction({ text }: { text: string }) {
  return (
    <p className="mt-1 text-sm text-muted-foreground sm:col-span-2" aria-live="polite">
      {text}
    </p>
  )
}

export function FileCardExamples({ section }: FileCardExamplesProps) {
  if (section === 'basic') return <BasicExample />
  if (section === 'states') return <StatesExample />
  if (section === 'upload') return <UploadExample />
  if (section === 'link') return <LinkExample />
  if (section === 'media') return <MediaExample />
  if (section === 'localised') return <LocalisedExample />
  return null
}

function BasicExample() {
  const { last, log } = useLastAction('Open one of the files.')
  return (
    <Frame>
      <FileCard name="Q3-financial-report.pdf" mimeType="application/pdf" sizeBytes={2.4 * MB} onOpen={log('Opened Q3-financial-report.pdf')} />
      <FileCard name="budget-2026.xlsx" sizeBytes={86 * KB} onOpen={log('Opened budget-2026.xlsx')} />
      <FileCard name="design-assets.zip" mimeType="application/zip" sizeBytes={148 * MB} onOpen={log('Opened design-assets.zip')} />
      <FileCard name="useFileCard.ts" mimeType="text/plain" sizeBytes={3200} onOpen={log('Opened useFileCard.ts')} />
      <FileCard name="kickoff-deck.pptx" sizeBytes={12.8 * MB} onOpen={log('Opened kickoff-deck.pptx')} />
      <FileCard name="meeting-notes.docx" sizeBytes={58 * KB} onOpen={log('Opened meeting-notes.docx')} />
      <LastAction text={last} />
    </Frame>
  )
}

function StatesExample() {
  const { last, log } = useLastAction('Try a button on one of the cards.')
  return (
    <Frame>
      <FileCard
        name="customer-interviews.mp4"
        sizeBytes={420 * MB}
        status="uploading"
        progress={45}
        onCancel={log('Cancelled customer-interviews.mp4')}
      />
      <FileCard name="raw-export.csv" sizeBytes={8 * MB} status="uploading" onCancel={log('Cancelled raw-export.csv')} />
      <FileCard
        name="whiteboard-photo.heic"
        sizeBytes={3.1 * MB}
        status="failed"
        error="Connection lost. Try again."
        onRetry={log('Trying whiteboard-photo.heic again')}
      />
      <FileCard
        name="contract-signed.pdf"
        sizeBytes={640 * KB}
        status="done"
        onOpen={log('Opened contract-signed.pdf')}
        onDownload={log('Downloaded contract-signed.pdf')}
      />
      <LastAction text={last} />
    </Frame>
  )
}

type UploadState = { status: 'uploading' | 'failed' | 'done'; progress: number }

function UploadExample() {
  const [state, setState] = React.useState<UploadState>({ status: 'uploading', progress: 0 })
  const timer = React.useRef<ReturnType<typeof setInterval> | null>(null)

  const stop = React.useCallback(() => {
    if (timer.current) clearInterval(timer.current)
    timer.current = null
  }, [])

  const start = React.useCallback(() => {
    stop()
    setState({ status: 'uploading', progress: 0 })
    timer.current = setInterval(() => {
      setState((s) => {
        const progress = Math.min(UPLOAD_DONE_PERCENT, s.progress + UPLOAD_STEP_PERCENT)
        return { status: progress === UPLOAD_DONE_PERCENT ? 'done' : 'uploading', progress }
      })
    }, UPLOAD_TICK_MS)
  }, [stop])

  React.useEffect(() => {
    start()
    return stop
  }, [start, stop])

  React.useEffect(() => {
    if (state.status !== 'uploading') stop()
  }, [state.status, stop])

  return (
    <div className="space-y-3">
      <FileCard
        name="product-walkthrough-final-v3.mov"
        sizeBytes={96 * MB}
        duration={312}
        status={state.status}
        progress={state.progress}
        error="Upload cancelled"
        onCancel={() => setState((s) => ({ ...s, status: 'failed' }))}
        onRetry={start}
        onOpen={() => {}}
        onDownload={() => {}}
      />
      <Button variant="outline" size="sm" onClick={start}>
        Restart upload
      </Button>
    </div>
  )
}

function LinkExample() {
  return (
    <Frame>
      <FileCard
        name="2026-10-17-engineering-all-hands-meeting-notes-and-action-items.docx"
        sizeBytes={58 * KB}
        href="#file-card-link"
        maxNameLength={28}
        onDownload={() => {}}
      />
      <FileCard
        name="architecture-overview-for-the-platform-review.pdf"
        sizeBytes={1.2 * MB}
        href="#file-card-link"
        target="_blank"
        maxNameLength={24}
        actions={
          <Button asChild variant="ghost" size="sm">
            <a href="#file-card-link" download>
              Save
            </a>
          </Button>
        }
      />
    </Frame>
  )
}

function MediaExample() {
  return (
    <Frame>
      <FileCard name="team-offsite.jpg" sizeBytes={4.2 * MB} dimensions={{ width: 4032, height: 3024 }} onOpen={() => {}} />
      <FileCard name="standup-recording.webm" sizeBytes={210 * MB} duration={1834} onOpen={() => {}} />
      <FileCard name="voice-note.m4a" sizeBytes={620 * KB} duration={47} onOpen={() => {}} />
      <FileCard
        name="launch-video-4k.mp4"
        sizeBytes={1.9 * KB * MB}
        duration={4321}
        dimensions={{ width: 3840, height: 2160 }}
        onOpen={() => {}}
      />
    </Frame>
  )
}

function LocalisedExample() {
  return (
    <Frame>
      <FileCard
        name="Quartalsbericht.pdf"
        sizeBytes={2.4 * MB}
        locale="de-DE"
        labels={{ download: 'Herunterladen', kinds: { pdf: 'PDF-Dokument' } }}
        onOpen={() => {}}
        onDownload={() => {}}
      />
      <FileCard
        name="Präsentation.key"
        sizeBytes={12.5 * MB}
        status="uploading"
        progress={62}
        locale="de-DE"
        labels={{
          uploading: 'Lädt hoch',
          cancel: 'Hochladen abbrechen',
          progress: (name) => `${name} wird hochgeladen`,
          kinds: { presentation: 'Präsentation' },
        }}
        onCancel={() => {}}
      />
    </Frame>
  )
}
