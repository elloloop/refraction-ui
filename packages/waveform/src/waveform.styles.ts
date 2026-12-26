import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property a waveform reads. A brand sets any of them; each falls back to the theme's tokens. */
export const waveformTokens: TokenContract = {
  name: 'waveform',
  tokens: {
    fg: { variable: '--rfr-waveform-fg', fallback: 'var(--accent-2,hsl(var(--primary)))', description: 'Bars, line or rings, unless `color` sets them' },
    height: { variable: '--rfr-waveform-height', fallback: '80px', description: 'Height, unless `height` sets it' },
    'bar-radius': { variable: '--rfr-waveform-bar-radius', fallback: '9999px', description: 'Ends of the bars' },
  },
}

export const waveformVariants = cva({
  base: 'relative block overflow-hidden',
  variants: {
    variant: {
      bars: '',
      line: '',
      rings: '',
    },
  },
  defaultVariants: {
    variant: 'bars',
  },
})

/**
 * A canvas cannot read CSS, so its own classes hold what it is painted with and
 * `readWaveformPaint` reads that back: `color`, where any CSS colour works, and
 * the bars' corners in `text-indent`, which a canvas has no other use for and
 * which the browser computes in pixels. The one-millisecond transition tells
 * the painter when a theme change has given the canvas another colour.
 */
export const waveformCanvasVariants = cva({
  base: 'block h-full w-full text-[color:var(--waveform-color,var(--rfr-waveform-fg,var(--accent-2,hsl(var(--primary)))))] [text-indent:var(--rfr-waveform-bar-radius,9999px)] [transition:color_1ms]',
})
