import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property a link preview reads. The dismiss button follows
 * Button and IconButton (`--rfr-button-*`, `--rfr-icon-button-*`).
 */
export const linkPreviewTokens: TokenContract = {
  name: 'link-preview',
  tokens: {
    width: { variable: '--rfr-link-preview-width', fallback: '28rem', description: 'Greatest width' },
    radius: { variable: '--rfr-link-preview-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners' },
    bg: { variable: '--rfr-link-preview-bg', fallback: 'hsl(var(--card))', description: 'Fill' },
    'bg-hover': { variable: '--rfr-link-preview-bg-hover', fallback: 'color-mix(in srgb,hsl(var(--foreground)) 4%,hsl(var(--card)))', description: 'Fill under the pointer' },
    border: { variable: '--rfr-link-preview-border', fallback: 'hsl(var(--border))', description: 'Outline, and the line under a wide image' },
    'border-hover': { variable: '--rfr-link-preview-border-hover', fallback: 'hsl(var(--foreground)/0.25)', description: 'Outline under the pointer' },
    'border-width': { variable: '--rfr-link-preview-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Outline width' },
    shadow: { variable: '--rfr-link-preview-shadow', fallback: 'none', description: 'Shadow; a preview belongs to its message, so it lies flat' },
    'shadow-hover': { variable: '--rfr-link-preview-shadow-hover', fallback: 'none', description: 'Shadow under the pointer' },
    padding: { variable: '--rfr-link-preview-padding', fallback: '1rem', description: 'Room around the text, full' },
    'padding-compact': { variable: '--rfr-link-preview-padding-compact', fallback: '0.75rem', description: 'Room around the image and the text, compact' },
    'media-bg': { variable: '--rfr-link-preview-media-bg', fallback: 'hsl(var(--muted))', description: 'Behind an image that is loading or failed' },
    'media-radius': { variable: '--rfr-link-preview-media-radius', fallback: 'calc(var(--radius) - 2px)', description: 'Corners of the image, compact' },
    'media-width': { variable: '--rfr-link-preview-media-width', fallback: '4rem', description: 'Width of the image, compact' },
    'site-fg': { variable: '--rfr-link-preview-site-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Name and address of the site' },
    'site-font-size': { variable: '--rfr-link-preview-site-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of those' },
    'site-icon-size': { variable: '--rfr-link-preview-site-icon-size', fallback: '1rem', description: 'Icon of the site' },
    'site-icon-radius': { variable: '--rfr-link-preview-site-icon-radius', fallback: 'min(0.25rem,var(--radius))', description: 'Corners of that icon' },
    'title-fg': { variable: '--rfr-link-preview-title-fg', fallback: 'hsl(var(--card-foreground))', description: 'Title' },
    'title-font-size': { variable: '--rfr-link-preview-title-font-size', fallback: 'var(--font-size-base,1rem)', description: 'Text size of the title, full' },
    'title-font-size-compact': { variable: '--rfr-link-preview-title-font-size-compact', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the title, compact' },
    'title-font-weight': { variable: '--rfr-link-preview-title-font-weight', fallback: '600', description: 'Weight of the title' },
    'description-fg': { variable: '--rfr-link-preview-description-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Description' },
    'description-font-size': { variable: '--rfr-link-preview-description-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size of the description' },
    ring: { variable: '--rfr-link-preview-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring' },
    duration: { variable: '--rfr-link-preview-duration', fallback: 'var(--transition-duration,150ms)', description: 'How long the change under the pointer takes' },
  },
}

/**
 * Root wrapper. `relative` anchors the dismiss button, which is a sibling of
 * the link (never inside it) positioned over the card's top-end corner.
 * Override the width cap with `--rfr-link-preview-width`, or an important
 * modifier (`!max-w-lg`): `cn` does not resolve Tailwind conflicts.
 */
export const linkPreviewVariants = cva({
  base: 'relative w-full max-w-[var(--rfr-link-preview-width,28rem)]',
  variants: {
    variant: {
      compact: '',
      full: '',
    },
  },
  defaultVariants: {
    variant: 'full',
  },
})

/**
 * The card itself: one `<a>`. Hover adds an underline to the title as well
 * as the tint, so the affordance is not carried by colour alone.
 */
export const linkPreviewCardVariants = cva({
  base: [
    'group flex overflow-hidden no-underline rounded-[var(--rfr-link-preview-radius,var(--card-radius,var(--radius)))]',
    'border-solid border-[length:var(--rfr-link-preview-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-link-preview-border,hsl(var(--border)))]',
    'bg-[var(--rfr-link-preview-bg,hsl(var(--card)))] [box-shadow:var(--rfr-link-preview-shadow,none)]',
    'hover:border-[color:var(--rfr-link-preview-border-hover,hsl(var(--foreground)/0.25))] hover:bg-[var(--rfr-link-preview-bg-hover,color-mix(in_srgb,hsl(var(--foreground))_4%,hsl(var(--card))))] hover:[box-shadow:var(--rfr-link-preview-shadow-hover,none)]',
    'transition-[background-color,border-color,box-shadow] duration-[var(--rfr-link-preview-duration,var(--transition-duration,150ms))] motion-reduce:transition-none',
    'focus-visible:[outline:2px_solid_var(--rfr-link-preview-ring,hsl(var(--ring)))] focus-visible:[outline-offset:2px]',
  ].join(' '),
  variants: {
    variant: {
      compact: 'flex-row items-start',
      full: 'flex-col',
    },
  },
  defaultVariants: {
    variant: 'full',
  },
})

/**
 * The fixed aspect box the image loads into. The adapter sets
 * `aspect-ratio` inline, so the box has its final size before the lazy image
 * arrives. Its fill shows while loading and if the image fails.
 */
export const linkPreviewMediaVariants = cva({
  base: 'relative shrink-0 overflow-hidden bg-[var(--rfr-link-preview-media-bg,hsl(var(--muted)))]',
  variants: {
    variant: {
      compact:
        'my-[var(--rfr-link-preview-padding-compact,0.75rem)] ms-[var(--rfr-link-preview-padding-compact,0.75rem)] w-[var(--rfr-link-preview-media-width,4rem)] rounded-[var(--rfr-link-preview-media-radius,calc(var(--radius)_-_2px))]',
      full: 'w-full border-solid border-b-[length:var(--rfr-link-preview-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-link-preview-border,hsl(var(--border)))]',
    },
  },
  defaultVariants: {
    variant: 'full',
  },
})

/** The image fills (and is cropped to) its aspect box. */
export const linkPreviewImageClass = 'absolute inset-0 h-full w-full object-cover'

/**
 * Text column. Padding lives only in the compound variants so the
 * dismiss-space end padding never fights a base `p-*` utility.
 */
export const linkPreviewBodyVariants = cva({
  base: 'flex min-w-0 flex-1 flex-col gap-1',
  variants: {
    variant: {
      compact: '',
      full: '',
    },
    reserveDismissSpace: {
      true: '',
      false: '',
    },
  },
  compoundVariants: [
    { variant: 'compact', reserveDismissSpace: 'false', class: 'p-[var(--rfr-link-preview-padding-compact,0.75rem)]' },
    { variant: 'compact', reserveDismissSpace: 'true', class: 'py-[var(--rfr-link-preview-padding-compact,0.75rem)] ps-[var(--rfr-link-preview-padding-compact,0.75rem)] pe-12' },
    { variant: 'full', reserveDismissSpace: 'false', class: 'p-[var(--rfr-link-preview-padding,1rem)]' },
    { variant: 'full', reserveDismissSpace: 'true', class: 'py-[var(--rfr-link-preview-padding,1rem)] ps-[var(--rfr-link-preview-padding,1rem)] pe-12' },
  ],
  defaultVariants: {
    variant: 'full',
    reserveDismissSpace: 'false',
  },
})

/** Site icon + site name (+ host) row. */
export const linkPreviewSiteClass =
  'flex min-w-0 items-center gap-1.5 text-[length:var(--rfr-link-preview-site-font-size,var(--font-size-xs,0.75rem))] leading-4 text-[color:var(--rfr-link-preview-site-fg,hsl(var(--muted-foreground)))]'

/** The site icon is decorative and sized in rem so it follows the text. */
export const linkPreviewSiteIconClass =
  'size-[var(--rfr-link-preview-site-icon-size,1rem)] shrink-0 rounded-[var(--rfr-link-preview-site-icon-radius,min(0.25rem,var(--radius)))] object-contain'

/** Site name / host text; truncates rather than wrapping the row. */
export const linkPreviewSiteTextClass = 'truncate'

/** Dot between the site name and the host. Decorative. */
export const linkPreviewSeparatorClass = 'shrink-0'

export const linkPreviewTitleVariants = cva({
  base: 'break-words text-[color:var(--rfr-link-preview-title-fg,hsl(var(--card-foreground)))] [font-weight:var(--rfr-link-preview-title-font-weight,600)] underline-offset-2 group-hover:underline',
  variants: {
    variant: {
      compact: 'line-clamp-1 text-[length:var(--rfr-link-preview-title-font-size-compact,var(--font-size-sm,0.875rem))] leading-snug',
      full: 'line-clamp-2 text-[length:var(--rfr-link-preview-title-font-size,var(--font-size-base,1rem))] leading-snug',
    },
  },
  defaultVariants: {
    variant: 'full',
  },
})

export const linkPreviewDescriptionVariants = cva({
  base: 'break-words text-[length:var(--rfr-link-preview-description-font-size,var(--font-size-sm,0.875rem))] leading-snug text-[color:var(--rfr-link-preview-description-fg,hsl(var(--muted-foreground)))]',
  variants: {
    variant: {
      compact: 'line-clamp-1',
      full: 'line-clamp-3',
    },
  },
  defaultVariants: {
    variant: 'full',
  },
})

/**
 * Dismiss button position: over the card's top-end corner, above the link.
 * Important, because the button's own `relative` would win and put it below
 * the card.
 */
export const linkPreviewDismissClass = '!absolute end-2 top-2 z-10'
