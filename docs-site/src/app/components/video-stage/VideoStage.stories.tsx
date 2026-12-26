import type * as React from 'react'
import { VideoStage, type VideoStageParticipant } from '@refraction-ui/react-video-stage'
import { VideoStageExamples } from './examples'
import { CameraPicture, type Person } from '../video-tile/pictures'

const people: (VideoStageParticipant & { person: Person })[] = [
  { id: 'a', name: 'Noor Haddad', person: 'sky', speaking: true },
  { id: 'b', name: 'Theo Lindqvist', person: 'sand', micState: 'muted' },
  { id: 'c', name: 'Imani Okoro', person: 'leaf', handRaised: true },
  { id: 'd', name: 'Mina Park', person: 'night' },
  { id: 'e', name: 'Lucia Ferrante', person: 'clay', micState: 'muted' },
  { id: 'f', name: 'Anneliese von Hohenberg-Lichtenstein', person: 'dusk' },
]
const camera = (p: { person: Person }) => <CameraPicture person={p.person} />

// Generated from the docs-site example (curated, real props/content).
const meta = { title: 'Calls & Media/VideoStage' }
export default meta

export const Grid = {
  render: () => <VideoStageExamples section="grid" />,
}

export const Paging = {
  render: () => <VideoStageExamples section="paging" />,
}

export const Presentation = {
  render: () => <VideoStageExamples section="presentation" />,
}

export const PinAndMaximize = {
  render: () => <VideoStageExamples section="pin-and-zoom" />,
}

export const ActiveSpeaker = {
  render: () => <VideoStageExamples section="active-speaker" />,
}

export const NarrowAndPortrait = {
  render: () => <VideoStageExamples section="compact" />,
}

// Real <video> elements playing canvas-drawn MediaStreams, attached through
// renderMedia. Storybook only: its pixels change per frame.
export const LiveStream = {
  render: () => <VideoStageExamples section="live-stream" />,
}

export const Everything = {
  render: () => (
    <div className="grid grid-cols-2 items-start gap-10">
      <div className="h-72">
        <VideoStage participants={people.slice(0, 2)} renderMedia={camera} aria-label="Two people" />
      </div>
      <div className="h-72">
        <VideoStage participants={people.slice(0, 4)} aria-label="Cameras off" />
      </div>
      <div className="h-96">
        <VideoStage participants={people} renderMedia={camera} aria-label="Pages of people" />
      </div>
      <div className="h-96">
        <VideoStage participants={people} defaultPinnedId="d" renderMedia={camera} aria-label="One person pinned" />
      </div>
      <div className="h-72">
        <VideoStage participants={people.slice(0, 4)} defaultZoomedId="b" renderMedia={camera} aria-label="One person over all" />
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
          '--rfr-video-stage-gap': '0.875rem',
          '--rfr-video-stage-control-bg': 'hsl(var(--primary))',
          '--rfr-video-stage-control-fg': 'hsl(var(--primary-foreground))',
          '--rfr-video-stage-control-radius': '0.5rem',
          '--rfr-video-stage-control-size': '2rem',
          '--rfr-video-stage-scroll-thumb-bg': 'hsl(var(--primary))',
          '--rfr-video-tile-radius': '1.25rem',
          '--rfr-video-tile-name-radius': '0.5rem',
        } as React.CSSProperties
      }
    >
      <div className="h-96">
        <VideoStage participants={people} renderMedia={camera} aria-label="Pages of people" />
      </div>
      <div className="h-96">
        <VideoStage participants={people.slice(0, 4)} defaultZoomedId="b" renderMedia={camera} aria-label="One person over all" />
      </div>
    </div>
  ),
}
