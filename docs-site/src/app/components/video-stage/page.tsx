import { VideoStageExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const videoStageProps = [
  {
    name: 'participants',
    type: 'T[] (T extends VideoStageParticipant)',
    description:
      'One entry per tile: `{ id, name, micState?, speaking?, handRaised?, screenShare?, avatarUrl?, local? }` plus any fields of your own, such as a stream, which come back typed in the render functions. A shared screen is an entry of its own with `screenShare: true`. Mark the viewer’s own camera `local`: it never becomes the active speaker.',
  },
  {
    name: 'renderMedia',
    type: '(participant: T, context: { region }) => ReactNode',
    description:
      "The picture of a tile, usually a `<video>` whose ref attaches the stream. Return `null` to show the avatar. `region` is `'grid'`, `'stage'`, `'rail'` or `'zoom'`; a maximized participant is drawn a second time in `'zoom'`.",
  },
  {
    name: 'layout',
    type: "'auto' | 'grid' | 'spotlight'",
    default: "'auto'",
    description:
      "`'auto'` shows the grid until someone is pinned or shares a screen, or speaks when `autoSpotlightSpeaker` is set. `'grid'` always shows the grid and has no pinning. `'spotlight'` always shows one participant large.",
  },
  {
    name: 'pinnedId',
    type: 'string | null',
    description: 'The pinned participant, when you keep that state yourself. `null` pins nobody.',
  },
  {
    name: 'defaultPinnedId',
    type: 'string | null',
    default: 'null',
    description: 'The participant pinned at first, when the stage keeps the state.',
  },
  {
    name: 'onPinnedIdChange',
    type: '(id: string | null) => void',
    description:
      'Called when the viewer pins or unpins someone, and with `null` when the pinned participant leaves.',
  },
  {
    name: 'zoomedId',
    type: 'string | null',
    description:
      'The maximized participant, who fills the whole stage, when you keep that state yourself. `null` for nobody.',
  },
  {
    name: 'defaultZoomedId',
    type: 'string | null',
    default: 'null',
    description: 'The participant maximized at first, when the stage keeps the state.',
  },
  {
    name: 'onZoomedIdChange',
    type: '(id: string | null) => void',
    description:
      'Called when the viewer maximizes or minimizes someone, and with `null` when that participant leaves.',
  },
  {
    name: 'autoSpotlightSpeaker',
    type: 'boolean',
    default: 'false',
    description:
      'Show whoever speaks large when nobody is pinned or presenting. They stay there until someone else speaks.',
  },
  {
    name: 'autoPinScreenShare',
    type: 'boolean',
    default: 'true',
    description:
      'Pin a shared screen when it starts, even over an existing pin. A screen that was already shared when the stage appears is shown large without being pinned.',
  },
  {
    name: 'renderTileActions',
    type: '(participant: T, context: { region, pinned, zoomed, closeOptions }) => ReactNode',
    description:
      'More buttons in a tile’s options, after pin and maximize. A ghost `IconButton` looks like the stage’s own. Give each one a name for screen readers, and call `closeOptions` when it is done.',
  },
  {
    name: 'renderTile',
    type: '(participant: T, context: { region, tileProps }) => ReactNode',
    description:
      'Replace a whole tile. `tileProps` holds everything the stage gives its own tiles: the states, the picture and the options. Spread it onto a `VideoTile` to keep them.',
  },
  {
    name: 'labels',
    type: 'Partial<VideoStageLabels>',
    description:
      'Your own words for `stage`, `tileOptions(name)`, `spotlight(name)`, `unpin(name)`, `maximize(name)`, `minimize`, `previous`, `next` and `scroller`.',
  },
  {
    name: 'tileLabels',
    type: 'Partial<VideoTileLabels>',
    description:
      'Your own words on every tile: `muted`, `speaking`, `handRaised`, `pinned` and `screenShare`.',
  },
  {
    name: 'aria-label',
    type: 'string',
    default: "'Call stage'",
    description: 'The name screen readers give the stage.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'More classes for the stage. It fills its parent, so give the parent a height.',
  },
]

const usageCode = `import { useEffect, useRef } from 'react'
import { VideoStage, type VideoStageParticipant } from '@refraction-ui/react'

// Your participant type: the stage's fields plus whatever your call SDK hands you.
type CallParticipant = VideoStageParticipant & { stream?: MediaStream }

function StreamVideo({ stream }: { stream: MediaStream }) {
  const ref = useRef<HTMLVideoElement>(null)
  useEffect(() => {
    if (ref.current) ref.current.srcObject = stream
  }, [stream])
  return <video ref={ref} autoPlay muted playsInline />
}

export function Call({ participants }: { participants: CallParticipant[] }) {
  return (
    <div style={{ height: '100dvh' }}>
      <VideoStage
        participants={participants}
        renderMedia={(p) => (p.stream ? <StreamVideo stream={p.stream} /> : null)}
      />
    </div>
  )
}`

const actionsCode = `import { useState } from 'react'
import { IconButton, VideoStage, type VideoStageProps } from '@refraction-ui/react'
import { VolumeOffIcon } from './icons'

type CallProps = Pick<VideoStageProps, 'participants' | 'renderMedia'> & {
  onMuteForMe: (id: string) => void
}

export function Call({ participants, renderMedia, onMuteForMe }: CallProps) {
  const [pinnedId, setPinnedId] = useState<string | null>(null)

  return (
    <VideoStage
      participants={participants}
      renderMedia={renderMedia}
      pinnedId={pinnedId}
      onPinnedIdChange={setPinnedId}
      renderTileActions={(person, { closeOptions }) =>
        person.local ? null : (
          <IconButton
            variant="ghost"
            icon={<VolumeOffIcon />}
            label={\`Mute \${person.name} for me\`}
            onClick={() => {
              onMuteForMe(person.id)
              closeOptions()
            }}
          />
        )
      }
    />
  )
}`

const brandCode = `/* Once for the whole app, or on any element around a stage. */
:root {
  --rfr-video-stage-gap: 0.875rem;
  --rfr-video-stage-control-bg: hsl(var(--primary));
  --rfr-video-stage-control-fg: hsl(var(--primary-foreground));
  --rfr-video-stage-control-radius: 0.5rem;
  --rfr-video-stage-scroll-thumb-bg: hsl(var(--primary));
  --rfr-video-tile-radius: 1.25rem;
}`

const code = (text: string) => <code className="rounded-sm bg-muted px-1 py-0.5 text-xs text-foreground">{text}</code>

export default function VideoStagePage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Video Stage</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          The whole picture area of a video call. Everyone is in a grid until someone shares a
          screen or is pinned; then that one is large and the others wait beside it.
        </p>
        <p className="mt-3 text-sm text-muted-foreground">
          The stage looks after pinning, shared screens, the active speaker and long calls by
          itself. To decide the layout yourself, use {code('VideoGrid')}. Both are made of{' '}
          {code('VideoTile')}s.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Example</h2>
        <p className="text-sm text-muted-foreground">
          Up to four people fill the stage: one alone, two side by side, four in two rows of two.
          The three dots in the corner of a tile open its options.
        </p>
        <VideoStageExamples section="grid" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react' }} />
        <p className="text-sm text-muted-foreground">
          For React only: the stage measures itself and remembers who is pinned, which needs code
          in the browser.
        </p>
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <p className="text-sm text-muted-foreground">
          Pass the people in the call and a function that draws the picture of each. The stage
          fills its parent, so the parent needs a height.
        </p>
        <CodeBlock frameworks={{ react: usageCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Paging</h2>
        <p className="text-sm text-muted-foreground">
          From five people on, the grid has pages. A wide stage turns them sideways and a tall
          one downwards. Swipe or scroll, or use the two buttons below the grid; the line between
          them shows how far there is to go.
        </p>
        <VideoStageExamples section="paging" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Presentation</h2>
        <p className="text-sm text-muted-foreground">
          A shared screen is shown large, with the people beside it, or below it on a tall or
          narrow stage. A screen shared during the call is pinned, so the newest presenter is
          always the one in view, and the viewer can still pin somebody else.
        </p>
        <VideoStageExamples section="presentation" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Pin and maximize</h2>
        <p className="text-sm text-muted-foreground">
          The options of a tile pin it, so it stays large, or maximize it over the whole stage.
          Add your own buttons to them with {code('renderTileActions')}; here one mutes a person
          for you alone. To know who is pinned, keep {code('pinnedId')} yourself, as the line
          below the call does.
        </p>
        <VideoStageExamples section="pin-and-zoom" />
        <CodeBlock frameworks={{ react: actionsCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Active speaker</h2>
        <p className="text-sm text-muted-foreground">
          With {code('autoSpotlightSpeaker')}, whoever speaks is shown large and stays there
          through a pause, until someone else speaks. The viewer&apos;s own tile never is. Choose
          who speaks to try it.
        </p>
        <VideoStageExamples section="active-speaker" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Narrow and portrait stages</h2>
        <p className="text-sm text-muted-foreground">
          The stage goes by its own size, not the window&apos;s, so it also fits a side panel or
          a phone. Here the people sit below the shared screen, and the long call turns its pages
          downwards in two columns.
        </p>
        <VideoStageExamples section="compact" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Accessibility</h2>
        <ul className="list-disc space-y-2 pl-5 text-sm text-muted-foreground">
          <li>
            The stage is a labelled group, and each tile is a group named for its participant
            (&ldquo;Owen Price (Presenting)&rdquo; for a shared screen).
          </li>
          <li>
            Every control is a button with a name: &ldquo;Options for Pia Berg&rdquo;,
            &ldquo;Spotlight Pia Berg&rdquo;, &ldquo;Unpin Pia Berg&rdquo;, &ldquo;Maximize Pia
            Berg&rdquo;, &ldquo;Minimize&rdquo;, &ldquo;Previous participants&rdquo; and
            &ldquo;More participants&rdquo;. All are in the tab order and show a focus ring.
          </li>
          <li>
            The three dots tell screen readers whether the options are open, and Tab moves from
            them into the options. Escape closes the options and goes back to the three dots.
            After pinning or unpinning, focus follows the person to where their tile moved.
          </li>
          <li>
            Maximizing moves focus to Minimize, and nothing underneath can be reached. Escape or
            Minimize goes back, with focus on that person&apos;s options.
          </li>
          <li>
            Pinned and speaking are never shown by colour alone: a pin badge and a sound-wave
            icon go with the coloured edge.
          </li>
          <li>For people who asked their system for less motion, pages jump instead of gliding.</li>
        </ul>
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Every part follows the theme until you set its custom property, on the stage or on
          anything around it; {code('videoStageTokens')} lists them all. The tiles are{' '}
          {code('VideoTile')}s, so their properties work here too.
        </p>
        <VideoStageExamples section="branded" />
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={videoStageProps} />
      </section>
    </div>
  )
}
