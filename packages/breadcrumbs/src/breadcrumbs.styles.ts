import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property a breadcrumb trail reads. A brand sets any of them; each falls back to the theme's tokens. */
export const breadcrumbsTokens: TokenContract = {
  name: 'breadcrumbs',
  tokens: {
    fg: { variable: '--rfr-breadcrumbs-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Steps above the current page' },
    'fg-hover': { variable: '--rfr-breadcrumbs-fg-hover', fallback: 'hsl(var(--foreground))', description: 'A link under the pointer' },
    'current-fg': { variable: '--rfr-breadcrumbs-current-fg', fallback: 'hsl(var(--foreground))', description: 'The current page' },
    'separator-fg': { variable: '--rfr-breadcrumbs-separator-fg', fallback: 'hsl(var(--muted-foreground)/0.5)', description: 'Separator' },
    'font-size': { variable: '--rfr-breadcrumbs-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size' },
    'font-weight': { variable: '--rfr-breadcrumbs-font-weight', fallback: '400', description: 'Weight of the steps above the current page' },
    'current-font-weight': { variable: '--rfr-breadcrumbs-current-font-weight', fallback: '500', description: 'Weight of the current page' },
    gap: { variable: '--rfr-breadcrumbs-gap', fallback: '0.375rem', description: 'Room on each side of a separator' },
    radius: { variable: '--rfr-breadcrumbs-radius', fallback: 'calc(var(--radius)-2px)', description: 'Corners of the focus ring' },
    ring: { variable: '--rfr-breadcrumbs-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring' },
    duration: { variable: '--rfr-breadcrumbs-duration', fallback: 'var(--transition-duration,150ms)', description: 'Time the colour takes to change' },
  },
}

export const breadcrumbsVariants = cva({
  base: 'flex min-w-0 flex-wrap items-center text-[length:var(--rfr-breadcrumbs-font-size,var(--font-size-sm,0.875rem))] leading-normal text-[color:var(--rfr-breadcrumbs-fg,hsl(var(--muted-foreground)))] [font-weight:var(--rfr-breadcrumbs-font-weight,400)]',
})

/** The list. A trail that is too long goes on in the next line. */
export const breadcrumbListStyles =
  'm-0 flex min-w-0 list-none flex-wrap items-center gap-x-[var(--rfr-breadcrumbs-gap,0.375rem)] gap-y-0.5 p-0'

/** A separator and the step after it, which stay together when the trail wraps. */
export const breadcrumbEntryStyles = 'flex min-w-0 max-w-full items-center gap-[var(--rfr-breadcrumbs-gap,0.375rem)]'

/** A step that leads nowhere, such as the ellipsis of a shortened trail. A name wider than the trail ends in an ellipsis. */
export const breadcrumbTextStyles = 'min-w-0 truncate py-0.5'

/** The current page (`active`), or a link to one of the pages above it. */
export const breadcrumbItemVariants = cva({
  base: `${breadcrumbTextStyles} transition-colors duration-[var(--rfr-breadcrumbs-duration,var(--transition-duration,150ms))] motion-reduce:transition-none`,
  variants: {
    active: {
      true: 'text-[color:var(--rfr-breadcrumbs-current-fg,hsl(var(--foreground)))] [font-weight:var(--rfr-breadcrumbs-current-font-weight,500)]',
      false:
        // The words cut themselves short, which would cut a wider ::after too, so the room to press is their own.
        '[@media(pointer:coarse)]:-mx-1.5 [@media(pointer:coarse)]:-my-2.5 [@media(pointer:coarse)]:px-1.5 [@media(pointer:coarse)]:py-3 rounded-[var(--rfr-breadcrumbs-radius,calc(var(--radius)-2px))] hover:text-[color:var(--rfr-breadcrumbs-fg-hover,hsl(var(--foreground)))] focus-visible:text-[color:var(--rfr-breadcrumbs-fg-hover,hsl(var(--foreground)))] focus-visible:[outline:2px_solid_var(--rfr-breadcrumbs-ring,hsl(var(--ring)))] focus-visible:[outline-offset:2px]',
    },
  },
  defaultVariants: {
    active: 'false',
  },
})

export const breadcrumbSeparatorStyles =
  'shrink-0 select-none font-normal text-[color:var(--rfr-breadcrumbs-separator-fg,hsl(var(--muted-foreground)/0.5))]'
