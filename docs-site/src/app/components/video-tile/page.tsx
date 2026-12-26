import { VideoTileExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const videoTileProps = [
  {
    name: 'name',
    type: 'string',
    description: 'Who it is. Shown on the tile, read by screen readers, and the source of the initials.',
  },
  {
    name: 'mediaSlot',
    type: 'ReactNode',
    description:
      'What the camera shows, mostly a `<video>`. It fills the tile, and its edges are cut off where it does not fit; a shared screen is shown whole. Leave it out while the camera is off. In Astro it is the content of the tile.',
  },
  {
    name: 'avatarUrl',
    type: 'string',
    description: 'A picture for while the camera is off. Without one, or when it fails to load, the initials show.',
  },
  {
    name: 'micState',
    type: "'on' | 'muted'",
    default: "'on'",
    description: '`muted` shows a crossed-out microphone beside the name.',
  },
  {
    name: 'speaking',
    type: 'boolean',
    default: 'false',
    description: 'The person speaks: a green line around the tile and a sound wave beside the name.',
  },
  {
    name: 'pinned',
    type: 'boolean',
    default: 'false',
    description: 'The tile is pinned: a line in the main colour and a pin. While the person speaks the line is green, and the pin stays.',
  },
  {
    name: 'handRaised',
    type: 'boolean',
    default: 'false',
    description: 'Shows a raised hand in the top corner at the start: on the left, or on the right in a right-to-left language.',
  },
  {
    name: 'screenShare',
    type: 'boolean',
    default: 'false',
    description: 'The tile holds a shared screen: it is shown whole, and the name says who is presenting.',
  },
  {
    name: 'reaction',
    type: 'ReactNode',
    description: 'An emoji in the top corner at the end. A screen reader does not hear it. In Astro it is the `reaction` slot.',
  },
  {
    name: 'menu',
    type: 'ReactNode',
    description:
      'The place in the top corner at the end for a button that opens options. A ghost button gets a fill there, to be seen on any picture. In Astro it is the `menu` slot.',
  },
  {
    name: 'fill',
    type: 'boolean',
    default: 'false',
    description: 'Fill the parent instead of keeping the shape of a wide screen, 16:9.',
  },
  {
    name: 'labels',
    type: 'Partial<VideoTileLabels>',
    description:
      'Your own words for `muted`, `speaking`, `handRaised`, `pinned` and `screenShare`, for another language.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Classes of the tile. In Astro it is `class`.',
  },
]

const usageCode = `import { useEffect, useRef } from 'react'
import { VideoTile } from '@refraction-ui/react'

// The stream comes from whichever call SDK you use.
function Camera({ stream }: { stream: MediaStream }) {
  const ref = useRef<HTMLVideoElement>(null)
  useEffect(() => {
    if (ref.current) ref.current.srcObject = stream
  }, [stream])
  return <video ref={ref} autoPlay muted playsInline />
}

export function Meeting({ stream }: { stream: MediaStream }) {
  return (
    <div className="grid gap-4 sm:grid-cols-2">
      <VideoTile name="Nora Ali" speaking mediaSlot={<Camera stream={stream} />} />
      <VideoTile name="Tomás Rey" micState="muted" />
    </div>
  )
}`

const astroUsageCode = `---
import { VideoTile } from '@refraction-ui/astro'
---

<VideoTile name="Nora Ali" speaking>
  <video src="/clips/nora.mp4" autoplay muted loop playsinline></video>
</VideoTile>

<VideoTile name="Tomás Rey" micState="muted" />`

const optionsCode = `import { useState } from 'react'
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuTrigger,
  IconButton,
  VideoTile,
} from '@refraction-ui/react'

function MoreIcon() {
  return (
    <svg viewBox="0 0 24 24" fill="currentColor">
      <circle cx="5" cy="12" r="2" />
      <circle cx="12" cy="12" r="2" />
      <circle cx="19" cy="12" r="2" />
    </svg>
  )
}

export function PinnableTile({ name }: { name: string }) {
  const [pinned, setPinned] = useState(false)

  return (
    <VideoTile
      name={name}
      pinned={pinned}
      menu={
        <DropdownMenu>
          <DropdownMenuTrigger asChild>
            <IconButton variant="ghost" icon={<MoreIcon />} label={\`Options for \${name}\`} />
          </DropdownMenuTrigger>
          <DropdownMenuContent align="end">
            <DropdownMenuItem onSelect={() => setPinned(!pinned)}>
              {pinned ? 'Unpin' : 'Pin'}
            </DropdownMenuItem>
          </DropdownMenuContent>
        </DropdownMenu>
      }
    />
  )
}`

const optionsAstroCode = `---
import { Button, VideoTile } from '@refraction-ui/astro'
---

<VideoTile name="Ravi Shah">
  <Button slot="menu" size="xs" variant="outline" aria-label="Pin Ravi Shah">Pin</Button>
</VideoTile>`

const brandCode = `/* Once for the whole app, or on any element around some tiles. */
:root {
  --rfr-video-tile-radius: 0px;
  --rfr-video-tile-edge-width: 4px;
  --rfr-video-tile-edge-speaking: hsl(var(--primary));
  --rfr-video-tile-name-bg: hsl(var(--primary));
  --rfr-video-tile-name-fg: hsl(var(--primary-foreground));
  --rfr-video-tile-name-radius: 0px;
  --rfr-video-tile-speaking-fg: currentColor;
  --rfr-video-tile-muted-fg: currentColor;
  --rfr-video-tile-avatar-radius: 0.75rem;
}`

const code = 'rounded-sm bg-muted px-1 py-0.5 text-xs text-foreground'

export default function VideoTilePage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Video Tile</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          One person in a video call: their camera or their initials, their name, and signs for
          who speaks, who is muted and who has a hand up.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Example</h2>
        <p className="text-sm text-muted-foreground">
          Nora speaks, Owen is muted, Pia has raised a hand, and Tomás has the camera off.
        </p>
        <VideoTileExamples section="media" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <p className="text-sm text-muted-foreground">
          Attach the stream to a <code className={code}>&lt;video&gt;</code> and hand that to the
          tile. The tile never touches the stream, so any call SDK will do. For a whole call, use{' '}
          <code className={code}>VideoGrid</code> or <code className={code}>VideoStage</code>,
          which are made of these tiles.
        </p>
        <CodeBlock frameworks={{ react: usageCode, astro: astroUsageCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Camera off</h2>
        <p className="text-sm text-muted-foreground">
          Without <code className={code}>mediaSlot</code> the tile shows the initials of the name,
          or the picture in <code className={code}>avatarUrl</code>.
        </p>
        <VideoTileExamples section="basic" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Speaking and muted</h2>
        <p className="text-sm text-muted-foreground">
          <code className={code}>speaking</code> draws a green line around the tile and a sound
          wave beside the name, so nobody has to tell it by colour alone.{' '}
          <code className={code}>micState=&quot;muted&quot;</code> shows a crossed-out microphone.
        </p>
        <VideoTileExamples section="speaking-muted" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">
          Pinned, raised hand and reactions
        </h2>
        <p className="text-sm text-muted-foreground">
          <code className={code}>pinned</code> adds a line in the main colour and a pin,{' '}
          <code className={code}>handRaised</code> a hand in the other corner, and{' '}
          <code className={code}>reaction</code> any emoji beside the pin. All of them can be on
          one tile.
        </p>
        <VideoTileExamples section="pinned" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Shared screen</h2>
        <p className="text-sm text-muted-foreground">
          With <code className={code}>screenShare</code> the whole screen stays in view, with
          nothing cut off, and the name says who is presenting. Give it a tile of its own beside
          the person&apos;s camera.
        </p>
        <VideoTileExamples section="hand-screen" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Options on a tile</h2>
        <p className="text-sm text-muted-foreground">
          Put a button or a menu in <code className={code}>menu</code>. It stays above the picture
          in the top corner. A button of the <code className={code}>ghost</code> variant gets a
          fill and an edge there, so that it shows on any picture;{' '}
          <code className={code}>--rfr-video-tile-menu-*</code> changes them.
        </p>
        <VideoTileExamples section="tile-options" />
        <CodeBlock frameworks={{ react: optionsCode, astro: optionsAstroCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The corners, the line around the tile, the name, the avatar and the badges are custom
          properties. Each one left out follows the theme;{' '}
          <code className={code}>videoTileTokens</code> lists them all.
        </p>
        <VideoTileExamples section="branded" />
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={videoTileProps} />
      </section>
    </div>
  )
}
