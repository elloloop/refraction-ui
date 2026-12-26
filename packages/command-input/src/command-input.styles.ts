import { touchTextClass } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property a command input reads. A brand sets any of them; each falls back to the theme's tokens. */
export const commandInputTokens: TokenContract = {
  name: 'command-input',
  tokens: {
    bg: { variable: '--rfr-command-input-bg', fallback: 'hsl(var(--background))', description: 'Fill' },
    fg: { variable: '--rfr-command-input-fg', fallback: 'hsl(var(--foreground))', description: 'Text' },
    placeholder: { variable: '--rfr-command-input-placeholder', fallback: 'hsl(var(--placeholder,var(--muted-foreground)))', description: 'Placeholder text' },
    border: { variable: '--rfr-command-input-border', fallback: 'hsl(var(--input))', description: 'Outline' },
    'border-hover': { variable: '--rfr-command-input-border-hover', fallback: 'hsl(var(--foreground)/0.25)', description: 'Outline under the pointer' },
    'border-invalid': { variable: '--rfr-command-input-border-invalid', fallback: 'hsl(var(--destructive-text,var(--destructive)))', description: 'Outline and focus ring while invalid' },
    'border-width': { variable: '--rfr-command-input-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Outline width' },
    ring: { variable: '--rfr-command-input-ring', fallback: 'hsl(var(--ring))', description: 'Focus ring' },
    radius: { variable: '--rfr-command-input-radius', fallback: 'calc(var(--radius)-2px)', description: 'Corners' },
    shadow: { variable: '--rfr-command-input-shadow', fallback: 'var(--shadow-sm)', description: 'Shadow' },
    height: { variable: '--rfr-command-input-height', fallback: 'var(--input-height,2.5rem)', description: 'Least height; it grows with the text' },
    'padding-x': { variable: '--rfr-command-input-padding-x', fallback: '0.75rem', description: 'Room left and right' },
    'padding-y': { variable: '--rfr-command-input-padding-y', fallback: 'calc((var(--rfr-command-input-height,var(--input-height,2.5rem)) - 1lh)/2 - var(--rfr-command-input-border-width,max(1px,var(--border-width,1px))))', description: 'Room above and below; centres a single line in the least height' },
    'font-size': { variable: '--rfr-command-input-font-size', fallback: 'var(--font-size-sm,0.875rem)', description: 'Text size' },
    'disabled-opacity': { variable: '--rfr-command-input-disabled-opacity', fallback: 'var(--disabled-opacity,0.5)', description: 'Opacity while disabled' },
  },
}

/** Holds the field and whatever opens under it. */
export const commandInputWrapperClass = 'relative w-full'

/**
 * The text a person types into: an editable element that looks like every
 * other field and grows with its text. While it is empty it shows a
 * `placeholder` attribute. `aria-invalid` and `aria-disabled` show on it.
 */
export const commandInputFieldClass =
  `min-h-[var(--rfr-command-input-height,var(--input-height,2.5rem))] w-full cursor-text whitespace-pre-wrap break-words rounded-[var(--rfr-command-input-radius,calc(var(--radius)-2px))] border-[length:var(--rfr-command-input-border-width,max(1px,var(--border-width,1px)))] border-solid border-[color:var(--rfr-command-input-border,hsl(var(--input)))] bg-[var(--rfr-command-input-bg,hsl(var(--background)))] px-[var(--rfr-command-input-padding-x,0.75rem)] py-[var(--rfr-command-input-padding-y,calc((var(--rfr-command-input-height,var(--input-height,2.5rem))_-_1lh)/2_-_var(--rfr-command-input-border-width,max(1px,var(--border-width,1px)))))] text-[length:var(--rfr-command-input-font-size,var(--font-size-sm,0.875rem))] [--typed-text-size:var(--rfr-command-input-font-size,var(--font-size-sm,0.875rem))] leading-5 text-[color:var(--rfr-command-input-fg,hsl(var(--foreground)))] [box-shadow:var(--rfr-command-input-shadow,var(--shadow-sm))] transition-[color,background-color,border-color] motion-reduce:transition-none hover:[&:not([aria-disabled=true]):not([aria-invalid=true])]:border-[color:var(--rfr-command-input-border-hover,hsl(var(--foreground)/0.25))] focus-visible:[outline:2px_solid_var(--rfr-command-input-ring,hsl(var(--ring)))] focus-visible:[outline-offset:-1px] aria-[invalid=true]:border-[color:var(--rfr-command-input-border-invalid,hsl(var(--destructive-text,var(--destructive))))] aria-[invalid=true]:focus-visible:[outline:2px_solid_var(--rfr-command-input-border-invalid,hsl(var(--destructive-text,var(--destructive))))] aria-disabled:cursor-not-allowed aria-disabled:opacity-[var(--rfr-command-input-disabled-opacity,var(--disabled-opacity,0.5))] empty:before:pointer-events-none empty:before:text-[color:var(--rfr-command-input-placeholder,hsl(var(--placeholder,var(--muted-foreground))))] empty:before:content-[attr(placeholder)] ${touchTextClass}`
