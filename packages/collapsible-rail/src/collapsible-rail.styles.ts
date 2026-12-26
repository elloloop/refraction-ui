import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property a collapsible rail reads. A brand sets any of them;
 * each falls back to the theme's tokens. Its two widths are props, and its
 * entries follow "Navigation" in the quality guide.
 */
export const collapsibleRailTokens: TokenContract = {
  name: 'collapsible-rail',
  tokens: {
    'overlay-bg': { variable: '--rfr-collapsible-rail-overlay-bg', fallback: 'hsl(var(--card))', description: 'Fill of the rail while it lies over the page, unless it has a class for it' },
    'overlay-fg': { variable: '--rfr-collapsible-rail-overlay-fg', fallback: 'hsl(var(--card-foreground))', description: 'Text of the rail while it lies over the page, unless it has a class for it' },
    'overlay-shadow': { variable: '--rfr-collapsible-rail-overlay-shadow', fallback: 'var(--shadow-lg)', description: 'Shadow of the rail while it lies over the page' },
    'backdrop-bg': { variable: '--rfr-collapsible-rail-backdrop-bg', fallback: 'hsl(var(--overlay,var(--neutral-foreground,var(--foreground)))/var(--overlay-opacity,0.5))', description: 'Shade over the page beside the open rail' },
    duration: { variable: '--rfr-collapsible-rail-duration', fallback: 'var(--transition-duration,150ms)', description: 'Time a change of width or colour takes' },
    'toggle-size': { variable: '--rfr-collapsible-rail-toggle-size', fallback: '1.5rem', description: 'Side of the round control on the edge' },
    'toggle-radius': { variable: '--rfr-collapsible-rail-toggle-radius', fallback: '9999px', description: 'Corners of that control' },
    'toggle-border-width': { variable: '--rfr-collapsible-rail-toggle-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Outline width of that control' },
    'toggle-shadow': { variable: '--rfr-collapsible-rail-toggle-shadow', fallback: 'var(--shadow-sm)', description: 'Shadow of that control' },
    'toggle-ring': { variable: '--rfr-collapsible-rail-toggle-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring of that control' },
    'toggle-ring-width': { variable: '--rfr-collapsible-rail-toggle-ring-width', fallback: '2px', description: 'Width of that ring' },
    'toggle-bg': { variable: '--rfr-collapsible-rail-toggle-bg', fallback: 'hsl(var(--card))', description: 'Fill of that control, default' },
    'toggle-fg': { variable: '--rfr-collapsible-rail-toggle-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Its chevron, default' },
    'toggle-border': { variable: '--rfr-collapsible-rail-toggle-border', fallback: 'hsl(var(--border))', description: 'Its outline, default' },
    'toggle-bg-hover': { variable: '--rfr-collapsible-rail-toggle-bg-hover', fallback: 'hsl(var(--muted))', description: 'Its fill under the pointer, default' },
    'toggle-fg-hover': { variable: '--rfr-collapsible-rail-toggle-fg-hover', fallback: 'hsl(var(--foreground))', description: 'Its chevron under the pointer, default' },
    'toggle-bg-active': { variable: '--rfr-collapsible-rail-toggle-bg-active', fallback: 'color-mix(in srgb,hsl(var(--muted)),hsl(var(--foreground)) 6%)', description: 'Its fill while pressed, default' },
    'toggle-tertiary-bg': { variable: '--rfr-collapsible-rail-toggle-tertiary-bg', fallback: 'hsl(var(--tertiary,var(--accent-foreground)))', description: 'Fill of that control, tertiary' },
    'toggle-tertiary-fg': { variable: '--rfr-collapsible-rail-toggle-tertiary-fg', fallback: 'hsl(var(--tertiary-foreground,var(--accent)))', description: 'Its chevron, tertiary' },
    'toggle-tertiary-border': { variable: '--rfr-collapsible-rail-toggle-tertiary-border', fallback: 'hsl(var(--border-subtle,var(--border)))', description: 'Its outline, tertiary' },
    'toggle-tertiary-bg-hover': { variable: '--rfr-collapsible-rail-toggle-tertiary-bg-hover', fallback: 'hsl(var(--primary))', description: 'Its fill under the pointer, tertiary' },
    'toggle-tertiary-fg-hover': { variable: '--rfr-collapsible-rail-toggle-tertiary-fg-hover', fallback: 'hsl(var(--primary-foreground))', description: 'Its chevron under the pointer, tertiary' },
    'toggle-tertiary-bg-active': { variable: '--rfr-collapsible-rail-toggle-tertiary-bg-active', fallback: 'color-mix(in srgb,hsl(var(--primary)),hsl(var(--primary-foreground)) 12%)', description: 'Its fill while pressed, tertiary' },
  },
}

/*
 * Every narrow-viewport class uses the arbitrary variant
 * `[@media(max-width:767px)]`, the same query as RAIL_MOBILE_MEDIA_QUERY, so
 * CSS and script agree to the pixel whatever breakpoints a theme defines. The
 * class strings are written out in full so Tailwind's scanner finds them.
 *
 * `[:where(&)]:` gives a class no specificity, so the surface a consumer gives
 * the rail wins whatever the order in the stylesheet.
 */

/**
 * The rail. On a wide viewport it sits in the layout at its width; on a narrow
 * one it is fixed to the start edge, capped at 80vw, and slides off screen
 * while closed (towards the left, or the right in right-to-left text). There it
 * covers the page, so it never goes without a fill.
 */
