import { cva } from '@refraction-ui/shared'
import {
  menuEnterClass,
  menuPaddingClass,
  menuRingClass,
  menuRowClass,
  menuRowFocusClass,
  menuRowHoverClass,
  menuSurfaceClass,
} from '@refraction-ui/dropdown-menu'
import { callControlsFocusRing, callControlsTransition } from './call-controls.styles.js'

/*
 * Styles for the prop-driven call dock. The dock reuses the toolbar and
 * round-button variants from `call-controls.styles.ts` and adds what a dock
 * needs on top: the width container, the groups, the joined mic/camera
 * capsules, badges, the leave pill and the "More controls" panel.
 *
 * Every colour is a theme token, so the dock follows light, dark and system
 * themes. The collapse rule is a container query on the dock's own width
 * (`CALL_CONTROLS_COLLAPSE_WIDTH`, 600 px), so it reacts to a side panel
 * narrowing the call column as well as to a phone screen.
 */

const unavailable =
  'aria-disabled:cursor-not-allowed aria-disabled:opacity-[var(--rfr-call-controls-button-opacity-disabled,var(--disabled-opacity,0.5))]'

/** Full-width wrapper: the size container the collapse rule measures. */
export const callControlsDockClass = '@container/call-controls relative flex w-full min-w-0 justify-center'

/** Added to the toolbar in dock mode: it anchors the "More controls" panel, which opens above the whole bar. */
export const callControlsDockBarClass = 'relative'

/** A group of controls, divided from the group before it. */
export const callControlsGroupVariants = cva({
  base: 'flex items-center border-solid border-0 border-s-[length:var(--rfr-call-controls-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-call-controls-border,hsl(var(--border)))] first:border-s-0 first:ps-0',
  variants: {
    size: {
      sm: 'gap-[var(--rfr-call-controls-gap-sm,0.375rem)] ps-[var(--rfr-call-controls-gap-sm,0.375rem)]',
      md: 'gap-[var(--rfr-call-controls-gap,0.5rem)] ps-[var(--rfr-call-controls-gap,0.5rem)]',
    },
  },
  defaultVariants: {
    size: 'md',
  },
})

/** Hides a group that collapses into "More controls" on a narrow dock. */
export const callControlsCollapseClass = '@max-[600px]/call-controls:hidden'

/** Holds "More controls" and its panel; shown only on a narrow dock. */
export const callControlsMoreClass = 'hidden @max-[600px]/call-controls:inline-flex'

/**
 * The name of a dock button, over it: under a mouse after a moment, and while
 * the keyboard's focus is on it. The button's `data-tooltip` holds the words;
 * the button has its name already, so nothing reads them twice. None stands
 * over an open panel's button.
 */
export const callControlsTooltipClass = [
  'after:pointer-events-none after:invisible after:absolute after:bottom-[calc(100%+0.375rem)] after:left-1/2 after:z-50 after:w-max after:max-w-[var(--rfr-tooltip-width,20rem)] after:-translate-x-1/2 after:content-[attr(data-tooltip)]',
  'after:rounded-[var(--rfr-tooltip-radius,min(0.5rem,calc(var(--radius)_-_2px)))] after:bg-[var(--rfr-tooltip-bg,hsl(var(--primary)))] after:px-[var(--rfr-tooltip-padding-x,0.625rem)] after:py-[var(--rfr-tooltip-padding-y,0.375rem)]',
  'after:text-[length:var(--rfr-tooltip-font-size,var(--font-size-xs,0.75rem))] after:leading-4 after:[font-weight:var(--rfr-tooltip-font-weight,500)] after:text-[color:var(--rfr-tooltip-fg,hsl(var(--primary-foreground)))] after:[box-shadow:var(--rfr-tooltip-shadow,var(--shadow-md))]',
  'hover:after:visible hover:after:delay-300 focus-visible:after:visible aria-expanded:after:hidden',
].join(' ')

