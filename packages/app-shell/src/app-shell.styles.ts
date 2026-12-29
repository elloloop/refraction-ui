import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property the app, page and auth shells read. A brand sets any of
 * them; each falls back to the theme's tokens. Sizes a shell takes as a prop
 * (sidebar width, header height, page width) stay props.
 */
export const appShellTokens: TokenContract = {
  name: 'app-shell',
  tokens: {
    bg: { variable: '--rfr-app-shell-bg', fallback: 'transparent', description: 'Fill of the whole shell; without one the page behind it shows' },
    'sidebar-bg': { variable: '--rfr-app-shell-sidebar-bg', fallback: 'hsl(var(--sidebar-background,var(--background)))', description: 'Fill of the sidebar' },
    'sidebar-fg': { variable: '--rfr-app-shell-sidebar-fg', fallback: 'hsl(var(--sidebar-foreground,var(--foreground)))', description: 'Text of the sidebar' },
    'sidebar-border': { variable: '--rfr-app-shell-sidebar-border', fallback: 'hsl(var(--sidebar-border,var(--border)))', description: 'Line between sidebar and page' },
    'drawer-bg': { variable: '--rfr-app-shell-drawer-bg', fallback: 'var(--rfr-app-shell-sidebar-bg,hsl(var(--sidebar-background,var(--background))))', description: 'Fill of the sidebar while it lies over the page' },
    'drawer-shadow': { variable: '--rfr-app-shell-drawer-shadow', fallback: 'var(--shadow-lg,0_8px_12px_rgb(0_0_0/0.04),0_12px_32px_rgb(0_0_0/0.02))', description: 'Shadow of the sidebar while it lies over the page' },
    'overlay-bg': { variable: '--rfr-app-shell-overlay-bg', fallback: 'hsl(var(--overlay,var(--neutral-foreground,var(--foreground)))/var(--overlay-opacity,0.5))', description: 'Shade over the page behind the open sidebar' },
    'header-bg': { variable: '--rfr-app-shell-header-bg', fallback: 'hsl(var(--background))', description: 'Fill of the header' },
    'header-border': { variable: '--rfr-app-shell-header-border', fallback: 'hsl(var(--border))', description: 'Line below the header' },
    'header-padding-x': { variable: '--rfr-app-shell-header-padding-x', fallback: '1rem', description: 'Room left and right in the header' },
    'mobile-nav-bg': { variable: '--rfr-app-shell-mobile-nav-bg', fallback: 'hsl(var(--background))', description: 'Fill of the bar at the bottom of a phone' },
    'mobile-nav-border': { variable: '--rfr-app-shell-mobile-nav-border', fallback: 'hsl(var(--border))', description: 'Line above that bar' },
    'mobile-nav-height': { variable: '--rfr-app-shell-mobile-nav-height', fallback: '3.5rem', description: 'Height of that bar; the page ends above it' },
    'border-width': { variable: '--rfr-app-shell-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of every line of a shell' },
    'content-padding-y': { variable: '--rfr-app-shell-content-padding-y', fallback: '1.5rem', description: 'Room above and below the content' },
    gutter: { variable: '--rfr-app-shell-gutter', fallback: '1rem', description: 'Room left and right of the content, on a phone' },
    'gutter-sm': { variable: '--rfr-app-shell-gutter-sm', fallback: '1.5rem', description: 'The same from 640px' },
    'gutter-lg': { variable: '--rfr-app-shell-gutter-lg', fallback: '2rem', description: 'The same from 1024px' },
    'toggle-fg': { variable: '--rfr-app-shell-toggle-fg', fallback: 'hsl(var(--foreground))', description: 'Icon of the button that opens the sidebar' },
    'toggle-bg-hover': { variable: '--rfr-app-shell-toggle-bg-hover', fallback: 'hsl(var(--muted))', description: 'Fill of that button under the pointer' },
    'toggle-bg-active': { variable: '--rfr-app-shell-toggle-bg-active', fallback: 'color-mix(in srgb,hsl(var(--muted)),hsl(var(--foreground)) 6%)', description: 'Fill of that button while pressed' },
    'toggle-radius': { variable: '--rfr-app-shell-toggle-radius', fallback: 'var(--button-radius,calc(var(--radius)-2px))', description: 'Corners of that button' },
    ring: { variable: '--rfr-app-shell-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring of that button' },
    duration: { variable: '--rfr-app-shell-duration', fallback: 'var(--transition-duration,150ms)', description: 'Time the sidebar and a change of colour take' },
    'page-nav-bg': { variable: '--rfr-app-shell-page-nav-bg', fallback: 'hsl(var(--background))', description: 'Fill of the bar on top of a page' },
    'page-nav-border': { variable: '--rfr-app-shell-page-nav-border', fallback: 'hsl(var(--border))', description: 'Line below that bar' },
    'section-padding-y': { variable: '--rfr-app-shell-section-padding-y', fallback: '3rem', description: 'Room above and below a section of a page, and in its footer' },
    'section-muted-bg': { variable: '--rfr-app-shell-section-muted-bg', fallback: 'hsl(var(--muted))', description: 'Fill of a muted section' },
    'section-primary-bg': { variable: '--rfr-app-shell-section-primary-bg', fallback: 'hsl(var(--primary))', description: 'Fill of a primary section' },
    'section-primary-fg': { variable: '--rfr-app-shell-section-primary-fg', fallback: 'hsl(var(--primary-foreground))', description: 'Text of a primary section' },
    'footer-bg': { variable: '--rfr-app-shell-footer-bg', fallback: 'hsl(var(--muted))', description: 'Fill of the footer' },
    'footer-border': { variable: '--rfr-app-shell-footer-border', fallback: 'hsl(var(--border))', description: 'Line above the footer' },
    'footer-gap': { variable: '--rfr-app-shell-footer-gap', fallback: '2rem', description: 'Room between the columns of the footer' },
    'auth-bg': { variable: '--rfr-app-shell-auth-bg', fallback: 'hsl(var(--muted))', description: 'Fill behind the card of an auth page' },
    'auth-card-bg': { variable: '--rfr-app-shell-auth-card-bg', fallback: 'hsl(var(--card))', description: 'Fill of that card' },
    'auth-card-fg': { variable: '--rfr-app-shell-auth-card-fg', fallback: 'hsl(var(--card-foreground))', description: 'Text of that card' },
    'auth-card-border': { variable: '--rfr-app-shell-auth-card-border', fallback: 'hsl(var(--border))', description: 'Outline of that card' },
    'auth-card-radius': { variable: '--rfr-app-shell-auth-card-radius', fallback: 'var(--card-radius,var(--radius))', description: 'Corners of that card' },
    'auth-card-padding': { variable: '--rfr-app-shell-auth-card-padding', fallback: 'var(--card-padding,1.5rem)', description: 'Room inside that card' },
    'auth-card-shadow': { variable: '--rfr-app-shell-auth-card-shadow', fallback: 'var(--card-shadow,var(--shadow-sm))', description: 'Shadow of that card' },
  },
}

