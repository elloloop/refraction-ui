import { RadialGauge } from '@refraction-ui/react-radial-gauge'

const zones = [
  { upTo: 33, tone: 'danger' as const },
  { upTo: 66, tone: 'warning' as const },
  { upTo: 100, tone: 'success' as const },
]

/** What the components page shows for RadialGauge. */
export default function Preview() {
  return (
    <div className="flex items-center gap-5">
      <RadialGauge value={86} zones={zones} sublabel="Readiness" aria-label="Readiness: 86 of 100" />
      <RadialGauge value={54} size="sm" zones={zones} sublabel="Pace" aria-label="Pace: 54 of 100" />
    </div>
  )
}
