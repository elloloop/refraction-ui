import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property an event calendar reads. Each falls back to the
 * theme's tokens, so a calendar without any looks like the rest of the theme.
 */
export const eventCalendarTokens: TokenContract = {
  name: 'event-calendar',
  tokens: {
    bg: { variable: '--rfr-event-calendar-bg', fallback: 'hsl(var(--background))', description: 'Background, also the hairline that keeps two events apart' },
    fg: { variable: '--rfr-event-calendar-fg', fallback: 'hsl(var(--foreground))', description: 'Text of the calendar' },
    border: { variable: '--rfr-event-calendar-border', fallback: 'hsl(var(--border))', description: 'The edge and the line below the header' },
    line: { variable: '--rfr-event-calendar-line', fallback: 'var(--rfr-event-calendar-border,hsl(var(--border)))', description: 'The lines between days and hours' },
    'border-width': { variable: '--rfr-event-calendar-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of the edge' },
    radius: { variable: '--rfr-event-calendar-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corner radius' },
    shadow: { variable: '--rfr-event-calendar-shadow', fallback: 'none', description: 'Shadow of the calendar' },
    ring: { variable: '--rfr-event-calendar-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring of a day, a slot and an event' },
    'muted-fg': { variable: '--rfr-event-calendar-muted-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Weekdays, hours and "+2 more"' },
    'title-font-size': { variable: '--rfr-event-calendar-title-font-size', fallback: 'var(--font-size-base,1rem)', description: 'Size of the title of the period' },
    'grid-max-height': { variable: '--rfr-event-calendar-grid-max-height', fallback: '35rem', description: 'Height at which days and weeks start to scroll' },
    'gutter-width': { variable: '--rfr-event-calendar-gutter-width', fallback: '4.5rem', description: 'Width of the column of hours' },
    'day-width': { variable: '--rfr-event-calendar-day-width', fallback: '4.5rem', description: 'Least width of a day in a week. A narrow calendar scrolls sideways' },
    'hour-height': { variable: '--rfr-event-calendar-hour-height', fallback: '4rem', description: 'Height of one hour' },
    'half-hour-border': { variable: '--rfr-event-calendar-half-hour-border', fallback: 'hsl(var(--border)/0.5)', description: 'The dashed lines between the hours' },
    'slot-bg-hover': { variable: '--rfr-event-calendar-slot-bg-hover', fallback: 'hsl(var(--muted)/0.5)', description: 'An empty day or slot under the pointer' },
    'slot-bg-chosen': { variable: '--rfr-event-calendar-slot-bg-chosen', fallback: 'hsl(var(--accent))', description: 'The days a drag goes over' },
    'today-bg': { variable: '--rfr-event-calendar-today-bg', fallback: 'hsl(var(--primary))', description: 'The circle around today' },
    'today-fg': { variable: '--rfr-event-calendar-today-fg', fallback: 'hsl(var(--primary-foreground))', description: 'The number in it' },
    'day-height': { variable: '--rfr-event-calendar-day-height', fallback: 'calc(2.25rem+1px+1.625rem*var(--day-events,3))', description: 'Least height of a day in a month. It has room for all its rows of events unless set' },
    'outside-bg': { variable: '--rfr-event-calendar-outside-bg', fallback: 'hsl(var(--muted)/0.4)', description: 'Days of the month before and after' },
    'outside-fg': { variable: '--rfr-event-calendar-outside-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Their numbers' },
    'event-radius': { variable: '--rfr-event-calendar-event-radius', fallback: 'min(calc(var(--radius)-4px),8px)', description: 'Corner radius of an event' },
    'event-font-size': { variable: '--rfr-event-calendar-event-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text of an event' },
    'event-bar': { variable: '--rfr-event-calendar-event-bar', fallback: 'color-mix(in srgb,currentColor 45%,transparent)', description: 'The bar at the start of an event' },
    'event-filter-hover': { variable: '--rfr-event-calendar-event-filter-hover', fallback: 'none', description: 'A filter over an event under the pointer' },
    'event-tint-hover': { variable: '--rfr-event-calendar-event-tint-hover', fallback: 'hsl(var(--foreground)/0.08)', description: 'What lies over the fill of an event under the pointer' },
    'preview-border': { variable: '--rfr-event-calendar-preview-border', fallback: 'hsl(var(--primary))', description: 'Outline of the event being drawn' },
    'preview-bg': { variable: '--rfr-event-calendar-preview-bg', fallback: 'hsl(var(--primary)/0.1)', description: 'Its fill' },
    'loading-bg': { variable: '--rfr-event-calendar-loading-bg', fallback: 'hsl(var(--muted-foreground)/0.14)', description: 'The blocks that stand for the events while they load' },
    'now-color': { variable: '--rfr-event-calendar-now-color', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'The line at the time it is now' },
    'event-primary-bg': { variable: '--rfr-event-calendar-event-primary-bg', fallback: 'hsl(var(--primary))', description: 'Primary event' },
    'event-primary-fg': { variable: '--rfr-event-calendar-event-primary-fg', fallback: 'hsl(var(--primary-foreground))', description: 'Its text' },
    'event-secondary-bg': { variable: '--rfr-event-calendar-event-secondary-bg', fallback: 'hsl(var(--secondary))', description: 'Secondary event' },
    'event-secondary-fg': { variable: '--rfr-event-calendar-event-secondary-fg', fallback: 'hsl(var(--secondary-foreground))', description: 'Its text' },
    'event-tertiary-bg': { variable: '--rfr-event-calendar-event-tertiary-bg', fallback: 'hsl(var(--tertiary))', description: 'Tertiary event' },
    'event-tertiary-fg': { variable: '--rfr-event-calendar-event-tertiary-fg', fallback: 'hsl(var(--tertiary-foreground))', description: 'Its text' },
    'event-accent-bg': { variable: '--rfr-event-calendar-event-accent-bg', fallback: 'hsl(var(--accent))', description: 'Accent event' },
    'event-accent-fg': { variable: '--rfr-event-calendar-event-accent-fg', fallback: 'hsl(var(--accent-foreground))', description: 'Its text' },
    'event-success-bg': { variable: '--rfr-event-calendar-event-success-bg', fallback: 'hsl(var(--success))', description: 'Success event' },
    'event-success-fg': { variable: '--rfr-event-calendar-event-success-fg', fallback: 'hsl(var(--success-foreground))', description: 'Its text' },
    'event-warning-bg': { variable: '--rfr-event-calendar-event-warning-bg', fallback: 'hsl(var(--warning))', description: 'Warning event' },
    'event-warning-fg': { variable: '--rfr-event-calendar-event-warning-fg', fallback: 'hsl(var(--warning-foreground))', description: 'Its text' },
    'event-info-bg': { variable: '--rfr-event-calendar-event-info-bg', fallback: 'hsl(var(--info))', description: 'Info event' },
    'event-info-fg': { variable: '--rfr-event-calendar-event-info-fg', fallback: 'hsl(var(--info-foreground))', description: 'Its text' },
    'event-destructive-bg': { variable: '--rfr-event-calendar-event-destructive-bg', fallback: 'hsl(var(--destructive))', description: 'Destructive event' },
    'event-destructive-fg': { variable: '--rfr-event-calendar-event-destructive-fg', fallback: 'hsl(var(--destructive-foreground))', description: 'Its text' },
    'event-muted-bg': { variable: '--rfr-event-calendar-event-muted-bg', fallback: 'hsl(var(--muted))', description: 'Muted event' },
    'event-muted-fg': { variable: '--rfr-event-calendar-event-muted-fg', fallback: 'hsl(var(--foreground))', description: 'Its text' },
  },
}

