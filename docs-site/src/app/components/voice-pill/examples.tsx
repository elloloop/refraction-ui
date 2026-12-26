'use client'

import { useEffect, useState, type CSSProperties, type ReactNode } from 'react'
import { Field } from '@refraction-ui/react-field'
import { NativeSelect } from '@refraction-ui/react-native-select'
import { SegmentedControl, SegmentedControlItem } from '@refraction-ui/react-segmented-control'
import { VoicePill, type VoicePillPosition } from '@refraction-ui/react-voice-pill'
import { cast, Glyph, portraits } from '../cast'

interface VoicePillExamplesProps {
  section: 'basic' | 'states' | 'position' | 'branded'
}

type Turn = 'alex' | 'ada' | 'nobody'

const LINES: { who: Turn; text: string }[] = [
  { who: 'alex', text: 'You said this loop never ends. What would have to change for it to stop?' },
  { who: 'ada', text: 'The number has to get smaller each time.' },
  { who: 'alex', text: 'Exactly. Which line would you change to do that?' },
  { who: 'ada', text: 'The last one, inside the loop. It should take one away.' },
]

const LEVEL = 0.6

/** How loud somebody is, ten times a second, as an audio meter tells it. */
function useVoice(speaking: boolean): number {
  const [level, setLevel] = useState(LEVEL)

  useEffect(() => {
    if (!speaking || window.matchMedia('(prefers-reduced-motion: reduce)').matches) return
    let step = 0
    const timer = window.setInterval(() => {
      step += 1
      setLevel(0.55 + 0.4 * Math.sin(step * 0.9) * Math.sin(step * 0.23))
    }, 100)
    return () => {
      window.clearInterval(timer)
      setLevel(LEVEL)
    }
  }, [speaking])

  return speaking ? level : 0
}

const PORTRAIT = <img src={portraits.ada} alt="" className="size-full object-cover" />

/** A small screen of its own: a pill that floats stays in it, as it stays in a window. */
function Screen({ className, children }: { className: string; children?: ReactNode }) {
  return (
    <div
      className={`relative rounded-[calc(var(--radius)-2px)] border border-border bg-background [contain:layout] ${className}`}
    >
      {children}
    </div>
  )
}

function Conversation() {
  const [turn, setTurn] = useState<Turn>('alex')
  const [muted, setMuted] = useState(false)
  const level = useVoice(turn !== 'nobody')
  const lines = turn === 'alex' ? LINES.slice(0, 3) : LINES

  return (
    <div className="space-y-6 rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-6 sm:p-8">
      <Screen className="min-h-[26rem] px-5 pb-24 pt-5 sm:px-8 sm:pt-8">
        <div className="mx-auto max-w-lg space-y-4">
          {lines.map(({ who, text }) => (
            <div key={text} className="text-sm">
              <p className="font-medium text-foreground">{who === 'ada' ? cast.ada : 'Alex, your tutor'}</p>
              <p className="mt-0.5 text-muted-foreground">{text}</p>
            </div>
          ))}
        </div>
        {turn === 'ada' ? (
          <VoicePill speaker="user" label={cast.ada} sub="Speaking" intensity={level} avatar={PORTRAIT} />
        ) : (
          <VoicePill
            label="Alex"
            sub={turn === 'nobody' ? 'Thinking…' : muted ? 'Muted' : 'Speaking'}
            intensity={level}
            muted={muted}
            onToggleMute={() => setMuted(!muted)}
          />
        )}
      </Screen>

      <div className="flex flex-wrap items-center justify-center gap-3">
        <span id="voice-pill-turn" className="text-sm font-medium text-foreground">
          Who speaks
        </span>
        <SegmentedControl
          aria-labelledby="voice-pill-turn"
          value={turn}
          onValueChange={(value) => setTurn(value as Turn)}
        >
          <SegmentedControlItem value="alex">Alex</SegmentedControlItem>
          <SegmentedControlItem value="ada">You</SegmentedControlItem>
          <SegmentedControlItem value="nobody">Nobody</SegmentedControlItem>
        </SegmentedControl>
      </div>
    </div>
  )
}

