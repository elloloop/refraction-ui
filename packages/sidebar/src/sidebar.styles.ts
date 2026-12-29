import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property a sidebar reads. A brand sets any of them; each falls back to the theme's tokens.
 * The `nav-` ones are those of every navigation entry, with the colours of the sidebar behind them: see
 * "Navigation" in the quality guide.
 */
export const sidebarTokens: TokenContract = {
  name: 'sidebar',
  tokens: {
    'nav-fg': { variable: '--rfr-nav-fg', fallback: 'hsl(var(--sidebar-foreground,var(--foreground))/0.7)', description: 'Text and icon at rest' },
    'nav-fg-hover': { variable: '--rfr-nav-fg-hover', fallback: 'hsl(var(--sidebar-foreground,var(--foreground)))', description: 'Text and icon under the pointer' },
    'nav-fg-current': { variable: '--rfr-nav-fg-current', fallback: 'hsl(var(--sidebar-accent-foreground,var(--accent-foreground)))', description: 'Text and icon of the current entry' },
    'nav-bg-hover': { variable: '--rfr-nav-bg-hover', fallback: 'hsl(var(--sidebar-foreground,var(--foreground))/0.05)', description: 'Fill under the pointer' },
    'nav-bg-active': { variable: '--rfr-nav-bg-active', fallback: 'hsl(var(--sidebar-foreground,var(--foreground))/0.1)', description: 'Fill while pressed' },
    'nav-bg-current': { variable: '--rfr-nav-bg-current', fallback: 'hsl(var(--sidebar-accent,var(--accent)))', description: 'Fill of the current entry' },
    'nav-ring': { variable: '--rfr-nav-ring', fallback: 'hsl(var(--sidebar-ring,var(--ring)))', description: 'Focus ring' },
    'nav-ring-width': { variable: '--rfr-nav-ring-width', fallback: '2px', description: 'Width of the focus ring' },
    'nav-radius': { variable: '--rfr-nav-radius', fallback: 'calc(var(--radius)-2px)', description: 'Corners' },
    'nav-font-size': { variable: '--rfr-nav-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size' },
    'nav-font-weight': { variable: '--rfr-nav-font-weight', fallback: '500', description: 'Text weight, as a number' },
    'nav-font-weight-current': { variable: '--rfr-nav-font-weight-current', fallback: '600', description: 'Text weight of the current entry' },
    'nav-icon-size': { variable: '--rfr-nav-icon-size', fallback: '1.25rem', description: 'Size of an icon, in every navigation' },
    'nav-duration': { variable: '--rfr-nav-duration', fallback: 'var(--transition-duration,150ms)', description: 'Time a change of colour takes' },
    bg: { variable: '--rfr-sidebar-bg', fallback: 'hsl(var(--sidebar-background,var(--background)))', description: 'Fill' },
    border: { variable: '--rfr-sidebar-border', fallback: 'hsl(var(--sidebar-border,var(--border)))', description: 'Line between sidebar and page' },
    'border-width': { variable: '--rfr-sidebar-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of that line' },
    width: { variable: '--rfr-sidebar-width', fallback: '16rem', description: 'Width' },
    'width-collapsed': { variable: '--rfr-sidebar-width-collapsed', fallback: '4rem', description: 'Width with icons only' },
    padding: { variable: '--rfr-sidebar-padding', fallback: '0.75rem', description: 'Room around the entries' },
    'section-gap': { variable: '--rfr-sidebar-section-gap', fallback: '1.5rem', description: 'Room between sections' },
    'heading-fg': { variable: '--rfr-sidebar-heading-fg', fallback: 'hsl(var(--sidebar-foreground,var(--foreground))/0.7)', description: 'Title of a section' },
    'heading-font-size': { variable: '--rfr-sidebar-heading-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size of that title' },
    'heading-font-weight': { variable: '--rfr-sidebar-heading-font-weight', fallback: '600', description: 'Weight of that title' },
    'item-height': { variable: '--rfr-sidebar-item-height', fallback: '2.25rem', description: 'Least height of an entry; a finger gets 2.75rem or more' },
    'item-padding-x': { variable: '--rfr-sidebar-item-padding-x', fallback: '0.75rem', description: 'Room left and right in an entry; the titles start at the same line' },
    'item-gap': { variable: '--rfr-sidebar-item-gap', fallback: '0.75rem', description: 'Room between icon and label' },
    'list-gap': { variable: '--rfr-sidebar-list-gap', fallback: '0.125rem', description: 'Room between entries' },
    'icon-size': { variable: '--rfr-sidebar-icon-size', fallback: 'var(--rfr-nav-icon-size,1.25rem)', description: 'Size of the icon' },
  },
}

