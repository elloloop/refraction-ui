import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property a calendar reads. A brand sets any of them; each falls back to the theme's tokens. */
export const calendarTokens: TokenContract = {
  name: 'calendar',
  tokens: {
    bg: { variable: '--rfr-calendar-bg', fallback: 'hsl(var(--card))', description: 'Fill of the surface' },
    fg: { variable: '--rfr-calendar-fg', fallback: 'hsl(var(--card-foreground))', description: 'Month, days and arrows' },
    border: { variable: '--rfr-calendar-border', fallback: 'hsl(var(--border))', description: 'Edge of the surface' },
    'border-width': { variable: '--rfr-calendar-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of that edge' },
    radius: { variable: '--rfr-calendar-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners of the surface' },
    shadow: { variable: '--rfr-calendar-shadow', fallback: 'none', description: 'Shadow of the surface' },
    padding: { variable: '--rfr-calendar-padding', fallback: '0.75rem', description: 'Room around month and days' },
    gap: { variable: '--rfr-calendar-gap', fallback: '0.125rem', description: 'Room between two days' },
    ring: { variable: '--rfr-calendar-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring of days and arrows' },
    'title-font-size': { variable: '--rfr-calendar-title-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the month' },
    'title-font-weight': { variable: '--rfr-calendar-title-font-weight', fallback: '600', description: 'Weight of the month' },
    'weekday-fg': { variable: '--rfr-calendar-weekday-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Names of the weekdays' },
    'weekday-font-size': { variable: '--rfr-calendar-weekday-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the weekdays' },
    'weekday-font-weight': { variable: '--rfr-calendar-weekday-font-weight', fallback: '500', description: 'Weight of the weekdays' },
    'day-size': { variable: '--rfr-calendar-day-size', fallback: '2.25rem', description: 'Width and height of a day and of an arrow' },
    'day-radius': { variable: '--rfr-calendar-day-radius', fallback: 'var(--button-radius,calc(var(--radius)-2px))', description: 'Corners of a day and of an arrow' },
    'day-font-size': { variable: '--rfr-calendar-day-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of a day' },
    'day-bg-hover': { variable: '--rfr-calendar-day-bg-hover', fallback: 'hsl(var(--accent))', description: 'Fill of a day or an arrow under the pointer' },
    'day-fg-hover': { variable: '--rfr-calendar-day-fg-hover', fallback: 'hsl(var(--accent-foreground))', description: 'Text of a day or an arrow under the pointer' },
    'day-bg-selected': { variable: '--rfr-calendar-day-bg-selected', fallback: 'hsl(var(--primary))', description: 'Fill of the selected day' },
    'day-bg-selected-hover': { variable: '--rfr-calendar-day-bg-selected-hover', fallback: 'hsl(var(--primary)/0.9)', description: 'Fill of the selected day under the pointer' },
    'day-fg-selected': { variable: '--rfr-calendar-day-fg-selected', fallback: 'hsl(var(--primary-foreground))', description: 'Text of the selected day' },
    'day-font-weight-selected': { variable: '--rfr-calendar-day-font-weight-selected', fallback: '500', description: 'Weight of the selected day' },
    'day-bg-range': { variable: '--rfr-calendar-day-bg-range', fallback: 'hsl(var(--accent))', description: 'Band behind the days of a range' },
    'day-bg-range-hover': { variable: '--rfr-calendar-day-bg-range-hover', fallback: 'color-mix(in srgb,hsl(var(--foreground)) 8%,hsl(var(--accent)))', description: 'Fill of a day between both ends of a range under the pointer' },
    'day-fg-range': { variable: '--rfr-calendar-day-fg-range', fallback: 'hsl(var(--accent-foreground))', description: 'Text of the days between both ends of a range' },
    'day-bg-today': { variable: '--rfr-calendar-day-bg-today', fallback: 'hsl(var(--accent))', description: 'Fill of today' },
    'day-fg-today': { variable: '--rfr-calendar-day-fg-today', fallback: 'hsl(var(--accent-foreground))', description: 'Text of today' },
    'day-font-weight-today': { variable: '--rfr-calendar-day-font-weight-today', fallback: '600', description: 'Weight of today' },
    'day-fg-outside': { variable: '--rfr-calendar-day-fg-outside', fallback: 'hsl(var(--muted-foreground))', description: 'Text of the days of the months before and after' },
    'disabled-opacity': { variable: '--rfr-calendar-disabled-opacity', fallback: 'var(--disabled-opacity,0.5)', description: 'Opacity of a day that cannot be chosen' },
  },
}

/** What a day and a month arrow share: size, corners, motion and the ring of the keyboard. */
const cellStyles =
  'relative inline-flex size-[var(--rfr-calendar-day-size,2.25rem)] shrink-0 items-center justify-center rounded-[var(--rfr-calendar-day-radius,var(--button-radius,calc(var(--radius)-2px)))] transition-colors motion-reduce:transition-none focus-visible:z-10 focus-visible:[outline:2px_solid_var(--rfr-calendar-ring,hsl(var(--ring)))] focus-visible:[outline-offset:2px]'

const hoverStyles =
  'enabled:hover:bg-[var(--rfr-calendar-day-bg-hover,hsl(var(--accent)))] enabled:hover:text-[color:var(--rfr-calendar-day-fg-hover,hsl(var(--accent-foreground)))]'

