'use client'

import * as React from 'react'
import { LevelBars, LiveLevelBars, type LevelBarsColor } from '@refraction-ui/react-level-bars'
import { Button } from '@refraction-ui/react-button'
import { cast, Face, Glyph } from '../cast'

export type LevelBarsExampleSection = 'basic' | 'taper' | 'colors' | 'live' | 'microphone'

interface LevelBarsExamplesProps {
  section: LevelBarsExampleSection
}

/** A fixed snapshot so the static examples render the same every time. */
const SNAPSHOT = [0.18, 0.42, 0.66, 0.92, 0.74, 0.5, 0.86, 0.61, 0.35, 0.22, 0.48, 0.3]
const EVEN_ROW = Array.from({ length: 13 }, () => 1)
const COLORS: { color: LevelBarsColor; means: string }[] = [
  { color: 'success', means: 'Good level' },
  { color: 'warning', means: 'A little loud' },
  { color: 'destructive', means: 'Too loud' },
  { color: 'muted', means: 'Muted' },
]
/** A voice message of a few seconds. */
const MESSAGE = Array.from({ length: 44 }, (_, i) => 0.16 + 0.84 * Math.abs(Math.sin(i * 0.9) * Math.sin(i * 0.21 + 0.4)))

/** How often the simulated input produces a new reading, in ms. */
const SIMULATED_INTERVAL_MS = 100
/** Phase steps of the two sines that make the simulated speech-like envelope. */
const SIMULATED_CARRIER_STEP = 0.9
const SIMULATED_ENVELOPE_STEP = 0.21

/** RMS of real speech sits well below 1; this lifts it into a readable range. */
const MICROPHONE_GAIN = 4

const panel = 'rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-6 sm:p-8'

export function LevelBarsExamples({ section }: LevelBarsExamplesProps) {
  if (section === 'basic') {
    return (
      <div className={panel}>
        <div className="mx-auto flex max-w-sm items-center gap-3">
          <Face who="grace" size="sm" />
          <div className="min-w-0 flex-1 space-y-1.5">
            <p className="flex justify-between gap-3 text-sm">
              <span className="font-medium text-foreground">{cast.grace}</span>
              <span className="tabular-nums text-muted-foreground">0:09</span>
            </p>
            <LevelBars levels={MESSAGE} height={28} barWidth={3} gap={3} className="max-w-full overflow-hidden" />
          </div>
        </div>
      </div>
    )
  }

  if (section === 'taper') {
    return (
      <div className={`${panel} grid gap-6 sm:grid-cols-3`}>
        {[
          { name: 'As it is', levels: SNAPSHOT, taper: false },
          { name: 'Tapered', levels: SNAPSHOT, taper: true },
          { name: 'Every level at 1, tapered', levels: EVEN_ROW, taper: true },
        ].map(({ name, levels, taper }) => (
          <figure key={name} className="flex flex-col items-center gap-3">
            <LevelBars levels={levels} height={40} barWidth={5} gap={4} taper={taper} />
            <figcaption className="text-xs text-muted-foreground">{name}</figcaption>
          </figure>
        ))}
      </div>
    )
  }

  if (section === 'colors') {
    return (
      <div className={`${panel} flex flex-wrap items-center gap-x-8 gap-y-4`}>
        {COLORS.map(({ color, means }) => (
          <span key={color} className="inline-flex items-center gap-3 text-sm text-foreground">
            <LevelBars levels={SNAPSHOT.slice(0, 8)} color={color} />
            {means}
          </span>
        ))}
      </div>
    )
  }

  if (section === 'live') return <SimulatedLiveExample />
  if (section === 'microphone') return <MicrophoneExample />
  return null
}

/** Deterministic, speech-like level for step `n` of the simulation. */
function simulatedLevel(step: number): number {
  const carrier = Math.abs(Math.sin(step * SIMULATED_CARRIER_STEP))
  const envelope = Math.abs(Math.sin(step * SIMULATED_ENVELOPE_STEP))
  return carrier * envelope
}

function SimulatedLiveExample() {
  const [step, setStep] = React.useState(0)

  React.useEffect(() => {
    const timer = setInterval(() => setStep((s) => s + 1), SIMULATED_INTERVAL_MS)
    return () => clearInterval(timer)
  }, [])

  const level = simulatedLevel(step)

  return (
    <div className={panel}>
      <div className="mx-auto w-[275px] max-w-full space-y-5">
        <div className="flex items-center gap-3">
          <span className="flex size-9 shrink-0 items-center justify-center rounded-full bg-category-2-wash text-category-2-foreground">
            <Glyph name="mic" className="size-[1.125rem]" />
          </span>
          <span className="min-w-0 flex-1 text-sm">
            <span className="block font-medium leading-5 text-foreground">Say something</span>
            <span className="block text-xs text-muted-foreground">Built-in microphone</span>
          </span>
          <span className="text-sm tabular-nums text-muted-foreground">{`${Math.round(level * 100)}%`}</span>
        </div>
        <LiveLevelBars level={level} bars={28} height={56} barWidth={5} gap={5} label="Sound level" />
      </div>
    </div>
  )
}

type MicrophoneState = 'idle' | 'listening' | 'unavailable'

/** Live microphone check: RMS of the analyser's time-domain samples, per frame. */
function MicrophoneExample() {
  const [state, setState] = React.useState<MicrophoneState>('idle')
  const [level, setLevel] = React.useState(0)
  const stopRef = React.useRef<(() => void) | null>(null)

  const stop = React.useCallback(() => {
    stopRef.current?.()
    stopRef.current = null
    setLevel(0)
    setState('idle')
  }, [])

  React.useEffect(() => () => stopRef.current?.(), [])

  const start = async () => {
    try {
      const stream = await navigator.mediaDevices.getUserMedia({ audio: true })
      const context = new AudioContext()
      const analyser = context.createAnalyser()
      context.createMediaStreamSource(stream).connect(analyser)
      const samples = new Float32Array(analyser.fftSize)
      let frame = 0

      const read = () => {
        analyser.getFloatTimeDomainData(samples)
        let sum = 0
        for (const sample of samples) sum += sample * sample
        setLevel(Math.sqrt(sum / samples.length) * MICROPHONE_GAIN)
        frame = requestAnimationFrame(read)
      }
      read()

      stopRef.current = () => {
        cancelAnimationFrame(frame)
        stream.getTracks().forEach((track) => track.stop())
        void context.close()
      }
      setState('listening')
    } catch {
      setState('unavailable')
    }
  }

  const listening = state === 'listening'

  return (
    <div className={`${panel} flex flex-wrap items-center gap-4`}>
      <Button variant={listening ? 'outline' : 'default'} onClick={listening ? stop : start}>
        {listening ? 'Stop' : 'Check microphone'}
      </Button>
      <LiveLevelBars level={level} bars={20} height={28} label="Microphone level" />
      <span className="text-sm text-muted-foreground" aria-live="polite">
        {state === 'unavailable'
          ? 'There is no microphone, or this page may not use it.'
          : listening
            ? 'Speak to see the level move.'
            : 'The microphone is off.'}
      </span>
    </div>
  )
}
