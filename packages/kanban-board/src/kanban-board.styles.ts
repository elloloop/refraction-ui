import { badgeVariants } from '@refraction-ui/badge'
import { buttonVariants } from '@refraction-ui/button'
import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property a kanban board reads. A brand sets any of them; each
 * falls back to the theme's tokens.
 */
export const kanbanBoardTokens: TokenContract = {
  name: 'kanban-board',
  tokens: {
    gap: { variable: '--rfr-kanban-board-gap', fallback: '0.75rem', description: 'Room between the columns' },
    'column-width': { variable: '--rfr-kanban-board-column-width', fallback: '17.5rem', description: 'Width of a column' },
    'column-bg': { variable: '--rfr-kanban-board-column-bg', fallback: 'hsl(var(--muted)/0.5)', description: 'Fill of a column' },
    'column-border': { variable: '--rfr-kanban-board-column-border', fallback: 'hsl(var(--border-subtle,var(--border)))', description: 'Outline of a column, once it has a width' },
    'column-border-width': { variable: '--rfr-kanban-board-column-border-width', fallback: '0px', description: 'Width of the outline of a column' },
    'column-radius': { variable: '--rfr-kanban-board-column-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners of a column' },
    'column-padding-x': { variable: '--rfr-kanban-board-column-padding-x', fallback: '0.75rem', description: 'Room left and right in a column' },
    'column-padding-y': { variable: '--rfr-kanban-board-column-padding-y', fallback: '0.75rem', description: 'Room above and below in a column' },
    'title-fg': { variable: '--rfr-kanban-board-title-fg', fallback: 'hsl(var(--foreground))', description: 'Title of a column' },
    'title-font-size': { variable: '--rfr-kanban-board-title-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the title' },
    'title-font-weight': { variable: '--rfr-kanban-board-title-font-weight', fallback: '600', description: 'Weight of the title' },
    'count-bg': { variable: '--rfr-kanban-board-count-bg', fallback: 'hsl(var(--background))', description: 'Fill behind the number of cards' },
    'count-fg': { variable: '--rfr-kanban-board-count-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Number of cards' },
    'count-bg-over': { variable: '--rfr-kanban-board-count-bg-over', fallback: 'hsl(var(--warning))', description: 'Fill behind the number of cards, once there are more than the limit' },
    'count-fg-over': { variable: '--rfr-kanban-board-count-fg-over', fallback: 'hsl(var(--warning-foreground))', description: 'Number of cards, once there are more than the limit' },
    'count-radius': { variable: '--rfr-kanban-board-count-radius', fallback: 'var(--badge-radius,9999px)', description: 'Corners behind the number of cards' },
    accent: { variable: '--rfr-kanban-board-accent', fallback: 'transparent', description: 'Bar of a column that names no accent of its own' },
    'accent-height': { variable: '--rfr-kanban-board-accent-height', fallback: '2px', description: 'Height of the bar, and of the accent of a card' },
    'note-bg': { variable: '--rfr-kanban-board-note-bg', fallback: 'hsl(var(--foreground)/0.05)', description: 'Fill of the note' },
    'note-fg': { variable: '--rfr-kanban-board-note-fg', fallback: 'hsl(var(--foreground)/0.8)', description: 'Text of the note' },
    'note-radius': { variable: '--rfr-kanban-board-note-radius', fallback: 'calc(var(--radius)-2px)', description: 'Corners of the note' },
    'card-gap': { variable: '--rfr-kanban-board-card-gap', fallback: '0.5rem', description: 'Room between the cards' },
    'card-bg': { variable: '--rfr-kanban-board-card-bg', fallback: 'hsl(var(--card))', description: 'Fill of a card' },
    'card-bg-hover': { variable: '--rfr-kanban-board-card-bg-hover', fallback: 'color-mix(in_srgb,hsl(var(--foreground))_4%,hsl(var(--card)))', description: 'Fill of a clickable card under the pointer' },
    'card-fg': { variable: '--rfr-kanban-board-card-fg', fallback: 'hsl(var(--card-foreground))', description: 'Text of a card' },
    'card-border': { variable: '--rfr-kanban-board-card-border', fallback: 'hsl(var(--border))', description: 'Outline of a card' },
    'card-border-hover': { variable: '--rfr-kanban-board-card-border-hover', fallback: 'hsl(var(--foreground)/0.25)', description: 'Outline of a clickable card under the pointer' },
    'card-border-width': { variable: '--rfr-kanban-board-card-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of the outline of a card' },
    'card-radius': { variable: '--rfr-kanban-board-card-radius', fallback: 'calc(var(--radius)-2px)', description: 'Corners of a card' },
    'card-shadow': { variable: '--rfr-kanban-board-card-shadow', fallback: 'var(--shadow-sm)', description: 'Shadow of a card' },
    'card-padding': { variable: '--rfr-kanban-board-card-padding', fallback: '0.75rem', description: 'Room inside a card' },
    'card-font-size': { variable: '--rfr-kanban-board-card-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of a card' },
    'more-height': { variable: '--rfr-kanban-board-more-height', fallback: '2rem', description: 'Height of the button for the cards left out, and of the one that adds a card' },
    'more-fg': { variable: '--rfr-kanban-board-more-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Text of those buttons' },
    'more-fg-hover': { variable: '--rfr-kanban-board-more-fg-hover', fallback: 'hsl(var(--foreground))', description: 'Text of those buttons under the pointer' },
    'more-bg-hover': { variable: '--rfr-kanban-board-more-bg-hover', fallback: 'hsl(var(--foreground)/0.07)', description: 'Fill of those buttons under the pointer' },
    'more-radius': { variable: '--rfr-kanban-board-more-radius', fallback: 'var(--button-radius,calc(var(--radius)-2px))', description: 'Corners of those buttons' },
    'move-size': { variable: '--rfr-kanban-board-move-size', fallback: '1.75rem', description: 'Height and width of the button that moves a card' },
    'move-fg': { variable: '--rfr-kanban-board-move-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Icon of that button' },
    'move-fg-hover': { variable: '--rfr-kanban-board-move-fg-hover', fallback: 'hsl(var(--foreground))', description: 'Icon of that button under the pointer' },
    'move-bg-hover': { variable: '--rfr-kanban-board-move-bg-hover', fallback: 'hsl(var(--foreground)/0.07)', description: 'Fill of that button under the pointer' },
    'move-radius': { variable: '--rfr-kanban-board-move-radius', fallback: 'var(--button-radius,calc(var(--radius)-2px))', description: 'Corners of that button' },
    'drag-shadow': { variable: '--rfr-kanban-board-drag-shadow', fallback: 'var(--shadow-lg)', description: 'Shadow of the card under the pointer while it is dragged' },
    'drag-opacity': { variable: '--rfr-kanban-board-drag-opacity', fallback: 'var(--disabled-opacity,0.5)', description: 'Opacity of the place a dragged card comes from' },
    'drop-border': { variable: '--rfr-kanban-board-drop-border', fallback: 'hsl(var(--primary))', description: 'Line where a dragged card will land, and the edge of that column' },
    'drop-border-width': { variable: '--rfr-kanban-board-drop-border-width', fallback: '2px', description: 'Width of that line and of that edge' },
    ring: { variable: '--rfr-kanban-board-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring of a card and of the buttons' },
    duration: { variable: '--rfr-kanban-board-duration', fallback: 'var(--transition-duration,150ms)', description: 'Time a change of colour takes' },
  },
}

