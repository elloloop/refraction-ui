import * as React from 'react'
import { LiveTranscript, type TranscriptEntry } from '@refraction-ui/react-live-transcript'
import type { Examples } from '../main'

const talk: TranscriptEntry[] = [
  { id: '1', speaker: 'Ada Lovelace', side: 'me', timestamp: '10:00', text: 'Shall we start with the engine?' },
  { id: '2', speaker: 'Ada Lovelace', side: 'me', timestamp: '10:00', text: 'I have the notes here.' },
  { id: '3', speaker: 'Grace Hopper', side: 'them', timestamp: '10:01', speakerColor: '#0f766e', text: 'Yes. The compiler is ready, and it turns the whole program into machine words without anybody doing it by hand.' },
  { id: '4', speaker: 'Alan Turing', timestamp: '10:02', text: 'A line with no side at all.' },
  { id: '5', speaker: 'Grace Hopper', side: 'them', interim: true, text: 'And one more thing about' },
]

const many: TranscriptEntry[] = Array.from({ length: 30 }, (_, i) => ({
  id: String(i),
  speaker: i % 4 < 2 ? 'Ada Lovelace' : 'Grace Hopper',
  text: `Line number ${i + 1} of the meeting.`,
}))

const examples: Examples = {
  talk: () => <LiveTranscript entries={talk} />,
  compact: () => <LiveTranscript compact entries={talk} />,
  scroll: () => <LiveTranscript autoFollow entries={many} className="h-80" />,
  still: () => <LiveTranscript entries={many} className="h-80" />,
  empty: () => (
    <div>
      <p>Before</p>
      <LiveTranscript entries={[]} />
      <p>After</p>
    </div>
  ),
  rtl: () => (
    <div dir="rtl">
      <LiveTranscript entries={talk} />
    </div>
  ),
}
export default examples
