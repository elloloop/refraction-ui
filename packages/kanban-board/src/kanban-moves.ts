/** A card that goes somewhere else. */
export interface KanbanMove {
  cardId: string
  /** The column it comes from. */
  from: string
  /** The column it goes to: the same one when only the order changes. */
  to: string
  /** Its place in that column once it is there; 0 is the top. */
  index: number
}

/** A column and the cards it shows, from top to bottom. */
export interface KanbanColumnCards {
  id: string
  cardIds: readonly string[]
}

/** What decides where a card can go. */
export interface KanbanMoveRules {
  /** The columns, from first to last. */
  columns: readonly KanbanColumnCards[]
  /** Most cards a column shows. No card is moved to where nobody sees it. */
  cardCap?: number
  /** Refuses a move by answering `false`. */
  canMove?: (move: KanbanMove) => boolean
}

function findCard({ columns }: KanbanMoveRules, cardId: string) {
  for (const [columnIndex, column] of columns.entries()) {
    const index = column.cardIds.indexOf(cardId)
    if (index >= 0) return { column, columnIndex, index }
  }
  return undefined
}

/**
 * The move that brings a card to a place in a column, by default to its top. A
 * place past the end is the last one. There is no move for a card that is there
 * already, and none to a column the board does not have.
 */
export function planKanbanMove(rules: KanbanMoveRules, cardId: string, to: string, index = 0): KanbanMove | undefined {
  const at = findCard(rules, cardId)
  const target = rules.columns.find((column) => column.id === to)
  if (!at || !target) return undefined
  const others = target.cardIds.length - (target === at.column ? 1 : 0)
  const place = Math.max(0, Math.min(index, others, (rules.cardCap ?? Infinity) - 1))
  if (target === at.column && place === at.index) return undefined
  return { cardId, from: at.column.id, to, index: place }
}

/** The keys that move a card, as `aria-keyshortcuts` names them. */
export const KANBAN_MOVE_KEYS = 'Shift+ArrowUp Shift+ArrowDown Shift+ArrowLeft Shift+ArrowRight'

/**
 * The move an arrow key asks for: one place up or down, or to the top of the
 * column beside it. On a page that runs from right to left the next column is
 * on the left.
 */
export function planKanbanMoveForKey(
  rules: KanbanMoveRules,
  cardId: string,
  key: string,
  rtl = false,
): KanbanMove | undefined {
  const at = findCard(rules, cardId)
  if (!at) return undefined
  if (key === 'ArrowUp') return planKanbanMove(rules, cardId, at.column.id, at.index - 1)
  if (key === 'ArrowDown') return planKanbanMove(rules, cardId, at.column.id, at.index + 1)
  if (key !== 'ArrowLeft' && key !== 'ArrowRight') return undefined
  const beside = rules.columns[at.columnIndex + ((key === 'ArrowRight') === rtl ? -1 : 1)]
  return beside && planKanbanMove(rules, cardId, beside.id)
}

/** A row of the menu that moves a card. */
export interface KanbanMoveChoice {
  /** To the top of another column, or one place up or down. */
  kind: 'column' | 'up' | 'down'
  /** Nothing when there is no place in that direction. */
  move?: KanbanMove
  /** Whether it can be chosen. */
  enabled: boolean
}

/** Every move the menu of a card offers: each other column, then up and down. */
export function kanbanMoveChoices(rules: KanbanMoveRules, cardId: string): KanbanMoveChoice[] {
  const at = findCard(rules, cardId)
  if (!at) return []
  const choice = (kind: KanbanMoveChoice['kind'], move: KanbanMove | undefined): KanbanMoveChoice => ({
    kind,
    move,
    enabled: move !== undefined && (rules.canMove?.(move) ?? true),
  })
  return [
    ...rules.columns
      .filter((column) => column !== at.column)
      .map((column) => choice('column', planKanbanMove(rules, cardId, column.id))),
    choice('up', planKanbanMoveForKey(rules, cardId, 'ArrowUp')),
    choice('down', planKanbanMoveForKey(rules, cardId, 'ArrowDown')),
  ]
}

/** Whether a card can go anywhere at all. One that cannot has no button to move it. */
export function isKanbanCardMovable(rules: KanbanMoveRules, cardId: string): boolean {
  // Without a rule every place will do, and there is no need to try them all.
  if (!rules.canMove) return rules.columns.length > 1 || (rules.columns[0]?.cardIds.length ?? 0) > 1
  return kanbanMoveChoices(rules, cardId).some(({ enabled }) => enabled)
}

/** The place at a height among the cards of a column, given without the card that is dragged. */
export function kanbanDropIndex(y: number, cards: readonly { top: number; bottom: number }[]): number {
  return cards.filter(({ top, bottom }) => y > (top + bottom) / 2).length
}

/** How near an edge a dragged card makes the board scroll, in px. */
const SCROLL_EDGE = 48
/** How far it scrolls in one frame at the very edge, in px. */
const SCROLL_MOST = 14

/**
 * How far to scroll in one frame while a card is dragged at `at`, between the
 * two ends of what is seen: less than 0 towards the start, 0 away from both
 * ends, and more the nearer it gets.
 */
export function kanbanEdgeScroll(at: number, start: number, end: number): number {
  const edge = Math.min(SCROLL_EDGE, (end - start) / 4)
  if (edge <= 0) return 0
  const past = Math.max(start + edge - at, at - (end - edge))
  if (past <= 0) return 0
  const step = Math.ceil(SCROLL_MOST * Math.min(1, past / edge))
  return at < start + edge ? -step : step
}

/** How to read a card, and how to write its column. */
export interface KanbanCardAccess<T> {
  getCardKey: (card: T) => string
  getCardColumnId: (card: T) => string
  /** The card as it is in another column. */
  setCardColumnId: (card: T, columnId: string) => T
}

/**
 * The cards after a move, as a new list: the moved card has its new column and
 * stands in its new place, and all others keep their order.
 */
export function applyKanbanMove<T>(
  cards: readonly T[],
  move: KanbanMove,
  { getCardKey, getCardColumnId, setCardColumnId }: KanbanCardAccess<T>,
): T[] {
  const from = cards.findIndex((card) => getCardKey(card) === move.cardId)
  if (from < 0) return [...cards]
  const next = cards.filter((_, index) => index !== from)
  const below = next.filter((card) => getCardColumnId(card) === move.to)[move.index]
  next.splice(below === undefined ? next.length : next.indexOf(below), 0, setCardColumnId(cards[from], move.to))
  return next
}
