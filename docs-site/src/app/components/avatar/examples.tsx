'use client'

import {
  Avatar,
  AvatarImage,
  AvatarFallback,
  type AvatarSize,
  type PresenceStatus,
} from '@refraction-ui/react-avatar'
import { portraits } from './portraits'
import { TeamIcon } from './team-icon'

/** The gap around a dot is in the colour behind the avatar, here that of a card. */
const card = 'rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 [--rfr-avatar-presence-border:hsl(var(--card))] sm:p-8'

interface AvatarExamplesProps {
  section: 'sizes' | 'fallback' | 'presence'
}

const PEOPLE: { name: string; initials: string; photo: string; presence: PresenceStatus; status: string }[] = [
  { name: 'Ada Lovelace', initials: 'AL', photo: portraits.ada, presence: 'online', status: 'Online' },
  { name: 'Grace Hopper', initials: 'GH', photo: portraits.grace, presence: 'away', status: 'Away' },
  { name: 'Alan Turing', initials: 'AT', photo: portraits.alan, presence: 'busy', status: 'Busy' },
  { name: 'Katherine Johnson', initials: 'KJ', photo: portraits.katherine, presence: 'dnd', status: 'Do Not Disturb' },
  { name: 'Edsger Dijkstra', initials: 'ED', photo: portraits.edsger, presence: 'offline', status: 'Offline' },
]

const SIZES: AvatarSize[] = ['xs', 'sm', 'md', 'lg', 'xl']

function PresenceExample() {
  return (
    <div
      data-testid="avatar-presence-example"
      className={`space-y-8 ${card}`}
    >
      <div className="flex flex-wrap items-end gap-6">
        {PEOPLE.map((person) => (
          <div key={person.name} className="flex flex-col items-center gap-2.5">
            <Avatar size="lg" aria-label={person.name} presence={person.presence}>
              <AvatarImage src={person.photo} alt="" />
              <AvatarFallback>{person.initials}</AvatarFallback>
            </Avatar>
            <span className="text-xs text-muted-foreground font-medium">{person.status}</span>
          </div>
        ))}
      </div>
      <div className="flex flex-wrap items-end gap-6">
        {SIZES.map((size) => (
          <div key={size} className="flex flex-col items-center gap-2.5">
            <Avatar size={size} aria-label={`Ada Lovelace, ${size}`} presence="online">
              <AvatarImage src={portraits.ada} alt="" />
              <AvatarFallback>AL</AvatarFallback>
            </Avatar>
            <span className="text-xs text-muted-foreground font-medium">{size}</span>
          </div>
        ))}
        <div className="flex flex-col items-center gap-2.5">
          <Avatar size="lg" shape="square" aria-label="Design team" presence="away">
            <AvatarFallback>DT</AvatarFallback>
          </Avatar>
          <span className="text-xs text-muted-foreground font-medium">square</span>
        </div>
      </div>
    </div>
  )
}

export function AvatarExamples({ section }: AvatarExamplesProps) {
  if (section === 'sizes') {
    return (
      <div className={card}>
        <div className="flex flex-wrap items-end gap-6">
          {SIZES.map((size) => (
            <div key={size} className="flex flex-col items-center gap-2.5">
              <div className="flex items-center gap-2">
                <Avatar size={size}>
                  <AvatarImage src={portraits.katherine} alt="Katherine Johnson" />
                  <AvatarFallback>KJ</AvatarFallback>
                </Avatar>
                <Avatar size={size}>
                  <AvatarFallback>GH</AvatarFallback>
                </Avatar>
              </div>
              <span className="text-xs text-muted-foreground font-medium">{size}</span>
            </div>
          ))}
        </div>
      </div>
    )
  }

  if (section === 'fallback') {
    return (
      <div className={card}>
        <div className="flex flex-wrap items-center gap-6">
          <div className="flex flex-col items-center gap-2.5">
            <Avatar size="lg">
              <AvatarImage src={portraits.ada} alt="Ada Lovelace" />
              <AvatarFallback>AL</AvatarFallback>
            </Avatar>
            <span className="text-xs text-muted-foreground font-medium">Photo</span>
          </div>
          <div className="flex flex-col items-center gap-2.5">
            <Avatar size="lg">
              <AvatarImage src="data:image/png;base64,invalid" alt="" />
              <AvatarFallback>GH</AvatarFallback>
            </Avatar>
            <span className="text-xs text-muted-foreground font-medium">Photo that fails</span>
          </div>
          <div className="flex flex-col items-center gap-2.5">
            <Avatar size="lg">
              <AvatarFallback>ED</AvatarFallback>
            </Avatar>
            <span className="text-xs text-muted-foreground font-medium">Initials alone</span>
          </div>
          <div className="flex flex-col items-center gap-2.5">
            <Avatar size="lg" shape="square">
              <AvatarFallback>DT</AvatarFallback>
            </Avatar>
            <span className="text-xs text-muted-foreground font-medium">A team, square</span>
          </div>
          <div className="flex flex-col items-center gap-2.5">
            <Avatar size="lg" shape="square" aria-label="Support team">
              <AvatarFallback>
                <TeamIcon />
              </AvatarFallback>
            </Avatar>
            <span className="text-xs text-muted-foreground font-medium">Icon</span>
          </div>
        </div>
      </div>
    )
  }

  if (section === 'presence') return <PresenceExample />

  return null
}
