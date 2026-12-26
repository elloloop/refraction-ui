import type * as React from 'react'
import { VoiceNote } from '@refraction-ui/react-voice-note'
import { DemoVoiceNote } from './demo-clip'
import { VoiceNoteExamples } from './examples'

const meta = { title: 'Calls & Media/VoiceNote' }
export default meta

export const Basic = { render: () => <VoiceNoteExamples section="basic" /> }
export const ControlledSpeed = { render: () => <VoiceNoteExamples section="speed" /> }
export const LocalisedLabels = { render: () => <VoiceNoteExamples section="labels" /> }
export const ErrorState = { render: () => <VoiceNoteExamples section="error" /> }


/** At the start, on its way, at another speed, from right to left and one that cannot be played; then narrow, and with long words. */
export const Everything = {
  render: () => (
    <div className="space-y-4">
      <DemoVoiceNote />
      <DemoVoiceNote startAt={7} />
      <DemoVoiceNote startAt={11.5} defaultPlaybackRate={1.5} />
      <div dir="rtl">
        <DemoVoiceNote startAt={4} />
      </div>
      <VoiceNote src="data:audio/ogg;base64,AAAA" samples={[0.2, 0.5, 0.9, 0.6, 0, 0, 0.8, 0.5, 0.2]} duration={8} />
      <div className="w-56 space-y-4">
        <DemoVoiceNote startAt={4} />
        <VoiceNote
          src="data:audio/ogg;base64,AAAA"
          samples={[]}
          labels={{ error: 'This voice note was recorded in a format that this browser cannot play' }}
        />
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
        '--rfr-voice-note-bg': 'hsl(var(--foreground))',
        '--rfr-voice-note-fg': 'hsl(var(--background))',
        '--rfr-voice-note-meta-fg': 'hsl(var(--background))',
        '--rfr-voice-note-played-fg': 'hsl(var(--background))',
        '--rfr-voice-note-unplayed-fg': 'hsl(var(--background)/0.4)',
        '--rfr-voice-note-playhead-bg': 'transparent',
        '--rfr-voice-note-border-width': '0px',
        '--rfr-voice-note-radius': 'var(--radius-pill,9999px)',
        '--rfr-voice-note-padding-x': '1rem',
        '--rfr-voice-note-gap': '1rem',
        '--rfr-button-radius': '9999px',
      } as React.CSSProperties}
    >
      <DemoVoiceNote startAt={5} />
    </div>
  ),
}
