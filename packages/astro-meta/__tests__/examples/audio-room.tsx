import { AudioRoom } from '@refraction-ui/react-audio-room'

export const states = (
  <AudioRoom
    aria-label="Friday talk"
    className="w-full"
    style={{ gap: '4px' }}
    participants={[
      { id: '1', name: 'Noor Haddad', speaking: true },
      { id: '2', name: 'Theo Lindqvist', muted: true, handRaised: true },
      { id: '3', name: 'Imani', avatarUrl: '/imani.png' },
      { id: '4', name: 'Owen Price', speaking: true, handRaised: true },
    ]}
  />
)
