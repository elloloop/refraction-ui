import type * as React from 'react'
import { LiveCaptions, type CaptionCue } from '@refraction-ui/react-live-captions'
import { LiveCaptionsExamples } from './examples'

const meta = { title: 'Calls & Media/LiveCaptions' }
export default meta

export const SingleLine = { render: () => <LiveCaptionsExamples section="single-line" /> }
export const TwoSpeakers = { render: () => <LiveCaptionsExamples section="two-speakers" /> }
export const InterimVsFinal = { render: () => <LiveCaptionsExamples section="interim" /> }

const cues: CaptionCue[] = [
  { id: '1', speaker: 'Maya', text: 'The bottleneck is review capacity.', final: true },
  { id: '2', text: 'Someone nobody has named yet speaks too.', final: true },
  { id: '3', speaker: 'Alex', text: 'Agreed, let me pull up', final: false },
]

const long = 'https://example.com/reports/2026/quarterly-summary-with-a-very-long-name-that-does-not-break-anywhere.pdf'

/** Finished and interim lines, with a speaker and without; over a picture; then a narrow one with a word that does not break. */
export const Everything = {
  render: () => (
    <div className="space-y-6">
      <LiveCaptions cues={cues} maxLines={3} />
      <LiveCaptions cues={cues} maxLines={1} />
      <div className="relative h-48 overflow-hidden rounded-lg bg-gradient-to-br from-primary to-accent">
        <LiveCaptions cues={cues} maxLines={2} position="absolute" className="inset-x-4 bottom-4" />
      </div>
      <div className="w-64">
        <LiveCaptions cues={[{ id: '1', speaker: 'Maya', text: long, final: true }]} />
      </div>
    </div>
  ),
}

/** A brand's own look, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="max-w-lg"
      style={{
        '--rfr-live-captions-bg': 'hsl(var(--foreground))',
        '--rfr-live-captions-fg': 'hsl(var(--background))',
        '--rfr-live-captions-speaker-fg': 'hsl(var(--background))',
        '--rfr-live-captions-speaker-font-weight': '700',
        '--rfr-live-captions-interim-fg': 'hsl(var(--background)/0.75)',
        '--rfr-live-captions-border-width': '0px',
        '--rfr-live-captions-radius': '0px',
        '--rfr-live-captions-shadow': 'none',
        '--rfr-live-captions-padding-x': '1.5rem',
        '--rfr-live-captions-padding-y': '1.25rem',
        '--rfr-live-captions-gap': '0.5rem',
        '--rfr-live-captions-font-size': '1.125rem',
      } as React.CSSProperties}
    >
      <LiveCaptions cues={cues} maxLines={3} />
    </div>
  ),
}
