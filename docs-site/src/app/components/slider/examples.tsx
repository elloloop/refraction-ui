'use client'

import * as React from 'react'
import { Slider } from '@refraction-ui/react-slider'

interface SliderExamplesProps {
  section: 'default' | 'range' | 'disabled'
}

export function SliderExamples({ section }: SliderExamplesProps) {
  const [value, setValue] = React.useState(40)
  const [volume, setVolume] = React.useState(70)
  const [warmth, setWarmth] = React.useState(18.5)

  if (section === 'default') {
    return (
      <div className="rounded-xl border border-border bg-card p-8">
        <div className="max-w-sm space-y-3">
          <div className="flex items-center justify-between text-sm">
            <span className="font-medium text-foreground">Brightness</span>
            <span className="tabular-nums text-muted-foreground">{value}</span>
          </div>
          <Slider value={value} onValueChange={setValue} aria-label="Brightness" />
        </div>
      </div>
    )
  }

  if (section === 'range') {
    return (
      <div className="rounded-xl border border-border bg-card p-8">
        <div className="max-w-sm space-y-8">
          <div className="space-y-3">
            <div className="flex items-center justify-between text-sm">
              <span className="font-medium text-foreground">Volume</span>
              <span className="tabular-nums text-muted-foreground">{volume}%</span>
            </div>
            <Slider step={5} value={volume} onValueChange={setVolume} aria-label="Volume" />
          </div>
          <div className="space-y-3">
            <div className="flex items-center justify-between text-sm">
              <span className="font-medium text-foreground">Temperature</span>
              <span className="tabular-nums text-muted-foreground">{warmth.toFixed(1)} °C</span>
            </div>
            <Slider min={10} max={28} step={0.5} value={warmth} onValueChange={setWarmth} aria-label="Temperature" />
          </div>
        </div>
      </div>
    )
  }

  if (section === 'disabled') {
    return (
      <div className="rounded-xl border border-border bg-card p-8">
        <div className="max-w-sm space-y-3">
          <div className="flex items-center justify-between text-sm">
            <span className="font-medium text-foreground">Playback speed</span>
            <span className="text-muted-foreground">Set by the host</span>
          </div>
          <Slider defaultValue={60} disabled aria-label="Playback speed" />
        </div>
      </div>
    )
  }

  return null
}
