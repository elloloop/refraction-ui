import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Horizontal alignment, named after Flutter's `TextAlign` values. */
export type MarkupTextAlign = 'start' | 'end' | 'left' | 'right' | 'center' | 'justify'

/**
 * Every custom property marked-up text reads. A brand sets any of them; each
 * falls back to the theme's tokens. Size and colour of the text itself are
 * those of the text around it.
 */
export const markupTextTokens: TokenContract = {
  name: 'markup-text',
  tokens: {
    'strong-fg': { variable: '--rfr-markup-text-strong-fg', fallback: 'inherit', description: 'Bold text' },
    'strong-font-weight': { variable: '--rfr-markup-text-strong-font-weight', fallback: '600', description: 'Weight of bold text' },
    link: { variable: '--rfr-markup-text-link', fallback: 'hsl(var(--primary-text,var(--primary)))', description: 'Links' },
    'link-hover': { variable: '--rfr-markup-text-link-hover', fallback: 'hsl(var(--primary-text,var(--primary)))', description: 'Links under the pointer' },
    'link-font-weight': { variable: '--rfr-markup-text-link-font-weight', fallback: 'inherit', description: 'Weight of links' },
    'code-bg': { variable: '--rfr-markup-text-code-bg', fallback: 'hsl(var(--foreground)/0.07)', description: 'Fill of code' },
    'code-fg': { variable: '--rfr-markup-text-code-fg', fallback: 'hsl(var(--foreground))', description: 'Code' },
    'code-radius': { variable: '--rfr-markup-text-code-radius', fallback: 'min(var(--radius),0.375em)', description: 'Corners of code' },
    'code-padding-x': { variable: '--rfr-markup-text-code-padding-x', fallback: '0.375em', description: 'Room left and right of code' },
    'code-padding-y': { variable: '--rfr-markup-text-code-padding-y', fallback: '0.125em', description: 'How far the fill of code reaches above and below its letters. It takes no room' },
    'code-font-family': { variable: '--rfr-markup-text-code-font-family', fallback: 'var(--font-mono,ui-monospace,monospace)', description: 'Typeface of code' },
    'code-font-size': { variable: '--rfr-markup-text-code-font-size', fallback: '0.875em', description: 'Size of code, in the size of the text around it' },
    'mention-bg': { variable: '--rfr-markup-text-mention-bg', fallback: 'hsl(var(--accent))', description: 'Fill of a mention' },
    'mention-bg-hover': { variable: '--rfr-markup-text-mention-bg-hover', fallback: 'color-mix(in srgb,hsl(var(--accent-foreground)) 10%,hsl(var(--accent)))', description: 'Fill of a mention under the pointer, when it is a button' },
    'mention-fg': { variable: '--rfr-markup-text-mention-fg', fallback: 'hsl(var(--accent-foreground))', description: 'Text of a mention' },
    'mention-fg-hover': { variable: '--rfr-markup-text-mention-fg-hover', fallback: 'hsl(var(--accent-foreground))', description: 'Text of a mention under the pointer, when it is a button' },
    'mention-radius': { variable: '--rfr-markup-text-mention-radius', fallback: 'min(var(--radius),0.375em)', description: 'Corners of a mention, and of the focus ring of a link' },
    'mention-padding-x': { variable: '--rfr-markup-text-mention-padding-x', fallback: '0.25em', description: 'Room left and right of a mention' },
    'mention-padding-y': { variable: '--rfr-markup-text-mention-padding-y', fallback: '0.0625em', description: 'How far the fill of a mention reaches above and below its letters. It takes no room' },
    'mention-font-weight': { variable: '--rfr-markup-text-mention-font-weight', fallback: '500', description: 'Weight of a mention' },
    ring: { variable: '--rfr-markup-text-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring of links and mentions' },
    'ring-width': { variable: '--rfr-markup-text-ring-width', fallback: '2px', description: 'Width of the focus ring' },
  },
}