const FOCUS_OUTLINE = 'focus-visible:[outline:2px_solid_var(--rfr-event-calendar-ring,hsl(var(--ring)))]'

/** The ring of a day or slot lies inside it, or its neighbours would cover it. */
const FOCUS_RING_INSET = `${FOCUS_OUTLINE} focus-visible:[outline-offset:-2px]`

/** Empty time under the pointer, where a press asks for a new event. */
const CREATE_HOVER = 'hover:bg-[var(--rfr-event-calendar-slot-bg-hover,hsl(var(--muted)/0.5))]'

/** The ring of an event leaves a hairline, so that it shows on a fill of its own colour. */
const FOCUS_RING = `${FOCUS_OUTLINE} focus-visible:[outline-offset:1px]`

/** Root container. */
export const eventCalendarVariants = cva({
  base: 'flex flex-col overflow-hidden rounded-[var(--rfr-event-calendar-radius,var(--card-radius,var(--radius)))] border-solid border-[length:var(--rfr-event-calendar-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-event-calendar-border,hsl(var(--border)))] bg-[var(--rfr-event-calendar-bg,hsl(var(--background)))] text-[color:var(--rfr-event-calendar-fg,hsl(var(--foreground)))] [box-shadow:var(--rfr-event-calendar-shadow,none)]',
  variants: {
    view: {
      day: '',
      week: '',
      month: '',
    },
  },
  defaultVariants: {
    view: 'week',
  },
})

