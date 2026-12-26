import type * as React from 'react'
import { VoicePill } from '@refraction-ui/react-voice-pill'
import { VoicePillExamples } from './examples'

const meta = { title: 'Calls & Media/VoicePill' }
export default meta

export const Basic = { render: () => <VoicePillExamples section="basic" /> }

const toggle = () => {}

/** Every speaker, quiet and loud; muted; with a control and without, an avatar of its own, and long words. */
export const Everything = {
  render: () => (
    <div className="space-y-6">
      {(['ai', 'user', 'guest'] as const).map((speaker) => (
        <div key={speaker} className="flex flex-wrap items-center gap-6">
          <VoicePill speaker={speaker} label="Alex" position="inline" />
          <VoicePill speaker={speaker} label="Alex" sub="Listening…" intensity={0.9} onToggleMute={toggle} position="inline" />
          <VoicePill speaker={speaker} label="Alex" sub="Muted" intensity={0.9} muted onToggleMute={toggle} position="inline" />
        </div>
      ))}
      <VoicePill
        label="Someone with a name that is much longer than the pill"
        sub="And a line below it that does not fit in there either, however hard it tries"
        avatar={<svg viewBox="0 0 24 24" width="20" height="20" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" aria-hidden="true"><path d="M5 10v4M9.5 6v12M14 9v6M18.5 11v2" /></svg>}
        onToggleMute={toggle}
        position="inline"
      />
    </div>
  ),
}

/** A brand's own look, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="max-w-lg"
      style={{
        '--rfr-voice-pill-bg': 'hsl(var(--foreground))',
        '--rfr-voice-pill-fg': 'hsl(var(--background))',
        '--rfr-voice-pill-sub-fg': 'hsl(var(--background))',
        '--rfr-voice-pill-border-width': '0px',
        '--rfr-voice-pill-radius': '0.75rem',
        '--rfr-voice-pill-accent': 'hsl(var(--category-2-wash))',
        '--rfr-voice-pill-accent-foreground': 'hsl(var(--category-2-foreground))',
        '--rfr-voice-pill-button-fg': 'hsl(var(--background))',
        '--rfr-voice-pill-font-weight': '700',
        '--rfr-voice-pill-gap': '1rem',
      } as React.CSSProperties}
    >
      <VoicePill label="Alex" sub="Listening…" intensity={0.6} onToggleMute={toggle} position="inline" />
    </div>
  ),
}
