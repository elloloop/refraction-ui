import { RadialGauge } from '@refraction-ui/react-radial-gauge'

export const plain = <RadialGauge value={64} label="Score" sublabel="of 100" aria-label="Score" />

export const zones = (
  <RadialGauge
    value={32}
    max={40}
    size="lg"
    thickness={12}
    showValue={false}
    aria-label="Load"
    zones={[
      { upTo: 20, tone: 'success' },
      { upTo: 30, tone: 'warning' },
      { upTo: 40, tone: 'danger' },
    ]}
  />
)
