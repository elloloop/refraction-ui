'use client'

import { Card, CardHeader, CardTitle, CardDescription, CardContent, CardFooter } from '@refraction-ui/react-card'
import { Button } from '@refraction-ui/react-button'
import { Face, type CastMember } from '../cast'

interface CardExamplesProps {
  section: 'basic' | 'tones' | 'link'
}

const notifications = [
  { dot: 'bg-info', text: 'New deployment started', when: '2 min' },
  { dot: 'bg-success', text: 'Build completed successfully', when: '14 min' },
  { dot: 'bg-warning', text: 'Review requested', when: '1 h' },
]

const members: CastMember[] = ['ada', 'alan', 'katherine', 'grace']

const links = [
  { href: '#members', title: 'Members', text: 'Invite people, and choose what each of them can do.' },
  { href: '#billing', title: 'Billing', text: 'Your plan, the cards you pay with and past invoices.' },
]

export function CardExamples({ section }: CardExamplesProps) {
  if (section === 'tones') {
    return (
      <div className="rounded-xl border border-border bg-background p-8">
        <div className="grid gap-6 sm:grid-cols-3">
          <Card variant="default">
            <CardHeader>
              <CardTitle>Default</CardTitle>
              <CardDescription>Raised a little from the page.</CardDescription>
            </CardHeader>
          </Card>
          <Card variant="subtle">
            <CardHeader>
              <CardTitle>Subtle</CardTitle>
              <CardDescription>Flat, for less important content.</CardDescription>
            </CardHeader>
          </Card>
          <Card variant="tertiary">
            <CardHeader>
              <CardTitle>Tertiary</CardTitle>
              <CardDescription>Tinted in the second accent.</CardDescription>
            </CardHeader>
          </Card>
        </div>
      </div>
    )
  }

  if (section === 'link') {
    return (
      <div className="rounded-xl border border-border bg-background p-8">
        <div className="grid gap-6 sm:grid-cols-2">
          {links.map((link) => (
            <Card key={link.title} asChild padding="default">
              <a href={link.href}>
                <CardTitle size="sm">{link.title}</CardTitle>
                <CardDescription className="mt-1.5">{link.text}</CardDescription>
              </a>
            </Card>
          ))}
        </div>
      </div>
    )
  }

  if (section === 'basic') {
    return (
      <div className="rounded-xl border border-border bg-background p-8">
        <div className="grid gap-6 sm:grid-cols-2">
          <Card className="flex flex-col">
            <CardHeader>
              <CardTitle>Invite your team</CardTitle>
              <CardDescription>People you invite can see and edit every board.</CardDescription>
            </CardHeader>
            <CardContent className="flex-1 space-y-4">
              <div className="flex -space-x-2">
                {members.map((who) => (
                  <Face key={who} who={who} size="sm" className="ring-2 ring-card" />
                ))}
              </div>
              <p className="text-sm leading-normal">3 of 10 seats are left. An invitation stays valid for 7 days.</p>
            </CardContent>
            <CardFooter>
              <Button size="sm">Send invitations</Button>
              <Button size="sm" variant="ghost">Not now</Button>
            </CardFooter>
          </Card>

          <Card className="flex flex-col">
            <CardHeader>
              <CardTitle>Notifications</CardTitle>
              <CardDescription>Three things happened while you were away.</CardDescription>
            </CardHeader>
            <CardContent className="flex-1">
              <ul className="space-y-3 text-sm">
                {notifications.map((n) => (
                  <li key={n.text} className="flex items-center gap-3">
                    <span className={`size-2 shrink-0 rounded-full ${n.dot}`} aria-hidden="true" />
                    <span className="min-w-0 flex-1">{n.text}</span>
                    <span className="text-xs tabular-nums text-muted-foreground">{n.when}</span>
                  </li>
                ))}
              </ul>
            </CardContent>
            <CardFooter>
              <Button variant="outline" size="sm">View all</Button>
            </CardFooter>
          </Card>
        </div>
      </div>
    )
  }

  return null
}