/*
 * `[:where(&)]:` gives a class no specificity, so what a consumer most often
 * changes on a shell (width, height, padding, fill, line) wins with a plain
 * `w-72`, `h-full`, `p-0` or `border-0`, whatever the order in the stylesheet.
 */

const gutters =
  '[:where(&)]:px-[var(--rfr-app-shell-gutter,1rem)] sm:[:where(&)]:px-[var(--rfr-app-shell-gutter-sm,1.5rem)] lg:[:where(&)]:px-[var(--rfr-app-shell-gutter-lg,2rem)]'

/** The whole shell: what stands in it is side by side, or one below the other if it holds a body. */
export const appShellStyles = [
  'relative flex w-full overflow-hidden [:where(&)]:h-screen [:where(&)]:bg-[var(--rfr-app-shell-bg,transparent)]',
  'has-[>[data-shell-body]]:flex-col has-[>[data-rfr-shell-body]]:flex-col',
].join(' ')

/**
 * What stands side by side below a header: the sidebars and the page. In a
 * shell, the header then reaches over the sidebar; in the main column, over the
 * second sidebar only.
 */
export const appShellBodyStyles = 'flex min-h-0 w-full flex-1'

/**
 * For the app shell on a phone: while its mobile nav is on screen, the content
 * ends above that bar and not behind it, or the footer does if there is one. A
 * BottomNav in there has the height of its own tokens.
 */
