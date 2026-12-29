import { badgeVariants } from '@refraction-ui/badge'
import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property a social auth button reads on top of Button's own
 * (`--rfr-button-*`: fill, outline, corners, height and type). The badge
 * follows Badge until a brand sets it here.
 */
export const socialAuthButtonTokens: TokenContract = {
  name: 'social-auth-button',
  tokens: {
    'icon-size': { variable: '--rfr-social-auth-button-icon-size', fallback: '1.125rem', description: 'Brand mark, and the spinner that takes its place' },
    gap: { variable: '--rfr-social-auth-button-gap', fallback: 'var(--rfr-button-gap,0.5rem)', description: 'Room between mark and label' },
    'row-gap': { variable: '--rfr-social-auth-button-row-gap', fallback: '0.75rem', description: 'Room between the buttons of a row' },
    'row-min-width': { variable: '--rfr-social-auth-button-row-min-width', fallback: '14.625rem', description: 'Smallest width of a button in a row of two. Where two do not fit, each has a line of its own' },
    'badge-bg': { variable: '--rfr-social-auth-button-badge-bg', fallback: 'var(--rfr-badge-bg,hsl(var(--primary)))', description: '"Last used", fill' },
    'badge-fg': { variable: '--rfr-social-auth-button-badge-fg', fallback: 'var(--rfr-badge-fg,hsl(var(--primary-foreground)))', description: '"Last used", text' },
    'badge-radius': { variable: '--rfr-social-auth-button-badge-radius', fallback: 'var(--rfr-badge-radius,var(--badge-radius,9999px))', description: '"Last used", corners' },
    'badge-font-size': { variable: '--rfr-social-auth-button-badge-font-size', fallback: '0.6875rem', description: '"Last used", text size' },
    'badge-font-weight': { variable: '--rfr-social-auth-button-badge-font-weight', fallback: 'var(--rfr-badge-font-weight,500)', description: '"Last used", weight of the text' },
  },
}

/**
 * Wrapper around an individual social auth button (positions the lastUsed
 * badge). It is as high as its button: in a line of text a small button would
 * sit on the baseline and leave room below.
 */
export const socialAuthButtonVariants = cva({
  base: 'relative flex',
})

/**
 * Layered on Button's classes. The spinner is as large as the mark it stands in
 * for, so the label stays where it is while the button loads. Where a class
 * sets the same thing as one of Button's, it uses the same utility: Tailwind
 * orders those by name, and `--rfr-social-auth-button` comes after
 * `--rfr-button`.
 */
export const socialAuthControlClass =
  'w-full justify-center gap-[var(--rfr-social-auth-button-gap,var(--rfr-button-gap,0.5rem))] [&_svg]:h-[var(--rfr-social-auth-button-icon-size,1.125rem)] [&_svg]:w-[var(--rfr-social-auth-button-icon-size,1.125rem)]'

/**
 * Responsive grid wrapper: two columns where two buttons fit beside each other
 * in the row itself, whatever the width of the window, and else one.
 */
export const socialAuthRowVariants = cva({
  base: 'grid grid-cols-[repeat(auto-fill,minmax(min(100%,max(var(--rfr-social-auth-button-row-min-width,14.625rem),calc((100%_-_var(--rfr-social-auth-button-row-gap,0.75rem))_/_2_-_0.1px))),1fr))] gap-[var(--rfr-social-auth-button-row-gap,0.75rem)]',
})

/**
 * "Last used" badge, centred on the button's top edge just inside its end
 * corner, so it stays within the button's width and clear of a neighbour in a
 * row. On a small button it sits higher, clear of the label. A press on it
 * reaches the button.
 */
export const lastUsedBadgeVariants = cva({
  base: `${badgeVariants({ size: 'sm' })} pointer-events-none absolute end-3 whitespace-nowrap [--rfr-badge-font-size-sm:var(--rfr-social-auth-button-badge-font-size,0.6875rem)] [&]:rounded-[var(--rfr-social-auth-button-badge-radius,var(--rfr-badge-radius,var(--badge-radius,9999px)))] [&]:bg-[var(--rfr-social-auth-button-badge-bg,var(--rfr-badge-bg,hsl(var(--primary))))] [&]:text-[color:var(--rfr-social-auth-button-badge-fg,var(--rfr-badge-fg,hsl(var(--primary-foreground))))] [&]:[font-weight:var(--rfr-social-auth-button-badge-font-weight,var(--rfr-badge-font-weight,500))]`,
  variants: {
    small: {
      true: 'top-0 -translate-y-3/4',
      false: 'top-0 -translate-y-1/2',
    },
  },
  defaultVariants: {
    small: 'false',
  },
})
