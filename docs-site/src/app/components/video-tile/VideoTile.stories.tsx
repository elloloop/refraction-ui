import type * as React from 'react'
import { VideoTile } from '@refraction-ui/react-video-tile'
import { DemoScreen } from '../../../components/demo-call-media'
import { VideoTileExamples } from './examples'
import { CameraPicture } from './pictures'

// Generated from the docs-site example (curated, real props/content).
const meta = { title: 'Calls & Media/VideoTile' }
export default meta

export const Basic = { render: () => <VideoTileExamples section="basic" /> }
export const SpeakingAndMuted = {
  render: () => <VideoTileExamples section="speaking-muted" />,
}
export const Pinned = {
  render: () => <VideoTileExamples section="pinned" />,
}
export const Media = { render: () => <VideoTileExamples section="media" /> }
export const HandRaisedAndScreenShare = {
  render: () => <VideoTileExamples section="hand-screen" />,
}
export const TileOptions = {
  render: () => <VideoTileExamples section="tile-options" />,
}
// A real <video> playing a canvas-drawn MediaStream — the element a call app
// attaches a participant track to. Storybook only: its pixels change per frame.
export const LiveStream = {
  render: () => <VideoTileExamples section="live-stream" />,
}

export const Everything = {
  render: () => (
    <div className="grid grid-cols-4 gap-4">
      <VideoTile name="Noor Haddad" mediaSlot={<CameraPicture person="sky" />} />
      <VideoTile name="Theo Lindqvist" speaking mediaSlot={<CameraPicture person="sand" />} />
      <VideoTile name="Imani Okoro" speaking micState="muted" mediaSlot={<CameraPicture person="leaf" />} />
      <VideoTile name="Lucia Ferrante" micState="muted" mediaSlot={<CameraPicture person="night" />} />
      <VideoTile name="Sefa Tuala" pinned handRaised reaction="👏" mediaSlot={<CameraPicture person="sky" />} />
      <VideoTile name="Mina Park" pinned handRaised reaction="👏 3" mediaSlot={<CameraPicture person="night" />} />
      <VideoTile name="Noor Haddad" screenShare mediaSlot={<DemoScreen />} />
      <VideoTile name="Anneliese von Hohenberg-Lichtenstein" micState="muted" screenShare mediaSlot={<DemoScreen />} />
      <VideoTile name="Priya Raman" />
      <VideoTile name="Jonas Weber" speaking />
      <VideoTile name="Cher" pinned micState="muted" />
      <VideoTile name="Anneliese von Hohenberg-Lichtenstein" handRaised reaction="🎉" micState="muted" />
      <div className="w-32">
        <VideoTile name="Priya Raman" micState="muted" />
      </div>
      <div className="h-14 w-32">
        <VideoTile name="Mina Park" fill speaking />
      </div>
      <div className="col-span-2 h-64">
        <VideoTile name="Priya Raman" fill />
      </div>
    </div>
  ),
}

export const Branded = {
  render: () => (
    <div
      className="grid grid-cols-3 gap-4"
      style={
        {
          '--rfr-video-tile-bg': 'hsl(var(--accent))',
          '--rfr-video-tile-radius': '0px',
          '--rfr-video-tile-edge-width': '4px',
          '--rfr-video-tile-edge-speaking': 'hsl(var(--primary))',
          '--rfr-video-tile-name-bg': 'hsl(var(--foreground))',
          '--rfr-video-tile-name-fg': 'hsl(var(--background))',
          '--rfr-video-tile-name-radius': '9999px',
          '--rfr-video-tile-name-padding-x': '0.75rem',
          '--rfr-video-tile-name-font-weight': '700',
          '--rfr-video-tile-speaking-fg': 'currentColor',
          '--rfr-video-tile-muted-fg': 'currentColor',
          '--rfr-video-tile-avatar-bg': 'hsl(var(--primary))',
          '--rfr-video-tile-avatar-fg': 'hsl(var(--primary-foreground))',
          '--rfr-video-tile-avatar-radius': '1rem',
          '--rfr-video-tile-avatar-size': '5rem',
          '--rfr-video-tile-badge-size': '2.25rem',
          '--rfr-video-tile-badge-radius': '0.5rem',
        } as React.CSSProperties
      }
    >
      <VideoTile name="Noor Haddad" speaking mediaSlot={<CameraPicture person="sky" />} />
      <VideoTile name="Mina Park" pinned handRaised reaction="👏" mediaSlot={<CameraPicture person="night" />} />
      <VideoTile name="Priya Raman" micState="muted" />
    </div>
  ),
}
