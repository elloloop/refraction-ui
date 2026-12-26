import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property the protection reads. A brand sets any of them; each falls back to the theme's tokens. */
export const contentProtectionTokens: TokenContract = {
  name: 'content-protection',
  tokens: {
    'watermark-fg': { variable: '--rfr-content-protection-watermark-fg', fallback: 'hsl(var(--foreground))', description: 'Color of the watermark, before its opacity' },
    'watermark-opacity': { variable: '--rfr-content-protection-watermark-opacity', fallback: '0.08', description: 'Opacity of the watermark. Text below it has to stay readable' },
    'watermark-font-size': { variable: '--rfr-content-protection-watermark-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the watermark. The room between the words grows with it' },
    'watermark-font-weight': { variable: '--rfr-content-protection-watermark-font-weight', fallback: '600', description: 'Text weight of the watermark' },
    'scrim-bg': { variable: '--rfr-content-protection-scrim-bg', fallback: 'hsl(var(--background)/0.6)', description: 'What lies between locked content and the overlay, so that the overlay can be read' },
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

/** Holds content that can be locked, and the overlay above it. It is as large as the larger of the two. */
export const contentProtectionAreaVariants = cva({
  base: '',
  variants: {
    locked: {
      // The blur would run out over whatever is beside the content.
      true: 'grid min-w-0 grid-cols-[minmax(0,1fr)] overflow-hidden rounded-[inherit]',
      false: 'contents',
    },
  },
  defaultVariants: {
    locked: 'false',
  },
})

/** The content that can be locked. The blur is a style of its own. */
export const contentProtectionContentVariants = cva({
  base: '',
  variants: {
    locked: {
      true: 'min-w-0 [grid-area:1/1]',
      false: 'contents',
    },
    absorbing: {
      true: 'pointer-events-none',
      false: '',
    },
  },
  defaultVariants: {
    locked: 'false',
    absorbing: 'false',
  },
})

/** Between locked content and the overlay. */
export const contentProtectionScrimClass =
  'pointer-events-none absolute inset-0 z-40 rounded-[inherit] bg-[var(--rfr-content-protection-scrim-bg,hsl(var(--background)/0.6))]'

/** What stands in the middle of locked content, above its watermark. */
export const contentProtectionOverlayClass = 'relative z-[60] max-w-full place-self-center [grid-area:1/1]'

/** The layer over the content. An `svg` in it fills it with the text. */
export const watermarkVariants = cva({
  base: 'pointer-events-none absolute inset-0 z-50 select-none overflow-hidden rounded-[inherit] text-[color:var(--rfr-content-protection-watermark-fg,hsl(var(--foreground)))] text-[length:var(--rfr-content-protection-watermark-font-size,var(--font-size-sm,0.875rem))] [font-weight:var(--rfr-content-protection-watermark-font-weight,600)] opacity-[var(--rfr-content-protection-watermark-opacity,0.08)]',
})