export const appShellMobileNavInsetStyles = [
  'has-[[data-shell-footer]]:[--shell-content-inset:0px] has-[[data-rfr-shell-footer]]:[--shell-content-inset:0px]',
  'has-[[data-shell-mobile-nav]]:[--shell-bottom-inset:calc(var(--rfr-app-shell-mobile-nav-height,3.5rem)+env(safe-area-inset-bottom,0px))]',
  'has-[[data-rfr-shell-mobile-nav]:not([style*=none])]:[--shell-bottom-inset:calc(var(--rfr-app-shell-mobile-nav-height,3.5rem)+env(safe-area-inset-bottom,0px))]',
  'has-[[data-shell-mobile-nav]>[data-slot=bottom-nav]]:[--shell-bottom-inset:calc(var(--rfr-bottom-nav-tab-height,3.25rem)+2*var(--rfr-bottom-nav-padding,0.375rem)+var(--rfr-bottom-nav-border-width,max(1px,var(--border-width,1px)))+env(safe-area-inset-bottom,0px))]',
  'has-[[data-rfr-shell-mobile-nav]:not([style*=none])>[data-slot=bottom-nav]]:[--shell-bottom-inset:calc(var(--rfr-bottom-nav-tab-height,3.25rem)+2*var(--rfr-bottom-nav-padding,0.375rem)+var(--rfr-bottom-nav-border-width,max(1px,var(--border-width,1px)))+env(safe-area-inset-bottom,0px))]',
].join(' ')

/**
 * The sidebar: a column beside the page, or on a phone a drawer over it. "left"
 * is the side a line starts on, so in right-to-left text it is on the right.
 */
export const appShellSidebarVariants = cva({
  base: [
    'flex h-full shrink-0 flex-col overflow-y-auto overflow-x-hidden overscroll-contain border-solid outline-none',
    // A Sidebar in here has a line of its own.
    'has-[>[data-slot=sidebar]]:border-0',
    '[:where(&)]:bg-[var(--shell-drawer-bg,var(--rfr-app-shell-sidebar-bg,hsl(var(--sidebar-background,var(--background)))))] data-[drawer]:[--shell-drawer-bg:var(--rfr-app-shell-drawer-bg,var(--rfr-app-shell-sidebar-bg,hsl(var(--sidebar-background,var(--background)))))]',
    'text-[color:var(--rfr-app-shell-sidebar-fg,hsl(var(--sidebar-foreground,var(--foreground))))]',
    '[:where(&)]:border-[color:var(--rfr-app-shell-sidebar-border,hsl(var(--sidebar-border,var(--border))))]',
    // An open drawer is visible at once, so that it can take the focus.
    'transition-[width,transform,translate,visibility] data-[open]:transition-[width,transform,translate] duration-[var(--rfr-app-shell-duration,var(--transition-duration,150ms))] ease-out motion-reduce:transition-none motion-reduce:data-[open]:transition-none',
  ].join(' '),
  variants: {
    position: {
      left: '[:where(&)]:border-e-[length:var(--rfr-app-shell-border-width,max(1px,var(--border-width,1px)))]',
      right: 'order-last [:where(&)]:border-s-[length:var(--rfr-app-shell-border-width,max(1px,var(--border-width,1px)))]',
    },
    drawer: {
      false: 'relative [:where(&)]:w-[var(--shell-sidebar-width)]',
      true: 'absolute top-0 z-40 max-w-[85%] [:where(&)]:w-[var(--shell-sidebar-full-width)]',
    },
    // A closed drawer is hidden, not only moved away: nothing in it takes the keyboard.
    open: {
      true: 'translate-x-0 [box-shadow:var(--rfr-app-shell-drawer-shadow,var(--shadow-lg,0_8px_12px_rgb(0_0_0/0.04),0_12px_32px_rgb(0_0_0/0.02)))]',
      false: 'invisible',
      none: '',
    },
  },
  compoundVariants: [
    { position: 'left', drawer: 'true', class: 'start-0' },
    { position: 'right', drawer: 'true', class: 'end-0' },
    { position: 'left', open: 'false', class: '-translate-x-full rtl:translate-x-full' },
    { position: 'right', open: 'false', class: 'translate-x-full rtl:-translate-x-full' },
  ],
  defaultVariants: {
    position: 'left',
    drawer: 'false',
    open: 'none',
  },
})

/** The second sidebar, which has a width of its own and is never collapsed. */
export const appShellRightSidebarStyles =
  '[--shell-sidebar-width:var(--shell-right-sidebar-width)] [--shell-sidebar-full-width:var(--shell-right-sidebar-width)]'

/** The column beside the sidebar. */
export const appShellMainStyles = 'flex h-full min-w-0 flex-1 flex-col'

export const appShellHeaderStyles = [
  'sticky top-0 z-30 flex shrink-0 items-center border-solid',
  '[:where(&)]:h-[var(--shell-header-height)] [:where(&)]:px-[var(--rfr-app-shell-header-padding-x,1rem)] [:where(&)]:bg-[var(--rfr-app-shell-header-bg,hsl(var(--background)))]',
  '[:where(&)]:border-b-[length:var(--rfr-app-shell-border-width,max(1px,var(--border-width,1px)))] [:where(&)]:border-[color:var(--rfr-app-shell-header-border,hsl(var(--border)))]',
].join(' ')

