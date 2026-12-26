import { VoiceNoteExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const voiceNoteProps = [
  {
    name: 'src',
    type: 'string',
    description: 'Where the audio is. Until someone presses play, the browser loads only its length.',
  },
  {
    name: 'samples',
    type: 'number[] | Float32Array',
    description:
      'How loud the note is over time, from 0 to 1, for the waveform. Any number of them; about 60 look best. Work them out once, when the note is recorded. Formerly `peaks`, which still works.',
  },
  {
    name: 'duration',
    type: 'number',
    description:
      'The length in seconds. It shows before the audio has loaded, and where the browser cannot tell, as with most recordings in WebM.',
  },
  {
    name: 'playbackRate',
    type: 'number',
    description: 'The speed, when your app holds it.',
  },
  {
    name: 'defaultPlaybackRate',
    type: 'number',
    default: '1',
    description: 'The speed to start with, when the note holds it itself.',
  },
  {
    name: 'playbackRates',
    type: 'number[]',
    default: '[1, 1.5, 2]',
    description: 'The speeds the speed button goes through, one press at a time, and then from the start again.',
  },
  {
    name: 'onPlaybackRateChange',
    type: '(rate: number) => void',
    description: 'Called with the next of `playbackRates` when the speed button is pressed.',
  },
  {
    name: 'labels',
    type: 'Partial<VoiceNoteLabels>',
    description:
      'Your own words for `group`, `play`, `pause`, `seek`, `playbackRate`, `loading` and `error`, and `position` for the place in the note as screen readers say it, from its two times.',
  },
  {
    name: 'getAriaValueText',
    type: '(currentTime: number, duration: number) => string',
    description:
      'What screen readers say for the place in the note, from its seconds, in place of `labels.position`. Without either, "0:12 of 0:45".',
  },
  {
    name: 'onStateChange',
    type: "(state: 'idle' | 'loading' | 'playing' | 'paused' | 'ended' | 'error') => void",
    description: 'Called when the note starts, stops, ends or fails.',
  },
  {
    name: 'aria-label',
    type: 'string',
    default: "'Voice note'",
    description: 'The name of the player. Say whose note it is.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Classes of the player.',
  },
]

const usageCode = `import { VoiceNote } from '@refraction-ui/react'

type Note = { url: string; samples: number[]; seconds: number; author: string }

export function VoiceMessage({ note }: { note: Note }) {
  return (
    <VoiceNote
      src={note.url}
      samples={note.samples}
      duration={note.seconds}
      aria-label={\`Voice note from \${note.author}\`}
    />
  )
}`

const speedCode = `import { useState } from 'react'
import { VoiceNote } from '@refraction-ui/react'

type Note = { id: string; url: string; samples: number[]; seconds: number; author: string }

export function VoiceMessages({ notes }: { notes: Note[] }) {
  const [rate, setRate] = useState(1)

  return notes.map((note) => (
    <VoiceNote
      key={note.id}
      src={note.url}
      samples={note.samples}
      duration={note.seconds}
      playbackRate={rate}
      onPlaybackRateChange={setRate}
      aria-label={\`Voice note from \${note.author}\`}
    />
  ))
}`

const labelsCode = `<VoiceNote
  src={note.url}
  samples={note.samples}
  duration={note.seconds}
  aria-label={\`Sprachnachricht von \${note.author}\`}
  labels={{
    play: 'Abspielen',
    pause: 'Pause',
    seek: 'Position',
    playbackRate: 'Wiedergabegeschwindigkeit',
    loading: 'Wird geladen…',
    error: 'Diese Sprachnachricht kann nicht abgespielt werden',
    position: (elapsed, total) => \`\${elapsed} von \${total}\`,
  }}
/>`

const brandCode = `/* Once for the whole app, or on any element around some voice notes. */
:root {
  --rfr-voice-note-bg: hsl(var(--foreground));
  --rfr-voice-note-fg: hsl(var(--background));
  --rfr-voice-note-meta-fg: hsl(var(--background));
  --rfr-voice-note-played-fg: hsl(var(--background));
  --rfr-voice-note-unplayed-fg: hsl(var(--background) / 0.4);
  --rfr-voice-note-playhead-bg: transparent;
  --rfr-voice-note-border-width: 0px;
  --rfr-voice-note-radius: 9999px;
  --rfr-voice-note-padding-x: 1rem;
  --rfr-button-radius: 9999px;
}`

const code = 'rounded-sm bg-muted px-1 py-0.5 text-xs text-foreground'

export default function VoiceNotePage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="mb-2 flex items-center gap-3">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Voice Note</h1>
        <p className="mt-3 text-lg leading-relaxed text-muted-foreground">
          A small player for a recorded message: play and pause, a waveform to move along, the time
          and the speed.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Example</h2>
        <p className="text-sm text-muted-foreground">
          Press play, or press and drag on the waveform to go to another place. The button at the end
          changes the speed.
        </p>
        <VoiceNoteExamples section="basic" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <p className="text-sm text-muted-foreground">
          For React only: the player keeps the time and the speed as it plays.
        </p>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <p className="text-sm text-muted-foreground">
          Work out <code className={code}>samples</code> and <code className={code}>duration</code> once,
          when the note is recorded or uploaded, and keep them with it.
        </p>
        <CodeBlock frameworks={{ react: usageCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">One speed for every note</h2>
        <p className="text-sm text-muted-foreground">
          Hold the speed in your app to have all the notes of a conversation share it. Change it on
          one of these and the other follows.
        </p>
        <VoiceNoteExamples section="speed" />
        <CodeBlock frameworks={{ react: speedCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">In another language</h2>
        <p className="text-sm text-muted-foreground">
          Every word comes from <code className={code}>labels</code>, also those that say the place in
          the note to screen readers. Where the text runs from right to left, so does the waveform.
        </p>
        <VoiceNoteExamples section="labels" />
        <CodeBlock frameworks={{ react: labelsCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">When it cannot be played</h2>
        <p className="text-sm text-muted-foreground">
          If the audio does not load, or the browser does not know its format, the note says so and its
          buttons are disabled.
        </p>
        <VoiceNoteExamples section="error" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Accessibility</h2>
        <ul className="list-disc space-y-2 ps-5 text-sm text-muted-foreground">
          <li>
            On the waveform, the arrow keys move by 5 seconds, and Home and End go to the start and the
            end. Until its length is known there is nowhere to go. Screen readers say the position as &quot;0:12 of 0:45&quot;.
          </li>
          <li>
            The first button is named for what it does next, &quot;Play&quot; or &quot;Pause&quot;, and
            the last one for the speed, &quot;Playback speed 1.5×&quot;.
          </li>
          <li>Loading and errors are read out, and shown in words, not only in color.</li>
          <li>
            Both buttons and the waveform can be pressed on at least 44 by 44 pixels, and the loading
            sign stands still for people who asked for less motion.
          </li>
          <li>
            Give each note an <code className={code}>aria-label</code> that says whose it is, so that
            several on a page can be told apart.
          </li>
        </ul>
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The colors, the outline, the corners, the spacing and the text size are custom properties. The
          ones you leave out follow your theme; <code className={code}>voiceNoteTokens</code> lists them
          all. The buttons follow those of Button.
        </p>
        <VoiceNoteExamples section="branded" />
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={voiceNoteProps} />
      </section>
    </div>
  )
}
