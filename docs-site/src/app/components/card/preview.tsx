import { Card, CardContent, CardDescription, CardFooter, CardHeader, CardTitle } from '@refraction-ui/react-card'
import { Button } from '@refraction-ui/react-button'
import type { CSSProperties } from 'react'
import { Face, type CastMember } from '../cast'

const team: CastMember[] = ['ada', 'katherine', 'edsger', 'margaret']

/** What the components page shows for Card. */
export default function Preview() {
  return (
    <Card
      className="w-full max-w-[18.5rem]"
      style={{ '--rfr-card-padding': '1rem', '--rfr-card-title-font-size': '1rem' } as CSSProperties}
    >
      <CardHeader>
        <CardTitle>Invite your team</CardTitle>
        <CardDescription>Four are here, six seats are left.</CardDescription>
      </CardHeader>
      <CardContent>
        <div className="flex -space-x-2">
          {team.map((who) => (
            <Face key={who} who={who} size="sm" className="ring-2 ring-card" />
          ))}
          <span className="flex size-8 items-center justify-center rounded-full bg-accent text-xs font-medium text-accent-foreground ring-2 ring-card">
            +6
          </span>
        </div>
      </CardContent>
      <CardFooter>
        <Button size="sm">Send invitations</Button>
        <Button size="sm" variant="ghost">Not now</Button>
      </CardFooter>
    </Card>
  )
}
