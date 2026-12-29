import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property a list item reads. A brand sets any of them; each
 * falls back to the theme's tokens.
 */
export const listItemTokens: TokenContract = {
  name: 'list-item',
  tokens: {
    'group-gap': { variable: '--rfr-list-item-group-gap', fallback: '0.125rem', description: 'Room between the rows' },
    fg: { variable: '--rfr-list-item-fg', fallback: 'hsl(var(--foreground))', description: 'Title of a row, and every line of an emphasised one' },
    'fg-selected': { variable: '--rfr-list-item-fg-selected', fallback: 'hsl(var(--accent-foreground))', description: 'The same in the selected row' },
    bg: { variable: '--rfr-list-item-bg', fallback: 'transparent', description: 'Fill of a row' },
    'bg-hover': { variable: '--rfr-list-item-bg-hover', fallback: 'hsl(var(--muted))', description: 'Fill of the row under the pointer' },
    'bg-active': { variable: '--rfr-list-item-bg-active', fallback: 'color-mix(in_srgb,hsl(var(--muted)),hsl(var(--foreground))_6%)', description: 'Fill of a row while it is pressed' },
    'bg-selected': { variable: '--rfr-list-item-bg-selected', fallback: 'hsl(var(--accent))', description: 'Fill of the selected row' },
    radius: { variable: '--rfr-list-item-radius', fallback: 'calc(var(--radius)-2px)', description: 'Corners of a row' },
    ring: { variable: '--rfr-list-item-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring of a row and of its action' },
    'bar-bg': { variable: '--rfr-list-item-bar-bg', fallback: 'hsl(var(--primary))', description: 'Bar at the start of the selected row' },
    'bar-width': { variable: '--rfr-list-item-bar-width', fallback: '0.25rem', description: 'Width of the bar' },
    gap: { variable: '--rfr-list-item-gap', fallback: '0.75rem', description: 'Room between the leading slot, the text and the trailing slot' },
    'padding-x': { variable: '--rfr-list-item-padding-x', fallback: '0.75rem', description: 'Room left and right in a row' },
    'padding-y': { variable: '--rfr-list-item-padding-y', fallback: '0.5rem', description: 'Room above and below in a row' },
    'padding-y-compact': { variable: '--rfr-list-item-padding-y-compact', fallback: '0.25rem', description: 'Room above and below in a row, compact' },
    height: { variable: '--rfr-list-item-height', fallback: '3.5rem', description: 'Least height of a row' },
    'height-compact': { variable: '--rfr-list-item-height-compact', fallback: '2.75rem', description: 'Least height of a row, compact' },
    'font-size': { variable: '--rfr-list-item-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the title' },
    'font-weight': { variable: '--rfr-list-item-font-weight', fallback: '500', description: 'Text weight of the title' },
    'font-weight-emphasized': { variable: '--rfr-list-item-font-weight-emphasized', fallback: '700', description: 'Text weight of the title of an emphasised row' },
    'meta-font-weight-emphasized': { variable: '--rfr-list-item-meta-font-weight-emphasized', fallback: '600', description: 'Text weight of the time of an emphasised row' },
    'subtitle-fg': { variable: '--rfr-list-item-subtitle-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Second line' },
    'subtitle-fg-selected': { variable: '--rfr-list-item-subtitle-fg-selected', fallback: 'inherit', description: 'Second line of the selected row. It has the title\'s colour, because a quieter one is hard to read on the fill' },
    'subtitle-font-size': { variable: '--rfr-list-item-subtitle-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the second line' },
    'meta-fg': { variable: '--rfr-list-item-meta-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Time at the end of the first line, and the trailing slot' },
    'meta-fg-selected': { variable: '--rfr-list-item-meta-fg-selected', fallback: 'inherit', description: 'The same in the selected row, in the title\'s colour' },
    'meta-font-size': { variable: '--rfr-list-item-meta-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the time and the trailing slot' },
    'action-fg': { variable: '--rfr-list-item-action-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Icon of the action' },
    'action-fg-hover': { variable: '--rfr-list-item-action-fg-hover', fallback: 'hsl(var(--foreground))', description: 'Icon of the action under the pointer' },
    'action-bg-hover': { variable: '--rfr-list-item-action-bg-hover', fallback: 'hsl(var(--foreground)/0.08)', description: 'Fill of the action under the pointer, seen on the fill of its row' },
    'action-radius': { variable: '--rfr-list-item-action-radius', fallback: 'calc(var(--radius)-2px)', description: 'Corners of the action' },
    'action-size': { variable: '--rfr-list-item-action-size', fallback: '2.75rem', description: 'Width and height of the action' },
  },
}