/**
 * `[:where(&)]:` gives a class no specificity, so a consumer's `w-72`, `bg-card` or `border-0` wins.
 * A narrow window has no room beside the page, so the sidebar hides there, but not in the drawer of an
 * app shell or in a sheet or dialog, which are opened to show it.
 */
export const sidebarVariants = cva({
  base: [
    'hidden md:flex [[data-shell-sidebar]_&]:flex [[data-rfr-shell-sidebar]_&]:flex [[role=dialog]_&]:flex shrink-0 flex-col overflow-y-auto overflow-x-hidden border-solid',
    'transition-[width] duration-[var(--transition-duration,150ms)] motion-reduce:transition-none',
    '[:where(&)]:border-e-[length:var(--rfr-sidebar-border-width,max(1px,var(--border-width,1px)))] [:where(&)]:border-[color:var(--rfr-sidebar-border,hsl(var(--sidebar-border,var(--border))))]',
    '[:where(&)]:bg-[var(--rfr-sidebar-bg,hsl(var(--sidebar-background,var(--background))))]',
  ].join(' '),
  variants: {
    collapsed: {
      true: '[:where(&)]:w-[var(--rfr-sidebar-width-collapsed,4rem)]',
      false: '[:where(&)]:w-[var(--rfr-sidebar-width,16rem)]',
    },
  },
  defaultVariants: {
    collapsed: 'false',
  },
})

/** Around the sections. */
export const sidebarBodyClass =
  'flex flex-col gap-[var(--rfr-sidebar-section-gap,1.5rem)] p-[var(--rfr-sidebar-padding,0.75rem)]'

/** Title of a section, on the same line as the labels or icons below it. */
export const sidebarHeadingClass =
  'mb-1 px-[var(--rfr-sidebar-item-padding-x,0.75rem)] py-1 text-[length:var(--rfr-sidebar-heading-font-size,var(--font-size-xs,0.75rem))] leading-4 [font-weight:var(--rfr-sidebar-heading-font-weight,600)] uppercase tracking-[0.05em] text-[color:var(--rfr-sidebar-heading-fg,hsl(var(--sidebar-foreground,var(--foreground))/0.7))]'

export const sidebarListClass =
  'm-0 flex list-none flex-col gap-[var(--rfr-sidebar-list-gap,0.125rem)] p-0'

export const sidebarItemVariants = cva({
  base: [
    'flex min-h-[var(--rfr-sidebar-item-height,2.25rem)] items-center rounded-[var(--rfr-nav-radius,calc(var(--radius)-2px))] text-[length:var(--rfr-nav-font-size,var(--font-size-sm,0.875rem))] leading-5 no-underline [@media(pointer:coarse)]:min-h-[max(2.75rem,var(--rfr-sidebar-item-height,2.25rem))]',
    'transition-[color,background-color] duration-[var(--rfr-nav-duration,var(--transition-duration,150ms))] motion-reduce:transition-none',
    'focus-visible:[outline:var(--rfr-nav-ring-width,2px)_solid_var(--rfr-nav-ring,hsl(var(--sidebar-ring,var(--ring))))] focus-visible:[outline-offset:calc(var(--rfr-nav-ring-width,2px)*-1)]',
  ].join(' '),
  variants: {
    active: {
      true: 'bg-[var(--rfr-nav-bg-current,hsl(var(--sidebar-accent,var(--accent))))] text-[color:var(--rfr-nav-fg-current,hsl(var(--sidebar-accent-foreground,var(--accent-foreground))))] [font-weight:var(--rfr-nav-font-weight-current,600)]',
      // The page is one of its children, which has the fill.
      within:
        'text-[color:var(--rfr-nav-fg-hover,hsl(var(--sidebar-foreground,var(--foreground))))] [font-weight:var(--rfr-nav-font-weight-current,600)] hover:bg-[var(--rfr-nav-bg-hover,hsl(var(--sidebar-foreground,var(--foreground))/0.05))] active:bg-[var(--rfr-nav-bg-active,hsl(var(--sidebar-foreground,var(--foreground))/0.1))]',
      false:
        'text-[color:var(--rfr-nav-fg,hsl(var(--sidebar-foreground,var(--foreground))/0.7))] [font-weight:var(--rfr-nav-font-weight,500)] hover:bg-[var(--rfr-nav-bg-hover,hsl(var(--sidebar-foreground,var(--foreground))/0.05))] hover:text-[color:var(--rfr-nav-fg-hover,hsl(var(--sidebar-foreground,var(--foreground))))] active:bg-[var(--rfr-nav-bg-active,hsl(var(--sidebar-foreground,var(--foreground))/0.1))]',
    },
    // Icons only: the icon stands in the middle of its fill.
    collapsed: {
      true: 'justify-center px-0 py-2',
      false: 'gap-[var(--rfr-sidebar-item-gap,0.75rem)] px-[var(--rfr-sidebar-item-padding-x,0.75rem)] py-1.5',
    },
  },
  defaultVariants: {
    active: 'false',
    collapsed: 'false',
  },
})

