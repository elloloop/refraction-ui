import { badgeVariants } from '@refraction-ui/badge'
import { buttonVariants } from '@refraction-ui/button'
import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property a task list and its bulk action bar read. A brand sets
 * any of them; each falls back to the theme's tokens.
 */
export const taskListTokens: TokenContract = {
  name: 'task-list',
  tokens: {
    fg: { variable: '--rfr-task-list-fg', fallback: 'hsl(var(--card-foreground,var(--foreground)))', description: 'Text' },
    gap: { variable: '--rfr-task-list-gap', fallback: '1rem', description: 'Room between the groups' },
    'padding-x': { variable: '--rfr-task-list-padding-x', fallback: '1rem', description: 'Room left and right in a header and a row' },
    ring: { variable: '--rfr-task-list-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring' },
    duration: { variable: '--rfr-task-list-duration', fallback: 'var(--transition-duration,150ms)', description: 'Time a change of colour and the turn of the chevron take' },
    'select-all-fg': { variable: '--rfr-task-list-select-all-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Text beside the select-all box' },
    'group-bg': { variable: '--rfr-task-list-group-bg', fallback: 'hsl(var(--card))', description: 'Fill of a group' },
    'group-border': { variable: '--rfr-task-list-group-border', fallback: 'hsl(var(--border))', description: 'Outline of a group' },
    'group-border-width': { variable: '--rfr-task-list-group-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of the outline' },
    'group-radius': { variable: '--rfr-task-list-group-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners of a group' },
    'group-shadow': { variable: '--rfr-task-list-group-shadow', fallback: 'none', description: 'Shadow of a group' },
    'header-bg-hover': { variable: '--rfr-task-list-header-bg-hover', fallback: 'hsl(var(--muted))', description: 'Fill of a header under the pointer' },
    'header-height': { variable: '--rfr-task-list-header-height', fallback: '2.75rem', description: 'Least height of a header' },
    'title-font-size': { variable: '--rfr-task-list-title-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of a group title' },
    'title-font-weight': { variable: '--rfr-task-list-title-font-weight', fallback: '600', description: 'Text weight of a group title' },
    'title-fg-overdue': { variable: '--rfr-task-list-title-fg-overdue', fallback: 'hsl(var(--destructive-text))', description: 'Title of the overdue group' },
    'title-fg-done': { variable: '--rfr-task-list-title-fg-done', fallback: 'hsl(var(--muted-foreground))', description: 'Title of the group of finished tasks' },
    'summary-fg': { variable: '--rfr-task-list-summary-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Counts and chevron in a header, and the line of an empty group' },
    'summary-font-size': { variable: '--rfr-task-list-summary-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the counts' },
    'row-border': { variable: '--rfr-task-list-row-border', fallback: 'hsl(var(--border-subtle,var(--border)))', description: 'Lines between the rows' },
    'row-border-width': { variable: '--rfr-task-list-row-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of the lines' },
    'row-bg-hover': { variable: '--rfr-task-list-row-bg-hover', fallback: 'hsl(var(--muted)/0.6)', description: 'Fill of the row under the pointer' },
    'row-bg-selected': { variable: '--rfr-task-list-row-bg-selected', fallback: 'hsl(var(--accent))', description: 'Fill of a selected row' },
    'row-fg-selected': { variable: '--rfr-task-list-row-fg-selected', fallback: 'hsl(var(--accent-foreground))', description: 'Title of a selected row' },
    'row-height': { variable: '--rfr-task-list-row-height', fallback: '2.75rem', description: 'Least height of a row' },
    'row-padding-y': { variable: '--rfr-task-list-row-padding-y', fallback: '0.5rem', description: 'Room above and below in a row' },
    'row-font-size': { variable: '--rfr-task-list-row-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of a row' },
    'row-font-weight': { variable: '--rfr-task-list-row-font-weight', fallback: '400', description: 'Text weight of a title' },
    'row-font-weight-unseen': { variable: '--rfr-task-list-row-font-weight-unseen', fallback: '600', description: 'Text weight of a title that is new to the reader' },
    'row-fg-completed': { variable: '--rfr-task-list-row-fg-completed', fallback: 'hsl(var(--muted-foreground))', description: 'Title of a finished task' },
    'check-radius': { variable: '--rfr-task-list-check-radius', fallback: '9999px', description: 'Corners of the box that finishes a task. It is round, so that it does not look like the box that selects one' },
    'dot-bg': { variable: '--rfr-task-list-dot-bg', fallback: 'hsl(var(--primary))', description: 'Dot of a task that is new to the reader' },
    'due-radius': { variable: '--rfr-task-list-due-radius', fallback: 'var(--badge-radius,9999px)', description: 'Corners of the due date' },
    'due-font-size': { variable: '--rfr-task-list-due-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the due date' },
    'due-bg': { variable: '--rfr-task-list-due-bg', fallback: 'hsl(var(--muted))', description: 'Fill of the due date' },
    'due-fg': { variable: '--rfr-task-list-due-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Text of the due date' },
    'due-soon-bg': { variable: '--rfr-task-list-due-soon-bg', fallback: 'hsl(var(--warning)/0.16)', description: 'Fill of the due date, soon' },
    'due-soon-fg': { variable: '--rfr-task-list-due-soon-fg', fallback: 'hsl(var(--foreground))', description: 'Text of the due date, soon' },
    'due-overdue-bg': { variable: '--rfr-task-list-due-overdue-bg', fallback: 'hsl(var(--destructive-text)/0.09)', description: 'Fill of the due date, overdue' },
    'due-overdue-bg-selected': { variable: '--rfr-task-list-due-overdue-bg-selected', fallback: 'hsl(var(--card))', description: 'Fill of the due date, overdue, in a selected row' },
    'due-overdue-fg': { variable: '--rfr-task-list-due-overdue-fg', fallback: 'hsl(var(--destructive-text))', description: 'Text of the due date, overdue' },
    'bar-bg': { variable: '--rfr-task-list-bar-bg', fallback: 'hsl(var(--popover))', description: 'Fill of the bulk action bar' },
    'bar-fg': { variable: '--rfr-task-list-bar-fg', fallback: 'hsl(var(--popover-foreground))', description: 'Text of the bulk action bar' },
    'bar-border': { variable: '--rfr-task-list-bar-border', fallback: 'hsl(var(--border))', description: 'Outline of the bulk action bar' },
    'bar-radius': { variable: '--rfr-task-list-bar-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners of the bulk action bar' },
    'bar-shadow': { variable: '--rfr-task-list-bar-shadow', fallback: 'var(--shadow-md)', description: 'Shadow of the bulk action bar' },
    'clear-fg': { variable: '--rfr-task-list-clear-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Cross that clears the selection' },
    'clear-bg-hover': { variable: '--rfr-task-list-clear-bg-hover', fallback: 'hsl(var(--muted))', description: 'Fill behind the cross under the pointer' },
    'clear-radius': { variable: '--rfr-task-list-clear-radius', fallback: 'var(--button-radius,var(--radius))', description: 'Corners of that fill' },
  },
}