/** Header bar: today / previous / next, the period title and the view switch. */
export const eventCalendarHeaderClass =
  'flex flex-wrap items-center gap-2 border-b border-[color:var(--rfr-event-calendar-border,hsl(var(--border)))] px-3 py-2'

/** Group holding the today / previous / next controls. */
export const eventCalendarNavClass = 'flex items-center gap-1'

/** Extra classes for the icon-only previous / next buttons: a hit area wider than the button. */
export const eventCalendarNavIconClass = 'relative after:absolute after:-inset-1'

/** Visible period title (also a polite live region so paging is announced). */
export const eventCalendarTitleClass =
  'min-w-36 flex-1 [overflow-wrap:anywhere] text-[length:var(--rfr-event-calendar-title-font-size,var(--font-size-base,1rem))] font-semibold tabular-nums'

/** The time-grid (`role="grid"`) scroll container. The room at its end is for the ring of the last day's events. */
export const eventCalendarTimeGridClass =
  'relative max-h-[var(--rfr-event-calendar-grid-max-height,35rem)] overflow-auto pe-px'

/** Sticky header rowgroup holding the day headers and the all-day row. */
export const eventCalendarTimeGridHeadClass =
  'sticky top-0 z-30 min-w-min border-b border-[color:var(--rfr-event-calendar-border,hsl(var(--border)))] bg-[var(--rfr-event-calendar-bg,hsl(var(--background)))]'

/** The rowgroup of the hours. It is as wide as its days, also where the calendar is not. */
export const eventCalendarTimeGridBodyClass = 'min-w-min'

/** A row of days: of the time grid, or a week of a month. */
export const eventCalendarRowClass = 'flex'

/** The row of one slot. `--slot-hours` says how much of an hour it is. */
export const eventCalendarSlotRowClass =
  'flex h-[calc(var(--rfr-event-calendar-hour-height,4rem)*var(--slot-hours,1))]'

/** The fixed-width gutter column holding hour labels. */
export const eventCalendarGutterClass =
  'w-[var(--rfr-event-calendar-gutter-width,4.5rem)] shrink-0 pe-2 text-end text-[length:var(--font-size-xs,0.75rem)] tabular-nums text-[color:var(--rfr-event-calendar-muted-fg,hsl(var(--muted-foreground)))]'

/** The label of an hour, level with its line. */
export const eventCalendarHourLabelClass = 'block -translate-y-1/2 leading-none'

/** The room above the first line, which half of its label needs. One per day, so that the lines between days go through. */
export const eventCalendarGridStartClass =
  'h-2.5 min-w-[var(--rfr-event-calendar-day-width,4.5rem)] flex-1 border-s border-[color:var(--rfr-event-calendar-line,var(--rfr-event-calendar-border,hsl(var(--border))))]'

/** A day column header in the time grid. */
export const eventCalendarColumnHeaderVariants = cva({
  base: 'flex min-w-[var(--rfr-event-calendar-day-width,4.5rem)] flex-1 items-center py-2 text-[length:var(--font-size-xs,0.75rem)]',
  variants: {
    today: {
      true: 'font-semibold text-[color:var(--rfr-event-calendar-fg,hsl(var(--foreground)))]',
      false: 'text-[color:var(--rfr-event-calendar-muted-fg,hsl(var(--muted-foreground)))]',
    },
    /** `row` is for a day on its own, whose name belongs at the start of its events. */
    layout: {
      column: 'flex-col gap-0.5',
      row: 'gap-1.5 px-2',
    },
  },
  defaultVariants: {
    today: 'false',
    layout: 'column',
  },
})

