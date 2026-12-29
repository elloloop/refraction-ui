import * as React from 'react'
import { LiveCaptions, type CaptionCue } from '@refraction-ui/react-live-captions'
import type { Examples } from '../main'

const cues: CaptionCue[] = [
  { id: '1', speaker: 'Ada Lovelace', text: 'Shall we start with the engine?' },
  { id: '2', speaker: 'Grace Hopper', text: 'Yes, the compiler is ready.' },
  { id: '3', speaker: 'Alan Turing', text: 'I will take notes while', final: false },
]

const examples: Examples = {
  talk: () => <LiveCaptions cues={cues} />,
  three: () => <LiveCaptions cues={cues} maxLines={3} />,
  long: () => (
    <LiveCaptions
      cues={[
        { id: '1', speaker: 'Augusta Ada King, Countess of Lovelace', text: 'The analytical engine weaves algebraical patterns just as the loom weaves flowers and leaves, and it might act upon other things besides number.' },
        { id: '2', text: 'Antidisestablishmentarianism-pneumonoultramicroscopicsilicovolcanoconiosis-supercalifragilisticexpialidocious' },
      ]}
    />
  ),
  over: () => (
    <div style={{ position: 'relative', height: 260, background: '#64748b' }}>
      <LiveCaptions cues={cues} position="absolute" />
    </div>
  ),
  empty: () => (
    <div>
      <p>Before</p>
      <LiveCaptions cues={[]} />
      <p>After</p>
    </div>
  ),
  rtl: () => (
    <div dir="rtl">
      <LiveCaptions cues={cues} />
    </div>
  ),
}
export default examples
