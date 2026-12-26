import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'
import { buttonInLineClass, buttonVariants } from '@refraction-ui/button'
import type { ToastVariant } from './toast.js'

/**
 * Every custom property a toast reads. A brand sets any of them; each falls
 * back to the theme's tokens. Its two buttons are small Buttons in these colours;
 * their size, corners and type are Button's (`--rfr-button-*`).
 */
export const toastTokens: TokenContract = {
  name: 'toast',
  tokens: {
    bg: { variable: '--rfr-toast-bg', fallback: 'hsl(var(--popover))', description: 'Fill. Keep it opaque: the page lies behind it' },
    fg: { variable: '--rfr-toast-fg', fallback: 'hsl(var(--popover-foreground))', description: 'Title, or the message of a toast without one' },
    border: { variable: '--rfr-toast-border', fallback: 'hsl(var(--border))', description: 'Outline' },
    'success-bg': { variable: '--rfr-toast-success-bg', fallback: 'hsl(var(--success)/0.08)', description: 'Tint over the fill, success' },
    'success-fg': { variable: '--rfr-toast-success-fg', fallback: 'hsl(var(--success-text,var(--success)))', description: 'Title, success' },
    'success-border': { variable: '--rfr-toast-success-border', fallback: 'hsl(var(--success)/0.35)', description: 'Outline, success' },
    'error-bg': { variable: '--rfr-toast-error-bg', fallback: 'hsl(var(--destructive-text,var(--destructive))/0.08)', description: 'Tint over the fill, error' },
    'error-fg': { variable: '--rfr-toast-error-fg', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Title, error' },
    'error-border': { variable: '--rfr-toast-error-border', fallback: 'hsl(var(--destructive-text,var(--destructive))/0.35)', description: 'Outline, error' },
    'warning-bg': { variable: '--rfr-toast-warning-bg', fallback: 'hsl(var(--warning)/0.08)', description: 'Tint over the fill, warning' },
    'warning-fg': { variable: '--rfr-toast-warning-fg', fallback: 'hsl(var(--warning-text,var(--warning)))', description: 'Title, warning' },
    'warning-border': { variable: '--rfr-toast-warning-border', fallback: 'hsl(var(--warning)/0.35)', description: 'Outline, warning' },
    'border-width': { variable: '--rfr-toast-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of the outline' },
    radius: { variable: '--rfr-toast-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners' },
    shadow: { variable: '--rfr-toast-shadow', fallback: 'var(--shadow-lg)', description: 'Shadow' },
    'padding-x': { variable: '--rfr-toast-padding-x', fallback: '1rem', description: 'Room left and right' },
    'padding-y': { variable: '--rfr-toast-padding-y', fallback: '0.875rem', description: 'Room above and below' },
    gap: { variable: '--rfr-toast-gap', fallback: '0.75rem', description: 'Room between the icon, the text and the buttons' },
    width: { variable: '--rfr-toast-width', fallback: '24rem', description: 'Width, at most the screen less its margins. Set it on the Toaster' },
    margin: { variable: '--rfr-toast-margin', fallback: '1rem', description: 'Room between the toasts and the edges of the screen. Set it on the Toaster' },
    'icon-size': { variable: '--rfr-toast-icon-size', fallback: '1.125rem', description: 'Size of the icon' },
    'font-size': { variable: '--rfr-toast-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the title and the message' },
    duration: { variable: '--rfr-toast-duration', fallback: '250ms', description: 'Time it takes to come in' },
    'title-font-weight': { variable: '--rfr-toast-title-font-weight', fallback: '600', description: 'Text weight of the title' },
    'description-fg': { variable: '--rfr-toast-description-fg', fallback: 'hsl(var(--popover-foreground)/0.8)', description: 'The message under a title' },
    'action-bg': { variable: '--rfr-toast-action-bg', fallback: 'transparent', description: 'Fill of the action' },
    'action-bg-hover': { variable: '--rfr-toast-action-bg-hover', fallback: 'hsl(var(--popover-foreground)/0.06)', description: 'Fill of the action under the pointer' },
    'action-fg': { variable: '--rfr-toast-action-fg', fallback: 'currentColor', description: 'Text of the action' },
    'action-border': { variable: '--rfr-toast-action-border', fallback: 'hsl(var(--popover-foreground)/0.2)', description: 'Outline of the action' },
    'close-fg': { variable: '--rfr-toast-close-fg', fallback: 'hsl(var(--popover-foreground)/0.6)', description: 'The dismiss button' },
    'close-fg-hover': { variable: '--rfr-toast-close-fg-hover', fallback: 'hsl(var(--popover-foreground))', description: 'The dismiss button under the pointer' },
    'close-size': { variable: '--rfr-toast-close-size', fallback: '1.25rem', description: 'Size of the cross' },
    'close-bg-hover': { variable: '--rfr-toast-close-bg-hover', fallback: 'hsl(var(--popover-foreground)/0.06)', description: 'Fill of the dismiss button under the pointer' },
    ring: { variable: '--rfr-toast-ring', fallback: 'hsl(var(--ring))', description: "Focus ring of the toast's buttons" },
  },
}

// Tinted variants paint their tint as a gradient layer of one colour over the
// opaque fill, so the page behind a toast never shows through it. Each class is
// written out in full because Tailwind only generates classes it can read in
// the source.
export const toastVariants = cva({
  base: 'pointer-events-auto relative flex w-full items-center justify-between gap-[var(--rfr-toast-gap,0.75rem)] overflow-hidden rounded-[var(--rfr-toast-radius,var(--card-radius,var(--radius)))] border-solid border-[length:var(--rfr-toast-border-width,max(1px,var(--border-width,1px)))] bg-[color:var(--rfr-toast-bg,hsl(var(--popover)))] px-[var(--rfr-toast-padding-x,1rem)] py-[var(--rfr-toast-padding-y,0.875rem)] text-[length:var(--rfr-toast-font-size,var(--font-size-sm,0.875rem))] leading-[calc(1.25/0.875)] [box-shadow:var(--rfr-toast-shadow,var(--shadow-lg))] transition-[opacity,transform] motion-reduce:transition-none motion-safe:animate-toast-in motion-safe:![animation-duration:var(--rfr-toast-duration,250ms)] motion-reduce:animate-none',
  variants: {
    variant: {
      default:
        'border-[color:var(--rfr-toast-border,hsl(var(--border)))] text-[color:var(--rfr-toast-fg,hsl(var(--popover-foreground)))]',
      success:
        'border-[color:var(--rfr-toast-success-border,hsl(var(--success)/0.35))] bg-[image:linear-gradient(var(--rfr-toast-success-bg,hsl(var(--success)/0.08)),var(--rfr-toast-success-bg,hsl(var(--success)/0.08)))] text-[color:var(--rfr-toast-success-fg,hsl(var(--success-text,var(--success))))]',
      error:
        'border-[color:var(--rfr-toast-error-border,hsl(var(--destructive-text,var(--destructive))/0.35))] bg-[image:linear-gradient(var(--rfr-toast-error-bg,hsl(var(--destructive-text,var(--destructive))/0.08)),var(--rfr-toast-error-bg,hsl(var(--destructive-text,var(--destructive))/0.08)))] text-[color:var(--rfr-toast-error-fg,hsl(var(--destructive-text,var(--destructive))))]',
      warning:
        'border-[color:var(--rfr-toast-warning-border,hsl(var(--warning)/0.35))] bg-[image:linear-gradient(var(--rfr-toast-warning-bg,hsl(var(--warning)/0.08)),var(--rfr-toast-warning-bg,hsl(var(--warning)/0.08)))] text-[color:var(--rfr-toast-warning-fg,hsl(var(--warning-text,var(--warning))))]',
    },
  },
  defaultVariants: {
    variant: 'default',
  },
})

/**
 * The shape that tells each status from the others without color, as the path
 * of an outline in a box of 24 by 24. A default toast has no status, so no icon.
 */
export const toastIconPaths: Partial<Record<ToastVariant, string>> = {
  success: 'M22 12a10 10 0 1 1-20 0a10 10 0 1 1 20 0ZM8 12.5l2.75 2.75L16 9.5',
  error: 'M22 12a10 10 0 1 1-20 0a10 10 0 1 1 20 0ZM15 9l-6 6M9 9l6 6',
  warning: 'M10.27 4 2.27 17.99a2 2 0 0 0 1.73 3h16a2 2 0 0 0 1.73-3L13.73 4a2 2 0 0 0-3.46 0ZM12 9v4M12 17h.01',
}

/** The icon, in the variant's text color and in the middle of the first line. */
export const toastIconClass =
  'flex h-[1lh] shrink-0 items-center self-start [&>svg]:size-[var(--rfr-toast-icon-size,1.125rem)]'

/** Heading above the message, when the toast has a title. */
export const toastTitleClass = '[font-weight:var(--rfr-toast-title-font-weight,600)]'

/** The message under a title. A toast without a title keeps the message unstyled. */
export const toastDescriptionClass =
  'mt-0.5 text-[color:var(--rfr-toast-description-fg,hsl(var(--popover-foreground)/0.8))]'

/**
 * The action button (e.g. "Undo"): a small button in the variant's text color.
 * Its margins let it stand taller than the line of text without making the
 * toast taller.
 */
export const toastActionClass = `${buttonVariants({ variant: 'outline', size: 'sm' })} ${buttonInLineClass} shrink-0 [--rfr-button-shadow:none] [--rfr-button-border:var(--rfr-toast-action-border,hsl(var(--popover-foreground)/0.2))] [--rfr-button-outline-bg:var(--rfr-toast-action-bg,transparent)] [--rfr-button-outline-bg-hover:var(--rfr-toast-action-bg-hover,hsl(var(--popover-foreground)/0.06))] [--rfr-button-outline-fg:var(--rfr-toast-action-fg,currentColor)] [--rfr-button-outline-fg-hover:var(--rfr-toast-action-fg,currentColor)] [--rfr-button-ring:var(--rfr-toast-ring,hsl(var(--ring)))]`

/** The dismiss button. It stays beside the first line, however long the message is. */
export const toastCloseClass = `${buttonVariants({ variant: 'ghost', size: 'icon-sm' })} ${buttonInLineClass} -me-2 shrink-0 self-start text-[length:var(--rfr-toast-close-size,1.25rem)] leading-none [--rfr-button-font-weight:400] [--rfr-button-ghost-fg:var(--rfr-toast-close-fg,hsl(var(--popover-foreground)/0.6))] [--rfr-button-ghost-fg-hover:var(--rfr-toast-close-fg-hover,hsl(var(--popover-foreground)))] [--rfr-button-ghost-bg-hover:var(--rfr-toast-close-bg-hover,hsl(var(--popover-foreground)/0.06))] [--rfr-button-ring:var(--rfr-toast-ring,hsl(var(--ring)))]`

/** Live region that announces toasts: present for assistive technology, invisible on screen. */
export const toastAnnouncerClass = 'sr-only'

/**
 * The text column of a toast. `min-w-0` lets it shrink below its longest
 * word and `break-words` wraps that word, so a long URL never pushes the
 * dismiss button out of the toast.
 */
export const toastContentClass = 'min-w-0 flex-1 break-words'

/**
 * The fixed container the toasts stack in. It keeps the same margin on both
 * sides, so on a phone it spans the screen minus the margins. Once its greatest
 * width is reached, `ms-auto` takes up the remaining space and keeps it at the
 * bottom end corner. Below, the margin starts above what the device keeps for
 * itself, such as a home indicator. `[:where(&)]:` gives the three no
 * specificity, so a consumer's `bottom-8` or `max-w-md` replaces them.
 */
export const toasterClass =
  'fixed [:where(&)]:inset-x-[var(--rfr-toast-margin,1rem)] [:where(&)]:bottom-[calc(var(--rfr-toast-margin,1rem)+env(safe-area-inset-bottom,0px))] z-50 ms-auto flex [:where(&)]:max-w-[var(--rfr-toast-width,24rem)] flex-col gap-2 pointer-events-none'
