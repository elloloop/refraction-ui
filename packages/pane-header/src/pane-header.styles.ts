import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property a pane header reads. A brand sets any of them; each falls back to the theme's tokens.
 * Its height is `--pane-header-height`, which the panes of one split view share.
 */
export const paneHeaderTokens: TokenContract = {
  name: 'pane-header',
  tokens: {
    height: { variable: '--pane-header-height', fallback: '3.5rem', description: 'Height, shared by neighbouring panes' },
    bg: { variable: '--rfr-pane-header-bg', fallback: 'hsl(var(--background))', description: 'Fill' },
    fg: { variable: '--rfr-pane-header-fg', fallback: 'hsl(var(--foreground))', description: 'Title and icons' },
    border: { variable: '--rfr-pane-header-border', fallback: 'hsl(var(--border))', description: 'Line below' },
    'border-width': { variable: '--rfr-pane-header-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of the line below' },
    'padding-x': { variable: '--rfr-pane-header-padding-x', fallback: '0.5rem', description: 'Room left and right of the controls; the title stands twice as far from the edge' },
    gap: { variable: '--rfr-pane-header-gap', fallback: '0.5rem', description: 'Room between back control, title and actions' },
    'avatar-gap': { variable: '--rfr-pane-header-avatar-gap', fallback: '0.75rem', description: 'Room between avatar and title' },
    'actions-gap': { variable: '--rfr-pane-header-actions-gap', fallback: '0.25rem', description: 'Room between the actions' },
    'title-font-size': { variable: '--rfr-pane-header-title-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the title' },
    'title-font-weight': { variable: '--rfr-pane-header-title-font-weight', fallback: 'var(--heading-weight,600)', description: 'Weight of the title' },
    'subtitle-fg': { variable: '--rfr-pane-header-subtitle-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Subtitle' },
    'subtitle-font-size': { variable: '--rfr-pane-header-subtitle-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of the subtitle' },
    'title-bg-hover': { variable: '--rfr-pane-header-title-bg-hover', fallback: 'hsl(var(--muted))', description: 'Fill of a title that is a button, under the pointer' },
    'title-bg-active': { variable: '--rfr-pane-header-title-bg-active', fallback: 'color-mix(in srgb,hsl(var(--muted)),hsl(var(--foreground)) 6%)', description: 'Fill of a title that is a button, pressed' },
    'title-radius': { variable: '--rfr-pane-header-title-radius', fallback: 'calc(var(--radius)-2px)', description: 'Corners of a title that is a button' },
    ring: { variable: '--rfr-pane-header-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring of a title that is a button' },
    duration: { variable: '--rfr-pane-header-duration', fallback: 'var(--transition-duration,150ms)', description: 'Time the fill takes to change' },
  },
}

/**
 * Root bar: one non-wrapping row with the rule underneath. Height comes from
 * the core's inline style (the shared custom property), not a class, so every
 * pane reads the same value. Border-box sizing keeps the rule inside that
 * height, which is what makes neighbouring rules meet.
 */
export const paneHeaderClass =
  'box-border flex w-full min-w-0 shrink-0 items-center gap-[var(--rfr-pane-header-gap,0.5rem)] border-0 border-solid border-b-[length:var(--rfr-pane-header-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-pane-header-border,hsl(var(--border)))] bg-[var(--rfr-pane-header-bg,hsl(var(--background)))] [:where(&)]:px-[var(--rfr-pane-header-padding-x,0.5rem)] text-[color:var(--rfr-pane-header-fg,hsl(var(--foreground)))]'

/** Leading slot (back control). Never shrinks, so the control stays tappable. */
export const paneHeaderLeadingClass = 'flex flex-none items-center'

/**
 * The title block: avatar + title + subtitle. `min-w-0 flex-1` lets it take the
 * free space and be the part that gives way, so the title truncates instead of
 * pushing the actions off the bar. `interactive` turns it into the title button
 * (44 px minimum target, hover + focus-visible ring, no motion when reduced).
 *
 * At the start of the bar the title stands where the pane's own content starts,
 * whether it is a button or not.
 */
export const paneHeaderTitleBlockVariants = cva({
  base: 'flex min-w-0 flex-1 items-center gap-[var(--rfr-pane-header-avatar-gap,0.75rem)]',
  variants: {
    interactive: {
      true: [
        'min-h-11 rounded-[var(--rfr-pane-header-title-radius,calc(var(--radius)-2px))] px-[var(--rfr-pane-header-padding-x,0.5rem)] text-start',
        'transition-colors duration-[var(--rfr-pane-header-duration,var(--transition-duration,150ms))] motion-reduce:transition-none',
        'hover:bg-[var(--rfr-pane-header-title-bg-hover,hsl(var(--muted)))] active:bg-[var(--rfr-pane-header-title-bg-active,color-mix(in_srgb,hsl(var(--muted)),hsl(var(--foreground))_6%))]',
        'focus-visible:[outline:2px_solid_var(--rfr-pane-header-ring,hsl(var(--ring)))] focus-visible:[outline-offset:-2px]',
      ].join(' '),
      false: 'first:ps-[var(--rfr-pane-header-padding-x,0.5rem)] last:pe-[var(--rfr-pane-header-padding-x,0.5rem)]',
    },
  },
  defaultVariants: {
    interactive: 'false',
  },
})

/**
 * Heading that wraps the title button when the title is tappable (a heading
 * cannot live inside a button). Resets heading typography so the title span
 * inside carries the text styles in both modes.
 */
export const paneHeaderHeadingClass = 'm-0 flex min-w-0 flex-1 text-base font-normal tracking-normal [font-family:inherit]'

/** Avatar slot. Fixed size, never shrinks. */
export const paneHeaderAvatarClass = 'flex flex-none items-center'

/** Column holding title over subtitle; `min-w-0` is what allows truncation. */
export const paneHeaderTextClass = 'flex min-w-0 flex-1 flex-col'

/** Title text — truncates with an ellipsis on one line. */
export const paneHeaderTitleClass =
  'm-0 block truncate text-[length:var(--rfr-pane-header-title-font-size,var(--font-size-sm,0.875rem))] leading-5 tracking-normal text-[color:var(--rfr-pane-header-fg,hsl(var(--foreground)))] [font-family:inherit] [font-weight:var(--rfr-pane-header-title-font-weight,var(--heading-weight,600))]'

/** Subtitle text — secondary, truncates with an ellipsis on one line. */
export const paneHeaderSubtitleClass =
  'm-0 block truncate text-[length:var(--rfr-pane-header-subtitle-font-size,var(--font-size-xs,0.75rem))] leading-4 text-[color:var(--rfr-pane-header-subtitle-fg,hsl(var(--muted-foreground)))]'

/** Visually hidden tap hint, read as part of the title button's description. */
export const paneHeaderHintClass = 'sr-only'

/** Trailing actions. `flex-none` so the actions never shrink or truncate. */
export const paneHeaderActionsClass = 'flex flex-none items-center gap-[var(--rfr-pane-header-actions-gap,0.25rem)]'
