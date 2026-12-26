import type * as React from 'react'
import { LiveTranscript, type TranscriptEntry } from '@refraction-ui/react-live-transcript'
import { LiveTranscriptExamples } from './examples'

const meta = { title: 'Calls & Media/LiveTranscript' }
export default meta

export const Basic = { render: () => <LiveTranscriptExamples section="basic" /> }
export const GroupedConsecutive = {
  render: () => <LiveTranscriptExamples section="grouped" />,
}
export const Compact = {
  render: () => <LiveTranscriptExamples section="compact" />,
}
export const MeAndThem = {
  render: () => <LiveTranscriptExamples section="sides" />,
}
export const InterimLines = {
  render: () => <LiveTranscriptExamples section="interim" />,
}
export const AutoFollow = {
  render: () => <LiveTranscriptExamples section="live" />,
}

const call: TranscriptEntry[] = [
  { id: '1', speaker: 'Sam', side: 'them', text: 'Thanks for making the time today.', timestamp: '0:00' },
  { id: '2', speaker: 'You', side: 'me', text: 'Happy to. Shall we start with the timeline?', timestamp: '0:03' },
  { id: '3', speaker: 'Sam', side: 'them', text: 'Yes. The first draft is nearly done.', timestamp: '0:07' },
  { id: '4', speaker: 'Sam', side: 'them', text: 'It is at https://example.com/reports/2026/quarterly-summary-with-a-very-long-name-that-does-not-break-anywhere.pdf' },
  { id: '5', speaker: 'Sam', side: 'them', text: 'and I can share it by', interim: true },
  { id: '6', speaker: 'You', side: 'me', text: 'that would be', interim: true, timestamp: '0:12' },
]

const meeting: TranscriptEntry[] = [
  { id: '1', speaker: 'Alice', text: 'So to summarise the agenda:', timestamp: '0:10', speakerColor: 'hsl(var(--category-5-foreground))' },
  { id: '2', speaker: 'Alice', text: 'First last week, then the questions.', speakerColor: 'hsl(var(--category-5-foreground))' },
  { id: '3', speaker: 'Someone with a name that is longer than the panel is wide', text: 'Sounds great.', timestamp: '0:22' },
  { id: '4', speaker: 'Bob', text: 'and the launch', interim: true },
]

/** Both sides of a call and a meeting, each compact too, with interim lines, a color of its own and long words. */
export const Everything = {
  render: () => (
    <div className="grid grid-cols-2 items-start gap-4">
      {[call, meeting].map((entries, i) =>
        [false, true].map((compact) => (
          <div key={`${i}-${compact}`} className="overflow-hidden rounded-xl border border-border bg-card">
            <LiveTranscript entries={entries} compact={compact} />
          </div>
        )),
      )}
    </div>
  ),
}

/** A brand's own look, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="max-w-lg"
      style={{
        '--rfr-live-transcript-them-bg': 'transparent',
        '--rfr-live-transcript-bubble-radius': '0px',
        '--rfr-live-transcript-bubble-padding-x': '1rem',
        '--rfr-live-transcript-bubble-padding-y': '0.75rem',
        '--rfr-live-transcript-gap': '1.5rem',
        '--rfr-live-transcript-speaker-font-weight': '700',
        '--rfr-live-transcript-speaker-font-size': 'var(--font-size-xs,0.75rem)',
        '--rfr-live-transcript-font-size': '1rem',
        '--rfr-live-transcript-me-bg': 'hsl(var(--category-1-wash))',
        '--rfr-live-transcript-timestamp-fg': 'hsl(var(--foreground)/0.75)',
        '--rfr-live-transcript-fg': 'hsl(var(--foreground))',
      } as React.CSSProperties}
    >
      <LiveTranscript entries={call.slice(0, 3)} />
    </div>
  ),
}
