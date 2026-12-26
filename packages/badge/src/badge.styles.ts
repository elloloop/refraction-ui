import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property a badge reads. A brand sets any of them; each falls back to the theme's tokens. */
export const badgeTokens: TokenContract = {
  name: 'badge',
  tokens: {
    radius: { variable: '--rfr-badge-radius', fallback: 'var(--badge-radius,9999px)', description: 'Corners' },
    shadow: { variable: '--rfr-badge-shadow', fallback: 'none', description: 'Shadow' },
    'font-weight': { variable: '--rfr-badge-font-weight', fallback: '500', description: 'Weight of the text, as a number' },
    gap: { variable: '--rfr-badge-gap', fallback: '0.25rem', description: 'Room between icon and text' },
    ring: { variable: '--rfr-badge-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring of a badge that is a link or a button' },
    'border-width': { variable: '--rfr-badge-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Outline width' },
    border: { variable: '--rfr-badge-border', fallback: 'transparent', description: 'Outline of a filled badge' },
    'outline-border': { variable: '--rfr-badge-outline-border', fallback: 'hsl(var(--input))', description: 'Outline, outline' },
    bg: { variable: '--rfr-badge-bg', fallback: 'hsl(var(--primary))', description: 'Fill, default' },
    'bg-hover': { variable: '--rfr-badge-bg-hover', fallback: 'hsl(var(--primary)/0.9)', description: 'Fill of a link under the pointer, default' },
    fg: { variable: '--rfr-badge-fg', fallback: 'hsl(var(--primary-foreground))', description: 'Text and icons, default' },
    'secondary-bg': { variable: '--rfr-badge-secondary-bg', fallback: 'hsl(var(--secondary))', description: 'Fill, secondary' },
    'secondary-bg-hover': { variable: '--rfr-badge-secondary-bg-hover', fallback: 'hsl(var(--secondary)/0.8)', description: 'Fill of a link under the pointer, secondary' },
    'secondary-fg': { variable: '--rfr-badge-secondary-fg', fallback: 'hsl(var(--secondary-foreground))', description: 'Text and icons, secondary' },
    'destructive-bg': { variable: '--rfr-badge-destructive-bg', fallback: 'hsl(var(--destructive))', description: 'Fill, destructive' },
    'destructive-bg-hover': { variable: '--rfr-badge-destructive-bg-hover', fallback: 'hsl(var(--destructive)/0.9)', description: 'Fill of a link under the pointer, destructive' },
    'destructive-fg': { variable: '--rfr-badge-destructive-fg', fallback: 'hsl(var(--destructive-foreground))', description: 'Text and icons, destructive' },
    'destructive-font-weight': { variable: '--rfr-badge-destructive-font-weight', fallback: 'calc(var(--rfr-badge-font-weight,500) + 100)', description: 'Weight of the text, destructive. A step heavier than the rest, so that a status is not told by its colour alone' },
    'outline-bg': { variable: '--rfr-badge-outline-bg', fallback: 'transparent', description: 'Fill, outline' },
    'outline-bg-hover': { variable: '--rfr-badge-outline-bg-hover', fallback: 'hsl(var(--accent))', description: 'Fill of a link under the pointer, outline' },
    'outline-fg': { variable: '--rfr-badge-outline-fg', fallback: 'hsl(var(--foreground))', description: 'Text and icons, outline' },
    'success-bg': { variable: '--rfr-badge-success-bg', fallback: 'hsl(var(--success))', description: 'Fill, success' },
    'success-bg-hover': { variable: '--rfr-badge-success-bg-hover', fallback: 'hsl(var(--success)/0.9)', description: 'Fill of a link under the pointer, success' },
    'success-fg': { variable: '--rfr-badge-success-fg', fallback: 'hsl(var(--success-foreground))', description: 'Text and icons, success' },
    'success-font-weight': { variable: '--rfr-badge-success-font-weight', fallback: 'calc(var(--rfr-badge-font-weight,500) + 100)', description: 'Weight of the text, success. A step heavier than the rest, so that a status is not told by its colour alone' },
    'warning-bg': { variable: '--rfr-badge-warning-bg', fallback: 'hsl(var(--warning))', description: 'Fill, warning' },
    'warning-bg-hover': { variable: '--rfr-badge-warning-bg-hover', fallback: 'hsl(var(--warning)/0.9)', description: 'Fill of a link under the pointer, warning' },
    'warning-fg': { variable: '--rfr-badge-warning-fg', fallback: 'hsl(var(--warning-foreground))', description: 'Text and icons, warning' },
    'warning-font-weight': { variable: '--rfr-badge-warning-font-weight', fallback: 'calc(var(--rfr-badge-font-weight,500) + 100)', description: 'Weight of the text, warning. A step heavier than the rest, so that a status is not told by its colour alone' },
    'tertiary-bg': { variable: '--rfr-badge-tertiary-bg', fallback: 'hsl(var(--tertiary,var(--accent-foreground)))', description: 'Fill, tertiary' },
    'tertiary-bg-hover': { variable: '--rfr-badge-tertiary-bg-hover', fallback: 'hsl(var(--tertiary,var(--accent-foreground))/0.9)', description: 'Fill of a link under the pointer, tertiary' },
    'tertiary-fg': { variable: '--rfr-badge-tertiary-fg', fallback: 'hsl(var(--tertiary-foreground,var(--accent)))', description: 'Text and icons, tertiary' },
    'positive-bg': { variable: '--rfr-badge-positive-bg', fallback: 'hsl(var(--positive,var(--success)))', description: 'Fill, positive' },
    'positive-bg-hover': { variable: '--rfr-badge-positive-bg-hover', fallback: 'hsl(var(--positive,var(--success))/0.9)', description: 'Fill of a link under the pointer, positive' },
    'positive-fg': { variable: '--rfr-badge-positive-fg', fallback: 'hsl(var(--positive-foreground,var(--success-foreground)))', description: 'Text and icons, positive' },
    'positive-font-weight': { variable: '--rfr-badge-positive-font-weight', fallback: 'calc(var(--rfr-badge-font-weight,500) + 100)', description: 'Weight of the text, positive. A step heavier than the rest, so that a status is not told by its colour alone' },
    'caution-bg': { variable: '--rfr-badge-caution-bg', fallback: 'hsl(var(--caution,var(--warning)))', description: 'Fill, caution' },
    'caution-bg-hover': { variable: '--rfr-badge-caution-bg-hover', fallback: 'hsl(var(--caution,var(--warning))/0.9)', description: 'Fill of a link under the pointer, caution' },
    'caution-fg': { variable: '--rfr-badge-caution-fg', fallback: 'hsl(var(--caution-foreground,var(--warning-foreground)))', description: 'Text and icons, caution' },
    'caution-font-weight': { variable: '--rfr-badge-caution-font-weight', fallback: 'calc(var(--rfr-badge-font-weight,500) + 100)', description: 'Weight of the text, caution. A step heavier than the rest, so that a status is not told by its colour alone' },
    'done-bg': { variable: '--rfr-badge-done-bg', fallback: 'hsl(var(--done,var(--info)))', description: 'Fill, done' },
    'done-bg-hover': { variable: '--rfr-badge-done-bg-hover', fallback: 'hsl(var(--done,var(--info))/0.9)', description: 'Fill of a link under the pointer, done' },
    'done-fg': { variable: '--rfr-badge-done-fg', fallback: 'hsl(var(--info-foreground))', description: 'Text and icons, done' },
    'done-font-weight': { variable: '--rfr-badge-done-font-weight', fallback: 'calc(var(--rfr-badge-font-weight,500) + 100)', description: 'Weight of the text, done. A step heavier than the rest, so that a status is not told by its colour alone' },
    'padding-x-sm': { variable: '--rfr-badge-padding-x-sm', fallback: '0.4375rem', description: 'Room left and right, sm' },
    'padding-y-sm': { variable: '--rfr-badge-padding-y-sm', fallback: '0px', description: 'Room above and below, sm' },
    'font-size-sm': { variable: '--rfr-badge-font-size-sm', fallback: '0.6875rem', description: 'Text size, sm' },
    'padding-x': { variable: '--rfr-badge-padding-x', fallback: '0.5625rem', description: 'Room left and right, default' },
    'padding-y': { variable: '--rfr-badge-padding-y', fallback: '0.125rem', description: 'Room above and below, default' },
    'font-size': { variable: '--rfr-badge-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size, default' },
  },
}