/**
 * The outer board: a row of columns that scrolls sideways.
 *
 * `movable: 'true'` is for one whose cards can be dragged: the pointer holds
 * the card wherever it goes.
 */
export const kanbanBoardVariants = cva({
  base: 'flex flex-row gap-[var(--rfr-kanban-board-gap,0.75rem)] overflow-x-auto pb-2',
  variants: {
    movable: {
      true: '[&[data-rfr-kanban-dragging]_*]:cursor-grabbing!',
      false: '',
    },
  },
  defaultVariants: {
    movable: 'false',
  },
})

/**
 * A single column. All columns are equally wide, whatever stands in them.
 *
 * - `scroll: 'true'`  — no higher than the board; its cards scroll under its title.
 * - `movable: 'true'` — takes cards that are dragged, and has an edge while one is over it.
 */
export const kanbanColumnVariants = cva({
  base: [
    'flex w-[var(--rfr-kanban-board-column-width,17.5rem)] shrink-0 flex-col rounded-[var(--rfr-kanban-board-column-radius,var(--card-radius,var(--radius)))] bg-[var(--rfr-kanban-board-column-bg,hsl(var(--muted)/0.5))]',
    'border-[length:var(--rfr-kanban-board-column-border-width,0px)] border-[color:var(--rfr-kanban-board-column-border,hsl(var(--border-subtle,var(--border))))]',
    'px-[var(--rfr-kanban-board-column-padding-x,0.75rem)] py-[var(--rfr-kanban-board-column-padding-y,0.75rem)]',
  ].join(' '),
  variants: {
    scroll: {
      true: 'max-h-full',
      false: '',
    },
    movable: {
      true: 'data-[rfr-kanban-over]:[outline:var(--rfr-kanban-board-drop-border-width,2px)_solid_var(--rfr-kanban-board-drop-border,hsl(var(--primary)))] data-[rfr-kanban-over]:[outline-offset:-2px]',
      false: '',
    },
  },
  defaultVariants: {
    scroll: 'false',
    movable: 'false',
  },
})

