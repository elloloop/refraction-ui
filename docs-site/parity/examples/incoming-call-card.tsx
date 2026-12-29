import * as React from 'react'
import { IncomingCallCard, type IncomingCallCardProps } from '@refraction-ui/react-incoming-call-card'
import type { Examples } from '../main'

const none = () => {}

/** A transformed frame holds the fixed overlay at its top end. */
const Frame = (props: Partial<IncomingCallCardProps>) => (
  <div style={{ position: 'relative', height: 420, transform: 'translateZ(0)' }}>
    <IncomingCallCard callerName="Ada Lovelace" autoFocus={false} onAccept={none} onDecline={none} {...props} />
  </div>
)

const examples: Examples = {
  video: () => <Frame kind="video" detail="Design review" timeoutSeconds={30} remaining={25} />,
  audio: () => <Frame />,
  ringing: () => <Frame autoFocus kind="audio" kindLabel="Huddle" timeoutSeconds={90} remaining={65} acceptLabel="Join" declineLabel="Not now" />,
  ended: () => <Frame timeoutSeconds={30} remaining={0} />,
  window: () => (
    <div style={{ height: 460 }}>
      <IncomingCallCard layout="window" callerName="Grace Hopper" kind="video" detail="Weekly sync" timeoutSeconds={30} remaining={12} autoFocus={false} onAccept={none} onDecline={none} />
    </div>
  ),
  long: () => (
    <Frame
      callerName="Augusta Ada King, Countess of Lovelace and Mistress of the Analytical Engine"
      kind="video"
      detail="Quarterly review of the notes on the engine, with everybody who has ever read them"
    />
  ),
  rtl: () => (
    <div dir="rtl">
      <Frame kind="video" detail="Design review" timeoutSeconds={30} remaining={20} />
    </div>
  ),
}
export default examples