/** The day-of-month figure. Today is filled *and* circled, so it is not colour alone. */
export const eventCalendarDayNumberVariants = cva({
  base: 'inline-flex h-7 shrink-0 items-center justify-center rounded-full text-[length:var(--font-size-sm,0.875rem)] tabular-nums',
  variants: {
    today: {
      true: 'bg-[var(--rfr-event-calendar-today-bg,hsl(var(--primary)))] font-semibold text-[color:var(--rfr-event-calendar-today-fg,hsl(var(--primary-foreground)))]',
      false: '',
    },
    /** `pill` fits month-boundary text such as "Nov 1". */
    shape: {
      circle: 'w-7',
      pill: 'min-w-7 px-2 font-medium',
    },
  },
  defaultVariants: {
    today: 'false',
    shape: 'circle',
  },
})

/** All-day cell (one per day) in the time-grid head. */
export const eventCalendarAllDayCellVariants = cva({
  base: `relative min-w-[var(--rfr-event-calendar-day-width,4.5rem)] flex-1 border-s border-[color:var(--rfr-event-calendar-line,var(--rfr-event-calendar-border,hsl(var(--border))))] ${FOCUS_RING_INSET}`,
  variants: {
    preview: {
      true: 'bg-[var(--rfr-event-calendar-slot-bg-chosen,hsl(var(--accent)))]',
      false: '',
    },
    /** Whether a press asks for a new event. */
    creates: { true: 'cursor-pointer', false: '' },
  },
  compoundVariants: [{ preview: 'false', creates: 'true', class: CREATE_HOVER }],
  defaultVariants: {
    preview: 'false',
    creates: 'true',
  },
})

/** A slot cell of the time grid. */
export const eventCalendarSlotVariants = cva({
  base: `relative min-w-[var(--rfr-event-calendar-day-width,4.5rem)] flex-1 border-s border-t border-s-[color:var(--rfr-event-calendar-line,var(--rfr-event-calendar-border,hsl(var(--border))))] ${FOCUS_RING_INSET}`,
  variants: {
    hour: {
      true: 'border-t-[color:var(--rfr-event-calendar-line,var(--rfr-event-calendar-border,hsl(var(--border))))]',
      false: '[border-top-style:dashed] border-t-[color:var(--rfr-event-calendar-half-hour-border,hsl(var(--border)/0.5))]',
    },
    /** Whether a press asks for a new event. */
    creates: { true: `cursor-pointer ${CREATE_HOVER}`, false: '' },
  },
  defaultVariants: {
    hour: 'false',
    creates: 'true',
  },
})

/**
 * An event block / chip. `color` is a semantic token name; each fill uses its
 * paired foreground, and the bar at the start follows that.
 */
