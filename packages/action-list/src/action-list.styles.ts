import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property an action list reads. A brand sets any of them; each
 * falls back to the theme's tokens.
 */
export const actionListTokens: TokenContract = {
  name: 'action-list',
  tokens: {
    fg: { variable: '--rfr-action-list-fg', fallback: 'hsl(var(--foreground))', description: 'Title of a row' },
    bg: { variable: '--rfr-action-list-bg', fallback: 'transparent', description: 'Fill of a row' },
    'bg-hover': { variable: '--rfr-action-list-bg-hover', fallback: 'hsl(var(--muted))', description: 'Fill of the row under the pointer' },
    'bg-active': { variable: '--rfr-action-list-bg-active', fallback: 'color-mix(in_srgb,hsl(var(--muted)),hsl(var(--foreground))_6%)', description: 'Fill of a row while it is pressed' },
    border: { variable: '--rfr-action-list-border', fallback: 'hsl(var(--border-subtle,var(--border)))', description: 'Lines between the rows' },
    'border-width': { variable: '--rfr-action-list-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of the lines' },
    radius: { variable: '--rfr-action-list-radius', fallback: 'inherit', description: 'Corners of the list where it starts or ends the box it is in; those of the box' },
    ring: { variable: '--rfr-action-list-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring of a row' },
    gap: { variable: '--rfr-action-list-gap', fallback: '1rem', description: 'Room between the text and the trailing column' },
    'padding-x': { variable: '--rfr-action-list-padding-x', fallback: '1rem', description: 'Room left and right in a row' },
    'padding-y': { variable: '--rfr-action-list-padding-y', fallback: '0.75rem', description: 'Room above and below in a row' },
    'padding-x-compact': { variable: '--rfr-action-list-padding-x-compact', fallback: '0.75rem', description: 'Room left and right in a row, compact' },
    'padding-y-compact': { variable: '--rfr-action-list-padding-y-compact', fallback: '0.5rem', description: 'Room above and below in a row, compact' },
    'font-size': { variable: '--rfr-action-list-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the title' },
    'font-weight': { variable: '--rfr-action-list-font-weight', fallback: '600', description: 'Text weight of the title' },
    'description-fg': { variable: '--rfr-action-list-description-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Line under the title' },
    'description-font-size': { variable: '--rfr-action-list-description-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the line under the title' },
    'meta-fg': { variable: '--rfr-action-list-meta-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Third line' },
    'meta-font-size': { variable: '--rfr-action-list-meta-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the third line' },
    'trailing-fg': { variable: '--rfr-action-list-trailing-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Trailing column' },
    'trailing-font-size': { variable: '--rfr-action-list-trailing-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the trailing column' },
  },
}

/**
 * The list: rows separated by hairlines, no bullets. In a rounded card its
 * first and last row take the card's corners, so that their fill stays inside.
 */
export const actionListClass =
  'm-0 flex list-none flex-col divide-y-[length:var(--rfr-action-list-border-width,max(1px,var(--border-width,1px)))] divide-[color:var(--rfr-action-list-border,hsl(var(--border-subtle,var(--border))))] p-0 first:rounded-t-[var(--rfr-action-list-radius,inherit)] last:rounded-b-[var(--rfr-action-list-radius,inherit)] [&>li:first-child]:rounded-t-[inherit] [&>li:last-child]:rounded-b-[inherit]'

/** The button or link of a row: full width, whole row is the hit target. */
export const actionListItemVariants = cva({
  base: [
    'flex w-full cursor-pointer items-center no-underline [@media(pointer:coarse)]:min-h-11 gap-[var(--rfr-action-list-gap,1rem)] rounded-[inherit] bg-[var(--rfr-action-list-bg,transparent)] text-start text-[color:var(--rfr-action-list-fg,hsl(var(--foreground)))]',
    'transition-colors motion-reduce:transition-none hover:bg-[var(--rfr-action-list-bg-hover,hsl(var(--muted)))] active:bg-[var(--rfr-action-list-bg-active,color-mix(in_srgb,hsl(var(--muted)),hsl(var(--foreground))_6%))]',
    'focus-visible:[outline:2px_solid_var(--rfr-action-list-ring,hsl(var(--ring)))] focus-visible:[outline-offset:-2px]',
    'disabled:pointer-events-none disabled:opacity-[var(--disabled-opacity,0.5)]',
  ].join(' '),
  variants: {
    density: {
      default: 'px-[var(--rfr-action-list-padding-x,1rem)] py-[var(--rfr-action-list-padding-y,0.75rem)]',
      compact: 'px-[var(--rfr-action-list-padding-x-compact,0.75rem)] py-[var(--rfr-action-list-padding-y-compact,0.5rem)]',
    },
  },
  defaultVariants: {
    density: 'default',
  },
})

/** Leading text column (title, description, meta). */
export const actionListItemBodyClass = 'flex min-w-0 flex-1 flex-col gap-0.5'
/** Primary line. */
export const actionListItemTitleClass =
  'break-words text-[length:var(--rfr-action-list-font-size,var(--font-size-sm,0.875rem))] leading-[calc(1.25/0.875)] [font-weight:var(--rfr-action-list-font-weight,600)]'
/** Supporting line under the title. */
export const actionListItemDescriptionClass =
  'break-words text-[length:var(--rfr-action-list-description-font-size,var(--font-size-xs,0.75rem))] leading-[calc(1/0.75)] text-[color:var(--rfr-action-list-description-fg,hsl(var(--muted-foreground)))]'
/** Tertiary line (owner, tags, ids). */
export const actionListItemMetaClass =
  'break-words text-[length:var(--rfr-action-list-meta-font-size,var(--font-size-xs,0.75rem))] leading-[calc(1/0.75)] text-[color:var(--rfr-action-list-meta-fg,hsl(var(--muted-foreground)))]'
/** Trailing column (dates, sizes, counts). */
export const actionListItemTrailingClass =
  'flex flex-none items-center gap-4 text-[length:var(--rfr-action-list-trailing-font-size,var(--font-size-xs,0.75rem))] leading-[calc(1/0.75)] tabular-nums text-[color:var(--rfr-action-list-trailing-fg,hsl(var(--muted-foreground)))]'
