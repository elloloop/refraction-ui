import type { CSSProperties } from 'react'
import { AvatarGroup } from '@refraction-ui/react-avatar-group'
import { portraits } from '../avatar/portraits'

const PEOPLE = [
  { id: '1', name: 'Ada Lovelace', src: portraits.ada },
  { id: '2', name: 'Alan Turing', src: portraits.alan },
  { id: '3', name: 'Katherine Johnson', src: portraits.katherine },
  { id: '4', name: 'Grace Hopper' },
  { id: '5', name: 'Barbara Liskov', src: portraits.barbara },
  { id: '6', name: 'Edsger Dijkstra' },
]

/** What the components page shows for Avatar Group. */
export default function Preview() {
  return (
    <div
      className="w-full max-w-[16rem] rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 text-card-foreground"
      // The gap between the avatars has the colour of the card.
      style={{ '--rfr-avatar-group-border': 'hsl(var(--card))' } as CSSProperties}
    >
      <p className="text-base font-semibold">Design review</p>
      <p className="mb-4 mt-1 text-sm text-muted-foreground">Today, 14:00 to 14:45</p>
      <AvatarGroup users={PEOPLE} max={4} />
    </div>
  )
}
