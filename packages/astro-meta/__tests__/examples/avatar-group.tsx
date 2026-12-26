import { AvatarGroup } from '@refraction-ui/react-avatar-group'

/** Its own shape, words for a status and words for the count. */
export const words = (
  <AvatarGroup
    max={2}
    size="lg"
    aria-label="Guests"
    overflowLabel="and one other"
    users={[
      { id: '1', name: 'Design team', shape: 'square', status: 'away', statusLabel: 'Out' },
      { id: '2', name: 'Grace Hopper', status: 'dnd' },
      { id: '3', name: 'Alan Turing' },
    ]}
  />
)
