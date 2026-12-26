import type { TokenContract } from '@refraction-ui/shared'

/**
 * Every custom property a highlighted match reads. A brand sets any of them;
 * each falls back to the theme's tokens.
 */
export const highlightTextTokens: TokenContract = {
  name: 'highlight-text',
  tokens: {
    bg: { variable: '--rfr-highlight-text-bg', fallback: 'hsl(var(--warning))', description: 'Fill of a match' },
    fg: { variable: '--rfr-highlight-text-fg', fallback: 'hsl(var(--warning-foreground))', description: 'Letters of a match' },
    'font-weight': { variable: '--rfr-highlight-text-font-weight', fallback: '600', description: 'Weight of a match. `inherit` keeps the text from moving while a person types a search' },
    radius: { variable: '--rfr-highlight-text-radius', fallback: 'min(var(--radius),0.1875em)', description: 'Corners of a match' },
    spread: { variable: '--rfr-highlight-text-spread', fallback: '1px', description: 'How far the fill reaches past the letters. It takes no room' },
  },
}

/**
 * A highlighted match.
 *
 * Colour: `--warning` / `--warning-foreground` is the only existing token pair
 * that (a) clears WCAG AA (≥ 5.9:1, most themes ≥ 7.7:1) in every built-in
 * theme in both light and dark, and (b) stays distinct from `--accent`, the
 * active-row colour of menus and command lists that compose this component —
 * an accent highlight would vanish on the active row.
 *
 * Not colour alone: matches are also semibold, which survives greyscale,
 * colour-blindness and forced-colours modes. `box-decoration-clone` keeps the
 * rounded background intact when a match wraps across lines.
 */
export const highlightTextMarkClass = [
  'rounded-[var(--rfr-highlight-text-radius,min(var(--radius),0.1875em))]',
  'bg-[var(--rfr-highlight-text-bg,hsl(var(--warning)))]',
  '[box-shadow:0_0_0_var(--rfr-highlight-text-spread,1px)_var(--rfr-highlight-text-bg,hsl(var(--warning)))]',
  'text-[color:var(--rfr-highlight-text-fg,hsl(var(--warning-foreground)))]',
  '[font-weight:var(--rfr-highlight-text-font-weight,600)]',
  'box-decoration-clone',
].join(' ')
