import { LiveTranscript } from '@refraction-ui/react-live-transcript'

/** What the components page shows for Live Transcript. */
export default function Preview() {
  return (
    <div className="w-full rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-2">
      <LiveTranscript
        compact
        tabIndex={-1}
        entries={[
          { id: '1', speaker: 'Imani', side: 'them', text: 'The first draft is ready.', timestamp: '0:07' },
          { id: '2', speaker: 'You', side: 'me', text: 'Great, send it over.', timestamp: '0:11' },
        ]}
      />
    </div>
  )
}