// The width has no specificity, so a width class from outside wins.
export const calendarVariants = cva({
  base: '[:where(&)]:w-fit max-w-full rounded-[var(--rfr-calendar-radius,var(--card-radius,var(--radius)))] border-solid border-[length:var(--rfr-calendar-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-calendar-border,hsl(var(--border)))] bg-[var(--rfr-calendar-bg,hsl(var(--card)))] p-[var(--rfr-calendar-padding,0.75rem)] text-[color:var(--rfr-calendar-fg,hsl(var(--card-foreground)))] [box-shadow:var(--rfr-calendar-shadow,none)]',
})

export const dayVariants = cva({
  base: `${cellStyles} text-[length:var(--rfr-calendar-day-font-size,var(--font-size-sm,0.875rem))] leading-none tabular-nums`,
  variants: {
    state: {
      default: hoverStyles,
      selected:
        'bg-[var(--rfr-calendar-day-bg-selected,hsl(var(--primary)))] text-[color:var(--rfr-calendar-day-fg-selected,hsl(var(--primary-foreground)))] [font-weight:var(--rfr-calendar-day-font-weight-selected,500)] enabled:hover:bg-[var(--rfr-calendar-day-bg-selected-hover,hsl(var(--primary)/0.9))]',
      // Its fill is the band behind it.
      range:
        'text-[color:var(--rfr-calendar-day-fg-range,hsl(var(--accent-foreground)))] enabled:hover:bg-[var(--rfr-calendar-day-bg-range-hover,color-mix(in_srgb,hsl(var(--foreground))_8%,hsl(var(--accent))))]',
      today:
        'bg-[var(--rfr-calendar-day-bg-today,hsl(var(--accent)))] text-[color:var(--rfr-calendar-day-fg-today,hsl(var(--accent-foreground)))] [font-weight:var(--rfr-calendar-day-font-weight-today,600)]',
      disabled: 'cursor-not-allowed opacity-[var(--rfr-calendar-disabled-opacity,var(--disabled-opacity,0.5))]',
      outside: `text-[color:var(--rfr-calendar-day-fg-outside,hsl(var(--muted-foreground)))] ${hoverStyles}`,
    },
  },
  defaultVariants: {
    state: 'default',
  },
})

/** What the parts of the band behind a range share. A week it goes on over has round ends at the edge. */
const bandStyles =
  'before:absolute before:inset-y-0 before:bg-[var(--rfr-calendar-day-bg-range,hsl(var(--accent)))]'
const bandFromBefore =
  'before:start-[calc(var(--rfr-calendar-gap,0.125rem)/-2)] first:before:start-0 first:before:rounded-s-[var(--rfr-calendar-day-radius,var(--button-radius,calc(var(--radius)-2px)))]'
const bandToAfter =
  'before:end-[calc(var(--rfr-calendar-gap,0.125rem)/-2)] last:before:end-0 last:before:rounded-e-[var(--rfr-calendar-day-radius,var(--button-radius,calc(var(--radius)-2px)))]'

/** The place of a day in its week, as wide as its column, with the band of a range behind the day. */
export const dayCellVariants = cva({
  base: 'relative flex min-h-[var(--rfr-calendar-day-size,2.25rem)] w-full items-center justify-center',
  variants: {
    band: {
      none: '',
      start: `${bandStyles} before:start-1/2 ${bandToAfter}`,
      middle: `${bandStyles} ${bandFromBefore} ${bandToAfter}`,
      end: `${bandStyles} ${bandFromBefore} before:end-1/2`,
    },
  },
  defaultVariants: {
    band: 'none',
  },
})

/** The place of a day that the app draws: a square as wide as its column, with corners and focus of a day. */
export const calendarCustomDayStyles =
  'relative block aspect-square w-full min-w-[var(--rfr-calendar-day-size,2.25rem)] rounded-[var(--rfr-calendar-day-radius,var(--button-radius,calc(var(--radius)-2px)))] text-[length:var(--rfr-calendar-day-font-size,var(--font-size-sm,0.875rem))] focus-visible:z-10 focus-visible:[outline:2px_solid_var(--rfr-calendar-ring,hsl(var(--ring)))] focus-visible:[outline-offset:2px]'

/** The markers under the number of a day. */
export const calendarMarkersStyles = 'pointer-events-none absolute inset-x-0 bottom-0.5 flex justify-center'

/** The previous/next month buttons: as wide as a day, so each arrow sits over a column. */
export const calendarNavButtonStyles = `${cellStyles} ${hoverStyles} [&_svg]:size-4 rtl:[&_svg]:rotate-180`

/** Arrow, month, arrow on the seven columns of the days. */
export const calendarHeaderStyles =
  'grid grid-cols-7 items-center justify-items-center gap-[var(--rfr-calendar-gap,0.125rem)] pb-1'

/** The displayed month. */
export const calendarTitleStyles =
  'col-span-5 whitespace-nowrap text-[length:var(--rfr-calendar-title-font-size,var(--font-size-sm,0.875rem))] leading-5 [font-weight:var(--rfr-calendar-title-font-weight,600)]'

/** One row of weekday names or of days. */
export const calendarGridStyles = 'grid grid-cols-7 justify-items-center gap-[var(--rfr-calendar-gap,0.125rem)]'

/** The rows of days below each other. */
export const calendarWeeksStyles = 'grid gap-[var(--rfr-calendar-gap,0.125rem)]'

/** The name of a weekday above its column. */
export const calendarWeekdayStyles =
  'py-1.5 text-center text-[length:var(--rfr-calendar-weekday-font-size,var(--font-size-xs,0.75rem))] leading-4 text-[color:var(--rfr-calendar-weekday-fg,hsl(var(--muted-foreground)))] [font-weight:var(--rfr-calendar-weekday-font-weight,500)]'
