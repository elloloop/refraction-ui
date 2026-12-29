import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property a slot picker reads. A brand sets any of them; each falls back to the theme's tokens. */
export const slotPickerTokens: TokenContract = {
  name: 'slot-picker',
  tokens: {
    gap: { variable: '--rfr-slot-picker-gap', fallback: '1.25rem', description: 'Room between the days and the times' },
    'item-gap': { variable: '--rfr-slot-picker-item-gap', fallback: '0.5rem', description: 'Room between two days, and between two times' },
    'label-fg': { variable: '--rfr-slot-picker-label-fg', fallback: 'hsl(var(--foreground))', description: 'Heading of each part' },
    'label-font-size': { variable: '--rfr-slot-picker-label-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of a heading' },
    'label-font-weight': { variable: '--rfr-slot-picker-label-font-weight', fallback: '600', description: 'Weight of a heading' },
    'timezone-fg': { variable: '--rfr-slot-picker-timezone-fg', fallback: 'hsl(var(--muted-foreground))', description: 'The time zone beside the heading' },
    'timezone-font-size': { variable: '--rfr-slot-picker-timezone-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the time zone' },
    bg: { variable: '--rfr-slot-picker-bg', fallback: 'hsl(var(--background))', description: 'Fill of a day and of a time' },
    'bg-hover': { variable: '--rfr-slot-picker-bg-hover', fallback: 'hsl(var(--accent))', description: 'Fill under the pointer' },
    'bg-selected': { variable: '--rfr-slot-picker-bg-selected', fallback: 'hsl(var(--primary))', description: 'Fill of the chosen day and time' },
    'bg-selected-hover': { variable: '--rfr-slot-picker-bg-selected-hover', fallback: 'hsl(var(--primary)/0.9)', description: 'Fill of the chosen ones under the pointer' },
    fg: { variable: '--rfr-slot-picker-fg', fallback: 'hsl(var(--foreground))', description: 'Text' },
    'fg-hover': { variable: '--rfr-slot-picker-fg-hover', fallback: 'hsl(var(--accent-foreground))', description: 'Text under the pointer' },
    'fg-selected': { variable: '--rfr-slot-picker-fg-selected', fallback: 'hsl(var(--primary-foreground))', description: 'Text of the chosen day and time' },
    border: { variable: '--rfr-slot-picker-border', fallback: 'hsl(var(--input))', description: 'Outline of a day and of a time' },
    'border-width': { variable: '--rfr-slot-picker-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Outline width' },
    shadow: { variable: '--rfr-slot-picker-shadow', fallback: 'var(--button-shadow,none)', description: 'Shadow of a day and of a time' },
    ring: { variable: '--rfr-slot-picker-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring' },
    'disabled-opacity': { variable: '--rfr-slot-picker-disabled-opacity', fallback: 'var(--disabled-opacity,0.5)', description: 'Opacity of a time that is taken' },
    'day-width': { variable: '--rfr-slot-picker-day-width', fallback: '3.5rem', description: 'Least width of a day' },
    'day-padding-x': { variable: '--rfr-slot-picker-day-padding-x', fallback: '0.75rem', description: 'Room left and right in a day' },
    'day-padding-y': { variable: '--rfr-slot-picker-day-padding-y', fallback: '0.625rem', description: 'Room above and below in a day' },
    'day-radius': { variable: '--rfr-slot-picker-day-radius', fallback: 'var(--radius)', description: 'Corners of a day' },
    'weekday-fg': { variable: '--rfr-slot-picker-weekday-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Name of the weekday' },
    'weekday-font-size': { variable: '--rfr-slot-picker-weekday-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the weekday' },
    'number-font-size': { variable: '--rfr-slot-picker-number-font-size', fallback: 'var(--font-size-base,1rem)', description: 'Text size of the day of the month' },
    'number-font-weight': { variable: '--rfr-slot-picker-number-font-weight', fallback: '600', description: 'Weight of the day of the month' },
    'slot-height': { variable: '--rfr-slot-picker-slot-height', fallback: 'var(--input-height,2.5rem)', description: 'Height of a time. Under a finger it is at least 2.75rem' },
    'slot-width': { variable: '--rfr-slot-picker-slot-width', fallback: '5.5rem', description: 'Least width of a time. As many as fit stand side by side' },
    'slot-padding-x': { variable: '--rfr-slot-picker-slot-padding-x', fallback: '0.5rem', description: 'Room left and right in a time' },
    'slot-radius': { variable: '--rfr-slot-picker-slot-radius', fallback: 'var(--button-radius,calc(var(--radius)-2px))', description: 'Corners of a time' },
    'slot-font-size': { variable: '--rfr-slot-picker-slot-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of a time' },
    'slot-font-weight': { variable: '--rfr-slot-picker-slot-font-weight', fallback: '500', description: 'Weight of a time' },
    'empty-fg': { variable: '--rfr-slot-picker-empty-fg', fallback: 'hsl(var(--muted-foreground))', description: 'The line shown for a day without times' },
  },
}

