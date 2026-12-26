import { VideoTile } from '@refraction-ui/react-video-tile'

export const states = (
  <div>
    <VideoTile name="Noor Haddad" />
    <VideoTile name="Theo Lindqvist" micState="muted" pinned aria-label="You" className="w-full" />
    <VideoTile name="Imani" avatarUrl="/imani.png" handRaised fill />
    <VideoTile name="Owen Price" screenShare pinned labels={{ screenShare: 'Shares a screen' }} mediaSlot={<video />} />
  </div>
)

export const corner = (
  <VideoTile name="Noor Haddad" speaking reaction={<span>👏</span>} menu={<button aria-label="Options">…</button>} />
)
