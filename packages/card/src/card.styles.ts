import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property a card reads. A brand sets any of them; each falls back to the theme's tokens. */
export const cardTokens: TokenContract = {
  name: 'card',
  tokens: {
    radius: { variable: '--rfr-card-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners' },
    'border-width': { variable: '--rfr-card-border-width', fallback: 'var(--border-width,1px)', description: 'Outline width' },
    bg: { variable: '--rfr-card-bg', fallback: 'hsl(var(--card))', description: 'Fill, default' },
    fg: { variable: '--rfr-card-fg', fallback: 'hsl(var(--card-foreground))', description: 'Text, default' },
    border: { variable: '--rfr-card-border', fallback: 'hsl(var(--border))', description: 'Outline, default and subtle' },
    shadow: { variable: '--rfr-card-shadow', fallback: 'var(--card-shadow,var(--shadow-sm))', description: 'Shadow, default' },
    'subtle-bg': { variable: '--rfr-card-subtle-bg', fallback: 'hsl(var(--surface-subtle,var(--muted)))', description: 'Fill, subtle' },
    'subtle-fg': { variable: '--rfr-card-subtle-fg', fallback: 'hsl(var(--card-foreground))', description: 'Text, subtle' },
    'subtle-shadow': { variable: '--rfr-card-subtle-shadow', fallback: 'none', description: 'Shadow, subtle' },
    'tertiary-bg': { variable: '--rfr-card-tertiary-bg', fallback: 'hsl(var(--tertiary-soft,var(--accent)))', description: 'Fill, tertiary' },
    'tertiary-fg': { variable: '--rfr-card-tertiary-fg', fallback: 'hsl(var(--tertiary-soft-foreground,var(--accent-foreground)))', description: 'Text, tertiary' },
    'tertiary-border': { variable: '--rfr-card-tertiary-border', fallback: 'transparent', description: 'Outline, tertiary' },
    'tertiary-shadow': { variable: '--rfr-card-tertiary-shadow', fallback: 'none', description: 'Shadow, tertiary' },
    'tertiary-description-fg': { variable: '--rfr-card-tertiary-description-fg', fallback: 'hsl(var(--tertiary-soft-foreground,var(--accent-foreground)))', description: 'Text of the description, tertiary' },
    'bg-hover': { variable: '--rfr-card-bg-hover', fallback: 'color-mix(in srgb,hsl(var(--foreground)) 4%,hsl(var(--card)))', description: 'Fill under the pointer, default, when the card is a link or a button' },
    'border-hover': { variable: '--rfr-card-border-hover', fallback: 'hsl(var(--foreground)/0.25)', description: 'Outline under the pointer, when the card is a link or a button' },
    'shadow-hover': { variable: '--rfr-card-shadow-hover', fallback: 'var(--shadow-md)', description: 'Shadow under the pointer, when the card is a link or a button' },
    ring: { variable: '--rfr-card-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring, when the card is a link or a button' },
    duration: { variable: '--rfr-card-duration', fallback: 'var(--transition-duration,150ms)', description: 'How long the change under the pointer takes' },
    padding: { variable: '--rfr-card-padding', fallback: 'var(--card-padding,1.5rem)', description: 'Room inside the card, its header, content and footer' },
    'padding-compact': { variable: '--rfr-card-padding-compact', fallback: 'calc(var(--card-padding,1.5rem)/1.5)', description: 'Room inside a compact card' },
    'header-gap': { variable: '--rfr-card-header-gap', fallback: '0.375rem', description: 'Room between title and description' },
    'title-font-size-sm': { variable: '--rfr-card-title-font-size-sm', fallback: 'var(--font-size-base,1rem)', description: 'Text size of the title, sm' },
    'title-font-size': { variable: '--rfr-card-title-font-size', fallback: 'var(--font-size-xl,1.25rem)', description: 'Text size of the title, default' },
    'title-font-size-lg': { variable: '--rfr-card-title-font-size-lg', fallback: 'var(--font-size-2xl,1.5rem)', description: 'Text size of the title, lg' },
    'title-font-weight': { variable: '--rfr-card-title-font-weight', fallback: 'var(--heading-weight,600)', description: 'Weight of the title' },
    'title-font-family': { variable: '--rfr-card-title-font-family', fallback: 'inherit', description: 'Typeface of the title' },
    'description-font-size': { variable: '--rfr-card-description-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the description' },
    'description-fg': { variable: '--rfr-card-description-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Text of the description, default and subtle' },
    'footer-gap': { variable: '--rfr-card-footer-gap', fallback: '0.5rem', description: 'Room between what stands in the footer' },
  },
}

/**
 * `[:where(&)]:` gives a class no specificity, so a consumer's `p-0`,
 * `border-0`, `shadow-none` or `flex` wins whatever the order in the
 * stylesheet. Those are what cards are most often asked to change.
 *
 * A card is a link or a button through `asChild`; only then does it answer to
 * the pointer.
 */
