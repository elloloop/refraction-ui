'use client'

import { useEffect, useMemo, useState, type CSSProperties } from 'react'
import { Button } from '@refraction-ui/react-button'
import { SegmentedControl, SegmentedControlItem } from '@refraction-ui/react-segmented-control'
import { Slider } from '@refraction-ui/react-slider'
import { Switch } from '@refraction-ui/react-switch'
import { Waveform } from '@refraction-ui/react-waveform'
import { Face } from '../cast'
import { level, speech } from './samples'

interface WaveformExamplesProps {
  section: 'basic' | 'variants' | 'branded'
}

/** Ten levels a second, as an audio meter would give them. */
const LEVELS_A_SECOND = 10
const START = 24 * LEVELS_A_SECOND

function Recorder() {
  const [moment, setMoment] = useState(START)
  const [recording, setRecording] = useState(true)

  useEffect(() => {
    if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) setRecording(false)
  }, [])

  useEffect(() => {
    if (!recording) return
    const timer = window.setInterval(() => setMoment((now) => now + 1), 1000 / LEVELS_A_SECOND)
    return () => window.clearInterval(timer)
  }, [recording])

  const levels = useMemo(() => speech.map((_, i) => level(moment - speech.length + 1 + i)), [moment])
  const recent = useMemo(() => levels.slice(-44), [levels])
  const seconds = Math.floor(moment / LEVELS_A_SECOND)
  const wave = { height: 88, paused: true, 'aria-label': "Ada's voice" }

  return (
    <div className="rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-6 sm:p-8">
      <div className="flex items-center gap-3">
        <Face who="ada" size="sm" />
        <div className="min-w-0">
          <p className="text-sm font-medium text-foreground">Notes on the analytical engine</p>
          <p className="text-sm text-muted-foreground">Ada Lovelace</p>
        </div>
      </div>
      <div className="my-6 hidden sm:block">
        <Waveform samples={levels} barCount={levels.length} {...wave} />
      </div>
      <div className="my-6 sm:hidden">
        <Waveform samples={recent} barCount={recent.length} {...wave} />
      </div>
      <div className="flex items-center gap-3">
        <span className={`size-2 rounded-full ${recording ? 'bg-destructive' : 'bg-muted-foreground'}`} />
        <span className="text-sm text-foreground">{recording ? 'Recording' : 'Paused'}</span>
        <span className="text-sm tabular-nums text-muted-foreground">
          {Math.floor(seconds / 60)}:{String(seconds % 60).padStart(2, '0')}
        </span>
        <Button variant="outline" size="sm" className="ms-auto" onClick={() => setRecording(!recording)}>
          {recording ? 'Pause' : 'Go on'}
        </Button>
      </div>
    </div>
  )
}

const VARIANTS = [
  { variant: 'bars', name: 'Bars' },
  { variant: 'line', name: 'Line' },
  { variant: 'rings', name: 'Rings' },
] as const

const COLORS = [
  { name: 'Primary', value: 'hsl(var(--primary))' },
  { name: 'Text', value: 'hsl(var(--foreground))' },
  { name: 'Green', value: 'hsl(var(--success))' },
]

interface SettingProps {
  name: string
  shown: string
  value: number
  min: number
  max: number
  step: number
  onValueChange: (value: number) => void
}

function Setting({ name, shown, ...slider }: SettingProps) {
  return (
    <div className="space-y-2">
      <div className="flex items-center justify-between text-sm">
        <span className="font-medium text-foreground">{name}</span>
        <span className="text-xs tabular-nums text-muted-foreground">{shown}</span>
      </div>
      <Slider aria-label={name} aria-valuetext={shown} {...slider} />
    </div>
  )
}

function Variants() {
  const [intensity, setIntensity] = useState(0.9)
  const [barCount, setBarCount] = useState(32)
  const [color, setColor] = useState(COLORS[0].value)
  const [moves, setMoves] = useState(true)

  return (
    <div className="space-y-8 rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-6 sm:p-8">
      <div className="grid gap-8 md:grid-cols-3">
        {VARIANTS.map(({ variant, name }) => (
          <div key={variant} className="space-y-3">
            <p className="text-xs font-medium text-muted-foreground">{name}</p>
            <Waveform
              variant={variant}
              intensity={intensity}
              barCount={barCount}
              color={color}
              paused={!moves}
              height={96}
              aria-label={name}
            />
          </div>
        ))}
      </div>

      <div className="grid gap-x-8 gap-y-6 border-t border-border pt-6 md:grid-cols-2">
        <Setting
          name="Loudness"
          shown={`${Math.round(intensity * 100)}%`}
          value={intensity}
          min={0}
          max={1}
          step={0.01}
          onValueChange={setIntensity}
        />
        <Setting
          name="Bars"
          shown={String(barCount)}
          value={barCount}
          min={12}
          max={64}
          step={4}
          onValueChange={setBarCount}
        />
        <SegmentedControl aria-label="Color" value={color} onValueChange={setColor}>
          {COLORS.map(({ name, value }) => (
            <SegmentedControlItem key={value} value={value}>
              {name}
            </SegmentedControlItem>
          ))}
        </SegmentedControl>
        <label className="flex items-center gap-3 text-sm font-medium text-foreground">
          <Switch checked={moves} onCheckedChange={setMoves} />
          Move
        </label>
      </div>
    </div>
  )
}

/** The properties of "Make it yours" on the page, on an element around the waveform. */
function Branded() {
  return (
    <div
      className="rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-6 sm:p-8"
      style={
        {
          '--rfr-waveform-fg': 'hsl(var(--category-4))',
          '--rfr-waveform-bar-radius': '0px',
        } as CSSProperties
      }
    >
      <Waveform samples={speech} paused aria-label="A recorded sentence" />
    </div>
  )
}

export function WaveformExamples({ section }: WaveformExamplesProps) {
  switch (section) {
    case 'basic':
      return <Recorder />
    case 'variants':
      return <Variants />
    case 'branded':
      return <Branded />
    default:
      return null
  }
}