/** Column header row: icon slot + title + count badge. */
export const kanbanColumnHeaderClass = 'flex items-center gap-2'

/** Column title text. */
export const kanbanColumnTitleClass =
  'min-w-0 flex-1 truncate text-[length:var(--rfr-kanban-board-title-font-size,var(--font-size-sm,0.875rem))] leading-[calc(1.25/0.875)] [font-weight:var(--rfr-kanban-board-title-font-weight,600)] text-[color:var(--rfr-kanban-board-title-fg,hsl(var(--foreground)))]'

/** Column count: a badge, round for one digit, at the end of the title. */
export const kanbanColumnCountClass =
  `${badgeVariants({ variant: 'secondary' })} relative h-5 min-w-5 shrink-0 justify-center tabular-nums [--rfr-badge-radius:var(--rfr-kanban-board-count-radius,var(--badge-radius,9999px))] [--rfr-badge-secondary-bg:var(--rfr-kanban-board-count-bg,hsl(var(--background)))] [--rfr-badge-secondary-fg:var(--rfr-kanban-board-count-fg,hsl(var(--muted-foreground)))] [--rfr-badge-padding-x:0.3125rem] [--rfr-badge-padding-y:0px]`

/** The count of a column that holds more cards than its limit. It has an icon too, so that its colour is not the only sign. */
export const kanbanColumnCountOverClass =
  `${badgeVariants({ variant: 'warning' })} relative h-5 min-w-5 shrink-0 justify-center tabular-nums [--rfr-badge-radius:var(--rfr-kanban-board-count-radius,var(--badge-radius,9999px))] [--rfr-badge-warning-bg:var(--rfr-kanban-board-count-bg-over,hsl(var(--warning)))] [--rfr-badge-warning-fg:var(--rfr-kanban-board-count-fg-over,hsl(var(--warning-foreground)))] [--rfr-badge-padding-x:0.3125rem] [--rfr-badge-padding-y:0px]`

/** The icon of that count. */
export const kanbanColumnCountIconClass = 'size-3 shrink-0 [&[hidden]]:hidden'

/**
 * Thin accent bar directly below the header. It takes the `--kanban-accent`
 * of its column. Without one it is transparent and keeps its room, so that the
 * cards of all columns start on one line.
 */