/** Added to a round dock button: room for a badge, and a visible unavailable state. */
export const callControlsDockButtonClass = `relative ${unavailable}`

/** The icons the dock draws itself. */
export const callControlsIconVariants = cva({
  base: '',
  variants: {
    size: {
      sm: 'size-[var(--rfr-call-controls-icon-size-sm,1.125rem)]',
      md: 'size-[var(--rfr-call-controls-icon-size,1.25rem)]',
      row: 'size-[var(--rfr-menu-icon-size,1rem)]',
    },
  },
  defaultVariants: {
    size: 'md',
  },
})

/**
 * A mic or camera toggle joined to the slot beside it (a device menu
 * trigger). The capsule carries the tone, so both halves read as one control.
 */
export const callControlsCapsuleVariants = cva({
  base: `inline-flex shrink-0 items-stretch rounded-[var(--rfr-call-controls-button-radius,var(--radius-pill,9999px))] ${callControlsTransition}`,
  variants: {
    size: {
      sm: 'h-[var(--rfr-call-controls-button-size-sm,2.25rem)]',
      md: 'h-[var(--rfr-call-controls-button-size,2.75rem)]',
    },
    tone: {
      default:
        'bg-[var(--rfr-call-controls-button-bg,hsl(var(--muted)))] text-[color:var(--rfr-call-controls-button-fg,hsl(var(--foreground)))]',
      active:
        'bg-[var(--rfr-call-controls-button-active-bg,hsl(var(--primary)))] text-[color:var(--rfr-call-controls-button-active-fg,hsl(var(--primary-foreground)))]',
      destructive:
        'bg-[var(--rfr-call-controls-button-destructive-bg,hsl(var(--destructive)))] text-[color:var(--rfr-call-controls-button-destructive-fg,hsl(var(--destructive-foreground)))]',
    },
  },
  defaultVariants: {
    size: 'md',
    tone: 'default',
  },
})

/** The toggle half of a capsule; it takes its colour from the capsule. */
export const callControlsCapsuleButtonVariants = cva({
  base: [
    'relative inline-flex items-center justify-center rounded-s-[var(--rfr-call-controls-button-radius,var(--radius-pill,9999px))]',
    'bg-transparent text-current hover:bg-current/10 cursor-pointer',
    callControlsTransition,
    callControlsFocusRing,
    unavailable,
  ].join(' '),
  variants: {
    size: {
      sm: 'w-[var(--rfr-call-controls-button-size-sm,2.25rem)]',
      md: 'w-[var(--rfr-call-controls-button-size,2.75rem)]',
    },
  },
  defaultVariants: {
    size: 'md',
  },
})

/** Wraps the slot half of a capsule; a short line divides it from the toggle. */
export const callControlsCapsuleSlotClass =
  "relative inline-flex items-stretch before:pointer-events-none before:absolute before:inset-y-[28%] before:start-0 before:w-px before:bg-current/30 before:content-['']"

/**
 * Classes for a trigger placed in a capsule slot (for example a device menu's
 * chevron), so it fills the slot, takes the capsule's colour and shows the
 * same focus ring as the dock's own buttons. There is more room at its outer
 * side, where the corner is round.
 */
export const callControlsMenuTriggerClass = [
  'inline-flex self-stretch items-center justify-center rounded-e-[var(--rfr-call-controls-button-radius,var(--radius-pill,9999px))] ps-2 pe-3',
  'bg-transparent text-current hover:bg-current/10 aria-expanded:bg-current/15 cursor-pointer',
  callControlsTransition,
  callControlsFocusRing,
].join(' ')

/**
 * Count bubble over a control. Hidden from assistive tech; the name carries the count.
 * A wide count has its middle where a short one has it, so that it leaves the icon free.
 */
