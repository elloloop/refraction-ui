export interface CardGridProps {
  /** How many cards stand side by side at most. Fewer do where there is less room. */
  columns?: number
}

export function createCardGrid(_props: CardGridProps = {}) {
  return {
    dataAttributes: { 'data-slot': 'card-grid' }
  }
}
