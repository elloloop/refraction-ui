import * as React from 'react'
import { LevelBars, LiveLevelBars } from '@refraction-ui/react-level-bars'
import type { Examples } from '../main'

const column = 'flex w-80 max-w-full flex-col items-start gap-4'
const line = 'flex items-center gap-3'

const levels = [0.1, 0.3, 0.55, 0.8, 1, 0.7, 0.45, 0.9, 0.6, 0.35, 0.2, 0.05]
const flat = Array<number>(15).fill(1)
const colors = ['primary', 'foreground', 'success', 'destructive', 'warning', 'info', 'pending', 'neutral', 'muted'] as const

const examples: Examples = {
  given: () => (
    <div className={column}>
      <LevelBars levels={levels} label="Recording level" />
      <LevelBars levels={flat} />
      <LevelBars levels={flat} taper />
      <LevelBars levels={levels} taper />
    </div>
  ),
  colors: () => (
    <div className={column}>
      {colors.map((color) => (
        <div key={color} className={line}>
          <LevelBars levels={levels} color={color} />
          <span>{color}</span>
        </div>
      ))}
    </div>
  ),
  sizes: () => (
    <div className={column}>
      <LevelBars levels={levels} height={12} barWidth={2} gap={1} />
      <LevelBars levels={levels} height={48} barWidth={6} gap={3} />
      <LevelBars levels={levels} height={96} barWidth={12} gap={8} />
      <LevelBars levels={levels} gap={0} />
    </div>
  ),
  edges: () => (
    <div className={column}>
      <div className={line}>
        <LevelBars levels={[2, -1, Number.NaN, 0.02, 0, 0.5]} label="Odd readings" />
        <span>Odd readings</span>
      </div>
      <div className={line}>
        <LevelBars levels={[0, 0, 0, 0]} />
        <span>Silent</span>
      </div>
      <div className={line}>
        <LevelBars levels={[]} />
        <span>Empty</span>
      </div>
    </div>
  ),
  live: () => (
    <div className={column}>
      <LiveLevelBars level={0.6} label="Microphone level" />
      <LiveLevelBars level={0} />
      <LiveLevelBars level={1} bars={32} height={40} color="destructive" />
    </div>
  ),
  'live-first': () => (
    <div className={column}>
      <LiveLevelBars level={0.8} interval={60000} label="Microphone level" />
      <LiveLevelBars level={0.8} interval={60000} bars={6} barWidth={8} gap={4} />
    </div>
  ),
  rtl: () => (
    <div className={column} dir="rtl">
      <div className={line}>
        <LevelBars levels={levels} />
        <span>Recording level</span>
      </div>
      <LiveLevelBars level={0.8} interval={60000} />
    </div>
  ),
}
export default examples
