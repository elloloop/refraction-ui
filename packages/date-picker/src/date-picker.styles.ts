import { cva, touchTextClass } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property a date picker reads. The field has its own; the presets
 * are small outline buttons, and a dropdown is a popover with the days of a
 * calendar in it, so a brand sets those once. Each falls back to the theme's tokens.
 */
export const datePickerTokens: TokenContract = {
  name: 'date-picker',
  tokens: {
    bg: { variable: '--rfr-date-picker-bg', fallback: 'hsl(var(--background))', description: 'Fill' },
    'bg-readonly': { variable: '--rfr-date-picker-bg-readonly', fallback: 'hsl(var(--muted))', description: 'Fill while read-only' },
    fg: { variable: '--rfr-date-picker-fg', fallback: 'hsl(var(--foreground))', description: 'Text' },
    placeholder: { variable: '--rfr-date-picker-placeholder', fallback: 'hsl(var(--placeholder,var(--muted-foreground)))', description: 'The empty date' },
    'placeholder-readonly': { variable: '--rfr-date-picker-placeholder-readonly', fallback: 'hsl(var(--muted-foreground))', description: 'The empty date while read-only' },
    border: { variable: '--rfr-date-picker-border', fallback: 'hsl(var(--input))', description: 'Outline' },
    'border-hover': { variable: '--rfr-date-picker-border-hover', fallback: 'hsl(var(--foreground)/0.25)', description: 'Outline under the pointer' },
    'border-invalid': { variable: '--rfr-date-picker-border-invalid', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Outline and focus ring while invalid' },
    'border-width': { variable: '--rfr-date-picker-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Outline width' },
    ring: { variable: '--rfr-date-picker-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring' },
    radius: { variable: '--rfr-date-picker-radius', fallback: 'calc(var(--radius)-2px)', description: 'Corners' },
    shadow: { variable: '--rfr-date-picker-shadow', fallback: 'var(--shadow-sm)', description: 'Shadow' },
    'padding-x': { variable: '--rfr-date-picker-padding-x', fallback: '0.75rem', description: 'Room left and right' },
    'icon-fg': { variable: '--rfr-date-picker-icon-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Calendar icon' },
    'icon-fg-hover': { variable: '--rfr-date-picker-icon-fg-hover', fallback: 'hsl(var(--foreground))', description: 'Calendar icon under the pointer' },
    'message-fg': { variable: '--rfr-date-picker-message-fg', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Why a typed date was rejected' },
    height: { variable: '--rfr-date-picker-height', fallback: 'var(--input-height,2.5rem)', description: 'Height, default' },
    'font-size': { variable: '--rfr-date-picker-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size, default' },
    width: { variable: '--rfr-date-picker-width', fallback: '17.5rem', description: 'Width, unless a class says another' },
    'value-fg': { variable: '--rfr-date-picker-value-fg', fallback: 'hsl(var(--muted-foreground))', description: 'The date in your own format, beside the field' },
    'disabled-opacity': { variable: '--rfr-date-picker-disabled-opacity', fallback: 'var(--disabled-opacity,0.5)', description: 'Opacity while disabled' },
    gap: { variable: '--rfr-date-picker-gap', fallback: '0.5rem', description: 'Room between two presets' },
    'popover-radius': { variable: '--rfr-popover-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners' },
    'popover-border-width': { variable: '--rfr-popover-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of the edge' },
    'popover-border': { variable: '--rfr-popover-border', fallback: 'hsl(var(--border))', description: 'Edge of the surface' },
    'popover-bg': { variable: '--rfr-popover-bg', fallback: 'hsl(var(--popover))', description: 'Surface' },
    'calendar-padding': { variable: '--rfr-calendar-padding', fallback: '0.75rem', description: 'Room around month and days' },
    'popover-fg': { variable: '--rfr-popover-fg', fallback: 'hsl(var(--popover-foreground))', description: 'Text' },
    'popover-shadow': { variable: '--rfr-popover-shadow', fallback: 'var(--dropdown-shadow,var(--shadow-md))', description: 'Shadow' },
    'popover-duration': { variable: '--rfr-popover-duration', fallback: 'var(--transition-duration,150ms)', description: 'Time it takes to appear' },
    'calendar-day-bg-hover': { variable: '--rfr-calendar-day-bg-hover', fallback: 'hsl(var(--accent))', description: 'Fill of a day or an arrow under the pointer' },
    'calendar-day-fg-hover': { variable: '--rfr-calendar-day-fg-hover', fallback: 'hsl(var(--accent-foreground))', description: 'Text of a day or an arrow under the pointer' },
    'calendar-day-size': { variable: '--rfr-calendar-day-size', fallback: '2.25rem', description: 'Width and height of a day and of an arrow' },
    'calendar-day-radius': { variable: '--rfr-calendar-day-radius', fallback: 'var(--button-radius,calc(var(--radius)-2px))', description: 'Corners of a day and of an arrow' },
    'calendar-day-font-size': { variable: '--rfr-calendar-day-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of a day' },
    'calendar-ring': { variable: '--rfr-calendar-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring of days and arrows' },
    'calendar-day-bg-selected': { variable: '--rfr-calendar-day-bg-selected', fallback: 'hsl(var(--primary))', description: 'Fill of the selected day' },
    'calendar-day-fg-selected': { variable: '--rfr-calendar-day-fg-selected', fallback: 'hsl(var(--primary-foreground))', description: 'Text of the selected day' },
    'calendar-day-font-weight-selected': { variable: '--rfr-calendar-day-font-weight-selected', fallback: '500', description: 'Weight of the selected day' },
    'calendar-day-bg-selected-hover': { variable: '--rfr-calendar-day-bg-selected-hover', fallback: 'hsl(var(--primary)/0.9)', description: 'Fill of the selected day under the pointer' },
    'calendar-day-bg-today': { variable: '--rfr-calendar-day-bg-today', fallback: 'hsl(var(--accent))', description: 'Fill of today' },
    'calendar-day-fg-today': { variable: '--rfr-calendar-day-fg-today', fallback: 'hsl(var(--accent-foreground))', description: 'Text of today' },
    'calendar-day-font-weight-today': { variable: '--rfr-calendar-day-font-weight-today', fallback: '600', description: 'Weight of today' },
    'calendar-disabled-opacity': { variable: '--rfr-calendar-disabled-opacity', fallback: 'var(--disabled-opacity,0.5)', description: 'Opacity of a day that cannot be chosen' },
    'calendar-day-fg-outside': { variable: '--rfr-calendar-day-fg-outside', fallback: 'hsl(var(--muted-foreground))', description: 'Text of the days of the months before and after' },
    'button-height-xs': { variable: '--rfr-button-height-xs', fallback: 'max(1.5rem,calc(var(--input-height,2.5rem)-0.75rem))', description: 'Height, xs' },
    'button-radius': { variable: '--rfr-button-radius', fallback: 'var(--button-radius,calc(var(--radius)-2px))', description: 'Corners' },
    'button-border-width': { variable: '--rfr-button-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Outline width of the outline variant' },
    'button-border': { variable: '--rfr-button-border', fallback: 'hsl(var(--input))', description: 'Outline of the outline variant' },
    'button-outline-bg': { variable: '--rfr-button-outline-bg', fallback: 'hsl(var(--background))', description: 'Fill, outline' },
    'button-padding-x-xs': { variable: '--rfr-button-padding-x-xs', fallback: '0.5rem', description: 'Room left and right, xs' },
    'button-font-size-xs': { variable: '--rfr-button-font-size-xs', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size, xs' },
    'button-outline-fg': { variable: '--rfr-button-outline-fg', fallback: 'hsl(var(--foreground))', description: 'Text and icons, outline' },
    'button-font-weight': { variable: '--rfr-button-font-weight', fallback: '500', description: 'Weight of the text' },
    'button-shadow': { variable: '--rfr-button-shadow', fallback: 'var(--button-shadow,none)', description: 'Shadow of a filled button' },
    'button-outline-bg-hover': { variable: '--rfr-button-outline-bg-hover', fallback: 'hsl(var(--accent))', description: 'Fill under the pointer, outline' },
    'button-outline-fg-hover': { variable: '--rfr-button-outline-fg-hover', fallback: 'hsl(var(--accent-foreground))', description: 'Text under the pointer, outline' },
    'button-ring': { variable: '--rfr-button-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring' },
    'button-disabled-opacity': { variable: '--rfr-button-disabled-opacity', fallback: 'var(--disabled-opacity,0.5)', description: 'Opacity while disabled' },
  },
}

// The browser draws the parts of a date input: each is reached by its own name.
// The field is a grid, or the icon would stand right after the date. It is a mask, so it takes the colour of the field's other icons in light and dark.
const nativeDateStyles =
  '[&::-webkit-date-and-time-value]:text-start [&::-webkit-datetime-edit]:p-0 [&::-webkit-datetime-edit-fields-wrapper]:p-0 [&::-webkit-calendar-picker-indicator]:m-0 [&::-webkit-calendar-picker-indicator]:ms-auto [&::-webkit-calendar-picker-indicator]:size-4 [&::-webkit-calendar-picker-indicator]:shrink-0 [&::-webkit-calendar-picker-indicator]:p-0 [&::-webkit-calendar-picker-indicator]:bg-none [&::-webkit-calendar-picker-indicator]:bg-[var(--rfr-date-picker-icon-fg,hsl(var(--muted-foreground)))] [&::-webkit-calendar-picker-indicator]:[mask:url(data:image/svg+xml,%3Csvg%20xmlns=%27http://www.w3.org/2000/svg%27%20viewBox=%270%200%2024%2024%27%20fill=%27none%27%20stroke=%27%23000%27%20stroke-width=%272%27%20stroke-linecap=%27round%27%20stroke-linejoin=%27round%27%3E%3Cpath%20d=%27M8%202v4M16%202v4M3%2010h18%27/%3E%3Crect%20x=%273%27%20y=%274%27%20width=%2718%27%20height=%2718%27%20rx=%272%27/%3E%3C/svg%3E)_center/contain_no-repeat] enabled:[&::-webkit-calendar-picker-indicator]:cursor-pointer'

/**
 * The look of the field. Its ring lies over the outline, so nothing moves and no gap shows.
 * `data-empty` marks one without a date and `data-readonly` one that cannot be changed.
 */
const fieldLook =
  `h-[var(--rfr-date-picker-height,var(--input-height,2.5rem))] rounded-[var(--rfr-date-picker-radius,calc(var(--radius)-2px))] border-solid border-[length:var(--rfr-date-picker-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-date-picker-border,hsl(var(--input)))] bg-[var(--rfr-date-picker-bg,hsl(var(--background)))] py-1 text-[length:var(--rfr-date-picker-font-size,var(--font-size-sm,0.875rem))] [--typed-text-size:var(--rfr-date-picker-font-size,var(--font-size-sm,0.875rem))] text-start tabular-nums text-[color:var(--rfr-date-picker-fg,hsl(var(--foreground)))] [box-shadow:var(--rfr-date-picker-shadow,var(--shadow-sm))] transition-[color,background-color,border-color] motion-reduce:transition-none hover:[&:enabled:not([data-readonly],[aria-invalid=true])]:border-[color:var(--rfr-date-picker-border-hover,hsl(var(--foreground)/0.25))] focus-visible:[outline:2px_solid_var(--rfr-date-picker-ring,hsl(var(--ring)))] focus-visible:[outline-offset:-1px] disabled:cursor-not-allowed disabled:opacity-[var(--rfr-date-picker-disabled-opacity,var(--disabled-opacity,0.5))] [&[data-empty]:not(:focus)]:text-[color:var(--rfr-date-picker-placeholder,hsl(var(--placeholder,var(--muted-foreground))))] data-[readonly]:bg-[var(--rfr-date-picker-bg-readonly,hsl(var(--muted)))] data-[readonly]:[box-shadow:none] [&[data-readonly][data-empty]]:text-[color:var(--rfr-date-picker-placeholder-readonly,hsl(var(--muted-foreground)))] aria-[invalid=true]:border-[color:var(--rfr-date-picker-border-invalid,hsl(var(--destructive-text,var(--destructive))))] aria-[invalid=true]:focus-visible:[outline:2px_solid_var(--rfr-date-picker-border-invalid,hsl(var(--destructive-text,var(--destructive))))] ${touchTextClass}`

const fieldWidth = '[:where(&)]:w-[var(--rfr-date-picker-width,17.5rem)] min-w-0 max-w-full'

/** The field of `native`, which holds a date input of the browser. */
export const datePickerTriggerStyles = `inline-grid items-center ${fieldWidth} px-[var(--rfr-date-picker-padding-x,0.75rem)] ${fieldLook} ${nativeDateStyles}`

/** Around the field, its calendar button and the words under it. It has the width. */
export const datePickerRootStyles = `relative inline-flex flex-col ${fieldWidth}`

/** The field a date is typed into. It has room for the button at its end, and has the focus ring while its calendar is open. */
export const datePickerFieldStyles = `w-full text-ellipsis selection:bg-[hsl(var(--primary)/0.2)] ps-[var(--rfr-date-picker-padding-x,0.75rem)] pe-[calc(var(--rfr-date-picker-padding-x,0.75rem)+1.5rem)] ${fieldLook} placeholder:text-[color:var(--rfr-date-picker-placeholder,hsl(var(--placeholder,var(--muted-foreground))))] data-[readonly]:placeholder:text-[color:var(--rfr-date-picker-placeholder-readonly,hsl(var(--muted-foreground)))] aria-expanded:[outline:2px_solid_var(--rfr-date-picker-ring,hsl(var(--ring)))] aria-expanded:[outline-offset:-1px]`

/** The calendar at the end of the field. The place to press is larger than the icon. */
export const datePickerButtonStyles =
  "[@media(pointer:coarse)]:before:absolute [@media(pointer:coarse)]:before:-inset-2 [@media(pointer:coarse)]:before:content-[''] absolute end-[calc(var(--rfr-date-picker-padding-x,0.75rem)-0.375rem)] top-[calc((var(--rfr-date-picker-height,var(--input-height,2.5rem))-1.75rem)/2)] flex size-7 items-center justify-center rounded-[max(0px,calc(var(--rfr-date-picker-radius,calc(var(--radius)-2px))-2px))] text-[color:var(--rfr-date-picker-icon-fg,hsl(var(--muted-foreground)))] transition-colors motion-reduce:transition-none enabled:hover:text-[color:var(--rfr-date-picker-icon-fg-hover,hsl(var(--foreground)))] focus-visible:[outline:2px_solid_var(--rfr-date-picker-ring,hsl(var(--ring)))] focus-visible:[outline-offset:-2px] disabled:cursor-not-allowed disabled:opacity-[var(--rfr-date-picker-disabled-opacity,var(--disabled-opacity,0.5))] [&_svg]:size-4"

/** Why a typed date was rejected, under the field. */
export const datePickerMessageStyles =
  'mt-1.5 text-[length:var(--font-size-xs,0.75rem)] text-[color:var(--rfr-date-picker-message-fg,hsl(var(--destructive-text,var(--destructive))))]'

/** The chosen date in the caller's own format, beside the field. */
export const datePickerValueStyles =
  'ms-3 text-[length:var(--rfr-date-picker-font-size,var(--font-size-sm,0.875rem))] text-[color:var(--rfr-date-picker-value-fg,hsl(var(--muted-foreground)))]'

/** The surface of a dropdown, 4px under the field: that of every popover. */
export const datePickerDropdownStyles =
  'absolute z-50 mt-1 [:where(&)]:w-max max-w-[calc(100vw-1rem)] rounded-[var(--rfr-popover-radius,var(--card-radius,var(--radius)))] border-solid border-[length:var(--rfr-popover-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-popover-border,hsl(var(--border)))] bg-[var(--rfr-popover-bg,hsl(var(--popover)))] p-[var(--rfr-calendar-padding,0.75rem)] text-[color:var(--rfr-popover-fg,hsl(var(--popover-foreground)))] [box-shadow:var(--rfr-popover-shadow,var(--dropdown-shadow,var(--shadow-md)))] outline-none motion-safe:animate-fade-in-scale motion-safe:[animation-duration:var(--rfr-popover-duration,var(--transition-duration,150ms))]! motion-reduce:animate-none'

/** A calendar on that surface, which has the edge, the fill and the room. */
export const datePickerCalendarStyles =
  '[--rfr-calendar-bg:transparent] [--rfr-calendar-border-width:0px] [--rfr-calendar-fg:currentColor] [--rfr-calendar-padding:0px] [--rfr-calendar-radius:0px] [--rfr-calendar-shadow:none]'

export const datePickerGridStyles = 'w-full border-collapse'

const dayHoverStyles =
  'enabled:hover:bg-[var(--rfr-calendar-day-bg-hover,hsl(var(--accent)))] enabled:hover:text-[color:var(--rfr-calendar-day-fg-hover,hsl(var(--accent-foreground)))]'

/** A day in a dropdown: the same as one in a calendar. */
export const datePickerDayVariants = cva({
  base: 'relative inline-flex size-[var(--rfr-calendar-day-size,2.25rem)] shrink-0 items-center justify-center rounded-[var(--rfr-calendar-day-radius,var(--button-radius,calc(var(--radius)-2px)))] text-[length:var(--rfr-calendar-day-font-size,var(--font-size-sm,0.875rem))] leading-none tabular-nums transition-colors motion-reduce:transition-none focus-visible:z-10 focus-visible:[outline:2px_solid_var(--rfr-calendar-ring,hsl(var(--ring)))] focus-visible:[outline-offset:2px]',
  variants: {
    state: {
      default: dayHoverStyles,
      selected:
        'bg-[var(--rfr-calendar-day-bg-selected,hsl(var(--primary)))] text-[color:var(--rfr-calendar-day-fg-selected,hsl(var(--primary-foreground)))] [font-weight:var(--rfr-calendar-day-font-weight-selected,500)] enabled:hover:bg-[var(--rfr-calendar-day-bg-selected-hover,hsl(var(--primary)/0.9))]',
      today:
        'bg-[var(--rfr-calendar-day-bg-today,hsl(var(--accent)))] text-[color:var(--rfr-calendar-day-fg-today,hsl(var(--accent-foreground)))] [font-weight:var(--rfr-calendar-day-font-weight-today,600)]',
      disabled: 'pointer-events-none opacity-[var(--rfr-calendar-disabled-opacity,var(--disabled-opacity,0.5))]',
      outside: `text-[color:var(--rfr-calendar-day-fg-outside,hsl(var(--muted-foreground)))] ${dayHoverStyles}`,
    },
  },
  defaultVariants: {
    state: 'default',
  },
})

/** Hours and minutes under the days of a dropdown. */
export const datePickerTimeStyles =
  'mt-3 flex items-center gap-2 border-t-[length:var(--rfr-popover-border-width,max(1px,var(--border-width,1px)))] border-solid border-[color:var(--rfr-popover-border,hsl(var(--border)))] pt-3 text-[length:var(--rfr-date-picker-font-size,var(--font-size-sm,0.875rem))]'

/** A small input in that row, as wide as two digits unless a class says another. */
export const datePickerTimeInputStyles =
  `h-[calc(var(--rfr-date-picker-height,var(--input-height,2.5rem))-0.5rem)] [:where(&)]:w-14 rounded-[var(--rfr-date-picker-radius,calc(var(--radius)-2px))] border-solid border-[length:var(--rfr-date-picker-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-date-picker-border,hsl(var(--input)))] bg-[var(--rfr-date-picker-bg,hsl(var(--background)))] px-2 text-center text-[length:var(--rfr-date-picker-font-size,var(--font-size-sm,0.875rem))] [--typed-text-size:var(--rfr-date-picker-font-size,var(--font-size-sm,0.875rem))] tabular-nums text-[color:var(--rfr-date-picker-fg,hsl(var(--foreground)))] transition-[color,background-color,border-color] motion-reduce:transition-none hover:[&:enabled:not([aria-invalid=true])]:border-[color:var(--rfr-date-picker-border-hover,hsl(var(--foreground)/0.25))] focus-visible:[outline:2px_solid_var(--rfr-date-picker-ring,hsl(var(--ring)))] focus-visible:[outline-offset:-1px] aria-[invalid=true]:border-[color:var(--rfr-date-picker-border-invalid,hsl(var(--destructive-text,var(--destructive))))] aria-[invalid=true]:focus-visible:[outline:2px_solid_var(--rfr-date-picker-border-invalid,hsl(var(--destructive-text,var(--destructive))))] disabled:cursor-not-allowed disabled:opacity-[var(--rfr-date-picker-disabled-opacity,var(--disabled-opacity,0.5))] ${touchTextClass}`

/** The row of preset buttons ("Today", "Tomorrow", …) next to the picker. */
export const datePickerPresetsStyles = 'mt-2 flex flex-wrap gap-[var(--rfr-date-picker-gap,0.5rem)]'

/** The same row above the days of an open calendar. It takes their width and adds none of its own. */
export const datePickerPopoverPresetsStyles =
  'mb-3 flex w-0 min-w-full flex-wrap gap-[var(--rfr-date-picker-gap,0.5rem)]'

/** A preset: our small outline button. */
export const datePickerPresetStyles =
  'inline-flex h-[var(--rfr-button-height-xs,max(1.5rem,calc(var(--input-height,2.5rem)-0.75rem)))] items-center justify-center whitespace-nowrap rounded-[var(--rfr-button-radius,var(--button-radius,calc(var(--radius)-2px)))] border-solid border-[length:var(--rfr-button-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-button-border,hsl(var(--input)))] bg-[var(--rfr-button-outline-bg,hsl(var(--background)))] px-[var(--rfr-button-padding-x-xs,0.5rem)] text-[length:var(--rfr-button-font-size-xs,var(--font-size-xs,0.75rem))] text-[color:var(--rfr-button-outline-fg,hsl(var(--foreground)))] [font-weight:var(--rfr-button-font-weight,500)] [box-shadow:var(--rfr-button-shadow,var(--button-shadow,none))] transition-colors motion-reduce:transition-none hover:bg-[var(--rfr-button-outline-bg-hover,hsl(var(--accent)))] hover:text-[color:var(--rfr-button-outline-fg-hover,hsl(var(--accent-foreground)))] focus-visible:[outline:2px_solid_var(--rfr-button-ring,hsl(var(--ring)))] focus-visible:[outline-offset:2px] disabled:pointer-events-none disabled:opacity-[var(--rfr-button-disabled-opacity,var(--disabled-opacity,0.5))]'
