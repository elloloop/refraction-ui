import { AudioRoomExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const audioRoomProps = [
  {
    name: 'participants',
    type: 'AudioParticipant[]',
    description: 'Required. The people in the room, in the order in which they stand.',
  },
  {
    name: 'aria-label',
    type: 'string',
    default: "'Audio room'",
    description: 'What the room is called for assistive technology, such as the subject of the talk.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Added to the classes of the room. It is `class` in Astro.',
  },
]

const participantProps = [
  { name: 'id', type: 'string', description: 'Required. Tells one person from another.' },
  { name: 'name', type: 'string', description: 'Required. Shown below the orb, and read out together with the states.' },
  { name: 'avatarUrl', type: 'string', description: 'The picture. Without one, or when it fails to load, the orb shows initials.' },
  { name: 'speaking', type: 'boolean', default: 'false', description: 'Puts a ring around the orb.' },
  { name: 'muted', type: 'boolean', default: 'false', description: 'Puts a crossed-out microphone at the lower corner.' },
  { name: 'handRaised', type: 'boolean', default: 'false', description: 'Puts a hand at the upper corner.' },
]

const speakingOrbProps = [
  { name: 'name', type: 'string', description: 'Required. Read out together with the states, and the source of the initials.' },
  { name: 'avatarUrl', type: 'string', description: 'The picture. Without one, or when it fails to load, the orb shows initials.' },
  { name: 'speaking', type: 'boolean', default: 'false', description: 'Puts a ring around the orb.' },
  { name: 'muted', type: 'boolean', default: 'false', description: 'Puts a crossed-out microphone at the lower corner.' },
  { name: 'handRaised', type: 'boolean', default: 'false', description: 'Puts a hand at the upper corner.' },
  { name: 'className', type: 'string', description: 'Added to the classes of the orb.' },
]

const usageCode = `import { AudioRoom } from '@refraction-ui/react'

const people = [
  { id: '1', name: 'Katherine Johnson', avatarUrl: '/katherine.jpg', speaking: true },
  { id: '2', name: 'Alan Turing', avatarUrl: '/alan.jpg', muted: true },
  { id: '3', name: 'Barbara Liskov', handRaised: true },
]

export function Talk() {
  return <AudioRoom participants={people} aria-label="Friday talk" />
}`

const astroUsageCode = `---
import { AudioRoom } from '@refraction-ui/astro'

const people = [
  { id: '1', name: 'Katherine Johnson', avatarUrl: '/katherine.jpg', speaking: true },
  { id: '2', name: 'Alan Turing', avatarUrl: '/alan.jpg', muted: true },
  { id: '3', name: 'Barbara Liskov', handRaised: true },
]
---

<AudioRoom participants={people} aria-label="Friday talk" />`

const orbCode = `import { SpeakingOrb } from '@refraction-ui/react'

<SpeakingOrb name="Katherine Johnson" avatarUrl="/katherine.jpg" speaking />`

const brandCode = `/* Around the rooms you want to change, or on :root. */
.talk {
  --rfr-audio-room-orb-size: 6rem;
  --rfr-audio-room-item-width: 7rem;
  --rfr-audio-room-speaking-border: hsl(var(--success));
  --rfr-audio-room-speaking-bg: hsl(var(--success) / 0.3);
  --rfr-avatar-radius: 1.5rem;
}`

export default function AudioRoomPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Audio Room</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          The people of a call without video, with whoever speaks, is muted or raises a hand marked on their picture.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">A talk</h2>
        <p className="text-sm text-muted-foreground">
          You are the last one: unmute, or raise your hand. A row holds two, three or four people as the room fills, and
          fewer where it is narrow.
        </p>
        <AudioRoomExamples section="basic" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react', astro: '@refraction-ui/astro' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode, astro: astroUsageCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">One person</h2>
        <p className="text-sm text-muted-foreground">
          In React, <code className="text-xs bg-muted px-1 rounded-sm">SpeakingOrb</code> is one person alone, for a list or the
          head of a call. The states can be combined.
        </p>
        <AudioRoomExamples section="states" />
        <CodeBlock code={orbCode} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          Colours, sizes and the ring are custom properties. Each one left out follows the theme, and an orb takes its
          fill, initials and corners from Avatar;{' '}
          <code className="text-xs bg-muted px-1 rounded-sm">audioRoomTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <h3 className="text-sm font-semibold text-foreground">AudioRoom</h3>
        <PropsTable props={audioRoomProps} />
        <h3 className="text-sm font-semibold text-foreground">AudioParticipant</h3>
        <PropsTable props={participantProps} />
        <h3 className="text-sm font-semibold text-foreground">SpeakingOrb</h3>
        <PropsTable props={speakingOrbProps} />
      </section>
    </div>
  )
}
