import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'
import type { CalloutVariant } from './callout.js'

/** Every custom property a callout reads. A brand sets any of them; each falls back to the theme's tokens. */
export const calloutTokens: TokenContract = {
  name: 'callout',
  tokens: {
    bg: { variable: '--rfr-callout-bg', fallback: 'hsl(var(--muted)/0.5)', description: 'Fill' },
    fg: { variable: '--rfr-callout-fg', fallback: 'hsl(var(--foreground))', description: 'Icon, title and plain text' },
    border: { variable: '--rfr-callout-border', fallback: 'hsl(var(--border))', description: 'Outline' },
    'destructive-bg': { variable: '--rfr-callout-destructive-bg', fallback: 'hsl(var(--destructive-text,var(--destructive))/0.08)', description: 'Fill, destructive' },
    'destructive-fg': { variable: '--rfr-callout-destructive-fg', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Icon, title and plain text, destructive' },
    'destructive-border': { variable: '--rfr-callout-destructive-border', fallback: 'hsl(var(--destructive-text,var(--destructive))/0.25)', description: 'Outline, destructive' },
    'success-bg': { variable: '--rfr-callout-success-bg', fallback: 'hsl(var(--success)/0.08)', description: 'Fill, success' },
    'success-fg': { variable: '--rfr-callout-success-fg', fallback: 'hsl(var(--success-text,var(--success)))', description: 'Icon, title and plain text, success' },
    'success-border': { variable: '--rfr-callout-success-border', fallback: 'hsl(var(--success)/0.25)', description: 'Outline, success' },
    'warning-bg': { variable: '--rfr-callout-warning-bg', fallback: 'hsl(var(--warning)/0.08)', description: 'Fill, warning' },
    'warning-fg': { variable: '--rfr-callout-warning-fg', fallback: 'hsl(var(--warning-text,var(--warning)))', description: 'Icon, title and plain text, warning' },
    'warning-border': { variable: '--rfr-callout-warning-border', fallback: 'hsl(var(--warning)/0.25)', description: 'Outline, warning' },
    'info-bg': { variable: '--rfr-callout-info-bg', fallback: 'hsl(var(--info)/0.08)', description: 'Fill, info' },
    'info-fg': { variable: '--rfr-callout-info-fg', fallback: 'hsl(var(--info-text,var(--info)))', description: 'Icon, title and plain text, info' },
    'info-border': { variable: '--rfr-callout-info-border', fallback: 'hsl(var(--info)/0.25)', description: 'Outline, info' },
    'border-width': { variable: '--rfr-callout-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of the outline' },
    radius: { variable: '--rfr-callout-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners' },
    shadow: { variable: '--rfr-callout-shadow', fallback: 'none', description: 'Shadow' },
    'padding-x': { variable: '--rfr-callout-padding-x', fallback: '1rem', description: 'Room left and right' },
    'padding-y': { variable: '--rfr-callout-padding-y', fallback: '0.875rem', description: 'Room above and below' },
    gap: { variable: '--rfr-callout-gap', fallback: '0.75rem', description: 'Room between the icon, the text and the action' },
    'icon-size': { variable: '--rfr-callout-icon-size', fallback: '1.125rem', description: "Size of the variant's own icon, and of one given in its place" },
    'font-size': { variable: '--rfr-callout-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the title and the text' },
    'title-font-weight': { variable: '--rfr-callout-title-font-weight', fallback: '600', description: 'Text weight of the title' },
    'title-gap': { variable: '--rfr-callout-title-gap', fallback: '0.125rem', description: 'Room between the title and the text under it' },
    'description-fg': { variable: '--rfr-callout-description-fg', fallback: 'hsl(var(--foreground)/0.8)', description: 'The text under the title' },
  },
}

/** With an action in it, the callout lets that action go below the text, and centres a single line of text beside it.
 * The icon stays on the first line of a text that has a title and a description. */
export const calloutVariants = cva({
  base: 'relative flex w-full [overflow-wrap:anywhere] has-[[data-slot=callout-action]]:flex-wrap has-[[data-slot=callout-action]]:items-center gap-[var(--rfr-callout-gap,0.75rem)] rounded-[var(--rfr-callout-radius,var(--card-radius,var(--radius)))] border-solid border-[length:var(--rfr-callout-border-width,max(1px,var(--border-width,1px)))] px-[var(--rfr-callout-padding-x,1rem)] py-[var(--rfr-callout-padding-y,0.875rem)] text-[length:var(--rfr-callout-font-size,var(--font-size-sm,0.875rem))] leading-normal [box-shadow:var(--rfr-callout-shadow,none)]',
  variants: {
    variant: {
      default:
        'border-[color:var(--rfr-callout-border,hsl(var(--border)))] bg-[var(--rfr-callout-bg,hsl(var(--muted)/0.5))] text-[color:var(--rfr-callout-fg,hsl(var(--foreground)))]',
      destructive:
        'border-[color:var(--rfr-callout-destructive-border,hsl(var(--destructive-text,var(--destructive))/0.25))] bg-[var(--rfr-callout-destructive-bg,hsl(var(--destructive-text,var(--destructive))/0.08))] text-[color:var(--rfr-callout-destructive-fg,hsl(var(--destructive-text,var(--destructive))))]',
      success:
        'border-[color:var(--rfr-callout-success-border,hsl(var(--success)/0.25))] bg-[var(--rfr-callout-success-bg,hsl(var(--success)/0.08))] text-[color:var(--rfr-callout-success-fg,hsl(var(--success-text,var(--success))))]',
      warning:
        'border-[color:var(--rfr-callout-warning-border,hsl(var(--warning)/0.25))] bg-[var(--rfr-callout-warning-bg,hsl(var(--warning)/0.08))] text-[color:var(--rfr-callout-warning-fg,hsl(var(--warning-text,var(--warning))))]',
      info:
        'border-[color:var(--rfr-callout-info-border,hsl(var(--info)/0.25))] bg-[var(--rfr-callout-info-bg,hsl(var(--info)/0.08))] text-[color:var(--rfr-callout-info-fg,hsl(var(--info-text,var(--info))))]',
    },
  },
  defaultVariants: {
    variant: 'default',
  },
})

/** The icon's box is one line of text high, so an icon of any size is centred on the first line. */
export const calloutIconVariants = cva({
  base: 'flex h-[1lh] shrink-0 items-center [&:has(~[data-slot=callout-action]):has(~*_[data-slot=callout-title]):has(~*_[data-slot=callout-description])]:self-start',
})

/**
 * The shape that tells each status from the others without color, as the path
 * of an outline in a box of 24 by 24. A default callout has no status, so no icon.
 */
export const calloutIconPaths: Partial<Record<CalloutVariant, string>> = {
  destructive: 'M22 12a10 10 0 1 1-20 0a10 10 0 1 1 20 0ZM15 9l-6 6M9 9l6 6',
  success: 'M22 12a10 10 0 1 1-20 0a10 10 0 1 1 20 0ZM8 12.5l2.75 2.75L16 9.5',
  warning: 'M10.27 4 2.27 17.99a2 2 0 0 0 1.73 3h16a2 2 0 0 0 1.73-3L13.73 4a2 2 0 0 0-3.46 0ZM12 9v4M12 17h.01',
  info: 'M22 12a10 10 0 1 1-20 0a10 10 0 1 1 20 0ZM12 16v-4M12 8h.01',
}

/** The icon a callout draws by itself. It makes way for an icon placed beside it. */
export const calloutStatusIconVariants = cva({
  base: 'flex h-[1lh] shrink-0 items-center [&>svg]:size-[var(--rfr-callout-icon-size,1.125rem)] [&:has(~[data-slot=callout-action]):has(~*_[data-slot=callout-title]):has(~*_[data-slot=callout-description])]:self-start [&:has(~[data-slot=callout-icon])]:hidden',
})

/**
 * Title and text beside the icon. It shrinks, and wraps a word longer than its
 * line. Beside an action it asks for the room it needs to be read: where that
 * is not left, the action goes below.
 */
export const calloutContentVariants = cva({
  base: 'min-w-0 flex-1 break-words [&:has(~[data-slot=callout-action])]:basis-[min(12rem,60%)]',
})

export const calloutTitleVariants = cva({
  base: 'mb-[var(--rfr-callout-title-gap,0.125rem)] [font-weight:var(--rfr-callout-title-font-weight,600)] last:mb-0',
})

export const calloutDescriptionVariants = cva({
  base: 'text-[color:var(--rfr-callout-description-fg,hsl(var(--foreground)/0.8))]',
})

/** Buttons or a link at the end of the callout, on its row or below the text. */
export const calloutActionVariants = cva({
  base: 'ms-auto flex flex-wrap items-center justify-end gap-2 [overflow-wrap:normal]',
})