/** Drawn inside: headers and rows touch each other and the outline of their group. */
const FOCUS_RING =
  'focus-visible:[outline:2px_solid_var(--rfr-task-list-ring,hsl(var(--ring)))] focus-visible:[outline-offset:-2px]'

const MOTION = 'duration-[var(--rfr-task-list-duration,var(--transition-duration,150ms))] motion-reduce:transition-none'

/** Outer stack of groups. */
export const taskListClass =
  'flex flex-col gap-[var(--rfr-task-list-gap,1rem)] text-[color:var(--rfr-task-list-fg,hsl(var(--card-foreground,var(--foreground))))]'

/**
 * Bar above the groups holding the select-all checkbox in selection mode. Its
 * clear outline puts the box in one line with the boxes of the rows.
 */
export const taskListToolbarClass = [
  '-mb-2 flex min-h-11 items-center gap-3 border-x-[length:var(--rfr-task-list-group-border-width,max(1px,var(--border-width,1px)))] border-transparent px-[var(--rfr-task-list-padding-x,1rem)]',
  'text-[length:var(--rfr-task-list-row-font-size,var(--font-size-sm,0.875rem))] leading-[calc(1.25/0.875)] text-[color:var(--rfr-task-list-select-all-fg,hsl(var(--muted-foreground)))]',
].join(' ')

