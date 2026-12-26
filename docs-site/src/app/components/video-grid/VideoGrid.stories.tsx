import type * as React from 'react'
import { VideoGrid } from '@refraction-ui/react-video-grid'
import type { VideoTileData } from '@refraction-ui/react-video-grid'
import { VideoGridExamples } from './examples'
import { CameraPicture, type Person } from '../video-tile/pictures'

const people: (VideoTileData & { person: Person })[] = [
  { id: 'a', name: 'Noor Haddad', person: 'sky', speaking: true },
  { id: 'b', name: 'Theo Lindqvist', person: 'sand', micState: 'muted' },
  { id: 'c', name: 'Imani Okoro', person: 'leaf', handRaised: true },
  { id: 'd', name: 'Mina Park', person: 'night', pinned: true },
  { id: 'e', name: 'Lucia Ferrante', person: 'clay', micState: 'muted' },
  { id: 'f', name: 'Anneliese von Hohenberg-Lichtenstein', person: 'dusk' },
]

// Generated from the docs-site example (curated, real props/content).
const meta = { title: 'Calls & Media/VideoGrid' }
export default meta

export const SmallGroup = {
  render: () => <VideoGridExamples section="small-group" />,
}

export const LargeGrid = {
  render: () => <VideoGridExamples section="large-grid" />,
}

export const SpeakerView = {
  render: () => <VideoGridExamples section="speaker-view" />,
}

export const Media = {
  render: () => <VideoGridExamples section="media" />,
}

export const CustomTiles = {
  render: () => <VideoGridExamples section="tile-options" />,
}

// Real <video> elements playing canvas-drawn MediaStreams, attached through
// renderMedia. Storybook only: its pixels change per frame.
export const LiveStream = {
  render: () => <VideoGridExamples section="live-stream" />,
}

export const Everything = {
  render: () => (
    <div className="grid grid-cols-2 items-start gap-10">
      {[2, 3, 5].map((count) => (
        <VideoGrid
          key={count}
          layout="grid"
          participants={people.slice(0, count)}
          renderMedia={(p) => <CameraPicture person={p.person} />}
        />
      ))}
      <VideoGrid layout="grid" participants={people.slice(0, 5)} />
      <VideoGrid participants={people.slice(0, 1)} />
      <VideoGrid layout="speaker" participants={people} renderMedia={(p) => <CameraPicture person={p.person} />} />
      <div className="h-64">
        <VideoGrid layout="speaker" participants={people} spotlightId="d" />
      </div>
      <div dir="rtl">
        <VideoGrid layout="grid" participants={people.slice(0, 3)} />
      </div>
    </div>
  ),
}

export const Branded = {
  render: () => (
    <div
      className="grid grid-cols-2 items-start gap-10"
      style={
        {
          '--rfr-video-grid-gap': '1rem',
          '--rfr-video-grid-filmstrip-width': '7rem',
          '--rfr-video-tile-bg': 'hsl(var(--accent))',
          '--rfr-video-tile-radius': '1.5rem',
          '--rfr-video-tile-name-radius': '9999px',
        } as React.CSSProperties
      }
    >
      <VideoGrid layout="grid" participants={people.slice(0, 3)} />
      <VideoGrid layout="speaker" participants={people.slice(0, 4)} />
    </div>
  ),
}
