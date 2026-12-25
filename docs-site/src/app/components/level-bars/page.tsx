import { LevelBarsExamples } from './examples'
import { PropsTable } from '@/components/props-table'
import { CodeBlock } from '@/components/code-block'
import { InstallCommand } from '@/components/install-command'

const colorType =
  "'primary' | 'foreground' | 'success' | 'destructive' | 'warning' | 'info' | 'pending' | 'neutral' | 'muted'"

const colorProp = {
  name: 'color',
  type: colorType,
  default: "'primary'",
  description: 'The name of a color of the theme.',
}
const heightProp = {
  name: 'height',
  type: 'number',
  default: '24',
  description: 'Height of the meter, in px. A level of 1 fills it.',
}
const barWidthProp = {
  name: 'barWidth',
  type: 'number',
  default: '3',
  description: 'Width of one bar, in px.',
}
const gapProp = {
  name: 'gap',
  type: 'number',
  default: '2',
  description: 'Space between bars, in px.',
}
const labelProp = {
  name: 'label',
  type: 'string',
  description:
    'Names it for screen readers, which then read the level as a percentage.',
}
const classNameProp = {
  name: 'className',
  type: 'string',
  description: 'Classes for the box around the bars.',
}

const levelBarsProps = [
  {
    name: 'levels',
    type: 'number[] | Float32Array',
    description: 'Levels from 0 to 1, one bar each, from left to right.',
  },
  colorProp,
  heightProp,
  barWidthProp,
  gapProp,
  {
    name: 'taper',
    type: 'boolean',
    default: 'false',
    description: 'Makes the bars shorter towards both ends, down to 35% of their height.',
  },
  labelProp,
  classNameProp,
]

const liveLevelBarsProps = [
  {
    name: 'level',
    type: 'number',
    description: 'The level now, from 0 to 1. `NaN` counts as silence.',
  },
  colorProp,
  {
    name: 'bars',
    type: 'number',
    default: '16',
    description: 'How many levels it keeps.',
  },
  heightProp,
  barWidthProp,
  gapProp,
  {
    name: 'interval',
    type: 'number',
    default: '100',
    description:
      'Milliseconds between two bars, 16 at the least.',
  },
  labelProp,
  classNameProp,
]

const usageCode = `import { LevelBars, LiveLevelBars } from '@refraction-ui/react'

// The level of a microphone now, from 0 to 1.
export function MicrophoneCheck({ level }: { level: number }) {
  return <LiveLevelBars level={level} bars={28} height={56} barWidth={5} gap={5} label="Sound level" />
}

// The levels of a recording, one bar each.
export function VoiceMessage({ levels }: { levels: number[] }) {
  return <LevelBars levels={levels} height={28} gap={3} />
}`

const code = 'rounded-sm bg-muted px-1 font-mono text-xs'

const brandCode = `/* Once for the whole app, or on any element around some meters. */
:root {
  --rfr-level-bars-bg: hsl(var(--category-2));
  --rfr-level-bars-radius: 0px;
  --rfr-level-bars-duration: 60ms;
}`

export default function LevelBarsPage() {
  return (
    <div className="space-y-12">
      <div>
        <div className="flex items-center gap-3 mb-2">
          <span className="inline-flex items-center rounded-md bg-accent px-2 py-0.5 text-xs font-medium text-accent-foreground">
            Component
          </span>
        </div>
        <h1 className="text-3xl font-bold tracking-tight text-foreground">Level Bars</h1>
        <p className="mt-3 text-lg text-muted-foreground leading-relaxed">
          Shows how loud a sound is, while someone speaks or after it is recorded.
        </p>
      </div>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">While someone speaks</h2>
        <p className="text-sm text-muted-foreground">
          <code className={code}>LiveLevelBars</code> adds the current level on the right, ten times a second, and the
          oldest leaves on the left. In silence it is a row of dots. The voice here is made up.
        </p>
        <LevelBarsExamples section="live" />
      </section>

      <section className="space-y-3">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Installation</h2>
        <InstallCommand frameworkPackages={{ react: '@refraction-ui/react' }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Usage</h2>
        <CodeBlock frameworks={{ react: usageCode }} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">A finished recording</h2>
        <p className="text-sm text-muted-foreground">
          <code className={code}>LevelBars</code> draws the levels it is given, one bar each, and never moves by itself.
        </p>
        <LevelBarsExamples section="basic" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Taper</h2>
        <p className="text-sm text-muted-foreground">
          <code className={code}>taper</code> makes the bars shorter towards both ends. The middle keeps its height.
        </p>
        <LevelBarsExamples section="taper" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Colors</h2>
        <p className="text-sm text-muted-foreground">
          <code className={code}>color</code> takes the name of a color of the theme. Say what it means in words beside it.
        </p>
        <LevelBarsExamples section="colors" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Your own microphone</h2>
        <p className="text-sm text-muted-foreground">
          The level comes from an <code className={code}>AnalyserNode</code> of the browser, read on every frame.
          Nothing is recorded.
        </p>
        <LevelBarsExamples section="microphone" />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Accessibility</h2>
        <ul className="list-disc space-y-2 pl-5 text-sm text-muted-foreground">
          <li>Without a label it is hidden from screen readers, so put it beside text that says what it shows.</li>
          <li>
            With a <code className={code}>label</code> it is a <code className={code}>meter</code> and reads as a
            percentage: the current level, or the loudest bar of a recording.
          </li>
          <li>For people who ask for less motion, a bar goes straight to its new height.</li>
        </ul>
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">Make it yours</h2>
        <p className="text-sm text-muted-foreground">
          The color of each tone, the ends of the bars and the time they ease are custom properties. Each one left out
          follows the theme; <code className={code}>levelBarsTokens</code> lists them all.
        </p>
        <CodeBlock code={brandCode} language="css" />
      </section>

      <div className="h-px bg-border" />

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">LevelBars props</h2>
        <PropsTable props={levelBarsProps} />
      </section>

      <section className="space-y-4">
        <h2 className="text-xl font-semibold tracking-tight text-foreground">LiveLevelBars props</h2>
        <PropsTable props={liveLevelBarsProps} />
      </section>
    </div>
  )
}
