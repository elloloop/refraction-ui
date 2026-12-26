import type * as React from 'react'
import { LevelBars, type LevelBarsColor } from '@refraction-ui/react-level-bars'
import { LevelBarsExamples } from './examples'

const meta = { title: 'Calls & Media/LevelBars' }
export default meta

export const Basic = { render: () => <LevelBarsExamples section="basic" /> }
export const Tapered = { render: () => <LevelBarsExamples section="taper" /> }
export const Colors = { render: () => <LevelBarsExamples section="colors" /> }
export const Live = { render: () => <LevelBarsExamples section="live" /> }
export const MicrophoneCheck = {
  render: () => <LevelBarsExamples section="microphone" />,
}

const levels = [0.18, 0.42, 0.66, 0.92, 0.74, 0.5, 0.86, 0.61, 0.35, 0.22, 0.48, 0.3]
const colors: LevelBarsColor[] = ['primary', 'foreground', 'success', 'destructive', 'warning', 'info', 'pending', 'neutral', 'muted']

/** Every color; then full rows and other sizes, tapered and not. */
export const Everything = {
  render: () => (
    <div className="space-y-6">
      <div className="flex flex-wrap items-center gap-6">
        {colors.map((color) => (
          <span key={color} className="inline-flex items-center gap-2 text-sm text-muted-foreground">
            <LevelBars levels={levels.slice(0, 8)} color={color} />
            {color}
          </span>
        ))}
      </div>
      <div className="flex flex-wrap items-center gap-8">
        <LevelBars levels={levels.map(() => 1)} />
        <LevelBars levels={levels.map(() => 1)} taper />
        <LevelBars levels={levels} height={16} barWidth={2} gap={1} />
        <LevelBars levels={levels} height={64} barWidth={8} gap={4} taper />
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
        '--rfr-level-bars-bg': 'hsl(var(--category-2))',
        '--rfr-level-bars-radius': '0px',
      } as React.CSSProperties}
    >
      <LevelBars levels={levels} height={48} barWidth={6} gap={6} />
    </div>
  ),
}
