import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property a section head reads. A brand sets any of them; each falls back to the theme's tokens. */
export const sectionHeadTokens: TokenContract = {
  name: 'section-head',
  tokens: {
    width: { variable: '--rfr-section-head-width', fallback: '42rem', description: 'Widest a centred cluster gets' },
    'kicker-gap': { variable: '--rfr-section-head-kicker-gap', fallback: '0.5rem', description: 'Room between kicker and title' },
    'lede-gap': { variable: '--rfr-section-head-lede-gap', fallback: '0.75rem', description: 'Room between title and lede' },
    'kicker-fg': { variable: '--rfr-section-head-kicker-fg', fallback: 'hsl(var(--primary-text,var(--primary)))', description: 'Kicker' },
    'kicker-font-size': { variable: '--rfr-section-head-kicker-font-size', fallback: '0.6875rem', description: 'Text size of the kicker' },
    'kicker-font-weight': { variable: '--rfr-section-head-kicker-font-weight', fallback: '600', description: 'Weight of the kicker' },
    'kicker-letter-spacing': { variable: '--rfr-section-head-kicker-letter-spacing', fallback: '0.1em', description: 'Letter spacing of the kicker' },
    'title-fg': { variable: '--rfr-section-head-title-fg', fallback: 'hsl(var(--foreground))', description: 'Title' },
    'title-font-family': { variable: '--rfr-section-head-title-font-family', fallback: 'var(--font-heading,inherit)', description: 'Typeface of the title' },
    'title-font-size': { variable: '--rfr-section-head-title-font-size', fallback: 'var(--font-size-3xl,1.875rem)', description: 'Text size of the title' },
    'title-font-size-wide': { variable: '--rfr-section-head-title-font-size-wide', fallback: 'var(--rfr-section-head-title-font-size,var(--font-size-4xl,2.25rem))', description: 'Text size of the title from 640px on' },
    'title-font-weight': { variable: '--rfr-section-head-title-font-weight', fallback: 'var(--heading-weight,700)', description: 'Weight of the title' },
    'title-letter-spacing': { variable: '--rfr-section-head-title-letter-spacing', fallback: 'var(--heading-letter-spacing,-0.02em)', description: 'Letter spacing of the title' },
    'title-line-height': { variable: '--rfr-section-head-title-line-height', fallback: 'var(--heading-line-height,1.2)', description: 'Line height of the title' },
    'lede-fg': { variable: '--rfr-section-head-lede-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Lede' },
    'lede-font-size': { variable: '--rfr-section-head-lede-font-size', fallback: 'var(--font-size-base,1rem)', description: 'Text size of the lede' },
  },
}

/**
 * Container variant that controls the alignment of the whole cluster.
 * Center: auto-margins + text-center + constrained max-width for comfortable
 * line length. Left: no margin constraint, flush left.
 */
export const sectionHeadVariants = cva({
  base: 'flex min-w-0 flex-col',
  variants: {
    align: {
      // Centred lines of like length: no short last line under a long one.
      center: 'mx-auto text-center max-w-[var(--rfr-section-head-width,42rem)] [&>p]:text-balance',
      left: 'text-left',
    },
  },
  defaultVariants: {
    align: 'center',
  },
})

/** Small-caps eyebrow label above the title. */
export const sectionHeadKickerClass =
  'm-0 mb-[var(--rfr-section-head-kicker-gap,0.5rem)] break-words text-[length:var(--rfr-section-head-kicker-font-size,0.6875rem)] uppercase leading-4 tracking-[var(--rfr-section-head-kicker-letter-spacing,0.1em)] text-[color:var(--rfr-section-head-kicker-fg,hsl(var(--primary-text,var(--primary))))] [font-weight:var(--rfr-section-head-kicker-font-weight,600)]'

/** Primary h2 heading. */
export const sectionHeadTitleClass =
  'm-0 text-balance break-words text-[length:var(--rfr-section-head-title-font-size,var(--font-size-3xl,1.875rem))] sm:text-[length:var(--rfr-section-head-title-font-size-wide,var(--rfr-section-head-title-font-size,var(--font-size-4xl,2.25rem)))] leading-[var(--rfr-section-head-title-line-height,var(--heading-line-height,1.2))] tracking-[var(--rfr-section-head-title-letter-spacing,var(--heading-letter-spacing,-0.02em))] text-[color:var(--rfr-section-head-title-fg,hsl(var(--foreground)))] [font-family:var(--rfr-section-head-title-font-family,var(--font-heading,inherit))] [font-weight:var(--rfr-section-head-title-font-weight,var(--heading-weight,700))]'

/** Optional lede paragraph below the title. */
export const sectionHeadLedeClass =
  'm-0 mt-[var(--rfr-section-head-lede-gap,0.75rem)] break-words text-pretty text-[length:var(--rfr-section-head-lede-font-size,var(--font-size-base,1rem))] leading-relaxed text-[color:var(--rfr-section-head-lede-fg,hsl(var(--muted-foreground)))]'
