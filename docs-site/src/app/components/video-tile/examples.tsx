'use client'

import * as React from 'react'
import { VideoTile } from '@refraction-ui/react-video-tile'
import {
  DropdownMenu,
  DropdownMenuTrigger,
  DropdownMenuContent,
  DropdownMenuItem,
} from '@refraction-ui/react-dropdown-menu'
import { Button } from '@refraction-ui/react-button'
import { DemoScreen, LiveDemoVideo } from '../../../components/demo-call-media'
import { cast, portraits } from '../cast'
import { CameraPicture } from './pictures'

interface VideoTileExamplesProps {
  section:
    | 'basic'
    | 'speaking-muted'
    | 'pinned'
    | 'media'
    | 'hand-screen'
    | 'tile-options'
    | 'branded'
    | 'live-stream'
}

function MoreIcon() {
  return (
    <svg width="14" height="14" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true">
      <circle cx="5" cy="12" r="2" />
      <circle cx="12" cy="12" r="2" />
      <circle cx="19" cy="12" r="2" />
    </svg>
  )
}

/** The frame of an example, with the tiles two beside each other. */
function Frame({ children }: { children: React.ReactNode }) {
  return (
    <div className="rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 sm:p-8">
      <div className="mx-auto grid max-w-2xl gap-4 sm:grid-cols-2">{children}</div>
    </div>
  )
}

/** Tile options in the `menu` slot: pin, and mute for the viewer alone. */
function TileOptionsExample() {
  const [pinned, setPinned] = React.useState(false)
  const [muted, setMuted] = React.useState(false)
  const name = 'Ravi Shah'
  return (
    <div className="rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-4 sm:p-8">
      <div className="mx-auto max-w-sm">
        <VideoTile
          name={name}
          pinned={pinned}
          mediaSlot={<CameraPicture person="leaf" />}
          menu={
            <DropdownMenu>
              <DropdownMenuTrigger asChild>
                <Button
                  variant="outline"
                  size="icon-xs"
                  className="size-7 rounded-full"
                  aria-label={`Options for ${name}`}
                >
                  <MoreIcon />
                </Button>
              </DropdownMenuTrigger>
              <DropdownMenuContent align="end">
                <DropdownMenuItem onSelect={() => setPinned((p) => !p)}>
                  {pinned ? 'Unpin' : 'Pin'}
                </DropdownMenuItem>
                <DropdownMenuItem onSelect={() => setMuted((m) => !m)}>
                  {muted ? 'Unmute for me' : 'Mute for me'}
                </DropdownMenuItem>
              </DropdownMenuContent>
            </DropdownMenu>
          }
        />
      </div>
      <p className="mt-4 text-center text-sm text-muted-foreground" aria-live="polite">
        {muted ? 'You no longer hear Ravi.' : 'You hear Ravi.'}
      </p>
    </div>
  )
}

export function VideoTileExamples({ section }: VideoTileExamplesProps) {
  if (section === 'media') {
    return (
      <Frame>
        <VideoTile name="Nora Ali" speaking mediaSlot={<CameraPicture person="sky" />} />
        <VideoTile name="Owen Price" micState="muted" mediaSlot={<CameraPicture person="sand" />} />
        <VideoTile name="Pia Berg" handRaised mediaSlot={<CameraPicture person="night" />} />
        <VideoTile name="Tomás Rey" micState="muted" />
      </Frame>
    )
  }

  if (section === 'basic') {
    return (
      <Frame>
        <VideoTile name="Sofia Lund" />
        <VideoTile name={cast.katherine} avatarUrl={portraits.katherine} />
      </Frame>
    )
  }

  if (section === 'speaking-muted') {
    return (
      <Frame>
        <VideoTile name="Uma Okafor" speaking mediaSlot={<CameraPicture person="dusk" />} />
        <VideoTile name="Viktor Hale" micState="muted" mediaSlot={<CameraPicture person="sand" />} />
      </Frame>
    )
  }

  if (section === 'pinned') {
    return (
      <Frame>
        <VideoTile name="Wen Zhao" pinned mediaSlot={<CameraPicture person="night" />} />
        <VideoTile name="Sofia Lund" handRaised reaction="👏" mediaSlot={<CameraPicture person="clay" />} />
      </Frame>
    )
  }

  if (section === 'hand-screen') {
    return (
      <Frame>
        <VideoTile name="Owen Price" screenShare mediaSlot={<DemoScreen />} />
        <VideoTile name="Owen Price" mediaSlot={<CameraPicture person="sand" />} />
      </Frame>
    )
  }

  if (section === 'tile-options') return <TileOptionsExample />

  if (section === 'branded') {
    return (
      <div
        style={
          {
            '--rfr-video-tile-radius': '0px',
            '--rfr-video-tile-edge-width': '4px',
            '--rfr-video-tile-edge-speaking': 'hsl(var(--primary))',
            '--rfr-video-tile-name-bg': 'hsl(var(--primary))',
            '--rfr-video-tile-name-fg': 'hsl(var(--primary-foreground))',
            '--rfr-video-tile-name-radius': '0px',
            '--rfr-video-tile-speaking-fg': 'currentColor',
            '--rfr-video-tile-muted-fg': 'currentColor',
            '--rfr-video-tile-avatar-radius': '0.75rem',
          } as React.CSSProperties
        }
      >
        <Frame>
          <VideoTile name="Nora Ali" speaking mediaSlot={<CameraPicture person="sky" />} />
          <VideoTile name="Tomás Rey" micState="muted" />
        </Frame>
      </div>
    )
  }

  if (section === 'live-stream') {
    return (
      <Frame>
        <VideoTile name="Hana Sato" speaking mediaSlot={<LiveDemoVideo hue={200} />} />
        <VideoTile name="Ivan Petrov" mediaSlot={<LiveDemoVideo hue={30} />} />
      </Frame>
    )
  }

  return null
}