/** Root wrapper for the entire slot picker (day row + slots grid). */
export const slotPickerVariants = cva({
  base: 'flex min-w-0 flex-col gap-[var(--rfr-slot-picker-gap,1.25rem)]',
  variants: {},
  defaultVariants: {},
})

/** What a day and a time have in common: the look of an outlined button, filled once chosen. */
const item = [
  'inline-flex items-center justify-center border-solid border-[length:var(--rfr-slot-picker-border-width,max(1px,var(--border-width,1px)))] [box-shadow:var(--rfr-slot-picker-shadow,var(--button-shadow,none))]',
  'transition-colors motion-reduce:transition-none focus-visible:[outline:2px_solid_var(--rfr-slot-picker-ring,hsl(var(--ring)))] focus-visible:[outline-offset:2px]',
].join(' ')

const itemSelected = {
  // The fill runs under the outline, so a choice does not change the size.
  true: 'border-transparent bg-[var(--rfr-slot-picker-bg-selected,hsl(var(--primary)))] text-[color:var(--rfr-slot-picker-fg-selected,hsl(var(--primary-foreground)))]',
  false: 'border-[color:var(--rfr-slot-picker-border,hsl(var(--input)))] bg-[var(--rfr-slot-picker-bg,hsl(var(--background)))] text-[color:var(--rfr-slot-picker-fg,hsl(var(--foreground)))]',
}

const itemHover = {
  true: 'hover:bg-[var(--rfr-slot-picker-bg-selected-hover,hsl(var(--primary)/0.9))]',
  false: 'hover:bg-[var(--rfr-slot-picker-bg-hover,hsl(var(--accent)))] hover:text-[color:var(--rfr-slot-picker-fg-hover,hsl(var(--accent-foreground)))]',
}

/** Row of day chips. It scrolls where they do not fit, with room for the focus ring at its edges. */
export const slotPickerDayRowClass =
  '-m-1 flex items-stretch gap-[var(--rfr-slot-picker-item-gap,0.5rem)] overflow-x-auto p-1 [scrollbar-width:thin]'

/**
 * Individual day chip.
 *
 * `selected` → primary treatment; `unselected` → outlined.
 */
export const slotPickerDayVariants = cva({
  base: `${item} shrink-0 cursor-pointer flex-col gap-1 min-w-[var(--rfr-slot-picker-day-width,3.5rem)] rounded-[var(--rfr-slot-picker-day-radius,var(--radius))] px-[var(--rfr-slot-picker-day-padding-x,0.75rem)] py-[var(--rfr-slot-picker-day-padding-y,0.625rem)] disabled:cursor-not-allowed disabled:opacity-[var(--rfr-slot-picker-disabled-opacity,var(--disabled-opacity,0.5))]`,
  variants: {
    selected: {
      true: `${itemSelected.true} ${itemHover.true}`,
      false: `${itemSelected.false} ${itemHover.false}`,
    },
  },
  defaultVariants: {
    selected: 'false',
  },
})

