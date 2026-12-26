import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property a button reads. A brand sets any of them; each falls back to the theme's tokens. */
export const buttonTokens: TokenContract = {
  name: 'button',
  tokens: {
    radius: { variable: '--rfr-button-radius', fallback: 'var(--button-radius,calc(var(--radius)-2px))', description: 'Corners' },
    shadow: { variable: '--rfr-button-shadow', fallback: 'var(--button-shadow,none)', description: 'Shadow of a filled button' },
    'font-weight': { variable: '--rfr-button-font-weight', fallback: '500', description: 'Weight of the text' },
    gap: { variable: '--rfr-button-gap', fallback: '0.5rem', description: 'Room between icon and text' },
    ring: { variable: '--rfr-button-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring' },
    'disabled-opacity': { variable: '--rfr-button-disabled-opacity', fallback: 'var(--disabled-opacity,0.5)', description: 'Opacity while disabled or loading' },
    'border-width': { variable: '--rfr-button-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Outline width of the outline variant' },
    bg: { variable: '--rfr-button-bg', fallback: 'hsl(var(--primary))', description: 'Fill, default' },
    'bg-hover': { variable: '--rfr-button-bg-hover', fallback: 'hsl(var(--primary)/0.9)', description: 'Fill under the pointer, default' },
    fg: { variable: '--rfr-button-fg', fallback: 'hsl(var(--primary-foreground))', description: 'Text and icons, default' },
    'destructive-bg': { variable: '--rfr-button-destructive-bg', fallback: 'hsl(var(--destructive))', description: 'Fill, destructive' },
    'destructive-bg-hover': { variable: '--rfr-button-destructive-bg-hover', fallback: 'hsl(var(--destructive)/0.9)', description: 'Fill under the pointer, destructive' },
    'destructive-fg': { variable: '--rfr-button-destructive-fg', fallback: 'hsl(var(--destructive-foreground))', description: 'Text and icons, destructive' },
    'secondary-bg': { variable: '--rfr-button-secondary-bg', fallback: 'hsl(var(--secondary))', description: 'Fill, secondary' },
    'secondary-bg-hover': { variable: '--rfr-button-secondary-bg-hover', fallback: 'hsl(var(--secondary)/0.8)', description: 'Fill under the pointer, secondary' },
    'secondary-fg': { variable: '--rfr-button-secondary-fg', fallback: 'hsl(var(--secondary-foreground))', description: 'Text and icons, secondary' },
    'soft-bg': { variable: '--rfr-button-soft-bg', fallback: 'hsl(var(--primary-soft,var(--accent)))', description: 'Fill, soft' },
    'soft-bg-hover': { variable: '--rfr-button-soft-bg-hover', fallback: 'hsl(var(--primary-soft,var(--accent))/0.8)', description: 'Fill under the pointer, soft' },
    'soft-fg': { variable: '--rfr-button-soft-fg', fallback: 'hsl(var(--primary-soft-foreground,var(--accent-foreground)))', description: 'Text and icons, soft' },
    'tertiary-bg': { variable: '--rfr-button-tertiary-bg', fallback: 'hsl(var(--tertiary,var(--secondary)))', description: 'Fill, tertiary' },
    'tertiary-bg-hover': { variable: '--rfr-button-tertiary-bg-hover', fallback: 'hsl(var(--tertiary,var(--secondary))/0.9)', description: 'Fill under the pointer, tertiary' },
    'tertiary-fg': { variable: '--rfr-button-tertiary-fg', fallback: 'hsl(var(--tertiary-foreground,var(--secondary-foreground)))', description: 'Text and icons, tertiary' },
    'outline-bg': { variable: '--rfr-button-outline-bg', fallback: 'hsl(var(--background))', description: 'Fill, outline' },
    'outline-fg': { variable: '--rfr-button-outline-fg', fallback: 'hsl(var(--foreground))', description: 'Text and icons, outline' },
    'outline-bg-hover': { variable: '--rfr-button-outline-bg-hover', fallback: 'hsl(var(--accent))', description: 'Fill under the pointer, outline' },
    'outline-fg-hover': { variable: '--rfr-button-outline-fg-hover', fallback: 'hsl(var(--accent-foreground))', description: 'Text under the pointer, outline' },
    'ghost-bg': { variable: '--rfr-button-ghost-bg', fallback: 'transparent', description: 'Fill, ghost' },
    'ghost-fg': { variable: '--rfr-button-ghost-fg', fallback: 'hsl(var(--foreground))', description: 'Text and icons, ghost' },
    'ghost-bg-hover': { variable: '--rfr-button-ghost-bg-hover', fallback: 'hsl(var(--accent))', description: 'Fill under the pointer, ghost' },
    'ghost-fg-hover': { variable: '--rfr-button-ghost-fg-hover', fallback: 'hsl(var(--accent-foreground))', description: 'Text under the pointer, ghost' },
    border: { variable: '--rfr-button-border', fallback: 'hsl(var(--input))', description: 'Outline of the outline variant' },
    'link-fg': { variable: '--rfr-button-link-fg', fallback: 'hsl(var(--primary-text,var(--primary)))', description: 'Text, link' },
    'height-xs': { variable: '--rfr-button-height-xs', fallback: 'max(1.5rem,calc(var(--input-height,2.5rem)-0.75rem))', description: 'Height, xs' },
    'padding-x-xs': { variable: '--rfr-button-padding-x-xs', fallback: '0.5rem', description: 'Room left and right, xs' },
    'font-size-xs': { variable: '--rfr-button-font-size-xs', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size, xs' },
    'height-sm': { variable: '--rfr-button-height-sm', fallback: 'max(1.5rem,calc(var(--input-height,2.5rem)-0.5rem))', description: 'Height, sm' },
    'padding-x-sm': { variable: '--rfr-button-padding-x-sm', fallback: '0.75rem', description: 'Room left and right, sm' },
    'font-size-sm': { variable: '--rfr-button-font-size-sm', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size, sm' },
    height: { variable: '--rfr-button-height', fallback: 'var(--input-height,2.5rem)', description: 'Height, default' },
    'padding-x': { variable: '--rfr-button-padding-x', fallback: '1rem', description: 'Room left and right, default' },
    'font-size': { variable: '--rfr-button-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size, default' },
    'height-lg': { variable: '--rfr-button-height-lg', fallback: 'calc(var(--input-height,2.5rem)+0.25rem)', description: 'Height, lg' },
    'padding-x-lg': { variable: '--rfr-button-padding-x-lg', fallback: '2rem', description: 'Room left and right, lg' },
    'font-size-lg': { variable: '--rfr-button-font-size-lg', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size, lg' },
  },
}

/**
 * Extends a button's hit area to at least 44×44 CSS px — the WCAG 2.5.5 target
 * size — with a transparent, centred pseudo-element. The button keeps its
 * visual size and takes up the same space in the layout; only the area that
 * receives pointer input grows. `max(44px, 2.75rem)` never drops below 44 CSS
 * px and grows with the reader's text-size setting.
 *
 * The button becomes the pseudo-element's containing block through a
 * zero-specificity `position: relative` (`:where()`), so a consumer's
 * `absolute`, `fixed` or `sticky` class still wins. An ancestor with
 * `overflow: hidden` clips the extension.
 *
 * Neighbouring targets that sit closer than 44px apart overlap, and the later
 * one in the document wins the overlap — leave at least 44px between their
 * centres (e.g. `gap-2` between 36px `icon` buttons).
 */
export const buttonTouchTargetStyles =
  "[:where(&)]:relative after:absolute after:left-1/2 after:top-1/2 after:h-full after:w-full after:min-h-[max(44px,2.75rem)] after:min-w-[max(44px,2.75rem)] after:-translate-x-1/2 after:-translate-y-1/2 after:content-['']"

/** For a small button beside one line of text: takes its height back to that line, so that a bar is as high without it. */
export const buttonInLineClass =
  'my-[calc((1.25rem-var(--rfr-button-height-sm,max(1.5rem,calc(var(--input-height,2.5rem)-0.5rem))))/2)]'

export const buttonVariants = cva({
  base: 'inline-flex items-center justify-center [:where(&)]:gap-[var(--rfr-button-gap,0.5rem)] whitespace-nowrap rounded-[var(--rfr-button-radius,var(--button-radius,calc(var(--radius)-2px)))] [font-weight:var(--rfr-button-font-weight,500)] transition-colors motion-reduce:transition-none focus-visible:[outline:2px_solid_var(--rfr-button-ring,hsl(var(--ring)))] focus-visible:[outline-offset:2px] disabled:pointer-events-none disabled:opacity-[var(--rfr-button-disabled-opacity,var(--disabled-opacity,0.5))] data-[loading]:cursor-default data-[loading]:opacity-[var(--rfr-button-disabled-opacity,var(--disabled-opacity,0.5))] [&_svg]:pointer-events-none [&_svg]:shrink-0',
  variants: {
    variant: {
      default: 'bg-[var(--rfr-button-bg,hsl(var(--primary)))] text-[color:var(--rfr-button-fg,hsl(var(--primary-foreground)))] [box-shadow:var(--rfr-button-shadow,var(--button-shadow,none))] hover:bg-[var(--rfr-button-bg-hover,hsl(var(--primary)/0.9))]',
      // Alias for `default` — see resolveButtonVariant + issue #201. Same classes
      // so styling stays identical even if a consumer reaches into `buttonVariants`
      // directly without going through resolveButtonVariant.
      primary: 'bg-[var(--rfr-button-bg,hsl(var(--primary)))] text-[color:var(--rfr-button-fg,hsl(var(--primary-foreground)))] [box-shadow:var(--rfr-button-shadow,var(--button-shadow,none))] hover:bg-[var(--rfr-button-bg-hover,hsl(var(--primary)/0.9))]',
      destructive: 'bg-[var(--rfr-button-destructive-bg,hsl(var(--destructive)))] text-[color:var(--rfr-button-destructive-fg,hsl(var(--destructive-foreground)))] [box-shadow:var(--rfr-button-shadow,var(--button-shadow,none))] hover:bg-[var(--rfr-button-destructive-bg-hover,hsl(var(--destructive)/0.9))]',
      outline: 'border-[length:var(--rfr-button-border-width,max(1px,var(--border-width,1px)))] border-solid border-[color:var(--rfr-button-border,hsl(var(--input)))] [box-shadow:var(--rfr-button-shadow,var(--button-shadow,none))] bg-[var(--rfr-button-outline-bg,hsl(var(--background)))] text-[color:var(--rfr-button-outline-fg,hsl(var(--foreground)))] hover:bg-[var(--rfr-button-outline-bg-hover,hsl(var(--accent)))] hover:text-[color:var(--rfr-button-outline-fg-hover,hsl(var(--accent-foreground)))]',
      secondary: 'bg-[var(--rfr-button-secondary-bg,hsl(var(--secondary)))] text-[color:var(--rfr-button-secondary-fg,hsl(var(--secondary-foreground)))] [box-shadow:var(--rfr-button-shadow,var(--button-shadow,none))] hover:bg-[var(--rfr-button-secondary-bg-hover,hsl(var(--secondary)/0.8))]',
      soft: 'bg-[var(--rfr-button-soft-bg,hsl(var(--primary-soft,var(--accent))))] text-[color:var(--rfr-button-soft-fg,hsl(var(--primary-soft-foreground,var(--accent-foreground))))] [box-shadow:var(--rfr-button-shadow,var(--button-shadow,none))] hover:bg-[var(--rfr-button-soft-bg-hover,hsl(var(--primary-soft,var(--accent))/0.8))]',
      tertiary: 'bg-[var(--rfr-button-tertiary-bg,hsl(var(--tertiary,var(--secondary))))] text-[color:var(--rfr-button-tertiary-fg,hsl(var(--tertiary-foreground,var(--secondary-foreground))))] [box-shadow:var(--rfr-button-shadow,var(--button-shadow,none))] hover:bg-[var(--rfr-button-tertiary-bg-hover,hsl(var(--tertiary,var(--secondary))/0.9))]',
      ghost: 'bg-[var(--rfr-button-ghost-bg,transparent)] text-[color:var(--rfr-button-ghost-fg,hsl(var(--foreground)))] hover:bg-[var(--rfr-button-ghost-bg-hover,hsl(var(--accent)))] hover:text-[color:var(--rfr-button-ghost-fg-hover,hsl(var(--accent-foreground)))]',
      link: 'text-[color:var(--rfr-button-link-fg,hsl(var(--primary-text,var(--primary))))] underline-offset-4 hover:underline',
    },
    // A square has room for one icon: while it loads, that is the spinner.
    size: {
      xs: '[:where(&)]:h-[var(--rfr-button-height-xs,max(1.5rem,calc(var(--input-height,2.5rem)-0.75rem)))] [:where(&)]:px-[var(--rfr-button-padding-x-xs,0.5rem)] [:where(&)]:text-[length:var(--rfr-button-font-size-xs,var(--font-size-xs,0.75rem))]',
      sm: '[:where(&)]:h-[var(--rfr-button-height-sm,max(1.5rem,calc(var(--input-height,2.5rem)-0.5rem)))] [:where(&)]:px-[var(--rfr-button-padding-x-sm,0.75rem)] [:where(&)]:text-[length:var(--rfr-button-font-size-sm,var(--font-size-xs,0.75rem))]',
      default: '[:where(&)]:h-[var(--rfr-button-height,var(--input-height,2.5rem))] [:where(&)]:px-[var(--rfr-button-padding-x,1rem)] [:where(&)]:text-[length:var(--rfr-button-font-size,var(--font-size-sm,0.875rem))]',
      lg: '[:where(&)]:h-[var(--rfr-button-height-lg,calc(var(--input-height,2.5rem)+0.25rem))] [:where(&)]:px-[var(--rfr-button-padding-x-lg,2rem)] [:where(&)]:text-[length:var(--rfr-button-font-size-lg,var(--font-size-sm,0.875rem))]',
      icon: '[:where(&)]:h-[var(--rfr-button-height,var(--input-height,2.5rem))] [:where(&)]:w-[var(--rfr-button-height,var(--input-height,2.5rem))] [:where(&)]:text-[length:var(--rfr-button-font-size,var(--font-size-sm,0.875rem))] [&[data-loading]_svg~*]:hidden',
      'icon-sm': '[:where(&)]:h-[var(--rfr-button-height-sm,max(1.5rem,calc(var(--input-height,2.5rem)-0.5rem)))] [:where(&)]:w-[var(--rfr-button-height-sm,max(1.5rem,calc(var(--input-height,2.5rem)-0.5rem)))] [:where(&)]:text-[length:var(--rfr-button-font-size-sm,var(--font-size-xs,0.75rem))] [&[data-loading]_svg~*]:hidden',
      'icon-xs': '[:where(&)]:h-[var(--rfr-button-height-xs,max(1.5rem,calc(var(--input-height,2.5rem)-0.75rem)))] [:where(&)]:w-[var(--rfr-button-height-xs,max(1.5rem,calc(var(--input-height,2.5rem)-0.75rem)))] [:where(&)]:text-[length:var(--rfr-button-font-size-xs,var(--font-size-xs,0.75rem))] [&[data-loading]_svg~*]:hidden',
    },
    touchTarget: {
      true: buttonTouchTargetStyles,
      false: '',
    },
  },
  defaultVariants: {
    variant: 'default',
    size: 'default',
    touchTarget: 'false',
  },
})