function State({ name, children }: { name: string; children: ReactNode }) {
  return (
    <div className="flex min-w-0 flex-col items-start gap-3">
      <p className="text-xs font-medium text-muted-foreground">{name}</p>
      {children}
    </div>
  )
}

function States() {
  const [muted, setMuted] = useState(true)
  return (
    <div className="grid gap-8 rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-6 sm:grid-cols-2 sm:p-8 lg:grid-cols-3">
      <State name="The assistant speaks">
        <VoicePill speaker="ai" label="Alex" sub="Speaking" intensity={0.7} position="inline" />
      </State>
      <State name="The user speaks">
        <VoicePill speaker="user" label="You" sub="Speaking" intensity={0.7} position="inline" />
      </State>
      <State name="Nobody speaks">
        <VoicePill speaker="ai" label="Alex" sub="Thinking…" position="inline" />
      </State>
      <State name="Muted">
        <VoicePill
          speaker="ai"
          label="Alex"
          sub={muted ? 'Muted' : 'Speaking'}
          intensity={0.7}
          muted={muted}
          onToggleMute={() => setMuted(!muted)}
          position="inline"
        />
      </State>
      <State name="With a picture">
        <VoicePill speaker="user" label={cast.ada} sub="Speaking" intensity={0.7} avatar={PORTRAIT} position="inline" />
      </State>
      <State name="Without a second line">
        <VoicePill label="Recording" intensity={0.7} avatar={<Glyph name="mic" className="size-5" />} position="inline" />
      </State>
    </div>
  )
}

const POSITIONS: VoicePillPosition[] = [
  'top-start',
  'top-center',
  'top-end',
  'right-start',
  'right-center',
  'right-end',
  'bottom-end',
  'bottom-center',
  'bottom-start',
  'left-end',
  'left-center',
  'left-start',
]

function Position() {
  const [position, setPosition] = useState<VoicePillPosition>('top-end')
  return (
    <div className="space-y-6 rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-6 sm:p-8">
      <Field label="Position" className="w-44">
        <NativeSelect value={position} onChange={(event) => setPosition(event.target.value as VoicePillPosition)}>
          {POSITIONS.map((name) => (
            <option key={name}>{name}</option>
          ))}
        </NativeSelect>
      </Field>
      <Screen className="h-64">
        <VoicePill label="Alex" sub="Speaking" intensity={0.6} position={position} />
      </Screen>
    </div>
  )
}

/** The properties of "Make it yours" on the page, on an element around the pill. */
function Branded() {
  const [muted, setMuted] = useState(false)
  return (
    <div
      className="flex justify-center rounded-[var(--card-radius,var(--radius))] border border-border bg-card p-6 sm:p-8"
      style={
        {
          '--rfr-voice-pill-bg': 'hsl(var(--foreground))',
          '--rfr-voice-pill-fg': 'hsl(var(--background))',
          '--rfr-voice-pill-sub-fg': 'hsl(var(--background))',
          '--rfr-voice-pill-button-fg': 'hsl(var(--background))',
          '--rfr-voice-pill-accent': 'hsl(var(--category-2-wash))',
          '--rfr-voice-pill-accent-foreground': 'hsl(var(--category-2-foreground))',
          '--rfr-voice-pill-border-width': '0px',
          '--rfr-voice-pill-radius': '0.75rem',
          '--rfr-avatar-radius': '0.5rem',
        } as CSSProperties
      }
    >
      <VoicePill
        label="Alex"
        sub={muted ? 'Muted' : 'Speaking'}
        intensity={0.6}
        muted={muted}
        onToggleMute={() => setMuted(!muted)}
        position="inline"
      />
    </div>
  )
}

export function VoicePillExamples({ section }: VoicePillExamplesProps) {
  switch (section) {
    case 'basic':
      return <Conversation />
    case 'states':
      return <States />
    case 'position':
      return <Position />
    case 'branded':
      return <Branded />
    default:
      return null
  }
}