export const eventCalendarEventVariants = cva({
  base: [
    'flex min-w-0 overflow-hidden rounded-[var(--rfr-event-calendar-event-radius,min(calc(var(--radius)-4px),8px))] text-start text-[length:var(--rfr-event-calendar-event-font-size,var(--font-size-xs,0.75rem))] leading-tight [box-shadow:0_0_0_1px_var(--rfr-event-calendar-bg,hsl(var(--background)))]',
    // The bar at the start of the block, which each appearance places and colours.
    'before:absolute',
    'focus-visible:z-20',
    FOCUS_RING,
  ].join(' '),
  variants: {
    /** The calendar's colour: a compound below gives it to the fill or the edge. */
    color: { primary: '', secondary: '', tertiary: '', accent: '', success: '', warning: '', info: '', destructive: '', muted: '' },
    layout: {
      timed:
        'absolute z-10 py-[3px] ps-2.5 pe-1.5 [container-type:size] data-[continues-before]:rounded-t-none data-[continues-after]:rounded-b-none',
      bar: 'absolute z-10 h-6 [container-type:inline-size] items-center gap-1.5 ps-2.5 pe-1.5 data-[continues-before]:rounded-s-none data-[continues-after]:rounded-e-none',
      chip: 'relative h-6 w-full shrink-0 [container-type:inline-size] items-center gap-1.5 ps-2.5 pe-1.5 data-[continues-before]:rounded-s-none data-[continues-after]:rounded-e-none',
    },
    /**
     * `solid` fills the block with its colour. `tint` is quiet: a light wash of
     * the colour, its edge in the full colour and the text of the calendar.
     */
    appearance: {
      solid: 'before:inset-y-[3px] before:start-[3px] before:w-[3px] before:rounded-full before:bg-[var(--rfr-event-calendar-event-bar,color-mix(in_srgb,currentColor_45%,transparent))]',
      tint: 'bg-[color-mix(in_srgb,var(--event-color)_14%,var(--rfr-event-calendar-bg,hsl(var(--background))))] text-[color:var(--rfr-event-calendar-fg,hsl(var(--foreground)))] before:inset-y-0 before:start-0 before:w-1 before:rounded-none before:bg-[var(--event-color)]',
    },
    /** Whether a press opens it. */
    opens: {
      true: 'transition-[filter] motion-reduce:transition-none hover:[background-image:linear-gradient(var(--rfr-event-calendar-event-tint-hover,hsl(var(--foreground)/0.08)),var(--rfr-event-calendar-event-tint-hover,hsl(var(--foreground)/0.08)))] hover:[filter:var(--rfr-event-calendar-event-filter-hover,none)]',
      false: 'cursor-default',
    },
  },
  // A secondary, accent or muted fill is as pale as the page: its edge is in a grey that shows.
  compoundVariants: [
    { appearance: 'solid', color: 'primary', class: 'bg-[var(--rfr-event-calendar-event-primary-bg,hsl(var(--primary)))] text-[color:var(--rfr-event-calendar-event-primary-fg,hsl(var(--primary-foreground)))]' },
    { appearance: 'solid', color: 'secondary', class: 'bg-[var(--rfr-event-calendar-event-secondary-bg,hsl(var(--secondary)))] text-[color:var(--rfr-event-calendar-event-secondary-fg,hsl(var(--secondary-foreground)))]' },
    { appearance: 'solid', color: 'tertiary', class: 'bg-[var(--rfr-event-calendar-event-tertiary-bg,hsl(var(--tertiary)))] text-[color:var(--rfr-event-calendar-event-tertiary-fg,hsl(var(--tertiary-foreground)))]' },
    { appearance: 'solid', color: 'accent', class: 'bg-[var(--rfr-event-calendar-event-accent-bg,hsl(var(--accent)))] text-[color:var(--rfr-event-calendar-event-accent-fg,hsl(var(--accent-foreground)))]' },
    { appearance: 'solid', color: 'success', class: 'bg-[var(--rfr-event-calendar-event-success-bg,hsl(var(--success)))] text-[color:var(--rfr-event-calendar-event-success-fg,hsl(var(--success-foreground)))]' },
    { appearance: 'solid', color: 'warning', class: 'bg-[var(--rfr-event-calendar-event-warning-bg,hsl(var(--warning)))] text-[color:var(--rfr-event-calendar-event-warning-fg,hsl(var(--warning-foreground)))]' },
    { appearance: 'solid', color: 'info', class: 'bg-[var(--rfr-event-calendar-event-info-bg,hsl(var(--info)))] text-[color:var(--rfr-event-calendar-event-info-fg,hsl(var(--info-foreground)))]' },
    { appearance: 'solid', color: 'destructive', class: 'bg-[var(--rfr-event-calendar-event-destructive-bg,hsl(var(--destructive)))] text-[color:var(--rfr-event-calendar-event-destructive-fg,hsl(var(--destructive-foreground)))]' },
    { appearance: 'solid', color: 'muted', class: 'bg-[var(--rfr-event-calendar-event-muted-bg,hsl(var(--muted)))] text-[color:var(--rfr-event-calendar-event-muted-fg,hsl(var(--foreground)))]' },
    { appearance: 'tint', color: 'primary', class: '[--event-color:var(--rfr-event-calendar-event-primary-bg,hsl(var(--primary)))]' },
    { appearance: 'tint', color: 'secondary', class: '[--event-color:hsl(var(--muted-foreground))]' },
    { appearance: 'tint', color: 'tertiary', class: '[--event-color:var(--rfr-event-calendar-event-tertiary-bg,hsl(var(--tertiary)))]' },
    { appearance: 'tint', color: 'accent', class: '[--event-color:hsl(var(--muted-foreground))]' },
    { appearance: 'tint', color: 'success', class: '[--event-color:var(--rfr-event-calendar-event-success-bg,hsl(var(--success)))]' },
    { appearance: 'tint', color: 'warning', class: '[--event-color:var(--rfr-event-calendar-event-warning-bg,hsl(var(--warning)))]' },
    { appearance: 'tint', color: 'info', class: '[--event-color:var(--rfr-event-calendar-event-info-bg,hsl(var(--info)))]' },
    { appearance: 'tint', color: 'destructive', class: '[--event-color:var(--rfr-event-calendar-event-destructive-bg,hsl(var(--destructive)))]' },
    { appearance: 'tint', color: 'muted', class: '[--event-color:hsl(var(--muted-foreground))]' },
  ],
  defaultVariants: {
    color: 'primary',
    layout: 'timed',
    appearance: 'solid',
    opens: 'true',
  },
})