export const cardVariants = cva({
  base: [
    '[:where(&)]:block break-words rounded-[var(--rfr-card-radius,var(--card-radius,var(--radius)))] border-solid [:where(&)]:border-[length:var(--rfr-card-border-width,var(--border-width,1px))]',
    'focus-visible:[outline:2px_solid_var(--rfr-card-ring,hsl(var(--ring)))] focus-visible:[outline-offset:2px]',
    '[&:is(button)]:text-start motion-safe:[&:is(a,button)]:transition-[background-color,border-color,box-shadow] motion-safe:[&:is(a,button)]:duration-[var(--rfr-card-duration,var(--transition-duration,150ms))]',
    '[&:is(a,button)]:hover:border-[color:var(--rfr-card-border-hover,hsl(var(--foreground)/0.25))] [&:is(a,button)]:hover:[box-shadow:var(--rfr-card-shadow-hover,var(--shadow-md))]',
  ].join(' '),
  variants: {
    variant: {
      default:
        'bg-[var(--rfr-card-bg,hsl(var(--card)))] text-[color:var(--rfr-card-fg,hsl(var(--card-foreground)))] border-[color:var(--rfr-card-border,hsl(var(--border)))] [:where(&)]:[box-shadow:var(--rfr-card-shadow,var(--card-shadow,var(--shadow-sm)))] [&:is(a,button)]:hover:bg-[var(--rfr-card-bg-hover,color-mix(in_srgb,hsl(var(--foreground))_4%,hsl(var(--card))))]',
      // Lies flat on the page: less emphasis than the raised default.
      subtle:
        'bg-[var(--rfr-card-subtle-bg,hsl(var(--surface-subtle,var(--muted))))] text-[color:var(--rfr-card-subtle-fg,hsl(var(--card-foreground)))] border-[color:var(--rfr-card-border,hsl(var(--border)))] [:where(&)]:[box-shadow:var(--rfr-card-subtle-shadow,none)]',
      // Grey text turns muddy on a tint, so the description takes the tint's own ink.
      tertiary:
        'bg-[var(--rfr-card-tertiary-bg,hsl(var(--tertiary-soft,var(--accent))))] text-[color:var(--rfr-card-tertiary-fg,hsl(var(--tertiary-soft-foreground,var(--accent-foreground))))] border-[color:var(--rfr-card-tertiary-border,transparent)] [:where(&)]:[box-shadow:var(--rfr-card-tertiary-shadow,none)] [&_[data-slot=card-description]]:text-[color:var(--rfr-card-tertiary-description-fg,hsl(var(--tertiary-soft-foreground,var(--accent-foreground))))]',
    },
    padding: {
      none: '',
      default: '[:where(&)]:p-[var(--rfr-card-padding,var(--card-padding,1.5rem))]',
      compact: '[:where(&)]:p-[var(--rfr-card-padding-compact,calc(var(--card-padding,1.5rem)/1.5))]',
    },
  },
  defaultVariants: {
    variant: 'default',
    padding: 'none',
  },
})

export const cardHeaderVariants = cva({
  base: 'flex flex-col gap-[var(--rfr-card-header-gap,0.375rem)] [:where(&)]:p-[var(--rfr-card-padding,var(--card-padding,1.5rem))]',
})

export const cardTitleVariants = cva({
  base: '[font-family:var(--rfr-card-title-font-family,inherit)] [font-weight:var(--rfr-card-title-font-weight,var(--heading-weight,600))] leading-[var(--heading-line-height,1.2)] tracking-[var(--heading-letter-spacing,-0.02em)]',
  variants: {
    size: {
      sm: 'text-[length:var(--rfr-card-title-font-size-sm,var(--font-size-base,1rem))]',
      default: 'text-[length:var(--rfr-card-title-font-size,var(--font-size-xl,1.25rem))]',
      lg: 'text-[length:var(--rfr-card-title-font-size-lg,var(--font-size-2xl,1.5rem))]',
    },
  },
  defaultVariants: {
    size: 'default',
  },
})

export const cardDescriptionVariants = cva({
  base: 'text-[length:var(--rfr-card-description-font-size,var(--font-size-sm,0.875rem))] leading-[var(--line-height-normal,1.5)] text-[color:var(--rfr-card-description-fg,hsl(var(--muted-foreground)))]',
})

// The header above already leaves the room; a content or footer that comes first leaves its own.
export const cardContentVariants = cva({
  base: '[:where(&)]:px-[var(--rfr-card-padding,var(--card-padding,1.5rem))] [:where(&)]:pb-[var(--rfr-card-padding,var(--card-padding,1.5rem))] [:where(&:first-child)]:pt-[var(--rfr-card-padding,var(--card-padding,1.5rem))]',
})

// Buttons that do not fit side by side in a narrow card go on to the next line.
export const cardFooterVariants = cva({
  base: 'flex [:where(&)]:flex-wrap items-center gap-[var(--rfr-card-footer-gap,0.5rem)] [:where(&)]:px-[var(--rfr-card-padding,var(--card-padding,1.5rem))] [:where(&)]:pb-[var(--rfr-card-padding,var(--card-padding,1.5rem))] [:where(&:first-child)]:pt-[var(--rfr-card-padding,var(--card-padding,1.5rem))]',
})
