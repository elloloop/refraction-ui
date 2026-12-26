import { VideoGrid, type VideoTileData } from '@refraction-ui/react-video-grid'

const people: VideoTileData[] = [
  { id: 'a', name: 'Noor Haddad', speaking: true },
  { id: 'b', name: 'Theo Lindqvist', micState: 'muted' },
  { id: 'c', name: 'Imani', avatarUrl: '/imani.png', handRaised: true },
  { id: 'd', name: 'Owen Price', pinned: true, screenShare: true },
  { id: 'e', name: 'Mina' },
]

/** The docs example draws each picture with `renderMedia`, a function that an Astro page has no use for. */
export default <VideoGrid participants={people.slice(0, 4)} layout="grid" />

export const shortLastRow = <VideoGrid participants={people} style={{ gap: "4px" }} aria-label="Design review" />

export const speaker = <VideoGrid participants={people} layout="speaker" spotlightId="c" className="h-96" />

export const alone = <VideoGrid participants={people.slice(0, 1)} />