/** How events are filled. */
export type EventCalendarEventAppearance = 'solid' | 'tint'

/** "+N more" on an event of a cascade, for those that start with it. It opens that day. */
export const eventCalendarFoldedClass = [
  'absolute z-20 h-6 whitespace-nowrap rounded-full border border-[color:var(--rfr-event-calendar-border,hsl(var(--border)))] bg-[var(--rfr-event-calendar-bg,hsl(var(--background)))] px-1.5 text-[length:var(--rfr-event-calendar-event-font-size,var(--font-size-xs,0.75rem))] font-medium leading-none text-[color:var(--rfr-event-calendar-fg,hsl(var(--foreground)))]',
  'after:absolute after:-inset-0.5',
  'hover:bg-[hsl(var(--accent))] hover:text-[color:hsl(var(--accent-foreground))]',
  FOCUS_RING,
].join(' ')

/**
 * The text of an event in the time grid. How it lies follows the height that
 * is left: a short event has one line, a longer one its time below the title.
 */
export const eventCalendarEventBodyClass =
  'flex h-full w-full min-w-0 items-center gap-x-1.5 gap-y-0.5 [@container_(min-height:2rem)]:flex-col [@container_(min-height:2rem)]:items-stretch'

/** The part of a covered block that shows. Lower than a line, it has no words. */
export const eventCalendarCoveredClass =
  'block w-full min-w-0 self-start overflow-hidden [container-type:size] [&>span]:[@container_(max-height:0.93rem)]:invisible'

/** Event title text. It goes before the other words where room is short. */
export const eventCalendarEventTitleClass =
  'min-w-0 truncate font-medium [@container_(min-height:3rem)]:line-clamp-2 [@container_(min-height:3rem)]:whitespace-normal'

/** Event time / category text: what room the title leaves. A short event in a narrow day has none, nor has one between others. */
export const eventCalendarEventMetaClass =
  'min-w-0 flex-1 truncate [@container_(max-width:3.49rem)]:hidden [@container_(max-width:5.5rem)_and_(max-height:1.99rem)]:hidden [@container_(min-height:2rem)]:flex-none [@container_(min-height:4rem)_and_(min-width:3.5rem)]:line-clamp-2 [@container_(min-height:4rem)]:whitespace-normal'

/** The category in a month's chip. Only a wide day has room for it. */
export const eventCalendarChipMetaClass = 'hidden min-w-0 flex-1 truncate [@container_(min-width:14rem)]:inline'

/** The start time before a title. A narrow day leaves it out for the title's sake. */
export const eventCalendarEventLeadClass =
  'hidden shrink-0 tabular-nums [@container_(min-width:7rem)]:inline'

