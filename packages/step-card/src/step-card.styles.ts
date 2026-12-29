import { badgeVariants } from '@refraction-ui/badge'
import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'
import type { StepStatusIcon } from './step-card.js'

/** Every custom property a step card reads. A brand sets any of them; each falls back to the theme's tokens. Its button reads Button's own, its status Badge's. */
export const stepCardTokens: TokenContract = {
  name: 'step-card',
  tokens: {
    bg: { variable: '--rfr-step-card-bg', fallback: 'hsl(var(--card))', description: 'Fill' },
    fg: { variable: '--rfr-step-card-fg', fallback: 'hsl(var(--card-foreground))', description: 'Title, icon and links' },
    border: { variable: '--rfr-step-card-border', fallback: 'hsl(var(--border))', description: 'Outline' },
    'border-width': { variable: '--rfr-step-card-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Outline width' },
    radius: { variable: '--rfr-step-card-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners' },
    shadow: { variable: '--rfr-step-card-shadow', fallback: 'var(--card-shadow,var(--shadow-sm))', description: 'Shadow' },
    padding: { variable: '--rfr-step-card-padding', fallback: 'calc(var(--card-padding,1.5rem)/1.2)', description: 'Room inside' },
    'padding-y-collapsed': { variable: '--rfr-step-card-padding-y-collapsed', fallback: 'calc(var(--card-padding,1.5rem)/1.5)', description: 'Room above and below, collapsed' },
    gap: { variable: '--rfr-step-card-gap', fallback: '1rem', description: 'Room between the heading, the instructions and the button' },
    'icon-size': { variable: '--rfr-step-card-icon-size', fallback: '2.5rem', description: 'Width and height of the square behind the icon; the icon is half of it' },
    'icon-radius': { variable: '--rfr-step-card-icon-radius', fallback: 'var(--radius)', description: 'Corners of the square behind the icon' },
    'icon-bg': { variable: '--rfr-step-card-icon-bg', fallback: 'hsl(var(--muted))', description: 'Square behind the icon' },
    'icon-fg': { variable: '--rfr-step-card-icon-fg', fallback: 'inherit', description: 'Icon' },
    'title-font-size': { variable: '--rfr-step-card-title-font-size', fallback: 'var(--font-size-base,1rem)', description: 'Text size of the title' },
    'title-font-weight': { variable: '--rfr-step-card-title-font-weight', fallback: '600', description: 'Weight of the title, as a number' },
    'reason-font-size': { variable: '--rfr-step-card-reason-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the reason' },
    'reason-fg': { variable: '--rfr-step-card-reason-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Text of the reason and of the troubleshooting tips' },
    'hint-bg': { variable: '--rfr-step-card-hint-bg', fallback: 'hsl(var(--muted))', description: 'Fill of the hint shown while checking' },
    'hint-fg': { variable: '--rfr-step-card-hint-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Text of the hint shown while checking' },
    'hint-radius': { variable: '--rfr-step-card-hint-radius', fallback: 'calc(var(--radius)-2px)', description: 'Corners of the hint shown while checking' },
    'status-bg': { variable: '--rfr-step-card-status-bg', fallback: 'hsl(var(--muted))', description: 'Fill of the status, not checked yet. The others follow Badge' },
    'status-fg': { variable: '--rfr-step-card-status-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Text and icon of the status, not checked yet' },
    'status-border': { variable: '--rfr-step-card-status-border', fallback: 'hsl(var(--border))', description: 'Outline of the status, not checked yet' },
    'status-checking-bg': { variable: '--rfr-step-card-status-checking-bg', fallback: 'hsl(var(--info))', description: 'Fill of the status, checking' },
    'status-checking-fg': { variable: '--rfr-step-card-status-checking-fg', fallback: 'hsl(var(--info-foreground))', description: 'Text and icon of the status, checking' },
    'troubleshooting-font-size': { variable: '--rfr-step-card-troubleshooting-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the troubleshooting button and its tips' },
    'troubleshooting-title-font-weight': { variable: '--rfr-step-card-troubleshooting-title-font-weight', fallback: '500', description: 'Weight of the troubleshooting button, as a number' },
    ring: { variable: '--rfr-step-card-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring of the troubleshooting button' },
  },
}

/** Every custom property an instruction list reads. A brand sets any of them; each falls back to the theme's tokens. */
export const instructionListTokens: TokenContract = {
  name: 'instruction-list',
  tokens: {
    bg: { variable: '--rfr-instruction-list-bg', fallback: 'hsl(var(--muted))', description: 'Fill' },
    fg: { variable: '--rfr-instruction-list-fg', fallback: 'hsl(var(--foreground))', description: 'Title and steps' },
    radius: { variable: '--rfr-instruction-list-radius', fallback: 'var(--radius)', description: 'Corners' },
    'padding-x': { variable: '--rfr-instruction-list-padding-x', fallback: '1rem', description: 'Room left and right' },
    'padding-y': { variable: '--rfr-instruction-list-padding-y', fallback: '0.875rem', description: 'Room above and below' },
    gap: { variable: '--rfr-instruction-list-gap', fallback: '0.5rem', description: 'Room between two steps' },
    'font-size': { variable: '--rfr-instruction-list-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size' },
    'title-font-weight': { variable: '--rfr-instruction-list-title-font-weight', fallback: '600', description: 'Weight of the title, as a number' },
    'marker-fg': { variable: '--rfr-instruction-list-marker-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Number of a step' },
    'marker-font-weight': { variable: '--rfr-instruction-list-marker-font-weight', fallback: '500', description: 'Weight of the number, as a number' },
  },
}