/**
 * Visible keyboard focus ring shared by every focusable part of a row. It is
 * drawn inside, because the rows are too close to each other for one around.
 */
export const listItemFocusRingClass =
  'focus-visible:[outline:2px_solid_var(--rfr-list-item-ring,hsl(var(--ring)))] focus-visible:[outline-offset:-2px]'

/** The `<ul>` holding rows: no bullets, rows stacked with a hairline gap. */
export const listItemGroupClass = 'm-0 flex list-none flex-col gap-[var(--rfr-list-item-group-gap,0.125rem)] p-0'

/**
 * The `<li>` row. Selection is shown by a background AND a leading bar (a
 * shape), so it is never conveyed by colour alone. A row that does nothing
 * (`interactive: 'false'`) does not light up under the pointer.
 */
export const listItemVariants = cva({
  base: [
    'relative flex w-full min-w-0 items-center rounded-[var(--rfr-list-item-radius,calc(var(--radius)-2px))] text-start',
    'transition-colors motion-reduce:transition-none',
    'before:absolute before:inset-y-2 before:start-0 before:w-[var(--rfr-list-item-bar-width,0.25rem)] before:rounded-full',
  ].join(' '),
  variants: {
    selected: {
      true: 'bg-[var(--rfr-list-item-bg-selected,hsl(var(--accent)))] text-[color:var(--rfr-list-item-fg-selected,hsl(var(--accent-foreground)))] before:bg-[var(--rfr-list-item-bar-bg,hsl(var(--primary)))]',
      false: 'bg-[var(--rfr-list-item-bg,transparent)] text-[color:var(--rfr-list-item-fg,hsl(var(--foreground)))] before:bg-transparent',
    },
    interactive: { true: '', false: '' },
  },
  compoundVariants: [
    {
      selected: 'false',
      interactive: 'true',
      // A press on the row's own action is not a press on the row.
      class: 'hover:bg-[var(--rfr-list-item-bg-hover,hsl(var(--muted)))] [&:active:not(:has(>*+*:active))]:bg-[var(--rfr-list-item-bg-active,color-mix(in_srgb,hsl(var(--muted)),hsl(var(--foreground))_6%))]',
    },
  ],
  defaultVariants: {
    selected: 'false',
    interactive: 'true',
  },
})

/**
 * The content box (leading · body · trailing). In navigation it is the
 * `<button>` or `<a>`, so it resets their native chrome; the min-heights keep
 * even a compact row a ≥44 px pointer target.
 */
export const listItemContentVariants = cva({
  base: [
    'flex min-w-0 flex-1 items-center gap-[var(--rfr-list-item-gap,0.75rem)] rounded-[inherit] border-0 bg-transparent px-[var(--rfr-list-item-padding-x,0.75rem)]',
    'text-start text-inherit no-underline font-[inherit]',
  ].join(' '),
  variants: {
    density: {
      compact: 'min-h-[var(--rfr-list-item-height-compact,2.75rem)] py-[var(--rfr-list-item-padding-y-compact,0.25rem)]',
      comfortable: 'min-h-[var(--rfr-list-item-height,3.5rem)] py-[var(--rfr-list-item-padding-y,0.5rem)]',
    },
    interactive: {
      true: `cursor-pointer ${listItemFocusRingClass}`,
      false: '',
    },
  },
  defaultVariants: {
    density: 'comfortable',
    interactive: 'false',
  },
})

/** Leading slot (avatar, icon). */
export const listItemLeadingClass = 'flex flex-none items-center'

/** Text column; `min-w-0` lets its children truncate instead of overflowing. */
export const listItemBodyClass = 'flex min-w-0 flex-1 flex-col'

/** First line: title (shrinks + truncates) and meta (never shrinks). */
export const listItemTitleRowClass = 'flex min-w-0 items-baseline gap-2'