/**
 * The header's sidebar toggle, shown on small screens. A finger gets 44px; the
 * box reaches out by the room around its icon, so the icon and not the box
 * lines up with the content below.
 */
export const appShellSidebarToggleStyles = [
  '-ms-3 me-1 inline-flex size-11 shrink-0 cursor-pointer items-center justify-center rounded-[var(--rfr-app-shell-toggle-radius,var(--button-radius,calc(var(--radius)-2px)))]',
  'text-[color:var(--rfr-app-shell-toggle-fg,hsl(var(--foreground)))] hover:bg-[var(--rfr-app-shell-toggle-bg-hover,hsl(var(--muted)))] active:bg-[var(--rfr-app-shell-toggle-bg-active,color-mix(in_srgb,hsl(var(--muted)),hsl(var(--foreground))_6%))]',
  'transition-[background-color] duration-[var(--rfr-app-shell-duration,var(--transition-duration,150ms))] motion-reduce:transition-none',
  'focus-visible:[outline:2px_solid_var(--rfr-app-shell-ring,hsl(var(--ring)))] focus-visible:[outline-offset:-2px]',
].join(' ')

/** What scrolls: the whole column beside the sidebar, so that its scrollbar stands at the edge of the window. */
export const appShellContentScrollStyles = 'flex-1 overflow-y-auto'

const contentPadding = [
  gutters,
  '[:where(&)]:pt-[var(--rfr-app-shell-content-padding-y,1.5rem)] [:where(&)]:pb-[calc(var(--rfr-app-shell-content-padding-y,1.5rem)+var(--shell-content-inset,var(--shell-bottom-inset,0px)))]',
].join(' ')

/** The content where it has no greatest width: one element scrolls and has the room around it. */
export const appShellContentStyles = `${appShellContentScrollStyles} ${contentPadding}`

/** The content that has a greatest width, in the middle of what scrolls. */
export const appShellContentInnerStyles = `mx-auto min-h-full w-full ${contentPadding}`

/** The bar below the page. On a phone it stands above the mobile nav. */
export const appShellFooterStyles = 'mb-[var(--shell-bottom-inset,0px)] w-full shrink-0'

/** The bar at the bottom of a phone. Around a BottomNav, which has a look of its own, it only gives the place. */
export const appShellMobileNavStyles = [
  'absolute inset-x-0 bottom-0 z-30 flex items-center justify-around border-solid pb-[env(safe-area-inset-bottom,0px)]',
  'has-[>[data-slot=bottom-nav]]:h-auto has-[>[data-slot=bottom-nav]]:border-t-0 has-[>[data-slot=bottom-nav]]:pb-0',
  '[:where(&)]:h-[calc(var(--rfr-app-shell-mobile-nav-height,3.5rem)+env(safe-area-inset-bottom,0px))] [:where(&)]:bg-[var(--rfr-app-shell-mobile-nav-bg,hsl(var(--background)))]',
  '[:where(&)]:border-t-[length:var(--rfr-app-shell-border-width,max(1px,var(--border-width,1px)))] [:where(&)]:border-[color:var(--rfr-app-shell-mobile-nav-border,hsl(var(--border)))]',
].join(' ')

/** Above the header and the mobile nav, below the drawer. */
export const appShellOverlayStyles = [
  'absolute inset-0 z-[35] bg-[var(--rfr-app-shell-overlay-bg,hsl(var(--overlay,var(--neutral-foreground,var(--foreground)))/var(--overlay-opacity,0.5)))]',
  'transition-opacity duration-[var(--rfr-app-shell-duration,var(--transition-duration,150ms))] ease-out starting:opacity-0 motion-reduce:transition-none',
].join(' ')

export const pageShellNavVariants = cva({
  base: `flex items-center border-solid [:where(&)]:min-h-[var(--page-nav-height)] ${gutters}`,
  variants: {
    sticky: {
      true: 'sticky top-0 z-40',
      false: '',
    },
    transparent: {
      true: 'bg-transparent',
      false: [
        '[:where(&)]:bg-[var(--rfr-app-shell-page-nav-bg,hsl(var(--background)))]',
        '[:where(&)]:border-b-[length:var(--rfr-app-shell-border-width,max(1px,var(--border-width,1px)))] [:where(&)]:border-[color:var(--rfr-app-shell-page-nav-border,hsl(var(--border)))]',
      ].join(' '),
    },
  },
  defaultVariants: {
    sticky: 'true',
    transparent: 'false',
  },
})

