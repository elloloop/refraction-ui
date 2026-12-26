import type * as React from 'react'
import { Waveform } from '@refraction-ui/react-waveform'
import { WaveformExamples } from './examples'
import { speech } from './samples'

const meta = { title: 'Calls & Media/Waveform' }
export default meta

export const Basic = { render: () => <WaveformExamples section="basic" /> }

/** Every variant with many samples, with few, and from an intensity alone; then colors and sizes. */
export const Everything = {
  render: () => (
    <div className="space-y-6">
      {(['bars', 'line', 'rings'] as const).map((variant) => (
        <div key={variant} className="grid grid-cols-3 items-center gap-6">
          <Waveform samples={speech} variant={variant} paused />
          <Waveform samples={[0.2, 0.9, 0.5]} variant={variant} barCount={12} paused />
          <Waveform intensity={0.6} variant={variant} paused />
        </div>
      ))}
      <div className="grid grid-cols-3 items-center gap-6">
        <Waveform samples={speech} color="hsl(var(--muted-foreground))" height={24} paused />
        <Waveform samples={speech} color="hsl(var(--success))" amplitude={0.4} paused />
        <Waveform samples={speech} barCount={96} width={160} height={40} paused />
      </div>
    </div>
  ),
}

/** A brand's own look, from custom properties alone. */
export const Branded = {
  render: () => (
    <div
      className="max-w-lg"
      style={{
        '--rfr-waveform-fg': 'hsl(var(--category-4))',
        '--rfr-waveform-height': '3rem',
        '--rfr-waveform-bar-radius': '0px',
      } as React.CSSProperties}
    >
      <Waveform samples={speech} paused />
    </div>
  ),
}
