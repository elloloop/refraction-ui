import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property a sortable list reads. A brand sets any of them; each
 * falls back to the theme's tokens.
 */
export const sortableListTokens: TokenContract = {
  name: 'sortable-list',
  tokens: {
    gap: { variable: '--rfr-sortable-list-gap', fallback: '0.25rem', description: 'Room between the rows' },
    bg: { variable: '--rfr-sortable-list-bg', fallback: 'hsl(var(--card))', description: 'Fill of a row' },
    fg: { variable: '--rfr-sortable-list-fg', fallback: 'hsl(var(--card-foreground,var(--foreground)))', description: 'Text of a row' },
    border: { variable: '--rfr-sortable-list-border', fallback: 'hsl(var(--border))', description: 'Outline of a row' },
    'border-width': { variable: '--rfr-sortable-list-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of the outline' },
    radius: { variable: '--rfr-sortable-list-radius', fallback: 'calc(var(--radius)-2px)', description: 'Corners of a row' },
    shadow: { variable: '--rfr-sortable-list-shadow', fallback: 'none', description: 'Shadow of a row' },
    height: { variable: '--rfr-sortable-list-height', fallback: '2.75rem', description: 'Least height of a row' },
    'padding-x': { variable: '--rfr-sortable-list-padding-x', fallback: '0.75rem', description: 'Room left and right in a row' },
    'padding-y': { variable: '--rfr-sortable-list-padding-y', fallback: '0.5rem', description: 'Room above and below in a row' },
    'font-size': { variable: '--rfr-sortable-list-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of a row' },
    'bg-dragging': { variable: '--rfr-sortable-list-bg-dragging', fallback: 'hsl(var(--muted))', description: 'Fill of the place a dragged row will take' },
    'border-dragging': { variable: '--rfr-sortable-list-border-dragging', fallback: 'hsl(var(--ring))', description: 'Outline of that place' },
    'opacity-dragging': { variable: '--rfr-sortable-list-opacity-dragging', fallback: '0.6', description: 'Opacity of that place' },
    'grip-gap': { variable: '--rfr-sortable-list-grip-gap', fallback: '0.75rem', description: 'Room between the grip and the content' },
    'grip-fg': { variable: '--rfr-sortable-list-grip-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Grip' },
    'grip-fg-hover': { variable: '--rfr-sortable-list-grip-fg-hover', fallback: 'hsl(var(--foreground))', description: 'Grip under the pointer' },
    'grip-bg-hover': { variable: '--rfr-sortable-list-grip-bg-hover', fallback: 'hsl(var(--muted))', description: 'Fill behind the grip under the pointer' },
    'grip-radius': { variable: '--rfr-sortable-list-grip-radius', fallback: 'min(calc(var(--radius)-2px),0.375rem)', description: 'Corners of that fill' },
    ring: { variable: '--rfr-sortable-list-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring of the grip' },
    duration: { variable: '--rfr-sortable-list-duration', fallback: 'var(--transition-duration,150ms)', description: 'Time a change of colour takes' },
  },
}

/** The outer list container. */
export const sortableListVariants = cva({
  base: 'flex w-full flex-col gap-[var(--rfr-sortable-list-gap,0.25rem)]',
  variants: {
    disabled: {
      true: 'cursor-not-allowed opacity-[var(--disabled-opacity,0.5)] *:pointer-events-none',
      false: '',
    },
  },
  defaultVariants: {
    disabled: 'false',
  },
})

/**
 * A single row in the list. While a row is dragged the browser draws it under
 * the pointer; the `dragging` variant marks the place it will take.
 */
export const sortableListRowVariants = cva({
  base: [
    'flex min-h-[var(--rfr-sortable-list-height,2.75rem)] items-center gap-[var(--rfr-sortable-list-grip-gap,0.75rem)] rounded-[var(--rfr-sortable-list-radius,calc(var(--radius)-2px))] border-[length:var(--rfr-sortable-list-border-width,max(1px,var(--border-width,1px)))]',
    'px-[var(--rfr-sortable-list-padding-x,0.75rem)] py-[var(--rfr-sortable-list-padding-y,0.5rem)] [box-shadow:var(--rfr-sortable-list-shadow,none)]',
    'text-[length:var(--rfr-sortable-list-font-size,var(--font-size-sm,0.875rem))] leading-[calc(1.25/0.875)] text-[color:var(--rfr-sortable-list-fg,hsl(var(--card-foreground,var(--foreground))))]',
    'transition-colors duration-[var(--rfr-sortable-list-duration,var(--transition-duration,150ms))] motion-reduce:transition-none',
  ].join(' '),
  variants: {
    dragging: {
      true: 'border-dashed border-[color:var(--rfr-sortable-list-border-dragging,hsl(var(--ring)))] bg-[var(--rfr-sortable-list-bg-dragging,hsl(var(--muted)))] opacity-[var(--rfr-sortable-list-opacity-dragging,0.6)]',
      false: 'border-[color:var(--rfr-sortable-list-border,hsl(var(--border)))] bg-[var(--rfr-sortable-list-bg,hsl(var(--card)))]',
    },
  },
  defaultVariants: {
    dragging: 'false',
  },
})

/**
 * The drag-grip handle. Its box is larger than its icon, and the margins take
 * the difference back, so the icon stands on the row's padding. A finger may
 * miss it by a little, and does not scroll the page from it.
 */
export const sortableListGripClass = [
  'relative -mx-1.5 flex size-7 shrink-0 cursor-grab touch-none items-center justify-center rounded-[var(--rfr-sortable-list-grip-radius,min(calc(var(--radius)-2px),0.375rem))] active:cursor-grabbing',
  "[@media(pointer:coarse)]:after:absolute [@media(pointer:coarse)]:after:-inset-2 [@media(pointer:coarse)]:after:content-['']",
  'text-[color:var(--rfr-sortable-list-grip-fg,hsl(var(--muted-foreground)))] transition-colors duration-[var(--rfr-sortable-list-duration,var(--transition-duration,150ms))] motion-reduce:transition-none',
  'hover:bg-[var(--rfr-sortable-list-grip-bg-hover,hsl(var(--muted)))] hover:text-[color:var(--rfr-sortable-list-grip-fg-hover,hsl(var(--foreground)))]',
  'focus-visible:[outline:2px_solid_var(--rfr-sortable-list-ring,hsl(var(--ring)))] focus-visible:[outline-offset:0px]',
].join(' ')

/** Wraps the caller-supplied row content (fills remaining space). */
export const sortableListContentClass = 'min-w-0 flex-1 [overflow-wrap:anywhere]'