export const callControlsBadgeClass = [
  'pointer-events-none absolute -end-1 -top-1.5 translate-x-[calc((100%-var(--rfr-call-controls-badge-size,1.125rem))/2)] rtl:-translate-x-[calc((100%-var(--rfr-call-controls-badge-size,1.125rem))/2)] inline-flex h-[var(--rfr-call-controls-badge-size,1.125rem)] min-w-[var(--rfr-call-controls-badge-size,1.125rem)] items-center justify-center',
  'rounded-full bg-[var(--rfr-call-controls-badge-bg,hsl(var(--primary)))] px-1 text-[length:var(--rfr-call-controls-badge-font-size,0.6875rem)] font-semibold leading-none tabular-nums text-[color:var(--rfr-call-controls-badge-fg,hsl(var(--primary-foreground)))]',
  '[box-shadow:0_0_0_2px_var(--rfr-call-controls-bg,hsl(var(--card)))]',
].join(' ')

/** Dot on "More controls" when a collapsed control carries a count. */
export const callControlsMoreDotClass =
  'pointer-events-none absolute end-0.5 top-0.5 size-2.5 rounded-full bg-[var(--rfr-call-controls-badge-bg,hsl(var(--primary)))] [box-shadow:0_0_0_2px_var(--rfr-call-controls-bg,hsl(var(--card)))]'

/** The leave-call pill. */
export const callControlsLeaveVariants = cva({
  base: [
    'inline-flex shrink-0 cursor-pointer items-center justify-center rounded-[var(--rfr-call-controls-button-radius,var(--radius-pill,9999px))]',
    'bg-[var(--rfr-call-controls-button-destructive-bg,hsl(var(--destructive)))] text-[color:var(--rfr-call-controls-button-destructive-fg,hsl(var(--destructive-foreground)))] hover:bg-[var(--rfr-call-controls-button-destructive-bg-hover,hsl(var(--destructive)/0.9))]',
    callControlsTransition,
    callControlsFocusRing,
  ].join(' '),
  variants: {
    size: {
      sm: 'h-[var(--rfr-call-controls-button-size-sm,2.25rem)] w-[var(--rfr-call-controls-leave-width-sm,3.5rem)]',
      md: 'h-[var(--rfr-call-controls-button-size,2.75rem)] w-[var(--rfr-call-controls-leave-width,4rem)]',
    },
  },
  defaultVariants: {
    size: 'md',
  },
})

/** The "More controls" panel, opened above the dock and aligned to its end. */
export const callControlsPanelClass = [
  'absolute bottom-full end-0 z-50 mb-2 flex w-56 max-w-[calc(100vw-2rem)] flex-col',
  menuSurfaceClass,
  menuPaddingClass,
  menuEnterClass,
].join(' ')

/** One control as a row in the "More controls" panel. */
export const callControlsPanelItemClass = [
  'group/row cursor-pointer text-start outline-none',
  menuRowClass,
  menuRowHoverClass,
  menuRowFocusClass,
  menuRingClass,
  'aria-disabled:cursor-not-allowed aria-disabled:opacity-[var(--rfr-menu-item-opacity-disabled,var(--disabled-opacity,0.5))]',
].join(' ')

/** Icon of a panel row: muted, and in the row's own colour while it is active or the control is on. */
export const callControlsPanelIconVariants = cva({
  base: 'inline-flex shrink-0 group-hover/row:text-current group-focus/row:text-current',
  variants: {
    tone: {
      default: 'text-[color:var(--rfr-menu-icon-fg,hsl(var(--muted-foreground)))]',
      active: 'text-[color:hsl(var(--primary-text,var(--primary)))]',
      destructive: 'text-[color:hsl(var(--destructive-text,var(--destructive)))]',
    },
  },
  defaultVariants: {
    tone: 'default',
  },
})

/** Trailing count or check mark of a panel row. */
export const callControlsPanelMetaClass =
  'ms-auto inline-flex items-center gap-2 ps-4 text-[length:var(--rfr-menu-shortcut-font-size,var(--font-size-xs,0.75rem))] tabular-nums text-[color:var(--rfr-menu-shortcut-fg,hsl(var(--muted-foreground)))] group-hover/row:text-current group-focus/row:text-current'