export const collapsibleRailVariants = cva({
  base:
    'relative z-10 flex shrink-0 cursor-pointer flex-col overflow-visible ' +
    'transition-[width,translate,transform] duration-[var(--rfr-collapsible-rail-duration,var(--transition-duration,150ms))] ease-out motion-reduce:transition-none ' +
    '[@media(max-width:767px)]:fixed [@media(max-width:767px)]:inset-y-0 ' +
    '[@media(max-width:767px)]:start-0 [@media(max-width:767px)]:z-50 ' +
    '[@media(max-width:767px)]:h-dvh [@media(max-width:767px)]:max-w-[80vw] ' +
    '[@media(max-width:767px)]:[:where(&)]:bg-[var(--rfr-collapsible-rail-overlay-bg,hsl(var(--card)))] ' +
    '[@media(max-width:767px)]:[:where(&)]:text-[color:var(--rfr-collapsible-rail-overlay-fg,hsl(var(--card-foreground)))]',
  variants: {
    open: {
      true: '[@media(max-width:767px)]:translate-x-0 [@media(max-width:767px)]:[box-shadow:var(--rfr-collapsible-rail-overlay-shadow,var(--shadow-lg))]',
      false:
        '[@media(max-width:767px)]:pointer-events-none [@media(max-width:767px)]:-translate-x-full ' +
        '[@media(max-width:767px)]:rtl:translate-x-full',
    },
  },
  defaultVariants: {
    open: 'false',
  },
})

/**
 * The round control on the rail's end edge. `tone` matches the surface the
 * rail is drawn on. It is small so as not to weigh on the page; `before` is the
 * larger part that can be pressed. It hides with a closed overlay so it cannot
 * peek on screen.
 */
export const railEdgeToggleVariants = cva({
  base:
    "absolute end-[calc(var(--rfr-collapsible-rail-toggle-size,1.5rem)/-2)] top-3 z-10 flex size-[var(--rfr-collapsible-rail-toggle-size,1.5rem)] cursor-pointer items-center justify-center p-0 before:absolute before:-inset-2 before:content-[''] " +
    'rounded-[var(--rfr-collapsible-rail-toggle-radius,9999px)] border-solid border-[length:var(--rfr-collapsible-rail-toggle-border-width,max(1px,var(--border-width,1px)))] ' +
    '[box-shadow:var(--rfr-collapsible-rail-toggle-shadow,var(--shadow-sm))] ' +
    'transition-[background-color,border-color,color] duration-[var(--rfr-collapsible-rail-duration,var(--transition-duration,150ms))] motion-reduce:transition-none ' +
    'focus-visible:[outline:var(--rfr-collapsible-rail-toggle-ring-width,2px)_solid_var(--rfr-collapsible-rail-toggle-ring,hsl(var(--ring)))] focus-visible:[outline-offset:2px]',
  variants: {
    tone: {
      default:
        'bg-[var(--rfr-collapsible-rail-toggle-bg,hsl(var(--card)))] text-[color:var(--rfr-collapsible-rail-toggle-fg,hsl(var(--muted-foreground)))] border-[color:var(--rfr-collapsible-rail-toggle-border,hsl(var(--border)))] ' +
        'hover:bg-[var(--rfr-collapsible-rail-toggle-bg-hover,hsl(var(--muted)))] hover:text-[color:var(--rfr-collapsible-rail-toggle-fg-hover,hsl(var(--foreground)))] ' +
        'active:bg-[var(--rfr-collapsible-rail-toggle-bg-active,color-mix(in_srgb,hsl(var(--muted)),hsl(var(--foreground))_6%))]',
      tertiary:
        'bg-[var(--rfr-collapsible-rail-toggle-tertiary-bg,hsl(var(--tertiary,var(--accent-foreground))))] text-[color:var(--rfr-collapsible-rail-toggle-tertiary-fg,hsl(var(--tertiary-foreground,var(--accent))))] border-[color:var(--rfr-collapsible-rail-toggle-tertiary-border,hsl(var(--border-subtle,var(--border))))] ' +
        'hover:bg-[var(--rfr-collapsible-rail-toggle-tertiary-bg-hover,hsl(var(--primary)))] hover:text-[color:var(--rfr-collapsible-rail-toggle-tertiary-fg-hover,hsl(var(--primary-foreground)))] ' +
        'active:bg-[var(--rfr-collapsible-rail-toggle-tertiary-bg-active,color-mix(in_srgb,hsl(var(--primary)),hsl(var(--primary-foreground))_12%))]',
    },
    open: {
      true: '',
      false: '[@media(max-width:767px)]:hidden',
    },
  },
  defaultVariants: {
    tone: 'default',
    open: 'true',
  },
})

/** The chevron inside the edge control; it points the other way in right-to-left text. */
export const railEdgeToggleIconVariants = cva({
  base: 'size-3 rtl:-scale-x-100',
})

/**
 * The scrim under an open overlay. It covers the page beside the rail and
 * closes the rail when clicked; it never shows on a wide viewport.
 */
export const railBackdropVariants = cva({
  base:
    'fixed inset-0 z-40 cursor-pointer border-0 p-0 [:where(&)]:bg-[var(--rfr-collapsible-rail-backdrop-bg,hsl(var(--overlay,var(--neutral-foreground,var(--foreground)))/var(--overlay-opacity,0.5)))] ' +
    'transition-opacity duration-[var(--rfr-collapsible-rail-duration,var(--transition-duration,150ms))] ease-out starting:opacity-0 motion-reduce:transition-none ' +
    '[-webkit-tap-highlight-color:transparent] [@media(min-width:768px)]:hidden',
})
