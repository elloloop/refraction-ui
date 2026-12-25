import type * as React from 'react'
import { IncomingCallCard } from '@refraction-ui/react-incoming-call-card'
import { IncomingCallCardExamples } from './examples'

const still = () => {}

/** A small call window, which the card fills. */
function CallWindow({ className = 'h-[26rem] w-80', children }: { className?: string; children: React.ReactNode }) {
  return <div className={`${className} overflow-hidden rounded-[var(--radius)] border border-border`}>{children}</div>
}

// Generated from the docs-site example (curated, real props/content).
const meta = { title: 'Calls & Media/IncomingCallCard' }
export default meta

export const Overlay = { render: () => <IncomingCallCardExamples section="overlay" /> }
export const Video = { render: () => <IncomingCallCardExamples section="video" /> }
export const Window = { render: () => <IncomingCallCardExamples section="window" /> }
export const ControlledCountdown = {
  render: () => <IncomingCallCardExamples section="countdown" />,
}

export const Everything = {
  render: () => (
    <div className="flex flex-wrap items-start justify-center gap-6">
      <CallWindow>
        <IncomingCallCard layout="window" autoFocus={false} callerName="Mina Park" onAccept={still} onDecline={still} />
      </CallWindow>
      <CallWindow>
        <IncomingCallCard
          layout="window"
          autoFocus={false}
          kind="video"
          callerName="Anneliese von Hohenberg-Lichtenstein"
          context="Quarterly planning with the northern and southern field teams"
          timeoutSeconds={30}
          remaining={11}
          onAccept={still}
          onDecline={still}
        />
      </CallWindow>
      <CallWindow>
        <IncomingCallCard
          layout="window"
          autoFocus={false}
          callerName="Owen Price"
          timeoutSeconds={30}
          remaining={0}
          onAccept={still}
          onDecline={still}
          onTimeout={still}
        />
      </CallWindow>
      <CallWindow className="h-[26rem] w-60">
        <IncomingCallCard
          layout="window"
          autoFocus={false}
          callerName="Pia Berg"
          acceptLabel="Accept with video"
          declineLabel="Send to voicemail"
          onAccept={still}
          onDecline={still}
        />
      </CallWindow>
      <div className="relative h-[20rem] w-[26rem]" style={{ transform: 'translateZ(0)' }} dir="rtl">
        <IncomingCallCard
          autoFocus={false}
          callerName="Noor Haddad"
          context="Weekly planning"
          timeoutSeconds={30}
          remaining={24}
          onAccept={still}
          onDecline={still}
        />
      </div>
    </div>
  ),
}

export const Branded = {
  render: () => (
    <div
      className="relative h-[21rem]"
      style={
        {
          transform: 'translateZ(0)',
          '--rfr-incoming-call-card-bg': 'hsl(var(--foreground))',
          '--rfr-incoming-call-card-fg': 'hsl(var(--background))',
          '--rfr-incoming-call-card-description-fg': 'hsl(var(--background)/0.8)',
          '--rfr-incoming-call-card-border': 'transparent',
          '--rfr-incoming-call-card-radius': '1.75rem',
          '--rfr-incoming-call-card-halo-border': 'hsl(var(--background)/0.4)',
          '--rfr-incoming-call-card-bar-bg': 'hsl(var(--background)/0.2)',
          '--rfr-incoming-call-card-bar-fg': 'hsl(var(--background))',
          '--rfr-incoming-call-card-button-radius': '0.75rem',
          '--rfr-incoming-call-card-width': '20rem',
          '--rfr-avatar-radius': '1.25rem',
        } as React.CSSProperties
      }
    >
      <IncomingCallCard
        autoFocus={false}
        kind="video"
        callerName="Noor Haddad"
        timeoutSeconds={30}
        remaining={18}
        onAccept={still}
        onDecline={still}
      />
    </div>
  ),
}
