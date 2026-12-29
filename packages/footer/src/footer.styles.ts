import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property the footer reads. A brand sets any of them; each falls back to the theme's tokens. */
export const footerTokens: TokenContract = {
  name: 'footer',
  tokens: {
    bg: { variable: '--rfr-footer-bg', fallback: 'hsl(var(--background))', description: 'Surface' },
    border: { variable: '--rfr-footer-border', fallback: 'hsl(var(--border))', description: 'Line above the footer, and above the last row' },
    'border-width': { variable: '--rfr-footer-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Width of those lines' },
    'title-fg': { variable: '--rfr-footer-title-fg', fallback: 'hsl(var(--foreground))', description: 'Title of a column' },
    fg: { variable: '--rfr-footer-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Links and copyright' },
    'fg-hover': { variable: '--rfr-footer-fg-hover', fallback: 'hsl(var(--foreground))', description: 'A link under the pointer' },
    ring: { variable: '--rfr-footer-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring of a link' },
    'font-size': { variable: '--rfr-footer-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size' },
    'title-font-size': { variable: '--rfr-footer-title-font-size', fallback: 'var(--rfr-footer-font-size,var(--font-size-sm,0.875rem))', description: 'Text size of a column title' },
    width: { variable: '--rfr-footer-width', fallback: '80rem', description: 'Most the content grows to' },
    'padding-x': { variable: '--rfr-footer-padding-x', fallback: '1rem', description: 'Room left and right' },
    'padding-y': { variable: '--rfr-footer-padding-y', fallback: '2rem', description: 'Room above and below' },
    gap: { variable: '--rfr-footer-gap', fallback: '2rem', description: 'Room between columns, and between them and the last row' },
    'column-width': { variable: '--rfr-footer-column-width', fallback: '10rem', description: 'Least width of a column; two always fit side by side' },
    'icon-size': { variable: '--rfr-footer-icon-size', fallback: '1.25rem', description: 'Size of an icon among the social links' },
    duration: { variable: '--rfr-footer-duration', fallback: 'var(--transition-duration,150ms)', description: 'Time a change of colour takes' },
  },
}

export const footerVariants = cva({
  base: 'border-t-[length:var(--rfr-footer-border-width,max(1px,var(--border-width,1px)))] border-t-[color:var(--rfr-footer-border,hsl(var(--border)))] bg-[var(--rfr-footer-bg,hsl(var(--background)))] py-[var(--rfr-footer-padding-y,2rem)] text-[length:var(--rfr-footer-font-size,var(--font-size-sm,0.875rem))] leading-normal text-[color:var(--rfr-footer-fg,hsl(var(--muted-foreground)))]',
})

export const footerInnerClass = 'mx-auto max-w-[var(--rfr-footer-width,80rem)] px-[var(--rfr-footer-padding-x,1rem)]'

/** Columns start at the left and stay as close as they are wide, however few there are. */
export const footerColumnsClass =
  'grid grid-cols-[repeat(auto-fill,minmax(min(var(--rfr-footer-column-width,10rem),50%_-_var(--rfr-footer-gap,2rem)/2),1fr))] gap-[var(--rfr-footer-gap,2rem)]'

/** The title is a heading, so it sets its own size and line: the page's rules for headings are for its text. */
export const footerColumnTitleClass =
  'mb-3 text-[length:var(--rfr-footer-title-font-size,var(--rfr-footer-font-size,var(--font-size-sm,0.875rem)))] font-semibold leading-normal tracking-normal text-[color:var(--rfr-footer-title-fg,hsl(var(--foreground)))]'

export const footerColumnListClass = 'grid gap-2.5 [@media(pointer:coarse)]:gap-6'

/** The area to press reaches past the words, halfway to the next link. */
export const footerLinkClass =
  'relative inline-block rounded-sm no-underline transition-colors duration-[var(--rfr-footer-duration,var(--transition-duration,150ms))] after:absolute after:-inset-x-1 after:-inset-y-[0.3125rem] [@media(pointer:coarse)]:after:-inset-x-2 [@media(pointer:coarse)]:after:-inset-y-3.5 hover:text-[color:var(--rfr-footer-fg-hover,hsl(var(--foreground)))] focus-visible:text-[color:var(--rfr-footer-fg-hover,hsl(var(--foreground)))] focus-visible:[outline:2px_solid_var(--rfr-footer-ring,hsl(var(--ring)))] focus-visible:[outline-offset:2px] motion-reduce:transition-none'

/** The last row: copyright and social links. Below columns a line sets it apart. */
export const footerBottomVariants = cva({
  base: 'flex flex-wrap items-center justify-between gap-x-8 gap-y-4',
  variants: {
    divided: {
      true: 'mt-[var(--rfr-footer-gap,2rem)] border-t-[length:var(--rfr-footer-border-width,max(1px,var(--border-width,1px)))] border-t-[color:var(--rfr-footer-border,hsl(var(--border)))] pt-6',
      false: '',
    },
  },
  defaultVariants: { divided: 'false' },
})

export const footerSocialClass = 'flex flex-wrap items-center gap-x-5 gap-y-3 [&_a]:inline-flex [&_svg]:size-[var(--rfr-footer-icon-size,1.25rem)]'

/** Around a social link with a tooltip: as high as the link, so that it adds no line of text to the row. */
export const footerTooltipTriggerClass = 'inline-flex'