/** Name of the weekday in a day chip. */
export const slotPickerWeekdayVariants = cva({
  base: 'text-[length:var(--rfr-slot-picker-weekday-font-size,var(--font-size-xs,0.75rem))] leading-none',
  variants: {
    selected: {
      true: '',
      false: 'text-[color:var(--rfr-slot-picker-weekday-fg,hsl(var(--muted-foreground)))]',
    },
  },
  defaultVariants: {
    selected: 'false',
  },
})

/** Day of the month in a day chip. */
export const slotPickerDayNumberClass =
  'text-[length:var(--rfr-slot-picker-number-font-size,var(--font-size-base,1rem))] [font-weight:var(--rfr-slot-picker-number-font-weight,600)] leading-none tabular-nums'

/** Grid that holds the time-slot buttons: as many in a row as there is room for. */
export const slotPickerGridClass =
  'grid gap-[var(--rfr-slot-picker-item-gap,0.5rem)] grid-cols-[repeat(auto-fill,minmax(min(var(--rfr-slot-picker-slot-width,5.5rem),100%),1fr))]'

/**
 * Individual time-slot button. Under a finger it is at least 44px high. A long
 * label wraps, and the grid makes its row as high.
 *
 * `selected` → primary; `disabled` → dimmed regardless of selection.
 */
export const slotPickerSlotVariants = cva({
  base: `${item} min-h-[var(--rfr-slot-picker-slot-height,var(--input-height,2.5rem))] [@media(pointer:coarse)]:min-h-[max(2.75rem,var(--rfr-slot-picker-slot-height,var(--input-height,2.5rem)))] py-1 text-center rounded-[var(--rfr-slot-picker-slot-radius,var(--button-radius,calc(var(--radius)-2px)))] px-[var(--rfr-slot-picker-slot-padding-x,0.5rem)] text-[length:var(--rfr-slot-picker-slot-font-size,var(--font-size-sm,0.875rem))] [font-weight:var(--rfr-slot-picker-slot-font-weight,500)] tabular-nums`,
  variants: {
    selected: {
      true: itemSelected.true,
      false: itemSelected.false,
    },
    disabled: {
      true: 'cursor-not-allowed opacity-[var(--rfr-slot-picker-disabled-opacity,var(--disabled-opacity,0.5))]',
      false: 'cursor-pointer',
    },
  },
  compoundVariants: [
    { selected: 'true', disabled: 'false', class: itemHover.true },
    { selected: 'false', disabled: 'false', class: itemHover.false },
  ],
  defaultVariants: {
    selected: 'false',
    disabled: 'false',
  },
})

/** Section label above the day row or slot grid (e.g. "Pick a day"). */
export const slotPickerSectionLabelClass =
  'mb-2 flex flex-wrap items-baseline gap-x-2 text-[length:var(--rfr-slot-picker-label-font-size,var(--font-size-sm,0.875rem))] [font-weight:var(--rfr-slot-picker-label-font-weight,600)] text-[color:var(--rfr-slot-picker-label-fg,hsl(var(--foreground)))]'

/** Timezone label rendered beside the "Pick a time" heading. */
export const slotPickerTimezoneClass =
  'text-[length:var(--rfr-slot-picker-timezone-font-size,var(--font-size-xs,0.75rem))] font-normal text-[color:var(--rfr-slot-picker-timezone-fg,hsl(var(--muted-foreground)))]'

/** The line in place of the grid on a day without times. */
export const slotPickerEmptyClass =
  'flex min-h-[var(--rfr-slot-picker-slot-height,var(--input-height,2.5rem))] items-center text-[length:var(--rfr-slot-picker-slot-font-size,var(--font-size-sm,0.875rem))] text-[color:var(--rfr-slot-picker-empty-fg,hsl(var(--muted-foreground)))]'
