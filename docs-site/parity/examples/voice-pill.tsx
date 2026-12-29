import * as React from 'react'
import { VoicePill } from '@refraction-ui/react-voice-pill'
import type { Examples } from '../main'

const column = (children: React.ReactNode, width = 360) => (
  <div style={{ width, display: 'flex', flexDirection: 'column', alignItems: 'flex-start', gap: 12 }}>
    {children}
  </div>
)

function Muting() {
  const [muted, setMuted] = React.useState(false)
  return (
    <VoicePill position="inline" speaker="ai" label="Speaking" sub="Tap to mute" muted={muted} onToggleMute={() => setMuted((m) => !m)} />
  )
}

const examples: Examples = {
  speakers: () =>
    column(
      <>
        <VoicePill position="inline" speaker="ai" label="Listening" />
        <VoicePill position="inline" speaker="user" label="Speaking" />
        <VoicePill position="inline" speaker="Ada Lovelace" label="Waiting" />
        <VoicePill position="inline" label="No speaker named" />
      </>,
    ),
  details: () =>
    column(
      <>
        <VoicePill position="inline" speaker="ai" label="Speaking" sub="Answering your question" />
        <VoicePill position="inline" speaker="user" label="Muted" sub="Nobody can hear you" muted />
        <VoicePill position="inline" speaker="user" label="Muted" muted onToggleMute={() => {}} />
      </>,
    ),
  mute: () => column(<Muting />),
  intensity: () =>
    column(
      <>
        <VoicePill position="inline" speaker="ai" label="Quiet" intensity={0.2} />
        <VoicePill position="inline" speaker="user" label="Loud" intensity={1} />
        <VoicePill position="inline" speaker="Grace Hopper" label="Middle" intensity={0.6} />
      </>,
    ),
  long: () =>
    column(
      <VoicePill
        position="inline"
        speaker="ai"
        label="Speaking about a very long subject that will not fit in one line"
        sub="And a second line that also goes on and on until it has to be cut off"
        onToggleMute={() => {}}
      />,
      320,
    ),
  avatar: () => column(<VoicePill position="inline" speaker="Ada Lovelace" label="Speaking" avatar={<span>★</span>} />),
  floating: () => <VoicePill speaker="ai" label="Listening" onToggleMute={() => {}} />,
  'floating-corner': () => <VoicePill position="top-end" speaker="user" label="Speaking" />,
  'right-to-left': () => (
    <div dir="rtl" style={{ width: 360 }}>
      {column(
        <>
          <VoicePill position="inline" speaker="ai" label="Speaking" sub="Answering" onToggleMute={() => {}} />
          <VoicePill position="inline" speaker="user" label="Listening" />
        </>,
      )}
    </div>
  ),
}

export default examples