/** A label wrapping a checkbox plus its text. */
export const taskListSelectAllLabelClass = 'inline-flex cursor-pointer items-center gap-3'

/** One group: header + rows. */
export const taskGroupClass = [
  'rounded-[var(--rfr-task-list-group-radius,var(--card-radius,var(--radius)))] border-[length:var(--rfr-task-list-group-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-task-list-group-border,hsl(var(--border)))]',
  'bg-[var(--rfr-task-list-group-bg,hsl(var(--card)))] [box-shadow:var(--rfr-task-list-group-shadow,none)]',
].join(' ')

/** Header row: the fold trigger plus an optional trailing slot. The fill under the pointer reaches from edge to edge. */
export const taskGroupHeaderClass = [
  'flex items-center gap-2 pe-2 transition-colors',
  MOTION,
  'rounded-t-[calc(var(--rfr-task-list-group-radius,var(--card-radius,var(--radius)))-1px)] has-[>[data-task-nav][data-state=closed]]:rounded-b-[calc(var(--rfr-task-list-group-radius,var(--card-radius,var(--radius)))-1px)]',
  'has-[>[data-task-nav]:hover]:bg-[var(--rfr-task-list-header-bg-hover,hsl(var(--muted)))]',
].join(' ')

/** The fold toggle; a full-width, ≥44px-tall button. */
export const taskGroupTriggerClass = [
  'group/task-trigger flex min-h-[var(--rfr-task-list-header-height,2.75rem)] min-w-0 flex-1 cursor-pointer items-center gap-3 rounded-[inherit] ps-[var(--rfr-task-list-padding-x,1rem)] text-start',
  FOCUS_RING,
].join(' ')

/** Chevron that rotates when the group opens (static under reduced motion). */
export const taskGroupChevronClass = [
  'size-4 shrink-0 text-[color:var(--rfr-task-list-summary-fg,hsl(var(--muted-foreground)))] transition-transform',
  MOTION,
  'group-data-[state=open]/task-trigger:rotate-90 rtl:rotate-180',
].join(' ')

/** The title and its counts, which go below it where a line has no room for both. */
export const taskGroupWordsClass = 'flex min-w-0 flex-1 flex-wrap items-center gap-x-2'

/** Group title; overdue reads in the destructive tone (its text names it too). */
export const taskGroupTitleVariants = cva({
  base: 'min-w-0 truncate text-[length:var(--rfr-task-list-title-font-size,var(--font-size-sm,0.875rem))] leading-[calc(1.25/0.875)] [font-weight:var(--rfr-task-list-title-font-weight,600)]',
  variants: {
    bucket: {
      overdue: 'text-[color:var(--rfr-task-list-title-fg-overdue,hsl(var(--destructive-text)))]',
      today: 'text-inherit',
      upcoming: 'text-inherit',
      noDate: 'text-inherit',
      done: 'text-[color:var(--rfr-task-list-title-fg-done,hsl(var(--muted-foreground)))]',
      none: 'text-inherit',
    },
  },
  defaultVariants: { bucket: 'none' },
})

/** "4 open · 1 overdue". */
export const taskGroupSummaryClass =
  'min-w-0 text-[length:var(--rfr-task-list-summary-font-size,var(--font-size-xs,0.75rem))] leading-[calc(1/0.75)] text-[color:var(--rfr-task-list-summary-fg,hsl(var(--muted-foreground)))] tabular-nums'

const ROW_LINE =
  'border-[color:var(--rfr-task-list-row-border,hsl(var(--border-subtle,var(--border))))]'

/** The `<ul>` of rows. */
export const taskGroupBodyClass = [
  'flex flex-col divide-y-[length:var(--rfr-task-list-row-border-width,max(1px,var(--border-width,1px)))] divide-[color:var(--rfr-task-list-row-border,hsl(var(--border-subtle,var(--border))))]',
  'border-t-[length:var(--rfr-task-list-row-border-width,max(1px,var(--border-width,1px)))]',
  ROW_LINE,
].join(' ')

