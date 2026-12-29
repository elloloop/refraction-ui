import * as React from 'react'
import { VoiceNote } from '@refraction-ui/react-voice-note'
import type { Examples } from '../main'

const samples = Array.from({ length: 60 }, (_, i) => ((i * 37 + 11) % 100) / 100)

/** A silent mono WAV of so many seconds, so that the player has something real to load. */
function silence(seconds: number) {
  const rate = 3000
  const length = rate * seconds
  const bytes = new Uint8Array(44 + length).fill(128)
  const view = new DataView(bytes.buffer)
  const word = (at: number, text: string) => bytes.set([...text].map((c) => c.charCodeAt(0)), at)
  word(0, 'RIFF')
  view.setUint32(4, 36 + length, true)
  word(8, 'WAVEfmt ')
  view.setUint32(16, 16, true)
  view.setUint16(20, 1, true)
  view.setUint16(22, 1, true)
  view.setUint32(24, rate, true)
  view.setUint32(28, rate, true)
  view.setUint16(32, 1, true)
  view.setUint16(34, 8, true)
  word(36, 'data')
  view.setUint32(40, length, true)
  return URL.createObjectURL(new Blob([bytes], { type: 'audio/wav' }))
}
const note = silence(45)
/** A source that never gets its first byte: the player stays loading. */
const never = URL.createObjectURL(new MediaSource())

const width = (children: React.ReactNode, size = 360) => <div style={{ width: size }}>{children}</div>

const examples: Examples = {
  idle: () => width(<VoiceNote src={note} samples={samples} duration={45} />),
  'no-samples': () => width(<VoiceNote src={note} duration={45} />),
  speed: () => width(<VoiceNote src={note} samples={samples} duration={45} defaultPlaybackRate={2} />),
  loading: () => width(<VoiceNote src={never} samples={samples} duration={45} />),
  error: () => width(<VoiceNote src="data:audio/wav;base64,AAAA" samples={samples} duration={45} />),
  words: () =>
    width(
      <VoiceNote
        src={note}
        samples={samples}
        duration={45}
        playbackRates={[0.75, 1.25]}
        defaultPlaybackRate={0.75}
        labels={{ play: 'Abspielen', seek: 'Suchen', group: 'Sprachnachricht' }}
      />,
    ),
  narrow: () => width(<VoiceNote src={note} samples={samples} duration={45} />, 200),
  'right-to-left': () => (
    <div dir="rtl" style={{ width: 360 }}>
      <VoiceNote src={note} samples={samples} duration={45} />
    </div>
  ),
}

export default examples
