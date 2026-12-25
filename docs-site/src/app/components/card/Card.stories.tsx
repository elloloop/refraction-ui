import type * as React from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import { Card, CardHeader, CardTitle, CardDescription, CardContent, CardFooter } from '@refraction-ui/react-card'
import { Button } from '@refraction-ui/react-button'

const meta: Meta<typeof Card> = {
  title: 'Data Display/Card',
  component: Card,
  args: {},
}
export default meta

type Story = StoryObj<typeof Card>

export const Basic: Story = {
  render: (args) => (
    <Card {...args} className="max-w-md">
      <CardHeader>
        <CardTitle>Invite your team</CardTitle>
        <CardDescription>People you invite can see and edit every board in this workspace.</CardDescription>
      </CardHeader>
      <CardContent>
        <p className="text-sm leading-normal">
          You have 3 of 10 seats left. Invitations are sent by email and stay valid for 7 days.
        </p>
      </CardContent>
      <CardFooter>
        <Button size="sm">Send invitations</Button>
        <Button size="sm" variant="ghost">Not now</Button>
      </CardFooter>
    </Card>
  ),
}

// Issue #485 — subtle surface + tinted second-accent tones.
export const Tones: Story = {
  render: () => (
    <div className="flex flex-wrap gap-4">
      <Card variant="default" className="max-w-[14rem]">
        <CardHeader>
          <CardTitle>Default</CardTitle>
          <CardDescription>Standard surface.</CardDescription>
        </CardHeader>
      </Card>
      <Card variant="subtle" className="max-w-[14rem]">
        <CardHeader>
          <CardTitle>Subtle</CardTitle>
          <CardDescription>Lower-emphasis surface.</CardDescription>
        </CardHeader>
      </Card>
      <Card variant="tertiary" className="max-w-[14rem]">
        <CardHeader>
          <CardTitle>Tertiary</CardTitle>
          <CardDescription>Tinted second accent.</CardDescription>
        </CardHeader>
      </Card>
    </div>
  ),
}

const notifications = [
  { dot: 'bg-info', text: 'New deployment started', when: '2 min' },
  { dot: 'bg-success', text: 'Build completed successfully', when: '14 min' },
  { dot: 'bg-warning', text: 'Review requested', when: '1 h' },
]

export const Notifications: Story = {
  render: (args) => (
    <Card {...args} className="max-w-md">
      <CardHeader>
        <CardTitle>Notifications</CardTitle>
        <CardDescription>You have 3 unread messages.</CardDescription>
      </CardHeader>
      <CardContent>
        <ul className="space-y-3 text-sm">
          {notifications.map((n) => (
            <li key={n.text} className="flex items-center gap-3">
              <span className={`size-2 shrink-0 rounded-full ${n.dot}`} />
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
  ),
}

const variants = ['default', 'subtle', 'tertiary'] as const

/** Every tone with all its parts, both paddings, a link, long text and parts on their own. */
export const Everything: Story = {
  render: () => (
    <div className="space-y-6">
      <div className="grid gap-4 sm:grid-cols-3">
        {variants.map((variant) => (
          <Card key={variant} variant={variant}>
            <CardHeader>
              <CardTitle>Weekly summary</CardTitle>
              <CardDescription>Sent every Monday at 9:00.</CardDescription>
            </CardHeader>
            <CardContent>
              <p className="text-sm leading-normal">12 tasks finished, 4 still open.</p>
            </CardContent>
            <CardFooter>
              <Button size="sm">Open</Button>
              <Button size="sm" variant="ghost">Mute</Button>
            </CardFooter>
          </Card>
        ))}
      </div>
      <div className="grid items-start gap-4 sm:grid-cols-3">
        <Card padding="default">Default padding</Card>
        <Card padding="compact">Compact padding</Card>
        <Card>
          <CardContent>Content without a header</CardContent>
        </Card>
      </div>
      <div className="grid items-start gap-4 sm:grid-cols-3">
        {variants.map((variant) => (
          <Card key={variant} asChild variant={variant} padding="compact">
            <a href="#card">
              <CardTitle as="h4">A card that is a link</CardTitle>
              <CardDescription>It answers to the pointer and to the keyboard.</CardDescription>
            </a>
          </Card>
        ))}
      </div>
      <Card className="max-w-xs">
        <CardHeader>
          <CardTitle>Everything that changed in the shared workspace settings since your last visit</CardTitle>
          <CardDescription>
            quarterly-report-final-reviewed-and-approved-by-everybody-2026.pdf and 14 other files were moved.
          </CardDescription>
        </CardHeader>
      </Card>
    </div>
  ),
}

/** A brand's own card, from custom properties alone. */
export const Branded: Story = {
  render: () => (
    <div
      className="grid gap-5 sm:grid-cols-2"
      style={{
        '--rfr-card-radius': '0px',
        '--rfr-card-border': 'hsl(var(--foreground))',
        '--rfr-card-border-width': '2px',
        '--rfr-card-shadow': '6px 6px 0 hsl(var(--foreground))',
        '--rfr-card-padding': '1.25rem',
        '--rfr-card-header-gap': '0.125rem',
        '--rfr-card-title-font-size': '1.125rem',
        '--rfr-card-title-font-weight': '800',
        '--rfr-card-description-fg': 'hsl(var(--foreground))',
        '--rfr-card-subtle-shadow': '6px 6px 0 hsl(var(--border))',
      } as React.CSSProperties}
    >
      {(['default', 'subtle'] as const).map((variant) => (
        <Card key={variant} variant={variant}>
          <CardHeader>
            <CardTitle>Open studio</CardTitle>
            <CardDescription>Saturday, 10:00 to 16:00</CardDescription>
          </CardHeader>
          <CardContent>
            <p className="text-sm leading-normal">Print your own poster and take it home.</p>
          </CardContent>
        </Card>
      ))}
    </div>
  ),
}