export const kanbanAccentBarClass =
  'mt-1.5 mb-2 h-[var(--rfr-kanban-board-accent-height,2px)] shrink-0 rounded-pill bg-[var(--kanban-accent,var(--rfr-kanban-board-accent,transparent))]'

/**
 * Note/gate bar shown beneath the accent bar.
 * Displays brief stage notes (e.g. "Technical screen required").
 */
export const kanbanNoteBarClass =
  'mb-2 rounded-[var(--rfr-kanban-board-note-radius,calc(var(--radius)-2px))] bg-[var(--rfr-kanban-board-note-bg,hsl(var(--foreground)/0.05))] px-2.5 py-1.5 text-[length:var(--font-size-xs,0.75rem)] leading-[calc(1/0.75)] text-[color:var(--rfr-kanban-board-note-fg,hsl(var(--foreground)/0.8))]'

/** Column body: the stack of cards. */
export const kanbanColumnBodyClass = 'flex flex-col gap-[var(--rfr-kanban-board-card-gap,0.5rem)]'

/**
 * On top of the column body: the cards scroll in it, under a header that stays.
 * The room around them keeps shadows and focus rings from being cut off.
 */
export const kanbanColumnScrollClass =
  '-mx-1.5 -my-1 min-h-0 overflow-y-auto overscroll-y-contain px-1.5 py-1 [&>*]:shrink-0 focus-visible:[outline:2px_solid_var(--rfr-kanban-board-ring,hsl(var(--ring)))] focus-visible:[outline-offset:-2px]'

const quietButtonClass = [
  'w-full duration-[var(--rfr-kanban-board-duration,var(--transition-duration,150ms))]',
  '[--rfr-button-height-xs:var(--rfr-kanban-board-more-height,2rem)] [--rfr-button-radius:var(--rfr-kanban-board-more-radius,var(--button-radius,calc(var(--radius)-2px)))] [--rfr-button-ring:var(--rfr-kanban-board-ring,hsl(var(--ring)))]',
  '[--rfr-button-ghost-fg:var(--rfr-kanban-board-more-fg,hsl(var(--muted-foreground)))] [--rfr-button-ghost-bg-hover:var(--rfr-kanban-board-more-bg-hover,hsl(var(--foreground)/0.07))] [--rfr-button-ghost-fg-hover:var(--rfr-kanban-board-more-fg-hover,hsl(var(--foreground)))]',
].join(' ')

/** "+N more": Button's quiet variant, as wide as the cards. */
export const kanbanOverflowButtonClass = `${buttonVariants({ variant: 'ghost', size: 'xs' })} ${quietButtonClass}`

/** The button that adds a card, below the cards of a column. It stays there while they scroll. */
export const kanbanAddButtonClass =
  `${buttonVariants({ variant: 'ghost', size: 'xs', touchTarget: 'true' })} mt-[var(--rfr-kanban-board-card-gap,0.5rem)] shrink-0 ${quietButtonClass}`

/**
 * What stands around a card that can be moved or opened: the card, and over it
 * the buttons that do so. They are beside the card and not in it, as nothing
 * that can be pressed may stand inside a button.
 *
 * `movable: 'true'` leaves room for the move button in the card's top corner.
 */
export const kanbanItemVariants = cva({
  base: 'relative',
  variants: {
    movable: {
      true: [
        'cursor-grab select-none [-webkit-touch-callout:none] data-[rfr-kanban-dragged]:opacity-[var(--rfr-kanban-board-drag-opacity,var(--disabled-opacity,0.5))]',
        "[&_[data-rfr-kanban-card]]:before:[float:inline-end] [&_[data-rfr-kanban-card]]:before:content-['']",
        '[&_[data-rfr-kanban-card]]:before:h-[calc(var(--rfr-kanban-board-move-size,1.75rem)+0.25rem-var(--rfr-kanban-board-card-padding,0.75rem))]',
        '[&_[data-rfr-kanban-card]]:before:w-[calc(var(--rfr-kanban-board-move-size,1.75rem)+0.5rem-var(--rfr-kanban-board-card-padding,0.75rem))]',
      ].join(' '),
      false: '',
    },
  },
  defaultVariants: {
    movable: 'false',
  },
})

