import * as React from 'react'
import { LiveDot } from '@refraction-ui/react-live-dot'
import type { Examples } from '../main'

const column = 'flex w-80 max-w-full flex-col items-start gap-4'
const line = 'flex items-center gap-3'

const colors = ['success', 'primary', 'destructive', 'warning', 'info', 'pending', 'neutral', 'muted'] as const
const sizes = [['xs', 'Extra small'], ['sm', 'Small'], ['md', 'Medium'], ['lg', 'Large'], [1.5, 'Of my own']] as const

const examples: Examples = {
  colors: () => (
    <div className={column}>
      {colors.map((color) => (
        <div key={color} className={line}>
          <LiveDot color={color} />
          <span>{color}</span>
        </div>
      ))}
    </div>
  ),
  sizes: () => (
    <div className={column}>
      {sizes.map(([size, words]) => (
        <div key={words} className={line}>
          <LiveDot size={size} />
          <span>{words}</span>
        </div>
      ))}
    </div>
  ),
  still: () => (
    <div className={column}>
      {sizes.map(([size, words]) => (
        <div key={words} className={line}>
          <LiveDot size={size} live={false} color="destructive" />
          <span>{words}</span>
        </div>
      ))}
    </div>
  ),
  alone: () => (
    <div className="flex items-center gap-6">
      <LiveDot color="destructive" label="Recording" />
      <LiveDot label="Online" size="lg" />
      <LiveDot color="muted" live={false} label="Offline" size="lg" />
    </div>
  ),
  rtl: () => (
    <div className={column} dir="rtl">
      <div className={line}>
        <LiveDot color="destructive" />
        <span>Recording</span>
      </div>
      <div className={line}>
        <LiveDot live={false} color="muted" />
        <span>Offline</span>
      </div>
    </div>
  ),
}
export default examples