// Close by: there are words right beside it.
const FOCUS_RING =
  'focus-visible:[outline:var(--rfr-markup-text-ring-width,2px)_solid_var(--rfr-markup-text-ring,hsl(var(--ring)))] focus-visible:[outline-offset:1px]'

/**
 * Root element. Long URLs and unbroken strings wrap instead of overflowing.
 * Alignment needs a block box, so any explicit `textAlign` also makes a `span`
 * root block-level (a no-op for `p` / `div`).
 */
export const markupTextVariants = cva({
  base: '[overflow-wrap:anywhere]',
  variants: {
    textAlign: {
      inherit: '',
      start: 'block text-start',
      end: 'block text-end',
      left: 'block text-left',
      right: 'block text-right',
      center: 'block text-center',
      justify: 'block text-justify',
    },
  },
  defaultVariants: {
    textAlign: 'inherit',
  },
})

/** A chat message keeps the lines it was typed in. */
export const markupTextMessageClass = 'whitespace-pre-wrap'

/** A `**bold**` run (Flutter `strongStyle`'s default). */
export const markupTextStrongClass =
  'text-[color:var(--rfr-markup-text-strong-fg,inherit)] [font-weight:var(--rfr-markup-text-strong-font-weight,600)]'

/** Inline `` `code` ``; sized relative to the surrounding text. */
export const markupTextCodeClass =
  'box-decoration-clone rounded-[var(--rfr-markup-text-code-radius,min(var(--radius),0.375em))] bg-[var(--rfr-markup-text-code-bg,hsl(var(--foreground)/0.07))] px-[var(--rfr-markup-text-code-padding-x,0.375em)] py-[var(--rfr-markup-text-code-padding-y,0.125em)] [font-family:var(--rfr-markup-text-code-font-family,var(--font-mono,ui-monospace,monospace))] text-[length:var(--rfr-markup-text-code-font-size,0.875em)] text-[color:var(--rfr-markup-text-code-fg,hsl(var(--foreground)))]'

/** Auto-linked URL: underlined so it is never identified by colour alone. */
export const markupTextLinkClass = [
  'rounded-[var(--rfr-markup-text-mention-radius,min(var(--radius),0.375em))] text-[color:var(--rfr-markup-text-link,hsl(var(--primary-text,var(--primary))))] [font-weight:var(--rfr-markup-text-link-font-weight,inherit)]',
  'underline decoration-current/40 underline-offset-[0.2em]',
  'hover:text-[color:var(--rfr-markup-text-link-hover,hsl(var(--primary-text,var(--primary))))] hover:decoration-2 hover:decoration-current',
  'transition-colors motion-reduce:transition-none',
  FOCUS_RING,
].join(' ')

/**
 * Mention chip. The `interactive` variant is the button form used when the
 * consumer handles mention clicks.
 */
export const markupTextMentionVariants = cva({
  base: 'inline box-decoration-clone rounded-[var(--rfr-markup-text-mention-radius,min(var(--radius),0.375em))] bg-[var(--rfr-markup-text-mention-bg,hsl(var(--accent)))] px-[var(--rfr-markup-text-mention-padding-x,0.25em)] py-[var(--rfr-markup-text-mention-padding-y,0.0625em)] [font-weight:var(--rfr-markup-text-mention-font-weight,500)] text-[color:var(--rfr-markup-text-mention-fg,hsl(var(--accent-foreground)))]',
  variants: {
    interactive: {
      true: [
        'cursor-pointer border-0 transition-colors motion-reduce:transition-none',
        'hover:bg-[var(--rfr-markup-text-mention-bg-hover,color-mix(in_srgb,hsl(var(--accent-foreground))_10%,hsl(var(--accent))))] hover:text-[color:var(--rfr-markup-text-mention-fg-hover,hsl(var(--accent-foreground)))]',
        FOCUS_RING,
      ].join(' '),
      false: '',
    },
  },
  defaultVariants: {
    interactive: 'false',
  },
})

/** Visually hidden text (e.g. the "opens in a new tab" hint). */
export const markupTextSrOnlyClass = 'sr-only'