/**
 * The button of a card that opens. It lies over the whole card and shows only
 * its focus ring: the pointer goes through it, to the card and to whatever else
 * can be pressed there.
 */
export const kanbanOpenButtonClass =
  'pointer-events-none absolute inset-0 rounded-[var(--rfr-kanban-board-card-radius,calc(var(--radius)-2px))] focus-visible:[outline:2px_solid_var(--rfr-kanban-board-ring,hsl(var(--ring)))] focus-visible:[outline-offset:2px]'

/** The button in the corner of a card that moves it: its menu opens on a press, and a finger drags the card by it. */
export const kanbanMoveButtonClass = [
  buttonVariants({ variant: 'ghost', size: 'icon-xs', touchTarget: 'true' }),
  'absolute end-1 top-1 cursor-grab touch-none duration-[var(--rfr-kanban-board-duration,var(--transition-duration,150ms))]',
  '[--rfr-button-height-xs:var(--rfr-kanban-board-move-size,1.75rem)] [--rfr-button-radius:var(--rfr-kanban-board-move-radius,var(--button-radius,calc(var(--radius)-2px)))] [--rfr-button-ring:var(--rfr-kanban-board-ring,hsl(var(--ring)))]',
  '[--rfr-button-ghost-fg:var(--rfr-kanban-board-move-fg,hsl(var(--muted-foreground)))] [--rfr-button-ghost-bg-hover:var(--rfr-kanban-board-move-bg-hover,hsl(var(--foreground)/0.07))] [--rfr-button-ghost-fg-hover:var(--rfr-kanban-board-move-fg-hover,hsl(var(--foreground)))]',
].join(' ')

/** The icon of that button, and of the one that adds a card. */
export const kanbanButtonIconClass = 'size-3.5 shrink-0'

/** The card under the pointer while it is dragged. */
export const kanbanDragClass =
  'pointer-events-none z-50 [&_[data-rfr-kanban-card]]:[box-shadow:var(--rfr-kanban-board-drag-shadow,var(--shadow-lg))]'

/** The line where a dragged card will land. A border, as those stay when the system sets the colours. */
export const kanbanDropLineClass =
  'pointer-events-none z-40 h-0 border-0 border-solid border-t-[length:var(--rfr-kanban-board-drop-border-width,2px)] border-t-[color:var(--rfr-kanban-board-drop-border,hsl(var(--primary)))] bg-transparent p-0'

/*
 * The menu of a card reads the properties of every other menu, `--rfr-menu-*`,
 * with the fallbacks that `menuTokens` of the dropdown menu declares.
 */

/** The surface of the menu that moves a card. */
export const kanbanMenuClass = [
  'z-50 min-w-[var(--rfr-menu-width,10rem)] max-w-[calc(100vw-1rem)] overflow-y-auto overflow-x-hidden outline-none',
  'rounded-[var(--rfr-menu-radius,var(--card-radius,var(--radius)))] border-[length:var(--rfr-menu-border-width,max(1px,var(--border-width,1px)))] border-solid border-[color:var(--rfr-menu-border,hsl(var(--border)))]',
  'bg-[var(--rfr-menu-bg,hsl(var(--popover)))] text-[color:var(--rfr-menu-fg,hsl(var(--popover-foreground)))] [box-shadow:var(--rfr-menu-shadow,var(--dropdown-shadow,var(--shadow-md)))]',
  'px-[var(--rfr-menu-padding-x,0.25rem)] py-[var(--rfr-menu-padding-y,0.25rem)]',
].join(' ')

