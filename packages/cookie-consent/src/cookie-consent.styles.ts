import { badgeVariants } from '@refraction-ui/badge'
import { buttonVariants } from '@refraction-ui/button'
import { switchThumbVariants, switchVariants } from '@refraction-ui/switch'

/**
 * Every custom property the consent banner reads. A brand sets any of them;
 * each falls back to the theme's tokens. Its buttons, switches and badge read
 * those components' own (`--rfr-button-*`, `--rfr-switch-*`, `--rfr-badge-*`),
 * so they look like all the others.
 */
export const cookieConsentTokens = {
  name: 'cookie-consent',
  tokens: {
    bg: { variable: '--rfr-cookie-consent-bg', fallback: 'hsl(var(--popover))', description: 'Fill' },
    fg: { variable: '--rfr-cookie-consent-fg', fallback: 'hsl(var(--popover-foreground))', description: 'Titles and labels' },
    border: { variable: '--rfr-cookie-consent-border', fallback: 'hsl(var(--border))', description: 'Outline, and the lines between the categories' },
    'border-width': { variable: '--rfr-cookie-consent-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of the outline' },
    radius: { variable: '--rfr-cookie-consent-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners' },
    shadow: { variable: '--rfr-cookie-consent-shadow', fallback: 'var(--shadow-lg)', description: 'Shadow' },
    width: { variable: '--rfr-cookie-consent-width', fallback: '44rem', description: 'The widest the banner gets' },
    inset: { variable: '--rfr-cookie-consent-inset', fallback: '1rem', description: 'Least room between the banner and the edges of the window' },
    padding: { variable: '--rfr-cookie-consent-padding', fallback: '1.25rem', description: 'Room inside' },
    gap: { variable: '--rfr-cookie-consent-gap', fallback: '1rem', description: 'Room between the icon, the text and the buttons' },
    'font-size': { variable: '--rfr-cookie-consent-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the title, the text and the labels' },
    'font-size-sm': { variable: '--rfr-cookie-consent-font-size-sm', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the lines that describe the settings' },
    'title-font-weight': { variable: '--rfr-cookie-consent-title-font-weight', fallback: '600', description: 'Weight of the title' },
    'description-fg': { variable: '--rfr-cookie-consent-description-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Text under a title or a label' },
    'link-fg': { variable: '--rfr-cookie-consent-link-fg', fallback: 'hsl(var(--popover-foreground))', description: 'Link to the policy' },
    'icon-size': { variable: '--rfr-cookie-consent-icon-size', fallback: '2.5rem', description: 'Width and height of the chip around the cookie' },
    'icon-radius': { variable: '--rfr-cookie-consent-icon-radius', fallback: 'var(--radius-pill,9999px)', description: 'Corners of the chip' },
    'icon-bg': { variable: '--rfr-cookie-consent-icon-bg', fallback: 'hsl(var(--accent))', description: 'Chip' },
    duration: { variable: '--rfr-cookie-consent-duration', fallback: '250ms', description: 'Time the banner takes to come in' },
  },
}

/**
 * The strip along the edge of the window. It lets the pointer through to the
 * page beside the banner. `[&[hidden]]:hidden` keeps it away while it carries
 * `hidden`.
 */
export const cookieConsentClass =
  'pointer-events-none fixed inset-x-0 z-50 p-[var(--rfr-cookie-consent-inset,1rem)] [&[hidden]]:hidden'

export const cookieConsentPositionClass = {
  bottom: 'bottom-0 pb-[max(var(--rfr-cookie-consent-inset,1rem),env(safe-area-inset-bottom))]',
  top: 'top-0 pt-[max(var(--rfr-cookie-consent-inset,1rem),env(safe-area-inset-top))]',
}

/**
 * The banner itself. On a low screen it scrolls, so its buttons are always
 * within reach. Its views fit themselves to its own width, not the window's.
 */
export const cookieConsentPanelClass =
  'pointer-events-auto mx-auto [container-type:inline-size] max-h-[calc(100dvh_-_2_*_var(--rfr-cookie-consent-inset,1rem))] w-full max-w-[var(--rfr-cookie-consent-width,44rem)] overflow-y-auto rounded-[var(--rfr-cookie-consent-radius,var(--card-radius,var(--radius)))] border-solid border-[length:var(--rfr-cookie-consent-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-cookie-consent-border,hsl(var(--border)))] bg-[var(--rfr-cookie-consent-bg,hsl(var(--popover)))] text-[length:var(--rfr-cookie-consent-font-size,var(--font-size-sm,0.875rem))] leading-normal text-[color:var(--rfr-cookie-consent-fg,hsl(var(--popover-foreground)))] [box-shadow:var(--rfr-cookie-consent-shadow,var(--shadow-lg))] motion-safe:animate-fade-in-up motion-safe:![animation-duration:var(--rfr-cookie-consent-duration,250ms)] motion-reduce:animate-none'

/** The first view: icon and text, with the buttons beside them or, where that is too narrow, below. */
export const cookieConsentPromptClass =
  'grid grid-cols-[auto_minmax(0,1fr)] gap-[var(--rfr-cookie-consent-gap,1rem)] p-[var(--rfr-cookie-consent-padding,1.25rem)] [@container_(min-width:38rem)]:grid-cols-[auto_minmax(0,1fr)_auto] [@container_(min-width:38rem)]:items-center [&[hidden]]:hidden'

export const cookieConsentSettingsClass = 'p-[var(--rfr-cookie-consent-padding,1.25rem)] [&[hidden]]:hidden'

export const cookieConsentHeaderClass = 'flex items-center gap-[var(--rfr-cookie-consent-gap,1rem)]'

export const cookieConsentIconClass =
  'flex size-[var(--rfr-cookie-consent-icon-size,2.5rem)] shrink-0 items-center justify-center rounded-[var(--rfr-cookie-consent-icon-radius,var(--radius-pill,9999px))] bg-[var(--rfr-cookie-consent-icon-bg,hsl(var(--accent)))] text-[length:calc(var(--rfr-cookie-consent-icon-size,2.5rem)/2)] leading-none'

export const cookieConsentTextClass = 'min-w-0 break-words'

export const cookieConsentTitleClass = '[font-weight:var(--rfr-cookie-consent-title-font-weight,600)] focus:outline-none'

export const cookieConsentDescriptionClass =
  'mt-0.5 text-pretty text-[color:var(--rfr-cookie-consent-description-fg,hsl(var(--muted-foreground)))]'

/** The smaller lines of the settings. */
export const cookieConsentDetailClass =
  'mt-0.5 block text-pretty text-[length:var(--rfr-cookie-consent-font-size-sm,var(--font-size-xs,0.75rem))] text-[color:var(--rfr-cookie-consent-description-fg,hsl(var(--muted-foreground)))]'

export const cookieConsentLinkClass =
  'whitespace-nowrap rounded-sm font-medium text-[color:var(--rfr-cookie-consent-link-fg,hsl(var(--popover-foreground)))] underline underline-offset-4 decoration-1 hover:decoration-2 focus-visible:[outline:2px_solid_var(--rfr-button-ring,hsl(var(--ring)))] focus-visible:[outline-offset:2px]'

export const cookieConsentListClass = 'mt-3'

export const cookieConsentCategoryClass =
  'flex items-center justify-between gap-[var(--rfr-cookie-consent-gap,1rem)] border-0 border-t border-solid border-[color:var(--rfr-cookie-consent-border,hsl(var(--border)))] py-3 first:border-t-0'

export const cookieConsentLabelClass = 'block font-medium'

/** Side by side at the end; below the text they share the width and the quiet one goes last. */
export const cookieConsentPromptActionsClass = 'col-span-2 flex flex-wrap items-center gap-2 [@container_(min-width:38rem)]:col-span-1 [@container_(min-width:38rem)]:flex-nowrap'

export const cookieConsentSettingsActionsClass = 'mt-3 flex flex-wrap items-center gap-2'

const fill = 'grow [@container_(min-width:38rem)]:grow-0'

export const cookieConsentPrimaryButtonClass = `${buttonVariants()} ${fill}`

export const cookieConsentOutlineButtonClass = `${buttonVariants({ variant: 'outline' })} ${fill}`

/** It opens the settings and leads back from them. Its text keeps the banner's colour, whatever a brand makes that. */
export const cookieConsentQuietButtonClass = `${buttonVariants({ variant: 'ghost' })} [&]:text-[color:var(--rfr-button-ghost-fg,inherit)] order-last -mb-2 basis-full px-3 [@container_(min-width:38rem)]:order-none [@container_(min-width:38rem)]:mb-0 [@container_(min-width:38rem)]:basis-auto ${fill}`

/** The way back starts where the text above it starts. */
export const cookieConsentBackButtonClass = `${cookieConsentQuietButtonClass} [@container_(min-width:38rem)]:-ms-3 [@container_(min-width:38rem)]:me-auto`

/** For a category that cannot be switched off. */
export const cookieConsentBadgeClass = `${badgeVariants({ variant: 'secondary' })} shrink-0 whitespace-nowrap`

/** Our Switch, as a button that carries `aria-checked`. */
export const cookieConsentSwitchClass = {
  on: switchVariants({ checked: 'true' }),
  off: switchVariants({ checked: 'false' }),
}

export const cookieConsentSwitchThumbClass = {
  on: switchThumbVariants({ checked: 'true' }),
  off: switchThumbVariants({ checked: 'false' }),
}

/**
 * Our Switch, drawn on a checkbox, which needs no script. A checkbox holds no
 * element, so its `::before` is the thumb: only that, and what `:checked`
 * changes, is written out here.
 */
export const cookieConsentCheckboxClass = `${switchVariants({ checked: 'false' })} m-0 appearance-none checked:bg-[var(--rfr-switch-bg-checked,hsl(var(--primary)))] checked:enabled:hover:bg-[var(--rfr-switch-bg-checked-hover,hsl(var(--primary)/0.9))] [--switch-way:1] rtl:[--switch-way:-1] before:block before:size-[calc(var(--rfr-switch-height,1.25rem)_-_2_*_var(--rfr-switch-gap,2px))] before:rounded-[var(--rfr-switch-radius,var(--radius-pill,9999px))] before:bg-[var(--rfr-switch-thumb-bg,hsl(var(--background)))] before:[box-shadow:var(--rfr-switch-thumb-shadow,var(--shadow-sm))] before:transition before:duration-[var(--rfr-switch-duration,var(--transition-duration,150ms))] before:content-[''] checked:before:translate-x-[calc((var(--rfr-switch-width,2.25rem)_-_var(--rfr-switch-height,1.25rem))_*_var(--switch-way))] checked:before:bg-[var(--rfr-switch-thumb-bg-checked,var(--rfr-switch-thumb-bg,hsl(var(--primary-foreground))))] motion-reduce:before:transition-none`
