import { cva } from '@refraction-ui/shared'
import type { TokenContract } from '@refraction-ui/shared'

/** Every custom property a card grid reads. */
export const cardGridTokens: TokenContract = {
  name: 'card-grid',
  tokens: {
    gap: { variable: '--rfr-card-grid-gap', fallback: '1rem', description: 'Room between the cards' },
    columns: { variable: '--rfr-card-grid-columns', fallback: '3', description: 'How many cards stand side by side at most; the `columns` prop sets it' },
    'min-width': { variable: '--rfr-card-grid-min-width', fallback: '14rem', description: 'A card never gets narrower than this; fewer stand side by side instead' },
  },
}

/**
 * A column is as wide as `columns` of them allow, but never under the minimum:
 * the grid answers to the room it has, not to the width of the window.
 *
 * `[:where(&)]:` gives a class no specificity, so a consumer's own grid
 * classes win, whatever the order in the stylesheet.
 */
export const cardGridVariants = cva({
  base: '[:where(&)]:grid [:where(&)]:gap-[var(--rfr-card-grid-gap,1rem)] [:where(&)]:grid-cols-[repeat(auto-fill,minmax(max(min(100%,var(--rfr-card-grid-min-width,14rem)),calc((100%_-_(var(--rfr-card-grid-columns,3)_-_1)_*_var(--rfr-card-grid-gap,1rem))_/_var(--rfr-card-grid-columns,3))),1fr))]',
})
