/** A single column definition for the Kanban board. */
export type KanbanColumnDef = {
  /** Unique identifier for this column (matches cards' column id). */
  id: string
  /** Display title of the column (e.g. stage name). */
  title: string
  /** Optional accent color applied via CSS var `--kanban-accent`. */
  accent?: string
  /** Optional note or gate description shown below the column header. */
  note?: string
  /** Most cards the column should hold. The count is shown against it, and says so when there are more. */
  limit?: number
}

export interface KanbanBoardAPI {
  /** ARIA attributes to spread on the board container. */
  ariaProps: { role: 'group'; 'aria-label': string }
  /** Data attributes for styling hooks. */
  dataAttributes: Record<string, string>
}

/**
 * Build the framework-agnostic board props.
 *
 * Returns `role="group"` with a fixed accessible label and data attributes
 * so adapters can style based on state without inlining logic.
 */
export function createKanbanBoard(): KanbanBoardAPI {
  return {
    ariaProps: {
      role: 'group',
      'aria-label': 'Board',
    },
    dataAttributes: {
      'data-component': 'kanban-board',
    },
  }
}

/**
 * Bucket cards into a Map keyed by column id, preserving column order.
 * Columns that have no cards get an empty array entry so callers can always
 * iterate `columns` and look up their bucket safely.
 *
 * @param cards - All cards to distribute.
 * @param getColumnId - Selector that reads the column id from a card.
 * @param columns - Column definitions (determines output order).
 */
export function cardsByColumn<T>(
  cards: T[],
  getColumnId: (c: T) => string,
  columns: KanbanColumnDef[],
): Map<string, T[]> {
  const map = new Map<string, T[]>()
  // Pre-populate every column so empty columns are present.
  for (const col of columns) {
    map.set(col.id, [])
  }
  for (const card of cards) {
    const colId = getColumnId(card)
    const bucket = map.get(colId)
    if (bucket !== undefined) {
      bucket.push(card)
    }
    // Cards referencing unknown columns are silently dropped.
  }
  return map
}

/**
 * Split a card list into a visible slice and an overflow count.
 *
 * @param cards - Full list of cards in the column.
 * @param cap - Maximum visible cards. Defaults to 5.
 */
export function visibleAndOverflow<T>(
  cards: T[],
  cap = 5,
): { visible: T[]; overflow: number } {
  if (cards.length <= cap) {
    return { visible: cards, overflow: 0 }
  }
  return { visible: cards.slice(0, cap), overflow: cards.length - cap }
}

/** The element for the title of a column: a heading of level 1–6, by default 3. */
export function kanbanHeadingTag(level = 3): 'h1' | 'h2' | 'h3' | 'h4' | 'h5' | 'h6' {
  return `h${Math.min(6, Math.max(1, Math.round(level)))}` as 'h3'
}

/** Whether a column holds more cards than it should. A column without a limit never does. */
export function isKanbanColumnOver(count: number, limit: number | undefined): boolean {
  return limit !== undefined && count > limit
}

/**
 * The words of a board, for translation. `{card}`, `{column}`, `{count}`,
 * `{limit}` and `{position}` stand for what they name.
 */
export interface KanbanLabels {
  /** Stands for `{card}` on a board that has no name for its cards. */
  card: string
  /** The button that moves a card. */
  move: string
  /** Heading above the columns in its menu. */
  moveTo: string
  moveUp: string
  moveDown: string
  /** Said once a card stands in its new place. */
  moved: string
  /** Said when a card cannot go where a key sent it. */
  refused: string
  /** The number of cards in a column with a limit. */
  limit: string
  /** Follows that number, and what is said of a move, once there are more. */
  overLimit: string
  /** The button that adds a card. */
  addCard: string
  /** The name of that button. It starts with what the button shows. */
  addCardTo: string
  /** The button for the cards a column leaves out. */
  more: string
}

export const DEFAULT_KANBAN_LABELS: Readonly<KanbanLabels> = Object.freeze({
  card: 'card',
  move: 'Move {card}',
  moveTo: 'Move to',
  moveUp: 'Move up',
  moveDown: 'Move down',
  moved: 'Moved {card} to {column}, {position} of {count}',
  refused: 'Cannot move {card} there',
  limit: '{count} of {limit}',
  overLimit: 'over the limit',
  addCard: 'Add card',
  addCardTo: 'Add card to {column}',
  more: '+{count} more',
})

/** Puts values in the places a label has for them. */
export function fillKanbanLabel(label: string, values: Record<string, string | number>): string {
  return label.replace(/\{(\w+)\}/g, (place, name: string) => String(values[name] ?? place))
}

/** The number of cards in a column with a limit, in words: "4 of 3, over the limit". */
export function kanbanCountLabel(count: number, limit: number, labels: KanbanLabels): string {
  const said = fillKanbanLabel(labels.limit, { count, limit })
  return isKanbanColumnOver(count, limit) ? `${said}, ${labels.overLimit}` : said
}

/** What the icons draw, in a box of 24 by 24: six dots to hold a card by, a warning sign, and a plus. */
export const KANBAN_MOVE_ICON = 'M9 5h.01M9 12h.01M9 19h.01M15 5h.01M15 12h.01M15 19h.01'
export const KANBAN_OVER_ICON =
  'm21.73 18-8-14a2 2 0 0 0-3.48 0l-8 14A2 2 0 0 0 4 21h16a2 2 0 0 0 1.73-3M12 9v4M12 17h.01'
export const KANBAN_ADD_ICON = 'M12 5v14M5 12h14'