/** Shown when a group has no rows. */
export const taskGroupEmptyClass = [
  'flex min-h-[var(--rfr-task-list-row-height,2.75rem)] items-center px-[var(--rfr-task-list-padding-x,1rem)] py-[var(--rfr-task-list-row-padding-y,0.5rem)]',
  'text-[length:var(--rfr-task-list-row-font-size,var(--font-size-sm,0.875rem))] leading-[calc(1.25/0.875)] text-[color:var(--rfr-task-list-summary-fg,hsl(var(--muted-foreground)))]',
  'border-t-[length:var(--rfr-task-list-row-border-width,max(1px,var(--border-width,1px)))]',
  ROW_LINE,
].join(' ')

/** A row. Selected rows get a fill AND a check in the selection column. */
export const taskRowVariants = cva({
  base: [
    'group/task-row relative flex min-h-[var(--rfr-task-list-row-height,2.75rem)] items-center gap-3 px-[var(--rfr-task-list-padding-x,1rem)] py-[var(--rfr-task-list-row-padding-y,0.5rem)]',
    'text-[length:var(--rfr-task-list-row-font-size,var(--font-size-sm,0.875rem))] leading-[calc(1.25/0.875)] transition-colors',
    MOTION,
    'last:rounded-b-[calc(var(--rfr-task-list-group-radius,var(--card-radius,var(--radius)))-1px)]',
    FOCUS_RING,
  ].join(' '),
  variants: {
    selected: {
      true: 'bg-[var(--rfr-task-list-row-bg-selected,hsl(var(--accent)))] text-[color:var(--rfr-task-list-row-fg-selected,hsl(var(--accent-foreground)))]',
      false: 'hover:bg-[var(--rfr-task-list-row-bg-hover,hsl(var(--muted)/0.6))]',
    },
    interactive: {
      true: 'cursor-pointer',
      false: 'cursor-default',
    },
  },
  defaultVariants: { selected: 'false', interactive: 'false' },
})

/** The box that selects a row or every row: a 44px hit area via a pseudo-element. */
export const taskRowSelectClass = "relative me-1 before:absolute before:-inset-3.5 before:content-['']"

/**
 * The box that finishes a task: the same hit area, round, and with a pop when
 * the reader ticks it that stops under reduced motion.
 */
export const taskRowCheckClass = [
  "relative before:absolute before:-inset-3.5 before:content-['']",
  '[--rfr-checkbox-radius:var(--rfr-task-list-check-radius,9999px)]',
  'group-data-[completing]/task-row:motion-safe:animate-scale-in',
  'data-[readonly]:cursor-not-allowed data-[readonly]:opacity-[var(--disabled-opacity,0.5)]',
].join(' ')

/**
 * The title, and the due date and slots at its end. Where they would leave the
 * title less than 8rem, as on a phone, they go below it.
 */
export const taskRowContentClass = 'flex min-w-0 flex-1 flex-wrap items-center gap-x-3 gap-y-1'

/** The due date, the status and the owner. */
export const taskRowMetaClass = 'flex min-w-0 flex-wrap items-center gap-x-3 gap-y-1'

/** Title text. Completed strikes through; unseen is bold (plus a dot + text). */
export const taskRowTitleVariants = cva({
  base: `min-w-0 flex-[1_1_8rem] truncate transition-colors ${MOTION}`,
  variants: {
    completed: {
      true: 'line-through',
      false: 'text-inherit',
    },
    unseen: {
      true: '[font-weight:var(--rfr-task-list-row-font-weight-unseen,600)]',
      false: '[font-weight:var(--rfr-task-list-row-font-weight,400)]',
    },
    selected: { true: '', false: '' },
  },
  compoundVariants: [
    // On the fill of a selected row the quiet colour is hard to read.
    { completed: 'true', selected: 'false', class: 'text-[color:var(--rfr-task-list-row-fg-completed,hsl(var(--muted-foreground)))]' },
  ],
  defaultVariants: { completed: 'false', unseen: 'false', selected: 'false' },
})

/**
 * The unseen dot (decorative; the row also carries the word "Unseen"). It
 * stands in the padding of the row, so that every title starts at one line.
 */
export const taskRowUnseenDotClass =
  'absolute start-[calc((var(--rfr-task-list-padding-x,1rem)-0.375rem)/2)] size-1.5 rounded-full bg-[var(--rfr-task-list-dot-bg,hsl(var(--primary)))]'