/** A row of that menu. The one that has the focus is filled. */
export const kanbanMenuItemClass = [
  'flex min-h-[var(--rfr-menu-item-height,2rem)] w-full cursor-default select-none items-center text-start outline-none [@media(pointer:coarse)]:min-h-[max(44px,2.75rem)]',
  'rounded-[var(--rfr-menu-item-radius,calc(var(--rfr-menu-radius,var(--card-radius,var(--radius)))_-_var(--rfr-menu-padding-x,0.25rem)))] px-[var(--rfr-menu-item-padding-x,0.5rem)] py-[var(--rfr-menu-item-padding-y,0.25rem)] text-[length:var(--rfr-menu-item-font-size,var(--font-size-sm,0.875rem))] leading-5',
  'focus:bg-[var(--rfr-menu-item-bg-active,hsl(var(--accent)))] focus:text-[color:var(--rfr-menu-item-fg-active,hsl(var(--accent-foreground)))] focus-visible:[outline:2px_solid_var(--rfr-menu-ring,hsl(var(--ring)))] focus-visible:[outline-offset:-2px]',
  'data-[disabled]:pointer-events-none data-[disabled]:opacity-[var(--rfr-menu-item-opacity-disabled,var(--disabled-opacity,0.5))]',
].join(' ')

/** The heading above its columns. */
export const kanbanMenuLabelClass =
  'px-[var(--rfr-menu-item-padding-x,0.5rem)] py-1.5 text-[length:var(--rfr-menu-label-font-size,var(--font-size-xs,0.75rem))] leading-4 text-[color:var(--rfr-menu-label-fg,hsl(var(--muted-foreground)))] [font-weight:var(--rfr-menu-label-font-weight,500)]'

/** The line between its columns and the order. */
export const kanbanMenuSeparatorClass =
  'mx-[calc(var(--rfr-menu-padding-x,0.25rem)*-1)] my-[var(--rfr-menu-padding-y,0.25rem)] h-px bg-[var(--rfr-menu-separator-bg,hsl(var(--border)))]'

/**
 * Default card surface.
 *
 * Variants:
 * - `clickable: 'true'`  — answers to the pointer and to the keyboard's focus.
 * - `clickable: 'false'` — static (default).
 * - `accent: 'true'`     — its top edge takes the `--kanban-accent` of the card.
 */
export const kanbanCardVariants = cva({
  base: [
    'break-words rounded-[var(--rfr-kanban-board-card-radius,calc(var(--radius)-2px))] border-[length:var(--rfr-kanban-board-card-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-kanban-board-card-border,hsl(var(--border)))]',
    'bg-[var(--rfr-kanban-board-card-bg,hsl(var(--card)))] [:where(&)]:p-[var(--rfr-kanban-board-card-padding,0.75rem)] [box-shadow:var(--rfr-kanban-board-card-shadow,var(--shadow-sm))]',
    'text-[length:var(--rfr-kanban-board-card-font-size,var(--font-size-sm,0.875rem))] leading-[calc(1.25/0.875)] text-[color:var(--rfr-kanban-board-card-fg,hsl(var(--card-foreground)))]',
  ].join(' '),
  variants: {
    clickable: {
      true: [
        'cursor-pointer transition-[background-color,border-color] duration-[var(--rfr-kanban-board-duration,var(--transition-duration,150ms))] motion-reduce:transition-none',
        'hover:border-[color:var(--rfr-kanban-board-card-border-hover,hsl(var(--foreground)/0.25))] hover:bg-[var(--rfr-kanban-board-card-bg-hover,color-mix(in_srgb,hsl(var(--foreground))_4%,hsl(var(--card))))]',
        'focus-visible:[outline:2px_solid_var(--rfr-kanban-board-ring,hsl(var(--ring)))] focus-visible:[outline-offset:2px]',
      ].join(' '),
      false: '',
    },
    accent: {
      true: 'border-t-[length:var(--rfr-kanban-board-accent-height,2px)] border-t-[color:var(--kanban-accent)] hover:border-t-[color:var(--kanban-accent)]',
      false: '',
    },
  },
  defaultVariants: {
    clickable: 'false',
    accent: 'false',
  },
})
