/**
 * What the composer looks like. The frame is a field, the list of suggestions
 * is a menu and reads what every menu reads (`--rfr-menu-*`), and its buttons
 * are Button's (`--rfr-button-*`).
 *
 * Boolean-ish variants use string 'true'/'false' keys per repo convention
 * (raw booleans fail the dts build).
 */

import { buttonVariants } from '@refraction-ui/button'
import { cva, touchTextClass } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'
import {
  menuSurfaceClass,
  menuPaddingClass,
  menuEnterClass,
  menuRowClass,
  menuRowActiveClass,
  menuLabelClass,
} from '@refraction-ui/dropdown-menu'

/** Every custom property a composer reads. A brand sets any of them; each falls back to the theme's tokens. */
export const composerTokens: TokenContract = {
  name: 'composer',
  tokens: {
    bg: { variable: '--rfr-composer-bg', fallback: 'hsl(var(--background))', description: 'Fill' },
    'bg-filled': { variable: '--rfr-composer-bg-filled', fallback: 'hsl(var(--muted)/0.5)', description: 'Fill of the filled surface while nobody writes' },
    'bg-readonly': { variable: '--rfr-composer-bg-readonly', fallback: 'hsl(var(--surface-subtle,var(--muted)))', description: 'Fill while read-only' },
    'bg-drop': { variable: '--rfr-composer-bg-drop', fallback: 'hsl(var(--primary)/0.06)', description: 'Fill while files are held over it' },
    fg: { variable: '--rfr-composer-fg', fallback: 'hsl(var(--foreground))', description: 'Text' },
    placeholder: { variable: '--rfr-composer-placeholder', fallback: 'hsl(var(--placeholder,var(--muted-foreground)))', description: 'Placeholder text' },
    'placeholder-filled': { variable: '--rfr-composer-placeholder-filled', fallback: 'color-mix(in srgb,hsl(var(--muted-foreground)) 85%,hsl(var(--foreground)))', description: 'Placeholder text on the filled surface, a little stronger as its fill takes contrast away' },
    'placeholder-readonly': { variable: '--rfr-composer-placeholder-readonly', fallback: 'hsl(var(--muted-foreground))', description: 'Placeholder text while read-only' },
    border: { variable: '--rfr-composer-border', fallback: 'hsl(var(--input))', description: 'Outline' },
    'border-hover': { variable: '--rfr-composer-border-hover', fallback: 'hsl(var(--foreground)/0.25)', description: 'Outline under the pointer' },
    'border-invalid': { variable: '--rfr-composer-border-invalid', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Outline and focus ring while there is an error' },
    'border-drop': { variable: '--rfr-composer-border-drop', fallback: 'hsl(var(--primary))', description: 'Outline while files are held over it' },
    'border-width': { variable: '--rfr-composer-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Outline width' },
    ring: { variable: '--rfr-composer-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring, of the frame and of the buttons in it' },
    radius: { variable: '--rfr-composer-radius', fallback: 'min(1rem,calc(var(--radius)*2))', description: 'Corners' },
    shadow: { variable: '--rfr-composer-shadow', fallback: 'var(--shadow-sm)', description: 'Shadow of the outlined surface' },
    'padding-x': { variable: '--rfr-composer-padding-x', fallback: '1rem', description: 'Room left and right of the text' },
    'font-size': { variable: '--rfr-composer-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size' },
    'disabled-opacity': { variable: '--rfr-composer-disabled-opacity', fallback: 'var(--disabled-opacity,0.5)', description: 'Opacity while disabled' },
    'divider-bg': { variable: '--rfr-composer-divider-bg', fallback: 'hsl(var(--border))', description: 'Lines between the text and what is above and below it' },
    'hint-fg': { variable: '--rfr-composer-hint-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Small words around the text: notices, counter' },
    'error-bg': { variable: '--rfr-composer-error-bg', fallback: 'hsl(var(--destructive-text,var(--destructive))/0.06)', description: 'Behind an error above the text' },
    'error-fg': { variable: '--rfr-composer-error-fg', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Words of an error, and the counter past the limit' },
    'token-bg': { variable: '--rfr-composer-token-bg', fallback: 'hsl(var(--primary)/0.16)', description: 'Behind a mention, command or tag in the text' },
    'chip-bg': { variable: '--rfr-composer-chip-bg', fallback: 'hsl(var(--muted))', description: 'Fill of an attachment' },
    'chip-bg-error': { variable: '--rfr-composer-chip-bg-error', fallback: 'hsl(var(--destructive-text,var(--destructive))/0.12)', description: 'Fill of an attachment that failed' },
    'chip-fg': { variable: '--rfr-composer-chip-fg', fallback: 'hsl(var(--foreground))', description: 'Name of an attachment' },
    'chip-icon-fg': { variable: '--rfr-composer-chip-icon-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Icon, progress and remove button of an attachment' },
    'chip-border': { variable: '--rfr-composer-chip-border', fallback: 'transparent', description: 'Outline of an attachment' },
    'chip-radius': { variable: '--rfr-composer-chip-radius', fallback: 'calc(var(--radius)-2px)', description: 'Corners of an attachment' },
    'action-fg': { variable: '--rfr-composer-action-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Icon buttons in the row below the text' },
    'action-fg-hover': { variable: '--rfr-composer-action-fg-hover', fallback: 'hsl(var(--accent-foreground))', description: 'Those buttons under the pointer or switched on' },
    'action-bg-hover': { variable: '--rfr-composer-action-bg-hover', fallback: 'hsl(var(--accent))', description: 'Their fill under the pointer or switched on' },
    'send-size': { variable: '--rfr-composer-send-size', fallback: '2.25rem', description: 'Size of the send button' },
    'send-radius': { variable: '--rfr-composer-send-radius', fallback: 'var(--radius-pill,9999px)', description: 'Corners of the send button' },
    'send-bg': { variable: '--rfr-composer-send-bg', fallback: 'var(--rfr-button-bg,hsl(var(--primary)))', description: 'Fill of the send button' },
    'send-bg-hover': { variable: '--rfr-composer-send-bg-hover', fallback: 'var(--rfr-button-bg-hover,hsl(var(--primary)/0.9))', description: 'Its fill under the pointer' },
    'send-bg-disabled': { variable: '--rfr-composer-send-bg-disabled', fallback: 'hsl(var(--muted))', description: 'Its fill while there is nothing to send' },
    'send-fg': { variable: '--rfr-composer-send-fg', fallback: 'var(--rfr-button-fg,hsl(var(--primary-foreground)))', description: 'Icon of the send button' },
    'send-fg-disabled': { variable: '--rfr-composer-send-fg-disabled', fallback: 'hsl(var(--muted-foreground))', description: 'Its icon while there is nothing to send' },
    'stop-bg': { variable: '--rfr-composer-stop-bg', fallback: 'var(--rfr-composer-send-bg,var(--rfr-button-bg,hsl(var(--primary))))', description: 'Fill of the button that stops an answer' },
    'stop-fg': { variable: '--rfr-composer-stop-fg', fallback: 'var(--rfr-composer-send-fg,var(--rfr-button-fg,hsl(var(--primary-foreground))))', description: 'Icon of that button' },
    'panel-bg': { variable: '--rfr-composer-panel-bg', fallback: 'transparent', description: 'Fill of the panel below the text, such as one with emoji' },
    'menu-width': { variable: '--rfr-menu-width', fallback: '10rem', description: 'Least width' },
    'menu-item-font-size': { variable: '--rfr-menu-item-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of a row' },
    'menu-shortcut-fg': { variable: '--rfr-menu-shortcut-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Second words of a row, and what a list without rows says' },
    'menu-shortcut-font-size': { variable: '--rfr-menu-shortcut-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the second words' },
  },
}

/**
 * Outer surface (the frame around tray, field and action row). `surface` picks
 * the resting fill: `outlined` (the page's own) or `filled` (a calm muted fill
 * that turns into the page's while somebody writes).
 *
 * The focus ring lies over the outline, so nothing moves. It shows while the
 * text has the focus; the buttons in the frame have their own.
 * `data-readonly` and `data-dragover` on the element draw those states.
 */
export const composerSurfaceVariants = cva({
  base: 'overflow-hidden rounded-[var(--rfr-composer-radius,min(1rem,calc(var(--radius)*2)))] border-solid border-[length:var(--rfr-composer-border-width,max(1px,var(--border-width,1px)))] text-[color:var(--rfr-composer-fg,hsl(var(--foreground)))] has-[textarea:focus-visible]:[outline-offset:-1px] data-[readonly]:bg-[var(--rfr-composer-bg-readonly,hsl(var(--surface-subtle,var(--muted))))] data-[readonly]:[box-shadow:none] data-[dragover]:border-[color:var(--rfr-composer-border-drop,hsl(var(--primary)))] data-[dragover]:bg-[var(--rfr-composer-bg-drop,hsl(var(--primary)/0.06))] transition-[color,background-color,border-color] motion-reduce:transition-none',
  variants: {
    surface: {
      outlined: 'bg-[var(--rfr-composer-bg,hsl(var(--background)))] [box-shadow:var(--rfr-composer-shadow,var(--shadow-sm))]',
      filled: 'bg-[var(--rfr-composer-bg-filled,hsl(var(--muted)/0.5))] has-[textarea:focus-visible]:bg-[var(--rfr-composer-bg,hsl(var(--background)))] [&_textarea]:placeholder:text-[color:var(--rfr-composer-placeholder-filled,color-mix(in_srgb,hsl(var(--muted-foreground))_85%,hsl(var(--foreground))))]',
    },
    disabled: {
      true: 'pointer-events-none opacity-[var(--rfr-composer-disabled-opacity,var(--disabled-opacity,0.5))]',
      false: '',
    },
    error: {
      true: 'border-[color:var(--rfr-composer-border-invalid,hsl(var(--destructive-text,var(--destructive))))] has-[textarea:focus-visible]:[outline:2px_solid_var(--rfr-composer-border-invalid,hsl(var(--destructive-text,var(--destructive))))]',
      false: 'border-[color:var(--rfr-composer-border,hsl(var(--input)))] hover:border-[color:var(--rfr-composer-border-hover,hsl(var(--foreground)/0.25))] has-[textarea:focus-visible]:[outline:2px_solid_var(--rfr-composer-ring,hsl(var(--ring)))]',
    },
  },
  defaultVariants: {
    surface: 'outlined',
    disabled: 'false',
    error: 'false',
  },
})

/** Holds the field. However many lines are allowed, it leaves most of the screen free. */
export const composerFieldBoxClass = 'relative max-h-[40vh] overflow-hidden'

/** The text field itself, without a frame of its own; its colour is the surface's. */
export const composerFieldClass =
  `block w-full resize-none bg-transparent px-[var(--rfr-composer-padding-x,1rem)] py-3 text-[length:var(--rfr-composer-font-size,var(--font-size-sm,0.875rem))] [--typed-text-size:var(--rfr-composer-font-size,var(--font-size-sm,0.875rem))] leading-normal outline-none placeholder:text-[color:var(--rfr-composer-placeholder,hsl(var(--placeholder,var(--muted-foreground))))] read-only:placeholder:text-[color:var(--rfr-composer-placeholder-readonly,hsl(var(--muted-foreground)))] ${touchTextClass}`

/** The placeholder of a composer that has no text field, as static markup. */
export const composerPlaceholderClass =
  'text-[color:var(--rfr-composer-placeholder,hsl(var(--placeholder,var(--muted-foreground))))]'

/** The row below the field: its buttons line up with the text above them. */
export const composerActionsClass = 'flex items-center gap-1 px-2 pb-2'

/** A bar above the field, from edge to edge. */
export const composerBannerVariants = cva({
  base: 'flex items-center gap-3 border-solid border-[color:var(--rfr-composer-divider-bg,hsl(var(--border)))] border-b-[length:var(--rfr-composer-border-width,max(1px,var(--border-width,1px)))] px-[var(--rfr-composer-padding-x,1rem)] text-xs leading-5',
  variants: {
    tone: {
      // An error is shown whole: what went wrong may stand at its end.
      error: 'bg-[var(--rfr-composer-error-bg,hsl(var(--destructive-text,var(--destructive))/0.06))] py-2 break-words text-[color:var(--rfr-composer-error-fg,hsl(var(--destructive-text,var(--destructive))))]',
      neutral: 'min-h-9 py-1 text-[color:var(--rfr-composer-hint-fg,hsl(var(--muted-foreground)))]',
    },
  },
  defaultVariants: {
    tone: 'neutral',
  },
})

/** A line of small words right above the field, such as "Pasted text was trimmed". */
export const composerNoticeVariants = cva({
  base: 'px-[var(--rfr-composer-padding-x,1rem)] pt-3 text-xs leading-4',
  variants: {
    tone: {
      error: 'text-[color:var(--rfr-composer-error-fg,hsl(var(--destructive-text,var(--destructive))))]',
      neutral: 'text-[color:var(--rfr-composer-hint-fg,hsl(var(--muted-foreground)))]',
    },
  },
  defaultVariants: {
    tone: 'neutral',
  },
})

/** Button's quiet variant in its smallest size, for the words that can be pressed: Cancel, Retry. The frame clips, so its ring lies inside. */
export const composerTextButtonClass =
  `${buttonVariants({ variant: 'ghost', size: 'xs' })} shrink-0 cursor-pointer focus-visible:[outline-offset:-2px]!`

/** Attachment tray above the field, inside the frame. */
export const composerTrayClass = 'flex flex-wrap gap-1.5 px-[var(--rfr-composer-padding-x,1rem)] pt-3'

/**
 * A single attachment chip. Chips animate in on add (scale + fade) and, when
 * the adapter marks one `exiting`, animate out faster before unmounting. Both
 * degrade to opacity-only / instant under reduced motion.
 */
export const composerAttachmentChipVariants = cva({
  base: 'inline-flex min-h-7 max-w-full items-center gap-1.5 rounded-[var(--rfr-composer-chip-radius,calc(var(--radius)-2px))] [box-shadow:inset_0_0_0_1px_var(--rfr-composer-chip-border,transparent)] py-0.5 ps-2 pe-1 text-xs leading-4 origin-left transition-[opacity,scale] duration-150 ease-out motion-reduce:transition-none',
  variants: {
    status: {
      pending: 'bg-[var(--rfr-composer-chip-bg,hsl(var(--muted)))] text-[color:var(--rfr-composer-chip-fg,hsl(var(--foreground)))]',
      uploading: 'bg-[var(--rfr-composer-chip-bg,hsl(var(--muted)))] text-[color:var(--rfr-composer-chip-fg,hsl(var(--foreground)))]',
      ready: 'bg-[var(--rfr-composer-chip-bg,hsl(var(--muted)))] text-[color:var(--rfr-composer-chip-fg,hsl(var(--foreground)))]',
      error: 'bg-[var(--rfr-composer-chip-bg-error,hsl(var(--destructive-text,var(--destructive))/0.12))] text-[color:var(--rfr-composer-error-fg,hsl(var(--destructive-text,var(--destructive))))]',
    },
    exiting: {
      true: 'scale-90 opacity-0 motion-reduce:scale-100',
      false: 'motion-safe:animate-fade-in-scale',
    },
  },
  defaultVariants: {
    status: 'pending',
    exiting: 'false',
  },
})

/** The icon, the progress and the remove button of a chip. */
export const composerChipIconVariants = cva({
  base: 'shrink-0',
  variants: {
    status: {
      pending: 'text-[color:var(--rfr-composer-chip-icon-fg,hsl(var(--muted-foreground)))]',
      uploading: 'text-[color:var(--rfr-composer-chip-icon-fg,hsl(var(--muted-foreground)))]',
      ready: 'text-[color:var(--rfr-composer-chip-icon-fg,hsl(var(--muted-foreground)))]',
      error: '',
    },
  },
  defaultVariants: {
    status: 'pending',
  },
})

/** The name of an attachment; a long one ends in an ellipsis. */
export const composerChipNameClass = 'min-w-0 max-w-56 truncate'

/** Its shape is small, what a finger hits is the height of the chip. Its colour is that of the chip's icon. */
export const composerChipRemoveClass =
  "relative inline-flex size-5 shrink-0 cursor-pointer items-center justify-center rounded-[calc(var(--rfr-composer-chip-radius,calc(var(--radius)-2px))-1px)] -ms-0.5 hover:bg-[color-mix(in_srgb,currentColor_12%,transparent)] focus-visible:[outline:2px_solid_var(--rfr-composer-ring,hsl(var(--ring)))] focus-visible:[outline-offset:-1px] disabled:pointer-events-none disabled:opacity-[var(--rfr-composer-disabled-opacity,var(--disabled-opacity,0.5))] transition-colors motion-reduce:transition-none before:absolute before:-inset-1 before:content-['']"

/**
 * What marks a mention, command or tag behind the text. It takes no room, so
 * the words of a mirror and of the field above it stay at the same place.
 */
export const composerTokenMarkClass =
  'box-decoration-clone rounded-[2px] bg-[var(--rfr-composer-token-bg,hsl(var(--primary)/0.16))]' // token-check: allow a mark behind words has corners of a pixel or two in every theme

/** What may follow a picked command, such as `<pull request>`, until somebody types it. */
export const composerHintClass = composerPlaceholderClass

/** A committed inline token pill rendered by adapters over the flat string. */
export const composerTokenPillClass =
  `${composerTokenMarkClass} px-0.5 text-[color:var(--rfr-composer-fg,hsl(var(--foreground)))]`

/** The suggestion menu above or below the field: the surface of every menu. */
export const composerMenuClass =
  `z-50 w-72 min-w-[var(--rfr-menu-width,10rem)] max-w-full overflow-y-auto overflow-x-hidden ${menuSurfaceClass} ${menuPaddingClass} outline-none ${menuEnterClass}`

/** The words above the rows of the suggestion menu: the heading of a group of rows of any menu. */
export const composerMenuLabelClass = menuLabelClass

/** Searches the sent messages, above their rows. It has no ring: the caret and the highlighted row show where the keys go. */
export const composerHistoryFieldClass =
  `mb-[var(--rfr-menu-padding-y,0.25rem)] h-9 w-full shrink-0 rounded-none border-0 border-b-[length:var(--rfr-composer-border-width,max(1px,var(--border-width,1px)))] border-solid border-[color:var(--rfr-composer-divider-bg,hsl(var(--border)))] bg-transparent px-[var(--rfr-menu-item-padding-x,0.5rem)] text-[length:var(--rfr-menu-item-font-size,var(--font-size-sm,0.875rem))] [--typed-text-size:var(--rfr-menu-item-font-size,var(--font-size-sm,0.875rem))] text-inherit outline-none placeholder:text-[color:var(--rfr-composer-placeholder,hsl(var(--placeholder,var(--muted-foreground))))] [&::-webkit-search-cancel-button]:appearance-none ${touchTextClass}`

/** A suggestion row; `active` follows keyboard/pointer last-input-wins, so there is no fill for the pointer alone. */
export const composerMenuItemVariants = cva({
  base: `relative ${menuRowClass} cursor-default text-start outline-none [&_svg]:pointer-events-none [&_svg]:shrink-0`,
  variants: {
    active: {
      true: menuRowActiveClass,
      false: '',
    },
  },
  defaultVariants: {
    active: 'false',
  },
})

/** The second words of a row, at its end; in the row's own colour while it is active. */
export const composerMenuHintVariants = cva({
  base: 'min-w-0 max-w-[60%] truncate ps-2 text-[length:var(--rfr-menu-shortcut-font-size,var(--font-size-xs,0.75rem))]',
  variants: {
    active: {
      true: '',
      false: 'text-[color:var(--rfr-menu-shortcut-fg,hsl(var(--muted-foreground)))]',
    },
  },
  defaultVariants: {
    active: 'false',
  },
})

/** What the menu says while it has no rows: loading, nothing found, an error. */
export const composerMenuMessageVariants = cva({
  base: 'flex flex-col items-center gap-2 break-words px-4 pt-6 text-center text-[length:var(--rfr-menu-item-font-size,var(--font-size-sm,0.875rem))] leading-5',
  variants: {
    tone: {
      neutral: 'pb-6 text-[color:var(--rfr-menu-shortcut-fg,hsl(var(--muted-foreground)))]',
      // The button to try again brings room of its own.
      error: 'pb-4 text-[color:var(--rfr-composer-error-fg,hsl(var(--destructive-text,var(--destructive))))]',
    },
  },
  defaultVariants: {
    tone: 'neutral',
  },
})

/**
 * The inline expression/accessory panel docked below the field. It is part of
 * the composer's own stack (never a floating portal), so the textarea and the
 * message in progress stay fully visible while the panel is open. Opens with an
 * eased fade; reduced motion shows it instantly.
 */
export const composerAccessoryPanelClass =
  'border-solid border-[color:var(--rfr-composer-divider-bg,hsl(var(--border)))] border-t-[length:var(--rfr-composer-border-width,max(1px,var(--border-width,1px)))] bg-[var(--rfr-composer-panel-bg,transparent)] motion-safe:animate-fade-in'

/** Button's quiet variant as an icon in the action row; the one of the expression panel stays filled while that is open. */
export const composerAccessoryToggleVariants = cva({
  base: `${buttonVariants({ variant: 'ghost', size: 'icon-sm' })} shrink-0 cursor-pointer focus-visible:[outline-offset:-2px]! [--rfr-button-ghost-bg-hover:var(--rfr-composer-action-bg-hover,hsl(var(--accent)))] [--rfr-button-ghost-fg-hover:var(--rfr-composer-action-fg-hover,hsl(var(--accent-foreground)))] [--rfr-button-ring:var(--rfr-composer-ring,hsl(var(--ring)))] [--rfr-button-disabled-opacity:var(--rfr-composer-disabled-opacity,var(--disabled-opacity,0.5))]`,
  variants: {
    active: {
      true: '[--rfr-button-ghost-bg:var(--rfr-composer-action-bg-hover,hsl(var(--accent)))] [--rfr-button-ghost-fg:var(--rfr-composer-action-fg-hover,hsl(var(--accent-foreground)))]',
      false: '[--rfr-button-ghost-fg:var(--rfr-composer-action-fg,hsl(var(--muted-foreground)))]',
    },
  },
  defaultVariants: {
    active: 'false',
  },
})

/** Character counter; switches to the attention treatment at/over the limit. */
export const composerCounterVariants = cva({
  base: 'text-xs tabular-nums',
  variants: {
    overLimit: {
      true: 'font-medium text-[color:var(--rfr-composer-error-fg,hsl(var(--destructive-text,var(--destructive))))]',
      false: 'text-[color:var(--rfr-composer-hint-fg,hsl(var(--muted-foreground)))]',
    },
  },
  defaultVariants: {
    overLimit: 'false',
  },
})

const primaryActionClass =
  'inline-flex size-[var(--rfr-composer-send-size,2.25rem)] shrink-0 items-center justify-center rounded-[var(--rfr-composer-send-radius,var(--radius-pill,9999px))] focus-visible:[outline:2px_solid_var(--rfr-composer-ring,hsl(var(--ring)))] focus-visible:[outline-offset:2px] transition-[color,background-color,scale] duration-150 ease-out active:scale-95 motion-reduce:transition-none motion-reduce:active:scale-100 motion-safe:animate-scale-in [&_svg]:pointer-events-none [&_svg]:shrink-0'

/**
 * Primary action (send ⇄ stop swap driven by `{hasText, canSend, isBusy}`).
 * The colour/affordance change eases; the adapter keys the button on busy so
 * the swap pops in (scale) rather than snapping. Reduced motion keeps it calm.
 */
export const composerPrimaryActionVariants = cva({
  base: primaryActionClass,
  variants: {
    enabled: {
      true: 'cursor-pointer bg-[var(--rfr-composer-send-bg,var(--rfr-button-bg,hsl(var(--primary))))] text-[color:var(--rfr-composer-send-fg,var(--rfr-button-fg,hsl(var(--primary-foreground))))] hover:bg-[var(--rfr-composer-send-bg-hover,var(--rfr-button-bg-hover,hsl(var(--primary)/0.9)))]',
      false: 'cursor-default bg-[var(--rfr-composer-send-bg-disabled,hsl(var(--muted)))] text-[color:var(--rfr-composer-send-fg-disabled,hsl(var(--muted-foreground)))]',
    },
  },
  defaultVariants: {
    enabled: 'false',
  },
})

/** The same button while an answer is on its way: it stops that. It looks like the send button until a brand says otherwise. */
export const composerStopActionClass =
  `${primaryActionClass} cursor-pointer bg-[var(--rfr-composer-stop-bg,var(--rfr-composer-send-bg,var(--rfr-button-bg,hsl(var(--primary)))))] text-[color:var(--rfr-composer-stop-fg,var(--rfr-composer-send-fg,var(--rfr-button-fg,hsl(var(--primary-foreground)))))] hover:bg-[var(--rfr-composer-stop-bg,var(--rfr-composer-send-bg-hover,var(--rfr-button-bg-hover,hsl(var(--primary)/0.9))))]`
