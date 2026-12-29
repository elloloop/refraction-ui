import * as React from 'react'
import { Waveform } from '@refraction-ui/react-waveform'
import type { Examples } from '../main'

const levels = (count: number) => Array.from({ length: count }, (_, i) => ((i * 37 + 11) % 100) / 100)

const column = (children: React.ReactNode, width = 320) => (
  <div style={{ width: width + 2, display: 'flex', flexDirection: 'column', gap: 16, border: '1px solid #888' }}>{children}</div>
)

const examples: Examples = {
  bars: () => column(<Waveform samples={levels(48)} paused />),
  line: () => column(<Waveform samples={levels(48)} variant="line" paused />),
  rings: () => column(<Waveform samples={levels(48)} variant="rings" height={160} paused />),
  quiet: () =>
    column(
      <>
        <Waveform samples={levels(48)} barCount={16} intensity={0.5} height={48} paused />
        <Waveform samples={levels(48)} amplitude={0.3} height={48} paused />
        <Waveform samples={[-1, -0.5, 0, 0.5, 1]} barCount={5} height={48} paused />
      </>,
    ),
  silent: () =>
    column(
      <>
        <Waveform samples={[0, 0, 0, 0]} height={48} paused />
        <Waveform samples={[0, 0, 0, 0]} variant="line" height={48} paused />
      </>,
    ),
  narrow: () => column(<Waveform samples={levels(48)} barCount={96} height={32} paused />, 120),
  'right-to-left': () => (
    <div dir="rtl" style={{ width: 322 }}>{column(<Waveform samples={[0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.8, 1]} barCount={8} paused />)}</div>
  ),
}

export default examples
