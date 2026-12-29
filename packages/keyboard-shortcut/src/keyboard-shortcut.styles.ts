import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property a shortcut badge reads. A brand sets any of them; each falls back to the theme's tokens. */
export const keyboardShortcutTokens: TokenContract = {
  name: 'keyboard-shortcut',
  tokens: {
    bg: { variable: '--rfr-keyboard-shortcut-bg', fallback: 'hsl(var(--muted))', description: 'Fill' },
    fg: { variable: '--rfr-keyboard-shortcut-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Text' },
    border: { variable: '--rfr-keyboard-shortcut-border', fallback: 'color-mix(in srgb,hsl(var(--muted-foreground)) 25%,transparent)', description: 'Outline; many themes give a line the colour of the fill' },
    'border-width': { variable: '--rfr-keyboard-shortcut-border-width', fallback: 'max(1px,var(--border-width,1px))', description: 'Outline width' },
    radius: { variable: '--rfr-keyboard-shortcut-radius', fallback: 'min(calc(var(--radius)-2px),0.375rem)', description: 'Corners' },
    height: { variable: '--rfr-keyboard-shortcut-height', fallback: '1.25rem', description: 'Height, and the least width' },
    'padding-x': { variable: '--rfr-keyboard-shortcut-padding-x', fallback: '0.3125rem', description: 'Room left and right' },
    gap: { variable: '--rfr-keyboard-shortcut-gap', fallback: '0.25rem', description: 'Room between a key and the plus sign' },
    'font-family': { variable: '--rfr-keyboard-shortcut-font-family', fallback: 'inherit', description: 'Typeface' },
    'font-size': { variable: '--rfr-keyboard-shortcut-font-size', fallback: 'var(--font-size-xs,0.75rem)', description: 'Text size' },
    'font-weight': { variable: '--rfr-keyboard-shortcut-font-weight', fallback: '500', description: 'Weight of the text, as a number' },
    'separator-fg': { variable: '--rfr-keyboard-shortcut-separator-fg', fallback: 'hsl(var(--muted-foreground))', description: 'Plus sign between two keys' },
  },
}

/** A key, or a whole shortcut written as one word, as in ⌘K. */
export const shortcutKeyStyles =
  'inline-flex h-[var(--rfr-keyboard-shortcut-height,1.25rem)] min-w-[var(--rfr-keyboard-shortcut-height,1.25rem)] items-center justify-center whitespace-nowrap rounded-[var(--rfr-keyboard-shortcut-radius,min(calc(var(--radius)-2px),0.375rem))] border-[length:var(--rfr-keyboard-shortcut-border-width,max(1px,var(--border-width,1px)))] border-solid border-[color:var(--rfr-keyboard-shortcut-border,color-mix(in_srgb,hsl(var(--muted-foreground))_25%,transparent))] bg-[var(--rfr-keyboard-shortcut-bg,hsl(var(--muted)))] px-[var(--rfr-keyboard-shortcut-padding-x,0.3125rem)] [font-family:var(--rfr-keyboard-shortcut-font-family,inherit)] text-[length:var(--rfr-keyboard-shortcut-font-size,var(--font-size-xs,0.75rem))] [font-weight:var(--rfr-keyboard-shortcut-font-weight,500)] leading-none tracking-wide text-[color:var(--rfr-keyboard-shortcut-fg,hsl(var(--muted-foreground)))]'

/** The badge around a shortcut that is written as one word. */
export const shortcutBadgeStyles = shortcutKeyStyles

/** The row around the keys of a shortcut that has a badge for each. */
export const shortcutComboStyles =
  'inline-flex flex-wrap items-center gap-[var(--rfr-keyboard-shortcut-gap,0.25rem)] [font-family:var(--rfr-keyboard-shortcut-font-family,inherit)]'

export const shortcutSeparatorStyles =
  'text-[length:var(--rfr-keyboard-shortcut-font-size,var(--font-size-xs,0.75rem))] [font-weight:var(--rfr-keyboard-shortcut-font-weight,500)] leading-none text-[color:var(--rfr-keyboard-shortcut-separator-fg,hsl(var(--muted-foreground)))]'
