import type * as React from 'react'
import { InstructionList, StepCard, STEP_STATUSES } from '@refraction-ui/react-step-card'
import { StepCardExamples } from './examples'

const meta = { title: 'Feedback/StepCard' }
export default meta

export const Basic = { render: () => <StepCardExamples section="basic" /> }
export const Statuses = { render: () => <StepCardExamples section="statuses" /> }
export const LiveStatus = { render: () => <StepCardExamples section="live" /> }
export const SetupGuide = { render: () => <StepCardExamples section="guide" /> }
export const InstructionListOnly = {
  render: () => <StepCardExamples section="instruction-list" />,
}

function MicIcon() {
  return (
    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth={2} strokeLinecap="round" strokeLinejoin="round">
      <path d="M12 2a3 3 0 0 0-3 3v7a3 3 0 0 0 6 0V5a3 3 0 0 0-3-3Z" />
      <path d="M19 10v2a7 7 0 0 1-14 0v-2" />
      <path d="M12 19v3" />
    </svg>
  )
}

const INSTRUCTIONS = [
  'Open **System Settings**.',
  'Go to **Privacy & Security → Microphone**.',
  'Turn on **Refraction**.',
]

const TIPS = [
  'If **Refraction** is not in the list, quit and reopen the app, then try again.',
  'A managed Mac may block the microphone. Ask your IT team.',
]

/** Every status, open and collapsed, with and without an icon, a reason and an action, long text and a narrow card. */
export const Everything = {
  render: () => (
    <div className="grid items-start gap-6 lg:grid-cols-2">
      <div className="space-y-6">
        <StepCard
          icon={<MicIcon />}
          title="Microphone"
          reason="So people in your calls can hear you."
          status="needed"
          actionLabel="Open System Settings"
          instructionsTitle="How to allow it"
          instructions={INSTRUCTIONS}
          troubleshooting={TIPS}
        />
        <StepCard
          icon={<MicIcon />}
          title="Microphone"
          reason="So people in your calls can hear you."
          status="checking"
          actionLabel="Open System Settings"
          instructions={INSTRUCTIONS}
          liveHint="Waiting for you to turn on Refraction in System Settings…"
        />
        <InstructionList title="Turn on screen recording" steps={INSTRUCTIONS} />
        <InstructionList steps={['One step on its own.']} />
      </div>
      <div className="space-y-6">
        {STEP_STATUSES.map((status) => (
          <StepCard key={status} icon={<MicIcon />} title="Microphone" reason="So people can hear you." status={status} expanded={false} />
        ))}
        <StepCard icon={<MicIcon />} title="Microphone" status="granted" expanded={false} />
        <StepCard title="Without an icon" reason="The text starts at the edge." expanded={false} />
        <div className="max-w-[18rem]">
          <StepCard
            icon={<MicIcon />}
            title="Accessibility and input monitoring"
            reason="So the shortcut you hold to talk works in every app, not only in this one."
            status="notDetermined"
            actionLabel="Open settings"
            troubleshooting="Refraction has to be restarted once."
          />
        </div>
      </div>
    </div>
  ),
}

/** A brand's own card, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="max-w-lg space-y-6"
      style={
        {
          '--rfr-step-card-radius': '1rem',
          '--rfr-step-card-shadow': 'none',
          '--rfr-step-card-border-width': '2px',
          '--rfr-step-card-icon-radius': '9999px',
          '--rfr-step-card-icon-bg': 'hsl(var(--primary))',
          '--rfr-step-card-icon-fg': 'hsl(var(--primary-foreground))',
          '--rfr-step-card-title-font-size': '1.125rem',
          '--rfr-instruction-list-bg': 'hsl(var(--accent))',
          '--rfr-instruction-list-fg': 'hsl(var(--accent-foreground))',
          '--rfr-instruction-list-marker-fg': 'hsl(var(--accent-foreground))',
          '--rfr-instruction-list-radius': '0.75rem',
          '--rfr-button-radius': '9999px',
          '--rfr-badge-radius': '4px',
        } as React.CSSProperties
      }
    >
      <StepCard
        icon={<MicIcon />}
        title="Microphone"
        reason="So people in your calls can hear you."
        status="needed"
        actionLabel="Open System Settings"
        instructions={INSTRUCTIONS}
        troubleshooting={TIPS}
      />
      <StepCard icon={<MicIcon />} title="Microphone" reason="So people can hear you." status="granted" expanded={false} />
    </div>
  ),
}
