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
    '[@media(hover:hover)]:[:where(&:hover)]:border-[color:var(--rfr-link-card-border-hover,hsl(var(--foreground)/0.25))]',
    '[@media(hover:hover)]:[:where(&:hover)]:bg-[var(--rfr-link-card-bg-hover,color-mix(in_srgb,hsl(var(--foreground))_4%,hsl(var(--card))))]',
    '[@media(hover:hover)]:[:where(&:hover)]:[box-shadow:var(--rfr-link-card-shadow-hover,var(--shadow-md))]',
    'focus-visible:[outline:2px_solid_var(--rfr-link-card-ring,hsl(var(--ring)))] focus-visible:[outline-offset:2px]',
    'motion-safe:[:where(&)]:transition-[background-color,border-color,box-shadow] motion-safe:[:where(&)]:duration-[var(--rfr-link-card-duration,var(--transition-duration,150ms))]',
  ].join(' '),
})