// Only a badge that is a link or a button (`asChild`) answers the pointer: a
// label that lights up looks like something to press.
//
// A status is a step heavier than the other badges, for whoever cannot tell its
// colour.
//
// `:where()` keeps the gap and the width weaker than any class a consumer adds.
export const badgeVariants = cva({
  base: 'inline-flex items-center [:where(&)]:w-fit [:where(&)]:gap-[var(--rfr-badge-gap,0.25rem)] rounded-[var(--rfr-badge-radius,var(--badge-radius,9999px))] border-[length:var(--rfr-badge-border-width,max(1px,var(--border-width,1px)))] border-solid leading-4 [box-shadow:var(--rfr-badge-shadow,none)] transition-colors motion-reduce:transition-none focus-visible:[outline:2px_solid_var(--rfr-badge-ring,hsl(var(--ring)))] focus-visible:[outline-offset:2px]',
  variants: {
    variant: {
      default: '[font-weight:var(--rfr-badge-font-weight,500)] border-[color:var(--rfr-badge-border,transparent)] bg-[var(--rfr-badge-bg,hsl(var(--primary)))] text-[color:var(--rfr-badge-fg,hsl(var(--primary-foreground)))] [:is(a,button)&]:hover:bg-[var(--rfr-badge-bg-hover,hsl(var(--primary)/0.9))]',
      primary: '[font-weight:var(--rfr-badge-font-weight,500)] border-[color:var(--rfr-badge-border,transparent)] bg-[var(--rfr-badge-bg,hsl(var(--primary)))] text-[color:var(--rfr-badge-fg,hsl(var(--primary-foreground)))] [:is(a,button)&]:hover:bg-[var(--rfr-badge-bg-hover,hsl(var(--primary)/0.9))]',
      secondary: '[font-weight:var(--rfr-badge-font-weight,500)] border-[color:var(--rfr-badge-border,transparent)] bg-[var(--rfr-badge-secondary-bg,hsl(var(--secondary)))] text-[color:var(--rfr-badge-secondary-fg,hsl(var(--secondary-foreground)))] [:is(a,button)&]:hover:bg-[var(--rfr-badge-secondary-bg-hover,hsl(var(--secondary)/0.8))]',
      destructive: '[font-weight:var(--rfr-badge-destructive-font-weight,calc(var(--rfr-badge-font-weight,500)_+_100))] border-[color:var(--rfr-badge-border,transparent)] bg-[var(--rfr-badge-destructive-bg,hsl(var(--destructive)))] text-[color:var(--rfr-badge-destructive-fg,hsl(var(--destructive-foreground)))] [:is(a,button)&]:hover:bg-[var(--rfr-badge-destructive-bg-hover,hsl(var(--destructive)/0.9))]',
      outline: '[font-weight:var(--rfr-badge-font-weight,500)] border-[color:var(--rfr-badge-outline-border,hsl(var(--input)))] bg-[var(--rfr-badge-outline-bg,transparent)] text-[color:var(--rfr-badge-outline-fg,hsl(var(--foreground)))] [:is(a,button)&]:hover:bg-[var(--rfr-badge-outline-bg-hover,hsl(var(--accent)))]',
      success: '[font-weight:var(--rfr-badge-success-font-weight,calc(var(--rfr-badge-font-weight,500)_+_100))] border-[color:var(--rfr-badge-border,transparent)] bg-[var(--rfr-badge-success-bg,hsl(var(--success)))] text-[color:var(--rfr-badge-success-fg,hsl(var(--success-foreground)))] [:is(a,button)&]:hover:bg-[var(--rfr-badge-success-bg-hover,hsl(var(--success)/0.9))]',
      warning: '[font-weight:var(--rfr-badge-warning-font-weight,calc(var(--rfr-badge-font-weight,500)_+_100))] border-[color:var(--rfr-badge-border,transparent)] bg-[var(--rfr-badge-warning-bg,hsl(var(--warning)))] text-[color:var(--rfr-badge-warning-fg,hsl(var(--warning-foreground)))] [:is(a,button)&]:hover:bg-[var(--rfr-badge-warning-bg-hover,hsl(var(--warning)/0.9))]',
      tertiary: '[font-weight:var(--rfr-badge-font-weight,500)] border-[color:var(--rfr-badge-border,transparent)] bg-[var(--rfr-badge-tertiary-bg,hsl(var(--tertiary,var(--accent-foreground))))] text-[color:var(--rfr-badge-tertiary-fg,hsl(var(--tertiary-foreground,var(--accent))))] [:is(a,button)&]:hover:bg-[var(--rfr-badge-tertiary-bg-hover,hsl(var(--tertiary,var(--accent-foreground))/0.9))]',
      positive: '[font-weight:var(--rfr-badge-positive-font-weight,calc(var(--rfr-badge-font-weight,500)_+_100))] border-[color:var(--rfr-badge-border,transparent)] bg-[var(--rfr-badge-positive-bg,hsl(var(--positive,var(--success))))] text-[color:var(--rfr-badge-positive-fg,hsl(var(--positive-foreground,var(--success-foreground))))] [:is(a,button)&]:hover:bg-[var(--rfr-badge-positive-bg-hover,hsl(var(--positive,var(--success))/0.9))]',
      caution: '[font-weight:var(--rfr-badge-caution-font-weight,calc(var(--rfr-badge-font-weight,500)_+_100))] border-[color:var(--rfr-badge-border,transparent)] bg-[var(--rfr-badge-caution-bg,hsl(var(--caution,var(--warning))))] text-[color:var(--rfr-badge-caution-fg,hsl(var(--caution-foreground,var(--warning-foreground))))] [:is(a,button)&]:hover:bg-[var(--rfr-badge-caution-bg-hover,hsl(var(--caution,var(--warning))/0.9))]',
      done: '[font-weight:var(--rfr-badge-done-font-weight,calc(var(--rfr-badge-font-weight,500)_+_100))] border-[color:var(--rfr-badge-border,transparent)] bg-[var(--rfr-badge-done-bg,hsl(var(--done,var(--info))))] text-[color:var(--rfr-badge-done-fg,hsl(var(--info-foreground)))] [:is(a,button)&]:hover:bg-[var(--rfr-badge-done-bg-hover,hsl(var(--done,var(--info))/0.9))]',
    },
    size: {
      sm: 'px-[var(--rfr-badge-padding-x-sm,0.4375rem)] py-[var(--rfr-badge-padding-y-sm,0px)] text-[length:var(--rfr-badge-font-size-sm,0.6875rem)]',
      md: 'px-[var(--rfr-badge-padding-x,0.5625rem)] py-[var(--rfr-badge-padding-y,0.125rem)] text-[length:var(--rfr-badge-font-size,var(--font-size-xs,0.75rem))]',
    },
  },
  defaultVariants: {
    variant: 'default',
    size: 'md',
  },
})
