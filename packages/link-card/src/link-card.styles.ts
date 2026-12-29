import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property a link card reads. A brand sets any of them; each falls back to the theme's tokens. */
export const linkCardTokens: TokenContract = {
  name: 'link-card',
  tokens: {
    radius: { variable: '--rfr-link-card-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners' },
    'border-width': { variable: '--rfr-link-card-border-width', fallback: 'var(--border-width,1px)', description: 'Outline width' },
    border: { variable: '--rfr-link-card-border', fallback: 'hsl(var(--border))', description: 'Outline' },
    'border-hover': { variable: '--rfr-link-card-border-hover', fallback: 'hsl(var(--foreground)/0.25)', description: 'Outline under the pointer' },
    bg: { variable: '--rfr-link-card-bg', fallback: 'hsl(var(--card))', description: 'Fill' },
    'bg-hover': { variable: '--rfr-link-card-bg-hover', fallback: 'color-mix(in srgb,hsl(var(--foreground)) 4%,hsl(var(--card)))', description: 'Fill under the pointer' },
    fg: { variable: '--rfr-link-card-fg', fallback: 'hsl(var(--card-foreground))', description: 'Text' },
    shadow: { variable: '--rfr-link-card-shadow', fallback: 'var(--card-shadow,var(--shadow-sm))', description: 'Shadow' },
    'shadow-hover': { variable: '--rfr-link-card-shadow-hover', fallback: 'var(--shadow-md)', description: 'Shadow under the pointer' },
    ring: { variable: '--rfr-link-card-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring' },
    padding: { variable: '--rfr-link-card-padding', fallback: 'var(--card-padding,1.5rem)', description: 'Room inside' },
    duration: { variable: '--rfr-link-card-duration', fallback: 'var(--transition-duration,150ms)', description: 'How long the change under the pointer takes' },
    'disabled-opacity': { variable: '--rfr-link-card-disabled-opacity', fallback: 'var(--disabled-opacity,0.5)', description: 'How much of a disabled card shows' },
    gap: { variable: '--rfr-link-card-gap', fallback: '0.75rem', description: 'Room between the icon and the words' },
    'icon-fg': { variable: '--rfr-link-card-icon-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Icon' },
    'icon-size': { variable: '--rfr-link-card-icon-size', fallback: '1.25rem', description: 'Height and width of the icon' },
    'title-font-size': { variable: '--rfr-link-card-title-font-size', fallback: 'var(--font-size-base,1rem)', description: 'Text size of the title' },
    'title-font-weight': { variable: '--rfr-link-card-title-font-weight', fallback: 'var(--heading-weight,600)', description: 'Weight of the title' },
    'description-gap': { variable: '--rfr-link-card-description-gap', fallback: '0.25rem', description: 'Room above the description' },
    'description-fg': { variable: '--rfr-link-card-description-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Description' },
    'description-font-size': { variable: '--rfr-link-card-description-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the description' },
    'url-gap': { variable: '--rfr-link-card-url-gap', fallback: '0.5rem', description: 'Room above the address' },
    'url-fg': { variable: '--rfr-link-card-url-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Address' },
    'url-font-size': { variable: '--rfr-link-card-url-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the address' },
  },
}

/**
 * The look of Card, on a link.
 *
 * `[:where(&)]:` gives a class no specificity, so any class a consumer adds
 * wins, whatever the order in the stylesheet. That goes for the state under the
 * pointer too: a card in a consumer's own fill keeps it there.
 */
export const linkCardVariants = cva({
  base: [
    '[:where(&)]:block break-words border-solid [:where(&)]:no-underline',
    '[:where(&)]:rounded-[var(--rfr-link-card-radius,var(--card-radius,var(--radius)))]',
    '[:where(&)]:border-[length:var(--rfr-link-card-border-width,var(--border-width,1px))]',
    '[:where(&)]:border-[color:var(--rfr-link-card-border,hsl(var(--border)))]',
    '[:where(&)]:bg-[var(--rfr-link-card-bg,hsl(var(--card)))]',
    '[:where(&)]:text-[color:var(--rfr-link-card-fg,hsl(var(--card-foreground)))]',
    '[:where(&)]:[box-shadow:var(--rfr-link-card-shadow,var(--card-shadow,var(--shadow-sm)))]',
    '[:where(&)]:p-[var(--rfr-link-card-padding,var(--card-padding,1.5rem))]',
    '[@media(hover:hover)]:[:where(&:hover:not([aria-disabled=true]))]:border-[color:var(--rfr-link-card-border-hover,hsl(var(--foreground)/0.25))]',
    '[@media(hover:hover)]:[:where(&:hover:not([aria-disabled=true]))]:bg-[var(--rfr-link-card-bg-hover,color-mix(in_srgb,hsl(var(--foreground))_4%,hsl(var(--card))))]',
    '[@media(hover:hover)]:[:where(&:hover:not([aria-disabled=true]))]:[box-shadow:var(--rfr-link-card-shadow-hover,var(--shadow-md))]',
    'focus-visible:[outline:2px_solid_var(--rfr-link-card-ring,hsl(var(--ring)))] focus-visible:[outline-offset:2px]',
    'motion-safe:[:where(&)]:transition-[background-color,border-color,box-shadow] motion-safe:[:where(&)]:duration-[var(--rfr-link-card-duration,var(--transition-duration,150ms))]',
  ].join(' '),
  variants: {
    disabled: {
      true: 'cursor-not-allowed opacity-[var(--rfr-link-card-disabled-opacity,var(--disabled-opacity,0.5))]',
      false: '',
    },
  },
  defaultVariants: {
    disabled: 'false',
  },
})

/** The icon beside the words. */
export const linkCardContentClass = 'flex items-start gap-[var(--rfr-link-card-gap,0.75rem)]'

export const linkCardIconClass =
  'flex size-[var(--rfr-link-card-icon-size,1.25rem)] shrink-0 items-center justify-center text-[color:var(--rfr-link-card-icon-fg,hsl(var(--muted-foreground)))] [&>svg]:size-full'

/** The title, the description and the address, below each other. */
export const linkCardTextClass = 'flex min-w-0 flex-1 flex-col'

export const linkCardTitleClass =
  'text-[length:var(--rfr-link-card-title-font-size,var(--font-size-base,1rem))] [font-weight:var(--rfr-link-card-title-font-weight,var(--heading-weight,600))] leading-[var(--heading-line-height,1.2)] tracking-[var(--heading-letter-spacing,-0.02em)]'

export const linkCardDescriptionClass =
  'text-[length:var(--rfr-link-card-description-font-size,var(--font-size-sm,0.875rem))] leading-[var(--line-height-normal,1.5)] text-[color:var(--rfr-link-card-description-fg,hsl(var(--muted-foreground)))] [&:not(:first-child)]:mt-[var(--rfr-link-card-description-gap,0.25rem)]'

/** One line, cut off where it does not fit. */
export const linkCardUrlClass =
  'flex min-w-0 items-center gap-1 text-[length:var(--rfr-link-card-url-font-size,var(--font-size-xs,0.75rem))] leading-[var(--line-height-normal,1.5)] text-[color:var(--rfr-link-card-url-fg,hsl(var(--muted-foreground)))] [&:not(:first-child)]:mt-[var(--rfr-link-card-url-gap,0.5rem)]'

export const linkCardUrlIconClass = 'size-[1em] shrink-0'

export const linkCardUrlTextClass = 'min-w-0 truncate'