/** Room left and right of a section that asks for it. */
export const pageShellGutterStyles = gutters

export const pageShellSectionStyles =
  '[:where(&)]:py-[var(--rfr-app-shell-section-padding-y,3rem)]'

export const pageShellSectionBackgrounds = {
  default: '',
  muted: '[:where(&)]:bg-[var(--rfr-app-shell-section-muted-bg,hsl(var(--muted)))]',
  primary:
    '[:where(&)]:bg-[var(--rfr-app-shell-section-primary-bg,hsl(var(--primary)))] text-[color:var(--rfr-app-shell-section-primary-fg,hsl(var(--primary-foreground)))]',
  none: '',
} as const

export const pageShellFooterStyles = [
  'border-solid',
  pageShellSectionStyles,
  gutters,
  '[:where(&)]:bg-[var(--rfr-app-shell-footer-bg,hsl(var(--muted)))]',
  '[:where(&)]:border-t-[length:var(--rfr-app-shell-border-width,max(1px,var(--border-width,1px)))] [:where(&)]:border-[color:var(--rfr-app-shell-footer-border,hsl(var(--border)))]',
].join(' ')

/**
 * The footer's columns. A phone has no room for four beside each other, so it
 * shows two at most; `--page-footer-grid` holds the whole number.
 */
export const pageShellFooterGridVariants = cva({
  base: 'mx-auto grid max-w-[var(--page-max-width)] gap-[var(--rfr-app-shell-footer-gap,2rem)] md:[grid-template-columns:var(--page-footer-grid)]',
  variants: {
    columns: {
      one: 'grid-cols-1',
      many: 'grid-cols-2',
    },
  },
  defaultVariants: {
    columns: 'many',
  },
})

export const authShellVariants = cva({
  base: 'flex w-full flex-col justify-center [:where(&)]:min-h-screen p-[var(--rfr-app-shell-gutter,1rem)]',
  variants: {
    position: {
      center: 'items-center',
      left: 'items-start sm:ps-16 lg:ps-24',
    },
    background: {
      true: '[:where(&)]:bg-[var(--rfr-app-shell-auth-bg,hsl(var(--muted)))]',
      false: '',
    },
  },
  defaultVariants: {
    position: 'center',
    background: 'true',
  },
})

export const authShellCardVariants = cva({
  base: [
    'w-full border-solid rounded-[var(--rfr-app-shell-auth-card-radius,var(--card-radius,var(--radius)))]',
    '[:where(&)]:border-[length:var(--rfr-app-shell-border-width,max(1px,var(--border-width,1px)))] [:where(&)]:border-[color:var(--rfr-app-shell-auth-card-border,hsl(var(--border)))]',
    '[:where(&)]:bg-[var(--rfr-app-shell-auth-card-bg,hsl(var(--card)))] text-[color:var(--rfr-app-shell-auth-card-fg,hsl(var(--card-foreground)))]',
    '[:where(&)]:p-[var(--rfr-app-shell-auth-card-padding,var(--card-padding,1.5rem))] [:where(&)]:[box-shadow:var(--rfr-app-shell-auth-card-shadow,var(--card-shadow,var(--shadow-sm)))]',
  ].join(' '),
  variants: {
    maxWidth: {
      xs: 'max-w-xs',
      sm: 'max-w-sm',
      md: 'max-w-md',
    },
  },
  defaultVariants: {
    maxWidth: 'sm',
  },
})

/** Class names in full, because a stylesheet only holds the ones it finds written out. */
const MAX_WIDTHS: Record<string, string> = {
  xs: 'max-w-xs',
  sm: 'max-w-sm',
  md: 'max-w-md',
  lg: 'max-w-lg',
  xl: 'max-w-xl',
  '2xl': 'max-w-2xl',
  '3xl': 'max-w-3xl',
  '4xl': 'max-w-4xl',
  '5xl': 'max-w-5xl',
  '6xl': 'max-w-6xl',
  '7xl': 'max-w-7xl',
  prose: 'max-w-prose',
  full: 'max-w-full',
  none: 'max-w-none',
}

/** The class for a `maxWidth` prop such as `6xl`; another suffix is the consumer's to have in the stylesheet. */
export function getMaxWidthClass(maxWidth: string): string {
  return MAX_WIDTHS[maxWidth] ?? `max-w-${maxWidth}`
}
