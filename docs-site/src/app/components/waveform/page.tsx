import { WaveformExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const waveformProps = [
  {
    name: 'source',
    type: 'MediaStream | AnalyserNode | Float32Array | number[]',
    description:
      'React only. The sound to follow: a microphone or a call as a `MediaStream`, an `AnalyserNode` of your own, or levels like those of `samples`.',
  },
  {
    name: 'samples',
    type: 'Float32Array | number[]',
    description:
      'Levels you measured yourself, from 0 to 1, or sound samples from -1 to 1. Drawn instead of `source` when you give both.',
  },
  {
    name: 'intensity',
    type: 'number',
    default: '1',
    description:
      'How loud, from 0 to 1. It scales whatever is drawn. Without `source` and `samples`, it draws a made-up wave of that loudness.',
  },
  {
    name: 'variant',
    type: "'bars' | 'line' | 'rings'",
    default: "'bars'",
    description: 'The shape. Rings show only the loudest level, not the wave.',
  },
  {
    name: 'height',
    type: 'number | string',
    default: '80',
    description: 'In pixels, or any CSS length. It wins over `--rfr-waveform-height`.',
  },
  {
    name: 'width',
    type: 'number | string',
    default: "'100%'",
    description: 'In pixels, or any CSS length.',
  },
  {
    name: 'amplitude',
    type: 'number',
    default: '1',
    description: 'How much of the height the loudest level takes, from 0 to 1.',
  },
  {
    name: 'barCount',
    type: 'number',
    default: '48',
    description: 'How many bars, or points of the line. Longer sound is averaged down to it.',
  },
  {
    name: 'color',
    type: 'string',
    default: 'the primary color of the theme',
    description: 'Any CSS color, such as `hsl(var(--success))`. It wins over `--rfr-waveform-fg`.',
  },
  {
    name: 'smoothing',
    type: 'number',
    default: '0.8',
    description: 'How slowly the wave follows the sound, from 0 to 0.99. In Astro the wave does not move, so it changes nothing.',
  },
  {
    name: 'paused',
    type: 'boolean',
    default: 'false',
    description: 'Stops the movement. Set it for a recording: its levels are then drawn once, exactly as given.',
  },
  {
    name: 'aria-label',
    type: 'string',
    default: "'Audio waveform'",
    description: 'What a screen reader says for the picture.',
  },
  {
    name: 'className',
    type: 'string',
    description: 'Classes for the element around the canvas. In Astro it is `class`.',
  },
]

const frameworkPackages = {
  react: '@refraction-ui/react',
  astro: '@refraction-ui/astro',
}

const reactUsageCode = `import { useState } from 'react'
import { Button, Waveform } from '@refraction-ui/react'

export function Microphone() {
  const [stream, setStream] = useState<MediaStream>()

  async function start() {
    setStream(await navigator.mediaDevices.getUserMedia({ audio: true }))
  }

  function stop() {
    stream?.getTracks().forEach((track) => track.stop())
    setStream(undefined)
  }

  if (!stream) return <Button onClick={start}>Record</Button>

  return (
    <>
      <Waveform source={stream} aria-label="Your voice" />
      <Button onClick={stop}>Stop</Button>
    </>
  )
}`

const astroUsageCode = `---
import { Waveform } from '@refraction-ui/astro'

interface Props {
  /** From 0 to 1, measured when the recording was saved. */
  levels: number[]
}

const { levels } = Astro.props
---

<Waveform samples={levels} barCount={64} aria-label="Recording of the meeting" />`

const variantsCode = `<Waveform intensity={0.9} variant="bars" barCount={32} />
<Waveform intensity={0.9} variant="line" />
<Waveform intensity={0.9} variant="rings" />`

const brandCode = `/* Once for the whole app, or on any element around some waveforms. */
:root {
  --rfr-waveform-fg: hsl(var(--category-4));
  --rfr-waveform-height: 3rem;
  --rfr-waveform-bar-radius: 0px;
}`

const code = 'rounded-sm bg-muted px-1 py-0.5 text-xs text-foreground'

export default function WaveformPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="mb-2 flex items-center gap-3">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">Component</span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Waveform</h1>
        <p className="mt-3 text-lg leading-relaxed text-muted-foreground">
          Draws sound as bars, a line or rings: a microphone while someone speaks, or a recording they saved.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Example</h2>
        <p className="text-sm text-muted-foreground">
          A voice being recorded. The page uses made-up levels, so it never asks for your microphone.
        </p>
        <WaveformExamples section="basic" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={frameworkPackages} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <p className="text-sm text-muted-foreground">
          In React, give the microphone or the call as <code className={code}>source</code> and the wave follows it.
          For a recording, give its levels as <code className={code}>samples</code> and set{' '}
          <code className={code}>paused</code>. In Astro the wave is drawn once from{' '}
          <code className={code}>samples</code> and does not move.
        </p>
        <CodeBlock frameworks={{ react: reactUsageCode, astro: astroUsageCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Variants</h2>
        <p className="text-sm text-muted-foreground">
          When all you know is how loud it is, <code className={code}>intensity</code> alone draws a wave that moves by
          itself.
        </p>
        <WaveformExamples section="variants" />
        <CodeBlock code={variantsCode} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Accessibility</h2>
        <p className="text-sm text-muted-foreground">
          The waveform is a picture with a name. Say whose voice it is with <code className={code}>aria-label</code>,
          and give the words themselves as text nearby. For people who asked for less motion it stands still.
        </p>
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The color, the height and the ends of the bars are custom properties. What you leave out follows the theme;{' '}
          <code className={code}>waveformTokens</code> lists them all.
        </p>
        <WaveformExamples section="branded" />
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Props</h2>
        <PropsTable props={waveformProps} />
      </section>
    </div>
  )
}
