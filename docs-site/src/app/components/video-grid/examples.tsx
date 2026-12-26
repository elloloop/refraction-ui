'use client'

import * as React from 'react'
import { VideoGrid } from '@refraction-ui/react-video-grid'
import type { VideoTileData } from '@refraction-ui/react-video-grid'
import { VideoTile, getVideoTileLabel } from '@refraction-ui/react-video-tile'
import { Button } from '@refraction-ui/react-button'
import { DemoScreen, LiveDemoVideo } from '../../../components/demo-call-media'
import { CameraPicture, type Person } from '../video-tile/pictures'

interface VideoGridExamplesProps {
  section: 'media' | 'small-group' | 'large-grid' | 'speaker-view' | 'tile-options' | 'branded' | 'live-stream'
}

/** Your participant type: VideoTileData plus whatever your call SDK hands you. */
type CallParticipant = VideoTileData & { person?: Person; hue?: number }

const PEOPLE: CallParticipant[] = [
  { id: 'nora', name: 'Nora Ali', speaking: true, person: 'sky', hue: 200 },
  { id: 'owen', name: 'Owen Price', micState: 'muted', person: 'night', hue: 30 },
  { id: 'pia', name: 'Pia Berg', handRaised: true, person: 'clay', hue: 300 },
  { id: 'theo', name: 'Theo Lindqvist', person: 'sand', hue: 90 },
  { id: 'imani', name: 'Imani Okoro', micState: 'muted', person: 'leaf', hue: 140 },
  { id: 'vera', name: 'Vera Kovac', person: 'dusk', hue: 260 },
]

/** Owen Price shares a screen: one more tile of the same person. */
const SCREEN: CallParticipant = { id: 'owen-screen', name: 'Owen Price', screenShare: true }

const TOWN_HALL: VideoTileData[] = [
  'Nora Ali',
  'Owen Price',
  'Carol Nguyen',
  'Dev Anand',
  'Elena Rossi',
  'Femi Adeyemi',
  'Greta Holm',
  'Hugo Martin',
  'Ines Duarte',
  'Jonas Weber',
  'Kaori Mori',
  'Lars Dahl',
].map((name, i) => ({
  id: name,
  name,
  micState: i % 3 === 0 ? ('muted' as const) : ('on' as const),
  speaking: i === 2,
}))

const brand = {
  '--rfr-video-grid-gap': '1rem',
  '--rfr-video-grid-filmstrip-width': '7rem',
  '--rfr-video-tile-radius': '1.5rem',
  '--rfr-video-tile-name-radius': '9999px',
} as React.CSSProperties

const frame = 'rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 sm:p-6'

const camera = (p: CallParticipant) => (p.screenShare ? <DemoScreen /> : <CameraPicture person={p.person} />)

export function VideoGridExamples({ section }: VideoGridExamplesProps) {
  if (section === 'media') {
    return (
      <div className={frame}>
        <VideoGrid aria-label="Weekly planning" participants={PEOPLE} renderMedia={camera} />
      </div>
    )
  }

  if (section === 'small-group') {
    return (
      <div className={frame}>
        <VideoGrid aria-label="Cameras off" participants={PEOPLE.slice(0, 3)} />
      </div>
    )
  }

  if (section === 'large-grid') {
    return (
      <div className={frame}>
        <VideoGrid aria-label="Town hall" participants={TOWN_HALL} />
      </div>
    )
  }

  if (section === 'speaker-view') {
    return (
      <div className={frame}>
        <div className="h-[28rem]">
          <VideoGrid
            aria-label="Presentation"
            participants={[SCREEN, ...PEOPLE.slice(0, 5)]}
            layout="speaker"
            spotlightId={SCREEN.id}
            renderMedia={camera}
          />
        </div>
      </div>
    )
  }

  if (section === 'tile-options') {
    return <TileOptionsExample />
  }

  if (section === 'branded') {
    return (
      <div className={frame} style={brand}>
        <VideoGrid aria-label="Branded" participants={PEOPLE.slice(0, 4)} renderMedia={camera} />
      </div>
    )
  }

  if (section === 'live-stream') {
    return (
      <div className={frame}>
        <VideoGrid participants={PEOPLE.slice(0, 3)} renderMedia={(p) => <LiveDemoVideo hue={p.hue} />} />
      </div>
    )
  }

  return null
}

function SpotlightIcon() {
  return (
    <svg
      width="14"
      height="14"
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="2"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
    >
      <path d="M15 3h6v6" />
      <path d="M9 21H3v-6" />
      <path d="M21 3l-7 7" />
      <path d="M3 21l7-7" />
    </svg>
  )
}

/** Speaker view where each filmstrip tile's button moves it into the spotlight. */
function TileOptionsExample() {
  const [spotlightId, setSpotlightId] = React.useState('nora')
  return (
    <div className={frame}>
      <div className="h-[28rem]">
        <VideoGrid
          aria-label="Choose who is large"
          participants={PEOPLE.slice(0, 5)}
          layout="speaker"
          spotlightId={spotlightId}
          renderMedia={camera}
          renderTile={(p, { region, tileProps }) => (
            <VideoTile
              {...tileProps}
              pinned={region === 'spotlight'}
              menu={
                region === 'filmstrip' ? (
                  <Button
                    variant="outline"
                    size="icon-xs"
                    className="size-7"
                    aria-label={`Spotlight ${getVideoTileLabel(p.name, p)}`}
                    onClick={() => setSpotlightId(p.id)}
                  >
                    <SpotlightIcon />
                  </Button>
                ) : undefined
              }
            />
          )}
        />
      </div>
    </div>
  )
}