/** Title: single-line ellipsis; unread emphasis is a weight change (not colour). */
export const listItemTitleVariants = cva({
  base: 'min-w-0 flex-1 truncate [unicode-bidi:plaintext] [text-align:-webkit-match-parent] [text-align:match-parent] text-[length:var(--rfr-list-item-font-size,var(--font-size-sm,0.875rem))] leading-[calc(1.25/0.875)]',
  variants: {
    emphasized: {
      true: '[font-weight:var(--rfr-list-item-font-weight-emphasized,700)]',
      false: '[font-weight:var(--rfr-list-item-font-weight,500)]',
    },
  },
  defaultVariants: {
    emphasized: 'false',
  },
})

/**
 * Meta (a time) at the end of the title line: always fully visible. As strong
 * as the title in an emphasised row, and readable on the selected fill.
 */
export const listItemMetaVariants = cva({
  base: 'flex-none whitespace-nowrap [unicode-bidi:plaintext] text-[length:var(--rfr-list-item-meta-font-size,var(--font-size-xs,0.75rem))] leading-[calc(1/0.75)] tabular-nums',
  variants: {
    emphasized: {
      true: '[font-weight:var(--rfr-list-item-meta-font-weight-emphasized,600)] text-inherit',
      false: '',
    },
    selected: { true: '', false: '' },
  },
  compoundVariants: [
    { emphasized: 'false', selected: 'false', class: 'text-[color:var(--rfr-list-item-meta-fg,hsl(var(--muted-foreground)))]' },
    { emphasized: 'false', selected: 'true', class: 'text-[color:var(--rfr-list-item-meta-fg-selected,inherit)]' },
  ],
  defaultVariants: {
    emphasized: 'false',
    selected: 'false',
  },
})

/** Subtitle (a message preview): single-line ellipsis. */
export const listItemSubtitleVariants = cva({
  base: 'min-w-0 truncate [unicode-bidi:plaintext] [text-align:-webkit-match-parent] [text-align:match-parent] text-[length:var(--rfr-list-item-subtitle-font-size,var(--font-size-sm,0.875rem))] leading-[calc(1.25/0.875)]',
  variants: {
    emphasized: { true: 'text-inherit', false: '' },
    selected: { true: '', false: '' },
  },
  compoundVariants: [
    { emphasized: 'false', selected: 'false', class: 'text-[color:var(--rfr-list-item-subtitle-fg,hsl(var(--muted-foreground)))]' },
    { emphasized: 'false', selected: 'true', class: 'text-[color:var(--rfr-list-item-subtitle-fg-selected,inherit)]' },
  ],
  defaultVariants: {
    emphasized: 'false',
    selected: 'false',
  },
})

/** Trailing slot (count, check indicator): never shrinks, so it stays visible. */
export const listItemTrailingVariants = cva({
  base: 'flex flex-none items-center gap-2 text-[length:var(--rfr-list-item-meta-font-size,var(--font-size-xs,0.75rem))] leading-[calc(1/0.75)] tabular-nums',
  variants: {
    selected: {
      true: 'text-[color:var(--rfr-list-item-meta-fg-selected,inherit)]',
      false: 'text-[color:var(--rfr-list-item-meta-fg,hsl(var(--muted-foreground)))]',
    },
  },
  defaultVariants: {
    selected: 'false',
  },
})

/** The trailing slot of a row that is not selected. */
export const listItemTrailingClass = listItemTrailingVariants()

/** Wrapper for the separate action control, a sibling of the row's main button. */
export const listItemActionSlotClass = 'flex flex-none items-center pe-1'

/** Icon-only action button: a 44 px hit area, seen on the fill of its row. */
export const listItemActionButtonClass = [
  'inline-flex size-[var(--rfr-list-item-action-size,2.75rem)] flex-none cursor-pointer items-center justify-center rounded-[var(--rfr-list-item-action-radius,calc(var(--radius)-2px))] border-0 bg-transparent',
  'text-[color:var(--rfr-list-item-action-fg,hsl(var(--muted-foreground)))] transition-colors motion-reduce:transition-none',
  'hover:bg-[var(--rfr-list-item-action-bg-hover,hsl(var(--foreground)/0.08))] hover:text-[color:var(--rfr-list-item-action-fg-hover,hsl(var(--foreground)))]',
  'disabled:pointer-events-none disabled:opacity-[var(--disabled-opacity,0.5)]',
  listItemFocusRingClass,
].join(' ')