/** Around an entry, for its tooltip: the box beside which it shows while collapsed, and none otherwise. */
export const sidebarTooltipTriggerVariants = cva({
  variants: {
    collapsed: {
      true: 'flex [&>*]:flex-1',
      false: 'contents',
    },
  },
  defaultVariants: {
    collapsed: 'false',
  },
})

/** A box of one size for every icon, so the labels start on one line. */
export const sidebarIconClass =
  'inline-flex size-[var(--rfr-sidebar-icon-size,var(--rfr-nav-icon-size,1.25rem))] shrink-0 items-center justify-center leading-none [&>svg]:size-full'

export const sidebarLabelClass = 'min-w-0 flex-1 break-words text-start'

/** Around an entry with children and the button that shows them, which lies on the end of its fill. */
export const sidebarItemRowClass = 'relative'

/** Added to that entry: its words end before the button. */
export const sidebarParentItemClass =
  'pe-[var(--rfr-sidebar-item-height,2.25rem)] [@media(pointer:coarse)]:pe-[max(2.75rem,var(--rfr-sidebar-item-height,2.25rem))]'

/** The button that shows and hides the children of an entry. */
export const sidebarToggleVariants = cva({
  base: [
    'absolute inset-y-0 end-0 inline-flex w-[var(--rfr-sidebar-item-height,2.25rem)] cursor-pointer items-center justify-center rounded-[var(--rfr-nav-radius,calc(var(--radius)-2px))] [@media(pointer:coarse)]:w-[max(2.75rem,var(--rfr-sidebar-item-height,2.25rem))]',
    'transition-[color,background-color] duration-[var(--rfr-nav-duration,var(--transition-duration,150ms))] motion-reduce:transition-none',
    'focus-visible:[outline:var(--rfr-nav-ring-width,2px)_solid_var(--rfr-nav-ring,hsl(var(--sidebar-ring,var(--ring))))] focus-visible:[outline-offset:calc(var(--rfr-nav-ring-width,2px)*-1)]',
  ].join(' '),
  variants: {
    // On the fill of the current entry it takes the colour of the words there.
    active: {
      true: 'text-[color:var(--rfr-nav-fg-current,hsl(var(--sidebar-accent-foreground,var(--accent-foreground))))]',
      false:
        'text-[color:var(--rfr-nav-fg,hsl(var(--sidebar-foreground,var(--foreground))/0.7))] hover:bg-[var(--rfr-nav-bg-hover,hsl(var(--sidebar-foreground,var(--foreground))/0.05))] hover:text-[color:var(--rfr-nav-fg-hover,hsl(var(--sidebar-foreground,var(--foreground))))]',
    },
  },
  defaultVariants: {
    active: 'false',
  },
})

/** The chevron in that button; it points up while the children show. */
export const sidebarToggleIconClass =
  'size-4 transition-transform duration-[var(--rfr-nav-duration,var(--transition-duration,150ms))] motion-reduce:transition-none [[aria-expanded=true]>&]:rotate-180'

/** The children of an entry, along a line from the middle of its icon. Their words start where its words do. */
export const sidebarSublistClass =
  'm-0 ms-[calc(var(--rfr-sidebar-item-padding-x,0.75rem)+var(--rfr-sidebar-icon-size,var(--rfr-nav-icon-size,1.25rem))/2)] mt-[var(--rfr-sidebar-list-gap,0.125rem)] list-none border-solid border-s-[length:var(--rfr-sidebar-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-sidebar-border,hsl(var(--sidebar-border,var(--border))))] p-0 ps-[calc(var(--rfr-sidebar-icon-size,var(--rfr-nav-icon-size,1.25rem))/2-1px)] [&:not([hidden])]:flex flex-col gap-[var(--rfr-sidebar-list-gap,0.125rem)]'

/** What stands for an entry without an icon while the sidebar shows icons only: its first letter. */
export function getSidebarInitial(label: string): string {
  return Array.from(label.trim())[0]?.toUpperCase() ?? ''
}
