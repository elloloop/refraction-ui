'use client'

import * as React from 'react'
import { RadialGauge, type GaugeZone } from '@refraction-ui/react-radial-gauge'
import { Slider } from '@refraction-ui/react-slider'

interface RadialGaugeExamplesProps {
  section: 'basic' | 'zones' | 'sizes'
}

const ZONES: GaugeZone[] = [
  { upTo: 33, tone: 'danger' },
  { upTo: 66, tone: 'warning' },
  { upTo: 100, tone: 'success' },
]

const SCORES = [
  { name: 'Quality', value: 92 },
  { name: 'Speed', value: 58 },
  { name: 'Search', value: 24 },
]

const ROW = 'flex flex-wrap items-center justify-center gap-8'

export function RadialGaugeExamples({ section }: RadialGaugeExamplesProps) {
  if (section === 'basic') {
    return (
      <div className={`${ROW} rounded-xl border border-border bg-card p-8`}>
        <RadialGauge value={72} label="72%" sublabel="Storage" aria-label="Storage used" />
        <RadialGauge value={8.4} max={10} sublabel="of 10" aria-label="Average rating" />
        <RadialGauge value={18} max={25} label="18 / 25" sublabel="Lessons" aria-label="Lessons done" />
        <RadialGauge value={100} label="Done" sublabel="Backup" aria-label="Backup" />
      </div>
    )
  }

  if (section === 'zones') {
    return <ZonesExample />
  }

  if (section === 'sizes') {
    return (
      <div className={`${ROW} rounded-xl border border-border bg-card p-8`}>
        <RadialGauge value={68} size="sm" sublabel="Small" aria-label="Small gauge" />
        <RadialGauge value={68} size="md" sublabel="Medium" aria-label="Medium gauge" />
        <RadialGauge value={68} size="lg" sublabel="Large" aria-label="Large gauge" />
      </div>
    )
  }

  return null
}

function ZonesExample() {
  const [value, setValue] = React.useState(45)

  return (
    <div className="space-y-8 rounded-xl border border-border bg-card p-8">
      <div className={ROW}>
        {SCORES.map((score) => (
          <RadialGauge key={score.name} value={score.value} zones={ZONES} sublabel={score.name} aria-label={score.name} />
        ))}
      </div>
      <div className={`${ROW} border-t border-border pt-8`}>
        <RadialGauge value={value} zones={ZONES} sublabel="Try it" aria-label="Your value" />
        <div className="w-56 space-y-3">
          <label htmlFor="gauge-range" className="block text-sm font-medium text-foreground">
            Your value
          </label>
          <Slider id="gauge-range" value={value} onChange={setValue} className="w-full" />
        </div>
      </div>
    </div>
  )
}