/** Card root. Collapsed cards tighten their padding: only the header shows. */
export const stepCardVariants = cva({
  base: 'flex flex-col rounded-[var(--rfr-step-card-radius,var(--card-radius,var(--radius)))] border-[length:var(--rfr-step-card-border-width,max(1px,var(--border-width,1px)))] border-solid border-[color:var(--rfr-step-card-border,hsl(var(--border)))] bg-[var(--rfr-step-card-bg,hsl(var(--card)))] text-[color:var(--rfr-step-card-fg,hsl(var(--card-foreground)))] [box-shadow:var(--rfr-step-card-shadow,var(--card-shadow,var(--shadow-sm)))]',
  variants: {
    expanded: {
      true: 'gap-[var(--rfr-step-card-gap,1rem)] p-[var(--rfr-step-card-padding,calc(var(--card-padding,1.5rem)/1.2))]',
      false: 'gap-3 px-[var(--rfr-step-card-padding,calc(var(--card-padding,1.5rem)/1.2))] py-[var(--rfr-step-card-padding-y-collapsed,calc(var(--card-padding,1.5rem)/1.5))]',
    },
  },
  defaultVariants: {
    expanded: 'true',
  },
})

/** The icon, then the title, status and reason. */
export const stepCardHeaderClass = 'flex items-start gap-3'

/** Square well behind the caller's icon; the icon itself is decorative. */
export const stepCardIconClass =
  'inline-flex size-[var(--rfr-step-card-icon-size,2.5rem)] shrink-0 items-center justify-center rounded-[var(--rfr-step-card-icon-radius,var(--radius))] bg-[var(--rfr-step-card-icon-bg,hsl(var(--muted)))] text-[color:var(--rfr-step-card-icon-fg,inherit)] [&_svg]:size-[calc(var(--rfr-step-card-icon-size,2.5rem)/2)]'

/**
 * Column beside the icon; `min-w-0` lets long text wrap. A title without a
 * reason sits level with the middle of the icon.
 */
export const stepCardHeadingClass = 'flex min-w-0 flex-1 flex-col justify-center gap-1 self-stretch'

/** Title and status pill. The pill goes below the title where the two do not fit on one line. */
export const stepCardTitleRowClass = 'flex flex-wrap items-start justify-between gap-x-3 gap-y-1.5'

export const stepCardTitleClass =
  'min-w-0 flex-[1_1_8rem] break-words text-[length:var(--rfr-step-card-title-font-size,var(--font-size-base,1rem))] leading-snug [font-weight:var(--rfr-step-card-title-font-weight,600)]'

export const stepCardReasonClass =
  'break-words text-[length:var(--rfr-step-card-reason-font-size,var(--font-size-sm,0.875rem))] leading-normal text-[color:var(--rfr-step-card-reason-fg,hsl(var(--muted-foreground)))]'

/** Body below the header: instructions, action and troubleshooting. */
export const stepCardBodyClass = 'flex flex-col items-start gap-[var(--rfr-step-card-gap,1rem)]'

/**
 * The action button. A long label takes a second line instead of leaving the
 * card.
 */
export const stepCardActionClass =
  'h-auto! min-h-[var(--rfr-button-height,var(--input-height,2.5rem))] max-w-full whitespace-normal! py-2 text-center'

/** Hint shown while checking (e.g. "Waiting for System Settings…"). */
export const stepCardLiveHintClass =
  'flex items-center gap-2 rounded-[var(--rfr-step-card-hint-radius,calc(var(--radius)-2px))] bg-[var(--rfr-step-card-hint-bg,hsl(var(--muted)))] px-3 py-2 text-[length:var(--rfr-step-card-reason-font-size,var(--font-size-sm,0.875rem))] leading-normal text-[color:var(--rfr-step-card-hint-fg,hsl(var(--muted-foreground)))]'

/**
 * Status pill. Each tone uses a background/foreground token pair the theme
 * contrast checks cover; the icon and text carry the meaning, colour only
 * reinforces it.
 *
 * It is a Badge. The two tones Badge has no variant for take one of its
 * variants and set that variant's colours.
 */
