import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property the editor tabs read. A brand sets any of them; each falls back to the theme's tokens. */
export const editorTabsTokens: TokenContract = {
  name: 'editor-tabs',
  tokens: {
    bg: { variable: '--rfr-editor-tabs-bg', fallback: 'hsl(var(--muted))', description: 'The bar' },
    height: { variable: '--rfr-editor-tabs-height', fallback: '2.25rem', description: 'Height of the bar' },
    border: { variable: '--rfr-editor-tabs-border', fallback: 'hsl(var(--border))', description: 'Line under the bar and at the sides of the open tab' },
    'border-width': { variable: '--rfr-editor-tabs-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of those lines' },
    ring: { variable: '--rfr-editor-tabs-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring' },
    duration: { variable: '--rfr-editor-tabs-duration', fallback: 'var(--transition-duration,150ms)', description: 'Time a change of colour takes' },
    'tab-bg-hover': { variable: '--rfr-editor-tabs-tab-bg-hover', fallback: 'hsl(var(--background)/0.5)', description: 'Fill of a tab under the pointer' },
    'tab-bg-active': { variable: '--rfr-editor-tabs-tab-bg-active', fallback: 'hsl(var(--background))', description: 'Fill of the open tab. The same as the editor below it, so the two read as one' },
    'tab-fg': { variable: '--rfr-editor-tabs-tab-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Name and icon of a tab' },
    'tab-fg-hover': { variable: '--rfr-editor-tabs-tab-fg-hover', fallback: 'hsl(var(--foreground))', description: 'Name and icon of a tab under the pointer' },
    'tab-fg-active': { variable: '--rfr-editor-tabs-tab-fg-active', fallback: 'hsl(var(--foreground))', description: 'Name and icon of the open tab' },
    'tab-line-active': { variable: '--rfr-editor-tabs-tab-line-active', fallback: 'hsl(var(--primary))', description: 'Line along the top of the open tab' },
    'tab-line-width': { variable: '--rfr-editor-tabs-tab-line-width', fallback: '2px', description: 'Width of that line. A negative one draws it along the bottom' },
    'tab-radius': { variable: '--rfr-editor-tabs-tab-radius', fallback: '0px', description: 'Top corners of a tab' },
    'tab-padding-x': { variable: '--rfr-editor-tabs-tab-padding-x', fallback: '0.75rem', description: 'Room at the start and end of a tab' },
    'tab-gap': { variable: '--rfr-editor-tabs-tab-gap', fallback: '0.5rem', description: 'Room between icon, name and dot' },
    'tab-font-size': { variable: '--rfr-editor-tabs-tab-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size' },
    'tab-font-weight': { variable: '--rfr-editor-tabs-tab-font-weight', fallback: '500', description: 'Weight of the name' },
    'icon-size': { variable: '--rfr-editor-tabs-icon-size', fallback: '1rem', description: 'Size of the icon' },
    'dot-bg': { variable: '--rfr-editor-tabs-dot-bg', fallback: 'hsl(var(--warning))', description: 'Dot of a file with unsaved changes' },
    'dot-size': { variable: '--rfr-editor-tabs-dot-size', fallback: '0.5rem', description: 'Size of the dot' },
    'close-size': { variable: '--rfr-editor-tabs-close-size', fallback: '1.25rem', description: 'Size of the close button' },
    'close-radius': { variable: '--rfr-editor-tabs-close-radius', fallback: 'min(0.25rem,var(--radius))', description: 'Corners of the close button' },
    'close-bg-hover': { variable: '--rfr-editor-tabs-close-bg-hover', fallback: 'hsl(var(--foreground)/0.1)', description: 'Fill of the close button under the pointer' },
  },
}

/** The bar (`role="tablist"`). Where the tabs do not fit it scrolls. */
export const editorTabsVariants = cva({
  base: 'flex h-[var(--rfr-editor-tabs-height,2.25rem)] w-full min-w-0 items-stretch overflow-x-auto overflow-y-hidden bg-[var(--rfr-editor-tabs-bg,hsl(var(--muted)))] [box-shadow:inset_0_calc(-1*var(--rfr-editor-tabs-border-width,max(1px,var(--border-width,1px))))_var(--rfr-editor-tabs-border,hsl(var(--border)))] [scrollbar-width:none]',
  variants: {},
  defaultVariants: {},
})

/**
 * What holds one tab and its close button: a button cannot stand inside another
 * one. It takes `data-state`, `data-dirty` and `data-closable`. The open tab
 * covers the line under the bar, the others leave it visible.
 */