/** The current-time line (decorative; today's header carries `aria-current`). */
export const eventCalendarNowLineClass =
  'pointer-events-none absolute inset-x-0 z-20 h-0.5 -translate-y-1/2 bg-[var(--rfr-event-calendar-now-color,hsl(var(--destructive-text,var(--destructive))))] before:absolute before:-start-1 before:-top-1 before:size-2.5 before:rounded-full before:bg-[var(--rfr-event-calendar-now-color,hsl(var(--destructive-text,var(--destructive))))]'

/** Drag / click create preview block. */
export const eventCalendarPreviewClass =
  'pointer-events-none absolute inset-x-0.5 z-20 rounded-[var(--rfr-event-calendar-event-radius,min(calc(var(--radius)-4px),8px))] border-2 border-dashed border-[color:var(--rfr-event-calendar-preview-border,hsl(var(--primary)))] bg-[var(--rfr-event-calendar-preview-bg,hsl(var(--primary)/0.1))]'

/** What a block that stands for an event looks like while the events load. */
const PLACEHOLDER =
  'pointer-events-none rounded-[var(--rfr-event-calendar-event-radius,min(calc(var(--radius)-4px),8px))] bg-[var(--rfr-event-calendar-loading-bg,hsl(var(--muted-foreground)/0.14))] motion-safe:animate-pulse'

/** Such a block between the hours. */
export const eventCalendarTimedPlaceholderClass = `${PLACEHOLDER} absolute inset-x-0.5 z-10`

/** Such a block in a day of a month, as high as an event there. */
export const eventCalendarChipPlaceholderClass = `${PLACEHOLDER} h-6 w-full shrink-0`

/** Month grid (`role="grid"`). */
export const eventCalendarMonthGridClass = 'flex flex-col'

/** Month weekday header row. The line below it is that of the first week. */
export const eventCalendarMonthHeadClass = 'flex'

/** A month weekday column header. */
export const eventCalendarMonthColumnHeaderClass =
  'min-w-0 flex-1 py-2 text-center text-[length:var(--font-size-xs,0.75rem)] font-medium text-[color:var(--rfr-event-calendar-muted-fg,hsl(var(--muted-foreground)))]'

/** A month day cell. */
export const eventCalendarMonthCellVariants = cva({
  base: `flex min-h-[var(--rfr-event-calendar-day-height,calc(2.25rem+1px+1.625rem*var(--day-events,3)))] min-w-0 flex-1 flex-col gap-0.5 border-s border-t border-[color:var(--rfr-event-calendar-line,var(--rfr-event-calendar-border,hsl(var(--border))))] p-1 [container-type:inline-size] first:border-s-0 ${FOCUS_RING_INSET}`,
  variants: {
    outside: {
      true: 'bg-[var(--rfr-event-calendar-outside-bg,hsl(var(--muted)/0.4))] text-[color:var(--rfr-event-calendar-outside-fg,hsl(var(--muted-foreground)))]',
      false: '',
    },
    preview: {
      true: 'bg-[var(--rfr-event-calendar-slot-bg-chosen,hsl(var(--accent)))]',
      false: '',
    },
    /** Whether a press asks for a new event. */
    creates: { true: 'cursor-pointer', false: '' },
  },
  compoundVariants: [{ preview: 'false', creates: 'true', class: CREATE_HOVER }],
  defaultVariants: {
    outside: 'false',
    preview: 'false',
    creates: 'true',
  },
})

/** "+N more" overflow control in a month cell. */
export const eventCalendarMoreClass = [
  'h-6 w-full shrink-0 truncate rounded-[var(--rfr-event-calendar-event-radius,min(calc(var(--radius)-4px),8px))] ps-2.5 pe-1.5 text-start text-[length:var(--rfr-event-calendar-event-font-size,var(--font-size-xs,0.75rem))] font-medium text-[color:var(--rfr-event-calendar-muted-fg,hsl(var(--muted-foreground)))]',
  'hover:bg-[hsl(var(--accent))] hover:text-[color:hsl(var(--accent-foreground))]',
  FOCUS_RING,
].join(' ')

/** Visually hidden but announced. */
export const eventCalendarSrOnlyClass = 'sr-only'
