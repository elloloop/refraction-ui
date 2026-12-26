import { VideoGridExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const videoGridProps = [
  {
    name: 'participants',
    type: 'VideoTileData[]',
    description:
      'One tile each: `{ id, name, micState?, speaking?, pinned?, handRaised?, screenShare?, avatarUrl? }`, and any fields of your own, such as a stream, which `renderMedia` and `renderTile` receive with their types.',
  },
  {
    name: 'layout',
    type: "'auto' | 'grid' | 'speaker'",
    default: "'auto'",
    description: '`grid` gives everybody the same room. `speaker` shows one large and the rest in a row below. `auto` is a grid, or one large tile while nobody else is there.',
  },
  {
    name: 'spotlightId',
    type: 'string',
    default: 'the first participant',
    description: 'The `id` of who is large in `speaker`.',
  },
  {
    name: 'renderMedia',
    type: '(participant, { region }) => ReactNode',
    description:
      'React only. What the camera shows, mostly a `<video>` with the stream attached. Return `null` while it is off: then the picture or the initials show. `region` is `grid`, `spotlight` or `filmstrip`.',
  },
  {
    name: 'renderTile',
    type: '(participant, { region, tileProps }) => ReactNode',
    description:
      'React only. A tile of your own. Spread `tileProps` onto a `VideoTile` to keep the media and the signs of who speaks, and add to it.',
  },
  {
    name: 'tileLabels',
    type: 'Partial<VideoTileLabels>',
    default: 'English',
    description: 'The words of the tiles, for another language: `muted`, `speaking`, `handRaised`, `pinned` and `screenShare`.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Classes of the grid. In Astro it is `class`.',
  },
]

const usageCode = `import { useEffect, useRef } from 'react'
import { VideoGrid, type VideoTileData } from '@refraction-ui/react'

// What a tile needs, and what your call SDK hands you.
type Participant = VideoTileData & { stream?: MediaStream }

function Camera({ stream }: { stream: MediaStream }) {
  const ref = useRef<HTMLVideoElement>(null)
  useEffect(() => {
    if (ref.current) ref.current.srcObject = stream
  }, [stream])
  return <video ref={ref} autoPlay muted playsInline />
}

export function MeetingRoom({ participants }: { participants: Participant[] }) {
  return (
    <VideoGrid
      aria-label="Weekly planning"
      participants={participants}
      renderMedia={(p) => (p.stream ? <Camera stream={p.stream} /> : null)}
    />
  )
}`

const astroCode = `---
// Shows who is there. Live cameras need the React component.
import { VideoGrid } from '@refraction-ui/astro'

const participants = [
  { id: 'nora', name: 'Nora Ali', speaking: true },
  { id: 'owen', name: 'Owen Price', micState: 'muted' },
  { id: 'pia', name: 'Pia Berg', handRaised: true },
]
---

<VideoGrid aria-label="Weekly planning" participants={participants} />`

const speakerCode = `<VideoGrid
  participants={participants}
  layout="speaker"
  spotlightId={activeSpeakerId}
/>`

const tileCode = `<VideoGrid
  participants={participants}
  layout="speaker"
  spotlightId={spotlightId}
  renderTile={(p, { region, tileProps }) => (
    <VideoTile
      {...tileProps}
      menu={
        region === 'filmstrip' && (
          <IconButton
            variant="ghost"
            icon={<ExpandIcon />}
            label={\`Spotlight \${p.name}\`}
            onClick={() => setSpotlightId(p.id)}
          />
        )
      }
    />
  )}
/>`

const code = 'rounded-sm bg-muted px-1 py-0.5 text-xs text-foreground'

const brandCode = `/* Once for the whole app, or on any element around a grid. */
:root {
  --rfr-video-grid-gap: 1rem;
  --rfr-video-grid-filmstrip-width: 7rem;
  --rfr-video-tile-radius: 1.5rem;
  --rfr-video-tile-name-radius: 9999px;
}`

export default function VideoGridPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Video Grid</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          Everybody in a call, in tiles as large as their number allows, or one of them large and the rest in a row below.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Example</h2>
        <p className="text-sm text-muted-foreground">
          The outline shows who speaks. Drawn pictures stand in for the cameras here.
        </p>
        <VideoGridExamples section="media" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Cameras off</h2>
        <p className="text-sm text-muted-foreground">
          Without media a tile shows the picture of <code className={code}>avatarUrl</code>, or else the initials. A last
          row that is not full stands in the middle.
        </p>
        <VideoGridExamples section="small-group" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Many people</h2>
        <p className="text-sm text-muted-foreground">
          More people make more columns, up to six. The tiles keep their 16:9 shape, so a very large call can be higher than
          its place, and scrolls there.
        </p>
        <VideoGridExamples section="large-grid" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">One large, the rest in a row</h2>
        <p className="text-sm text-muted-foreground">
          <code className={code}>layout=&quot;speaker&quot;</code> is for a shared screen, or for whoever speaks. The large
          tile takes the height that its parent leaves.
        </p>
        <VideoGridExamples section="speaker-view" />
        <CodeBlock code={speakerCode} language="tsx" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Your own tiles</h2>
        <p className="text-sm text-muted-foreground">
          <code className={code}>renderTile</code> adds to a tile, or replaces it. Here each one in the row has a button that
          makes it the large one.
        </p>
        <VideoGridExamples section="tile-options" />
        <CodeBlock code={tileCode} language="tsx" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The room between the tiles and the width of the filmstrip are the grid&apos;s custom
          properties, listed in <code className={code}>videoGridTokens</code>; how a tile looks is
          the Video Tile&apos;s (<code className={code}>--rfr-video-tile-*</code>).
        </p>
        <VideoGridExamples section="branded" />
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={videoGridProps} />
      </section>
    </div>
  )
}