export const editorTabFrameClass =
  'group/tab relative flex shrink-0 rounded-t-[var(--rfr-editor-tabs-tab-radius,0px)] border-[length:var(--rfr-editor-tabs-border-width,max(1px,var(--border-width,1px)))] border-t-0 border-solid border-transparent transition-colors duration-[var(--rfr-editor-tabs-duration,var(--transition-duration,150ms))] motion-reduce:transition-none data-[state=inactive]:bg-clip-padding data-[state=inactive]:hover:bg-[var(--rfr-editor-tabs-tab-bg-hover,hsl(var(--background)/0.5))] data-[state=active]:border-x-[color:var(--rfr-editor-tabs-border,hsl(var(--border)))] data-[state=active]:first:border-s-transparent data-[state=active]:bg-[var(--rfr-editor-tabs-tab-bg-active,hsl(var(--background)))] data-[state=active]:[box-shadow:inset_0_var(--rfr-editor-tabs-tab-line-width,2px)_var(--rfr-editor-tabs-tab-line-active,hsl(var(--primary)))]'

/** A tab (`role="tab"`). */
export const editorTabVariants = cva({
  base: 'flex cursor-pointer select-none items-center gap-[var(--rfr-editor-tabs-tab-gap,0.5rem)] whitespace-nowrap rounded-t-[var(--rfr-editor-tabs-tab-radius,0px)] px-[var(--rfr-editor-tabs-tab-padding-x,0.75rem)] text-[length:var(--rfr-editor-tabs-tab-font-size,var(--font-size-sm,0.875rem))] [font-weight:var(--rfr-editor-tabs-tab-font-weight,500)] transition-colors duration-[var(--rfr-editor-tabs-duration,var(--transition-duration,150ms))] motion-reduce:transition-none focus-visible:[outline:2px_solid_var(--rfr-editor-tabs-ring,hsl(var(--ring)))] focus-visible:[outline-offset:-2px] group-data-[closable=true]/tab:pe-[calc(var(--rfr-editor-tabs-close-size,1.25rem)_+_0.75rem)]',
  variants: {
    state: {
      active: 'text-[color:var(--rfr-editor-tabs-tab-fg-active,hsl(var(--foreground)))]',
      inactive: 'text-[color:var(--rfr-editor-tabs-tab-fg,hsl(var(--muted-foreground)))] group-hover/tab:text-[color:var(--rfr-editor-tabs-tab-fg-hover,hsl(var(--foreground)))]',
    },
  },
  defaultVariants: {
    state: 'inactive',
  },
})

/**
 * The dot of a tab with unsaved changes. It stands where the close button is
 * and gives way to it under the pointer. Touch has no hover, so there both show.
 */
export const editorTabDirtyDotClass =
  'size-[var(--rfr-editor-tabs-dot-size,0.5rem)] shrink-0 rounded-full bg-[var(--rfr-editor-tabs-dot-bg,hsl(var(--warning)))] transition-opacity duration-[var(--rfr-editor-tabs-duration,var(--transition-duration,150ms))] motion-reduce:transition-none [@media(hover:hover)]:group-data-[closable=true]/tab:absolute [@media(hover:hover)]:group-data-[closable=true]/tab:end-[calc(0.375rem_+_(var(--rfr-editor-tabs-close-size,1.25rem)_-_var(--rfr-editor-tabs-dot-size,0.5rem))_/_2)] [@media(hover:hover)]:group-data-[closable=true]/tab:group-hover/tab:opacity-0'

/** The close button of a tab. Its target reaches past what is drawn. */
export const editorTabCloseButtonClass =
  "absolute end-1.5 top-1/2 inline-flex size-[var(--rfr-editor-tabs-close-size,1.25rem)] -translate-y-1/2 cursor-pointer items-center justify-center rounded-[var(--rfr-editor-tabs-close-radius,min(0.25rem,var(--radius)))] text-[color:var(--rfr-editor-tabs-tab-fg,hsl(var(--muted-foreground)))] transition-[color,background-color,opacity] duration-[var(--rfr-editor-tabs-duration,var(--transition-duration,150ms))] after:absolute after:-inset-1 after:content-[''] hover:bg-[var(--rfr-editor-tabs-close-bg-hover,hsl(var(--foreground)/0.1))] hover:text-[color:var(--rfr-editor-tabs-tab-fg-hover,hsl(var(--foreground)))] focus-visible:opacity-100 focus-visible:[outline:2px_solid_var(--rfr-editor-tabs-ring,hsl(var(--ring)))] motion-reduce:transition-none [@media(hover:hover)]:opacity-0 [@media(hover:hover)]:group-hover/tab:opacity-100 [@media(hover:hover)]:group-data-[state=active]/tab:group-data-[dirty=false]/tab:opacity-100"

/** The box of the icon before the name: always the same size, whatever is in it. */
export const editorTabIconClass =
  'inline-flex size-[var(--rfr-editor-tabs-icon-size,1rem)] shrink-0 items-center justify-center leading-none [&_svg]:size-full'
