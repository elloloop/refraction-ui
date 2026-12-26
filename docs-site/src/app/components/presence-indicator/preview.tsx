import { PresenceIndicator, type PresenceStatus } from '@refraction-ui/react-presence-indicator'
import { cast, Face, type CastMember } from '../cast'

const PEOPLE: [who: CastMember, status: PresenceStatus, label?: string][] = [
  ['ada', 'online'],
  ['grace', 'busy', 'In a meeting'],
  ['alan', 'away'],
  ['barbara', 'offline'],
]

/** What the components page shows for Presence Indicator. */
export default function Preview() {
  return (
    <ul className="w-full divide-y divide-border rounded-[var(--card-radius,var(--radius))] border border-border bg-card text-sm text-card-foreground">
      {PEOPLE.map(([who, status, label]) => (
        <li key={who} className="flex items-center gap-2.5 px-3.5 py-2">
          <Face who={who} />
          <span className="min-w-0 flex-1 truncate font-medium">{cast[who]}</span>
          <PresenceIndicator status={status} label={label} showLabel />
        </li>
      ))}
    </ul>
  )
}
