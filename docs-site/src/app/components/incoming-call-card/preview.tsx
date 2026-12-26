import { IncomingCallCard } from '@refraction-ui/react-incoming-call-card'
import { portraits } from '../cast'

const still = () => {}

/** What the components page shows for IncomingCallCard. */
export default function Preview() {
  return (
    <div className="w-full max-w-[16.25rem] overflow-hidden rounded-[var(--card-radius,var(--radius))] border border-border">
      <IncomingCallCard
        layout="window"
        autoFocus={false}
        className="h-auto"
        callerName="Margaret Hamilton"
        avatarSrc={portraits.margaret}
        onAccept={still}
        onDecline={still}
      />
    </div>
  )
}
