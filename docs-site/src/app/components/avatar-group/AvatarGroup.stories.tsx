import type * as React from 'react'
import type { Meta, StoryObj } from '@storybook/react'
import { AvatarGroup, type AvatarUser } from '@refraction-ui/react-avatar-group'
import { portraits } from '../avatar/portraits'
import { TeamIcon } from '../avatar/team-icon'
import { AvatarGroupExamples } from './examples'

const meta: Meta<typeof AvatarGroup> = {
  title: 'Data Display/AvatarGroup',
  component: AvatarGroup,
  argTypes: {
    max: { control: 'number' },
    size: { control: 'select', options: ['xs', 'sm', 'md', 'lg', 'xl'] },
  },
}
export default meta
type Story = StoryObj<typeof AvatarGroup>

export const Default: Story = {
  args: {
    max: 4,
    size: 'md',
    users: [
      { id: '1', name: 'Ada Lovelace', src: portraits.ada },
      { id: '2', name: 'Alan Turing', src: portraits.alan },
      { id: '3', name: 'Katherine Johnson', src: portraits.katherine },
      { id: '4', name: 'Grace Hopper' },
      { id: '5', name: 'Barbara Liskov' },
    ]
  },
  render: (args) => <AvatarGroup {...args} />
}

/**
 * Presence dots over the edge, a photo that fails (its initials stay) and a
 * "+N" button that opens a list of everyone.
 */
export const PresenceAndOverflow: Story = {
  render: () => <AvatarGroupExamples section="presence" />,
}

const people = [
  { id: '1', name: 'Ada Lovelace', src: portraits.ada, status: 'online' },
  { id: '2', name: 'Grace Hopper', src: 'data:image/png;base64,invalid', status: 'away' },
  { id: '3', name: 'Alan Turing', src: portraits.alan, status: 'busy' },
  { id: '4', name: 'Katherine Johnson', src: portraits.katherine, status: 'dnd' },
  { id: '5', name: 'Edsger Dijkstra', status: 'offline' },
  { id: '6', name: 'Barbara Liskov', src: portraits.barbara, status: 'online' },
] satisfies AvatarUser[]

const quiet = people.map(({ status: _, ...person }) => person)

/** Every size with and without presence, a "+N" that is a button and one that is not, few people and very many, and a team with an icon. */
export const Everything: Story = {
  render: () => (
    <div className="space-y-5">
      {(['xs', 'sm', 'md', 'lg', 'xl'] as const).map((size) => (
        <div key={size} className="flex flex-wrap items-center gap-8">
          <AvatarGroup users={quiet} max={4} size={size} />
          <AvatarGroup users={people} max={5} size={size} onOverflowClick={() => {}} />
        </div>
      ))}
      <div className="flex flex-wrap items-center gap-8">
        <AvatarGroup users={quiet.slice(0, 1)} />
        <AvatarGroup users={Array.from({ length: 128 }, (_, i) => ({ ...quiet[i % 6], id: String(i) }))} max={3} />
        <div dir="rtl">
          <AvatarGroup users={people} max={4} />
        </div>
        <AvatarGroup
          size="lg"
          users={[
            { id: 't', name: 'Design team', shape: 'square', status: 'away', icon: <TeamIcon /> },
            ...people.slice(0, 2),
          ]}
        />
      </div>
    </div>
  ),
}

/** A brand's own group, from custom properties alone. */
export const Branded: Story = {
  render: () => (
    <div
      style={{
        '--rfr-avatar-radius': '0.625rem',
        '--rfr-avatar-size': '2.75rem',
        '--rfr-avatar-bg': 'hsl(var(--secondary))',
        '--rfr-avatar-fg': 'hsl(var(--secondary-foreground))',
        '--rfr-avatar-font-weight': '700',
        '--rfr-avatar-group-overlap': '0.25rem',
        '--rfr-avatar-group-border-width': '3px',
        '--rfr-avatar-group-overflow-bg': 'hsl(var(--foreground))',
        '--rfr-avatar-group-overflow-fg': 'hsl(var(--background))',
        '--rfr-avatar-group-overflow-bg-hover': 'hsl(var(--primary))',
        '--rfr-avatar-group-overflow-fg-hover': 'hsl(var(--primary-foreground))',
      } as React.CSSProperties}
    >
      <AvatarGroup users={quiet} max={4} onOverflowClick={() => {}} />
    </div>
  ),
}
