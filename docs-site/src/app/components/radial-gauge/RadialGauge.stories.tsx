import * as React from 'react'
import { RadialGauge } from '@refraction-ui/react-radial-gauge'
import { RadialGaugeExamples } from './examples'

// Generated from the docs-site example (curated, real props/content).
const meta = { title: 'Data Display/RadialGauge' }
export default meta

export const Basic = { render: () => <RadialGaugeExamples section="basic" /> }
export const WithZones = {
  render: () => <RadialGaugeExamples section="zones" />,
}
export const Sizes = {
  render: () => <RadialGaugeExamples section="sizes" />,
}

const zones = [
  { upTo: 33, tone: 'danger' as const },
  { upTo: 66, tone: 'warning' as const },
  { upTo: 100, tone: 'success' as const },
]

function Case({ title, children }: { title: string; children: React.ReactNode }) {
  return (
    <figure className="min-w-0">
      <figcaption className="mb-3 text-sm text-muted-foreground">{title}</figcaption>
      <div className="flex flex-wrap items-center gap-6">{children}</div>
    </figure>
  )
}

export const Everything = {
  render: () => (
    <div className="grid gap-8">
      <Case title="Nothing, almost nothing, almost all, all">
        {[0, 1, 50, 99, 100].map((value) => (
          <RadialGauge key={value} value={value} aria-label={`${value} of 100`} />
        ))}
      </Case>
      {(['sm', 'md', 'lg'] as const).map((size) => (
        <Case key={size} title={`Each tone, ${size}`}>
          {[20, 50, 85].map((value) => (
            <RadialGauge key={value} size={size} value={value} zones={zones} sublabel="Score" aria-label={`${value}, ${size}`} />
          ))}
        </Case>
      ))}
      <Case title="Words, long words, many decimals, no text">
        <RadialGauge value={72} label="Lean Hire" sublabel="Interview" aria-label="Lean hire" />
        <RadialGauge value={91} label="Strongly recommended" sublabel="By four of five people" aria-label="Strongly recommended" />
        <RadialGauge value={100 / 3} sublabel="of 100" aria-label="A third" />
        <RadialGauge value={1284000} max={2000000} aria-label="Over a million" />
        <RadialGauge value={40} label="採用を強く推薦" sublabel="面接の結果" aria-label="Another script" />
        <RadialGauge value={65} showValue={false} aria-label="No text" />
      </Case>
      <Case title="Thin, thick, and another size">
        <RadialGauge value={64} thickness={3} aria-label="Thin" />
        <RadialGauge value={64} thickness={18} aria-label="Thick" />
        <RadialGauge value={64} className="size-10" thickness={14} showValue={false} aria-label="By a class" />
        <RadialGauge value={64} width={56} height={56} aria-label="By attributes" />
      </Case>
    </div>
  ),
}

export const Branded = {
  render: () => (
    <div
      className="flex flex-wrap items-center gap-6"
      style={
        {
          '--rfr-radial-gauge-size': '6.5rem',
          '--rfr-radial-gauge-size-lg': '9rem',
          '--rfr-radial-gauge-bg': 'hsl(var(--tertiary))',
          '--rfr-radial-gauge-success-bg': 'hsl(var(--tertiary))',
          '--rfr-radial-gauge-danger-bg': 'hsl(var(--foreground))',
          '--rfr-radial-gauge-track-bg': 'hsl(var(--tertiary) / 0.2)',
          '--rfr-radial-gauge-label-font-size': '28px',
          '--rfr-radial-gauge-label-font-size-lg': '40px',
          '--rfr-radial-gauge-label-font-weight': '300',
          '--rfr-radial-gauge-sublabel-fg': 'hsl(var(--foreground))',
        } as React.CSSProperties
      }
    >
      <RadialGauge value={42} aria-label="42 of 100" />
      <RadialGauge value={20} zones={zones} aria-label="20 of 100" />
      <RadialGauge value={85} size="lg" zones={zones} sublabel="Score" aria-label="85 of 100" />
    </div>
  ),
}