/** Due chip, as a badge as low as the text beside it; the label text states the urgency, the tone reinforces it. */
export const taskRowDueChipVariants = cva({
  base: `${badgeVariants({ variant: 'secondary' })} shrink-0 tabular-nums [--rfr-badge-radius:var(--rfr-task-list-due-radius,var(--badge-radius,9999px))] [--rfr-badge-font-size:var(--rfr-task-list-due-font-size,var(--font-size-xs,0.75rem))] [--rfr-badge-padding-x:0.4375rem] [--rfr-badge-padding-y:0.0625rem]`,
  variants: {
    tone: {
      normal: '[--rfr-badge-secondary-bg:var(--rfr-task-list-due-bg,hsl(var(--muted)))] [--rfr-badge-secondary-fg:var(--rfr-task-list-due-fg,hsl(var(--muted-foreground)))]',
      soon: '[--rfr-badge-secondary-bg:var(--rfr-task-list-due-soon-bg,hsl(var(--warning)/0.16))] [--rfr-badge-secondary-fg:var(--rfr-task-list-due-soon-fg,hsl(var(--foreground)))]',
      overdue: '[--rfr-badge-secondary-fg:var(--rfr-task-list-due-overdue-fg,hsl(var(--destructive-text)))]',
    },
    selected: { true: '', false: '' },
  },
  compoundVariants: [
    { tone: 'overdue', selected: 'false', class: '[--rfr-badge-secondary-bg:var(--rfr-task-list-due-overdue-bg,hsl(var(--destructive-text)/0.09))]' },
    // Red on red on the fill of a selected row is too faint to read.
    { tone: 'overdue', selected: 'true', class: '[--rfr-badge-secondary-bg:var(--rfr-task-list-due-overdue-bg-selected,hsl(var(--card)))]' },
  ],
  defaultVariants: { tone: 'normal', selected: 'false' },
})

/** Wrapper for the status / owner slots. */
export const taskRowSlotClass = 'inline-flex shrink-0 items-center'

/** Screen-reader-only text. */
export const taskSrOnlyClass = 'sr-only'

/** Bulk action bar container. */
export const bulkActionBarClass = [
  'flex flex-wrap items-center gap-3 rounded-[var(--rfr-task-list-bar-radius,var(--card-radius,var(--radius)))] border-[length:max(1px,var(--border-width,1px))] border-[color:var(--rfr-task-list-bar-border,hsl(var(--border)))]',
  'bg-[var(--rfr-task-list-bar-bg,hsl(var(--popover)))] py-1.5 pe-1.5 ps-[var(--rfr-task-list-padding-x,1rem)] [box-shadow:var(--rfr-task-list-bar-shadow,var(--shadow-md))]',
  'text-[length:var(--rfr-task-list-row-font-size,var(--font-size-sm,0.875rem))] leading-[calc(1.25/0.875)] text-[color:var(--rfr-task-list-bar-fg,hsl(var(--popover-foreground)))]',
  'motion-safe:animate-fade-in-up',
].join(' ')

/** The bar while nothing is selected: only its spoken count stays, and it takes no room. */
export const bulkActionBarClosedClass = 'contents'

/** "3 selected". */
export const bulkActionBarCountClass = 'font-medium tabular-nums'

/** Consumer-provided actions. */
export const bulkActionBarActionsClass = 'flex min-h-11 flex-1 flex-wrap items-center gap-2'

/** Icon-only clear button, Button's quiet variant, 44px wide and high. */
export const bulkActionBarClearClass = [
  buttonVariants({ variant: 'ghost', size: 'icon' }),
  'size-11 shrink-0 cursor-pointer focus-visible:[outline-offset:-2px]!',
  MOTION,
  '[--rfr-button-radius:var(--rfr-task-list-clear-radius,var(--button-radius,var(--radius)))] [--rfr-button-ring:var(--rfr-task-list-ring,hsl(var(--ring)))]',
  '[--rfr-button-ghost-fg:var(--rfr-task-list-clear-fg,hsl(var(--muted-foreground)))] [--rfr-button-ghost-bg-hover:var(--rfr-task-list-clear-bg-hover,hsl(var(--muted)))] [--rfr-button-ghost-fg-hover:currentColor]',
].join(' ')
