import * as React from 'react'
import { RadialGauge } from '@refraction-ui/react-radial-gauge'
import type { Examples } from '../main'

const row = 'flex flex-wrap items-center gap-4'

const zones = [
  { upTo: 30, tone: 'danger' as const },
  { upTo: 70, tone: 'warning' as const },
  { upTo: 100, tone: 'success' as const },
]

const examples: Examples = {
  values: () => (
    <div className={row}>
      {[0, 25, 64, 98, 100].map((value) => (
        <RadialGauge key={value} value={value} aria-label={`Score ${value}`} />
      ))}
    </div>
  ),
  sizes: () => (
    <div className={row}>
      <RadialGauge size="sm" value={64} label="Good" sublabel="of 100" aria-label="Small score" />
      <RadialGauge value={64} label="Good" sublabel="of 100" aria-label="Medium score" />
      <RadialGauge size="lg" value={64} label="Good" sublabel="of 100" aria-label="Large score" />
      <RadialGauge size="sm" value={64} aria-label="Small number" />
      <RadialGauge size="lg" value={64} sublabel="points" aria-label="Large number" />
    </div>
  ),
  zones: () => (
    <div className={row}>
      <RadialGauge value={20} zones={zones} aria-label="Low" />
      <RadialGauge value={55} zones={zones} aria-label="Middle" />
      <RadialGauge value={88} zones={zones} aria-label="High" />
      <RadialGauge value={70} zones={zones} aria-label="On the line" />
    </div>
  ),
  long: () => (
    <div className={row}>
      <RadialGauge value={66.66} aria-label="Fraction" />
      <RadialGauge value={3} min={1} max={5} label="Excellent work" sublabel="out of five stars" aria-label="Long words" />
      <RadialGauge size="sm" value={42} label="Outstanding" sublabel="this whole term" aria-label="Long words, small" />
      <RadialGauge value={42} showValue={false} aria-label="No number" />
      <RadialGauge value={42} thickness={16} aria-label="Thick" />
      <RadialGauge value={240} aria-label="Past the end" />
    </div>
  ),
  rtl: () => (
    <div className={row} dir="rtl">
      <RadialGauge value={25} label="25%" sublabel="done" aria-label="Progress" />
      <RadialGauge value={75} aria-label="Score" />
    </div>
  ),
}
export default examples
