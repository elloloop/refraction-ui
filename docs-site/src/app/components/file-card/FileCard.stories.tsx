import * as React from 'react'
import { FileCard } from '@refraction-ui/react-file-card'
import { FileCardExamples } from './examples'

// Generated from the docs-site example (curated, real props/content).
const meta = { title: 'Chat & AI/FileCard' }
export default meta

export const Basic = { render: () => <FileCardExamples section="basic" /> }
export const States = { render: () => <FileCardExamples section="states" /> }
export const Upload = { render: () => <FileCardExamples section="upload" /> }
export const Link = { render: () => <FileCardExamples section="link" /> }
export const Media = { render: () => <FileCardExamples section="media" /> }
export const Localised = { render: () => <FileCardExamples section="localised" /> }

const MB = 1024 * 1024
const noop = () => {}

/** Every kind and state, still. */
export const Everything = {
  render: () => (
    <div className="grid gap-3 sm:grid-cols-[repeat(2,minmax(0,24rem))]">
      <FileCard name="Q3-financial-report.pdf" size={2.4 * MB} onOpen={noop} onDownload={noop} />
      <FileCard name="Only-shown.txt" size={412} />
      <FileCard name="team-offsite.jpg" size={4.2 * MB} dimensions={{ width: 4032, height: 3024 }} onOpen={noop} />
      <FileCard name="voice-note.m4a" size={620 * 1024} duration={47} onOpen={noop} />
      <FileCard name="standup.webm" size={210 * MB} duration={1834} onOpen={noop} />
      <FileCard name="design-assets.zip" size={148 * MB} onOpen={noop} />
      <FileCard name="useFileCard.ts" size={3200} onOpen={noop} />
      <FileCard name="budget-2026.xlsx" size={86 * 1024} onOpen={noop} />
      <FileCard name="meeting-notes.docx" size={58 * 1024} onOpen={noop} />
      <FileCard name="kickoff-deck.pptx" size={12.8 * MB} onOpen={noop} />
      <FileCard name="unknown.bin" size={0} onOpen={noop} />
      <FileCard
        name="2026-10-17-engineering-all-hands-notes-and-actions.docx"
        size={58 * 1024}
        href="#file-card"
        onDownload={noop}
      />
      <FileCard name="interviews.mp4" size={420 * MB} status="uploading" progress={45} onCancel={noop} />
      <FileCard name="raw-export.csv" size={8 * MB} status="uploading" onCancel={noop} />
      <FileCard name="whiteboard.heic" size={3.1 * MB} status="failed" onRetry={noop} />
      <FileCard
        name="archive.zip"
        size={900 * MB}
        status="failed"
        error="This file is larger than the 500 MB your plan allows. Remove it, or ask an owner for more room."
        onRetry={noop}
      />
      <div className="max-w-56">
        <FileCard
          name="customer-interviews-final.mp4"
          size={420 * MB}
          duration={5400}
          status="uploading"
          progress={80}
          onCancel={noop}
        />
      </div>
    </div>
  ),
}

export const Branded = {
  render: () => (
    <div
      className="grid gap-3 sm:grid-cols-[repeat(2,minmax(0,24rem))]"
      style={
        {
          '--rfr-file-card-bg': 'hsl(var(--muted))',
          '--rfr-file-card-bg-hover': 'hsl(var(--accent))',
          '--rfr-file-card-border': 'transparent',
          '--rfr-file-card-radius': '1.25rem',
          '--rfr-file-card-padding': '1rem',
          '--rfr-file-card-icon-bg': 'hsl(var(--primary))',
          '--rfr-file-card-icon-fg': 'hsl(var(--primary-foreground))',
          '--rfr-file-card-icon-radius': '9999px',
          '--rfr-file-card-progress-height': '0.375rem',
        } as React.CSSProperties
      }
    >
      <FileCard name="Q3-financial-report.pdf" size={2.4 * MB} onOpen={noop} onDownload={noop} />
      <FileCard name="interviews.mp4" size={420 * MB} status="uploading" progress={45} onCancel={noop} />
    </div>
  ),
}
