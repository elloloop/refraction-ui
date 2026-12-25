import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property the watermark reads. A brand sets any of them; each falls back to the theme's tokens. */
export const contentProtectionTokens: TokenContract = {
  name: 'content-protection',
  tokens: {
    'watermark-fg': { variable: '--rfr-content-protection-watermark-fg', fallback: 'hsl(var(--foreground))', description: 'Color of the watermark, before its opacity' },
    'watermark-opacity': { variable: '--rfr-content-protection-watermark-opacity', fallback: '0.08', description: 'Opacity of the watermark. Text below it has to stay readable' },
    'watermark-font-size': { variable: '--rfr-content-protection-watermark-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the watermark. The room between the words grows with it' },
    'watermark-font-weight': { variable: '--rfr-content-protection-watermark-font-weight', fallback: '600', description: 'Text weight of the watermark' },
  },
}

/** Its own stacking context: the watermark lies over the content, and never over the page's own bars and menus. */
export const contentProtectionVariants = cva({
  base: 'relative isolate',
  variants: {
    selectable: {
      true: '',
      false: 'select-none',
    },
  },
  defaultVariants: {
    selectable: 'false',
  },
})

/** The layer over the content. An `svg` in it fills it with the text. */
export const watermarkVariants = cva({
  base: 'pointer-events-none absolute inset-0 z-50 select-none overflow-hidden rounded-[inherit] text-[color:var(--rfr-content-protection-watermark-fg,hsl(var(--foreground)))] text-[length:var(--rfr-content-protection-watermark-font-size,var(--font-size-sm,0.875rem))] [font-weight:var(--rfr-content-protection-watermark-font-weight,600)] opacity-[var(--rfr-content-protection-watermark-opacity,0.08)]',
})
