import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property a browser frame reads. The frame is a card and the
 * status is a badge, so what a brand set for those holds here too.
 */
export const browserChromeMockTokens: TokenContract = {
  name: 'browser-chrome-mock',
  tokens: {
    bg: { variable: '--rfr-browser-chrome-mock-bg', fallback: 'hsl(var(--card))', description: 'Behind the page' },
    border: { variable: '--rfr-browser-chrome-mock-border', fallback: 'hsl(var(--border))', description: 'Outline, and the line under the bar' },
    'border-width': { variable: '--rfr-browser-chrome-mock-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Their width' },
    radius: { variable: '--rfr-browser-chrome-mock-radius', fallback: 'var(--rfr-card-radius,var(--card-radius,var(--radius)))', description: 'Corners' },
    shadow: { variable: '--rfr-browser-chrome-mock-shadow', fallback: 'var(--rfr-card-shadow,var(--card-shadow,var(--shadow-sm)))', description: 'Shadow' },
    'bar-bg': { variable: '--rfr-browser-chrome-mock-bar-bg', fallback: 'hsl(var(--muted)/0.6)', description: 'Bar above the page' },
    'bar-padding-x': { variable: '--rfr-browser-chrome-mock-bar-padding-x', fallback: '0.75rem', description: 'Room at the two ends of the bar' },
    'bar-padding-y': { variable: '--rfr-browser-chrome-mock-bar-padding-y', fallback: '0.5rem', description: 'Room above and below what is in the bar' },
    'dot-size': { variable: '--rfr-browser-chrome-mock-dot-size', fallback: '0.625rem', description: 'Size of the three buttons of the window' },
    'dot-close-bg': { variable: '--rfr-browser-chrome-mock-dot-close-bg', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'The first of them' },
    'dot-minimize-bg': { variable: '--rfr-browser-chrome-mock-dot-minimize-bg', fallback: 'hsl(var(--warning))', description: 'The second' },
    'dot-zoom-bg': { variable: '--rfr-browser-chrome-mock-dot-zoom-bg', fallback: 'hsl(var(--success))', description: 'The third' },
    'url-bg': { variable: '--rfr-browser-chrome-mock-url-bg', fallback: 'hsl(var(--background))', description: 'Address field' },
    'url-border': { variable: '--rfr-browser-chrome-mock-url-border', fallback: 'hsl(var(--border))', description: 'Its outline' },
    'url-radius': { variable: '--rfr-browser-chrome-mock-url-radius', fallback: 'calc(var(--radius)-2px)', description: 'Its corners' },
    'url-width': { variable: '--rfr-browser-chrome-mock-url-width', fallback: '24rem', description: 'Its width, where there is room for it' },
    'url-font-size': { variable: '--rfr-browser-chrome-mock-url-font-size', fallback: '0.6875rem', description: 'Text size of the address' },
    'url-fg': { variable: '--rfr-browser-chrome-mock-url-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Path of the address' },
    'domain-fg': { variable: '--rfr-browser-chrome-mock-domain-fg', fallback: 'hsl(var(--foreground))', description: 'Domain of the address' },
    'domain-font-weight': { variable: '--rfr-browser-chrome-mock-domain-font-weight', fallback: '600', description: 'Weight of the domain' },
    'badge-radius': { variable: '--rfr-browser-chrome-mock-badge-radius', fallback: 'var(--rfr-badge-radius,var(--badge-radius,9999px))', description: 'Corners of the status' },
    'badge-font-size': { variable: '--rfr-browser-chrome-mock-badge-font-size', fallback: 'var(--rfr-badge-font-size-sm,0.6875rem)', description: 'Text size of the status' },
    'badge-font-weight': { variable: '--rfr-browser-chrome-mock-badge-font-weight', fallback: '600', description: 'Weight of the status' },
    'badge-live-bg': { variable: '--rfr-browser-chrome-mock-badge-live-bg', fallback: 'hsl(var(--success)/0.08)', description: 'Fill of the status, live' },
    'badge-live-fg': { variable: '--rfr-browser-chrome-mock-badge-live-fg', fallback: 'hsl(var(--success-text,var(--success)))', description: 'Text of the status, live' },
    'badge-rec-bg': { variable: '--rfr-browser-chrome-mock-badge-rec-bg', fallback: 'hsl(var(--destructive-text,var(--destructive))/0.08)', description: 'Fill of the status, rec' },
    'badge-rec-fg': { variable: '--rfr-browser-chrome-mock-badge-rec-fg', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Text and dot of the status, rec' },
  },
}

/** Outer frame wrapping the chrome bar and content. */
export const browserChromeMockVariants = cva({
  base: 'overflow-hidden rounded-[var(--rfr-browser-chrome-mock-radius,var(--rfr-card-radius,var(--card-radius,var(--radius))))] border-solid border-[length:var(--rfr-browser-chrome-mock-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-browser-chrome-mock-border,hsl(var(--border)))] bg-[var(--rfr-browser-chrome-mock-bg,hsl(var(--card)))] [box-shadow:var(--rfr-browser-chrome-mock-shadow,var(--rfr-card-shadow,var(--card-shadow,var(--shadow-sm))))]',
  variants: {},
  defaultVariants: {},
})

/**
 * The chrome toolbar row containing dots, URL bar, and optional badge. Its two
 * ends are as wide as each other, so the address is in the middle of the window
 * with a status and without one.
 */
export const chromeBarClass =
  'grid grid-cols-[minmax(max-content,1fr)_minmax(0,var(--rfr-browser-chrome-mock-url-width,24rem))_minmax(max-content,1fr)] items-center gap-3 border-solid border-x-0 border-t-0 border-b-[length:var(--rfr-browser-chrome-mock-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-browser-chrome-mock-border,hsl(var(--border)))] bg-[var(--rfr-browser-chrome-mock-bar-bg,hsl(var(--muted)/0.6))] px-[var(--rfr-browser-chrome-mock-bar-padding-x,0.75rem)] py-[var(--rfr-browser-chrome-mock-bar-padding-y,0.5rem)]'

/** The three traffic-light dots. */
export const trafficDotsClass = 'flex items-center gap-1.5'

/** A single traffic-light dot. */
export const trafficDotClass = 'size-[var(--rfr-browser-chrome-mock-dot-size,0.625rem)] rounded-full'

/** Each of the three, in the theme's own red, yellow and green. */
export const trafficDotVariants = cva({
  base: trafficDotClass,
  variants: {
    button: {
      close: 'bg-[var(--rfr-browser-chrome-mock-dot-close-bg,hsl(var(--destructive-text,var(--destructive))))]',
      minimize: 'bg-[var(--rfr-browser-chrome-mock-dot-minimize-bg,hsl(var(--warning)))]',
      zoom: 'bg-[var(--rfr-browser-chrome-mock-dot-zoom-bg,hsl(var(--success)))]',
    },
  },
  defaultVariants: {
    button: 'close',
  },
})

/** Centered URL bar. A long address is cut at its end, on one line. */
export const urlBarClass =
  'truncate rounded-[var(--rfr-browser-chrome-mock-url-radius,calc(var(--radius)-2px))] border-solid border-[length:var(--rfr-browser-chrome-mock-border-width,max(1px,var(--border-width,1px)))] border-[color:var(--rfr-browser-chrome-mock-url-border,hsl(var(--border)))] bg-[var(--rfr-browser-chrome-mock-url-bg,hsl(var(--background)))] px-3 py-1 text-center font-mono text-[length:var(--rfr-browser-chrome-mock-url-font-size,0.6875rem)] text-[color:var(--rfr-browser-chrome-mock-url-fg,hsl(var(--muted-foreground)))]'

/** Bold domain segment inside the URL bar. */
export const urlDomainClass =
  '[font-weight:var(--rfr-browser-chrome-mock-domain-font-weight,600)] text-[color:var(--rfr-browser-chrome-mock-domain-fg,hsl(var(--foreground)))]'

/**
 * Status badge shown in the chrome bar.
 *
 * live  → the theme's success colour
 * rec   → its destructive colour, with a pulsing dot
 *
 * The tint lies over the colour of the page rather than that of the bar, which is
 * too close to the text in a dark theme.
 */
export const statusBadgeVariants = cva({
  base: 'inline-flex items-center gap-1.5 justify-self-end bg-[hsl(var(--background))] rounded-[var(--rfr-browser-chrome-mock-badge-radius,var(--rfr-badge-radius,var(--badge-radius,9999px)))] px-2 py-0.5 uppercase leading-4 tracking-wide text-[length:var(--rfr-browser-chrome-mock-badge-font-size,var(--rfr-badge-font-size-sm,0.6875rem))] [font-weight:var(--rfr-browser-chrome-mock-badge-font-weight,600)]',
  variants: {
    status: {
      live: '[background-image:linear-gradient(var(--rfr-browser-chrome-mock-badge-live-bg,hsl(var(--success)/0.08))_0_0)] text-[color:var(--rfr-browser-chrome-mock-badge-live-fg,hsl(var(--success-text,var(--success))))]',
      rec: '[background-image:linear-gradient(var(--rfr-browser-chrome-mock-badge-rec-bg,hsl(var(--destructive-text,var(--destructive))/0.08))_0_0)] text-[color:var(--rfr-browser-chrome-mock-badge-rec-fg,hsl(var(--destructive-text,var(--destructive))))]',
    },
  },
  defaultVariants: {
    status: 'live',
  },
})

/** The dot of a recording. It pulses, for whoever did not ask for less motion. */
export const recordingDotClass = 'size-1.5 rounded-full bg-current motion-safe:animate-pulse'

/** Inner content area that receives slotted/children content. */
export const contentAreaClass = 'p-0'
