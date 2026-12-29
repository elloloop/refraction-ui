import * as React from 'react'
import { VideoTile } from '@refraction-ui/react-video-tile'
import { Button } from '@refraction-ui/react-button'
import type { Examples } from '../main'

/** A small square bitmap of two colours, the same bytes on both sides. */
function face() {
  const size = 16
  const bytes = new Uint8Array(54 + size * size * 3)
  const view = new DataView(bytes.buffer)
  bytes.set([66, 77])
  view.setUint32(2, bytes.length, true)
  view.setUint32(10, 54, true)
  view.setUint32(14, 40, true)
  view.setInt32(18, size, true)
  view.setInt32(22, size, true)
  view.setUint16(26, 1, true)
  view.setUint16(28, 24, true)
  for (let y = 0; y < size; y++)
    for (let x = 0; x < size; x++)
      bytes.set(x < y ? [50, 160, 220] : [120, 60, 170], 54 + (y * size + x) * 3)
  return 'data:image/bmp;base64,' + btoa(String.fromCharCode(...bytes))
}

const media = <div style={{ width: '100%', height: '100%', background: '#2a6f97' }} />

const column = (children: React.ReactNode, width = 320) => (
  <div style={{ width, display: 'flex', flexDirection: 'column', gap: 8 }}>{children}</div>
)

const examples: Examples = {
  states: () =>
    column(
      <>
        <VideoTile name="Ada Lovelace" />
        <VideoTile name="Grace Hopper" micState="muted" />
        <VideoTile name="Alan Turing" speaking />
        <VideoTile name="Edsger Dijkstra" pinned />
      </>,
      280,
    ),
  badges: () =>
    column(
      <>
        <VideoTile name="Ada Lovelace" handRaised />
        <VideoTile name="Grace Hopper" screenShare mediaSlot={media} />
        <VideoTile name="Alan Turing" micState="muted" speaking pinned handRaised screenShare />
      </>,
    ),
  avatar: () => column(<VideoTile name="Ada Lovelace" avatarUrl={face()} />),
  media: () => column(<VideoTile name="Grace Hopper" mediaSlot={media} speaking />),
  extras: () =>
    column(
      <VideoTile
        name="Ada Lovelace"
        reaction="+1"
        menu={<Button size="sm" variant="ghost">Menu</Button>}
      />,
    ),
  small: () =>
    column(
      <>
        <VideoTile name="Ada Lovelace" />
        <VideoTile name="Grace" micState="muted" handRaised />
      </>,
      128,
    ),
  long: () =>
    column(
      <VideoTile name="Augusta Ada King, Countess of Lovelace, first of the programmers" micState="muted" pinned />,
      240,
    ),
  'right-to-left': () => (
    <div dir="rtl" style={{ width: 320 }}>
      {column(<VideoTile name="Ada Lovelace" micState="muted" handRaised pinned reaction="+1" />)}
    </div>
  ),
}

export default examples