export const stepStatusPillVariants = cva({
  base: 'max-w-full shrink-0 [&_svg]:size-3.5',
  variants: {
    tone: {
      neutral: `${badgeVariants()} [--rfr-badge-bg:var(--rfr-step-card-status-bg,hsl(var(--muted)))] [--rfr-badge-fg:var(--rfr-step-card-status-fg,hsl(var(--muted-foreground)))] [--rfr-badge-border:var(--rfr-step-card-status-border,hsl(var(--border)))]`,
      attention: badgeVariants({ variant: 'warning' }),
      progress: `${badgeVariants({ variant: 'done' })} [--rfr-badge-done-bg:var(--rfr-step-card-status-checking-bg,hsl(var(--info)))] [--rfr-badge-done-fg:var(--rfr-step-card-status-checking-fg,hsl(var(--info-foreground)))]`,
      success: badgeVariants({ variant: 'success' }),
      danger: badgeVariants({ variant: 'destructive' }),
    },
  },
  defaultVariants: {
    tone: 'neutral',
  },
})

/** Status icon. The checking spinner stands still under reduced motion. */
export const stepStatusIconVariants = cva({
  base: 'shrink-0',
  variants: {
    spinning: {
      true: 'animate-spin motion-reduce:animate-none',
      false: '',
    },
  },
  defaultVariants: {
    spinning: 'false',
  },
})

/**
 * Disclosure button for the troubleshooting section. It takes the room of its
 * text; the `::before` around it makes it 44px tall to a finger.
 */
export const stepCardTroubleshootingTriggerClass = [
  "relative flex items-center gap-1 rounded-sm before:absolute before:-inset-x-2 before:-inset-y-3 before:content-['']",
  'text-[length:var(--rfr-step-card-troubleshooting-font-size,var(--font-size-sm,0.875rem))] leading-5 [font-weight:var(--rfr-step-card-troubleshooting-title-font-weight,500)]',
  'underline-offset-4 hover:underline',
  'focus-visible:[outline:2px_solid_var(--rfr-step-card-ring,hsl(var(--ring)))] focus-visible:[outline-offset:4px]',
  '[&>svg]:size-4 [&>svg]:transition-transform motion-reduce:[&>svg]:transition-none',
  '[&[data-state=open]>svg]:rotate-180',
].join(' ')

/** Troubleshooting content; the open animation stops under reduced motion. */
export const stepCardTroubleshootingContentClass =
  'relative w-full pt-3 text-[length:var(--rfr-step-card-troubleshooting-font-size,var(--font-size-sm,0.875rem))] leading-normal text-[color:var(--rfr-step-card-reason-fg,hsl(var(--muted-foreground)))] motion-reduce:animate-none'

export const stepCardTroubleshootingListClass = 'list-disc space-y-1.5 ps-5'

/** InstructionList root: a muted well. */
export const instructionListClass =
  'flex w-full flex-col gap-2 rounded-[var(--rfr-instruction-list-radius,var(--radius))] bg-[var(--rfr-instruction-list-bg,hsl(var(--muted)))] px-[var(--rfr-instruction-list-padding-x,1rem)] py-[var(--rfr-instruction-list-padding-y,0.875rem)] text-[length:var(--rfr-instruction-list-font-size,var(--font-size-sm,0.875rem))] leading-normal text-[color:var(--rfr-instruction-list-fg,hsl(var(--foreground)))]'

export const instructionListTitleClass = '[font-weight:var(--rfr-instruction-list-title-font-weight,600)]'

/**
 * Native decimal markers keep the list semantics (and "1 of 3") that a
 * `list-none` list loses in some screen readers. The numbers begin below the
 * title, and from ten steps on they have room for two digits.
 */
export const instructionListItemsClass =
  'flex list-decimal flex-col gap-[var(--rfr-instruction-list-gap,0.5rem)] ps-4 tabular-nums has-[>:nth-child(10)]:ps-6 marker:[font-weight:var(--rfr-instruction-list-marker-font-weight,500)] marker:text-[color:var(--rfr-instruction-list-marker-fg,hsl(var(--muted-foreground)))]'

export const instructionListItemClass = 'break-words ps-1'

/** SVG viewBox every status/chevron path below is drawn in. */
export const STEP_CARD_ICON_VIEWBOX = '0 0 24 24'

/** Stroke paths for each status icon (24×24, round caps). */
export const stepStatusIconPaths: Readonly<Record<StepStatusIcon, readonly string[]>> = {
  pending: ['M12 3a9 9 0 1 0 0 18a9 9 0 0 0 0-18Z', 'M12 7v5l3 2'],
  alert: ['M12 3a9 9 0 1 0 0 18a9 9 0 0 0 0-18Z', 'M12 8v4', 'M12 16h.01'],
  spinner: ['M21 12a9 9 0 1 1-6.219-8.56'],
  check: ['M20 6 9 17l-5-5'],
  cross: ['M18 6 6 18', 'm6 6 12 12'],
}

/** Chevron on the troubleshooting trigger. */
export const stepCardChevronPath = 'm6 9 6 6 6-6'
