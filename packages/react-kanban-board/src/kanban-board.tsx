import * as React from 'react'
import {
  createKanbanBoard,
  cardsByColumn,
  visibleAndOverflow,
  isKanbanColumnOver,
  kanbanCountLabel,
  kanbanHeadingTag,
  fillKanbanLabel,
  isKanbanCardMovable,
  isKanbanCardPress,
  mountKanbanMover,
  DEFAULT_KANBAN_LABELS,
  KANBAN_ADD_ICON,
  KANBAN_MOVE_ICON,
  KANBAN_MOVE_KEYS,
  KANBAN_OVER_ICON,
  kanbanBoardVariants,
  kanbanColumnVariants,
  kanbanColumnHeaderClass,
  kanbanColumnTitleClass,
  kanbanColumnCountClass,
  kanbanColumnCountOverClass,
  kanbanColumnCountIconClass,
  kanbanAccentBarClass,
  kanbanNoteBarClass,
  kanbanColumnBodyClass,
  kanbanColumnScrollClass,
  kanbanOverflowButtonClass,
  kanbanAddButtonClass,
  kanbanCardVariants,
  kanbanItemVariants,
  kanbanOpenButtonClass,
  kanbanMoveButtonClass,
  kanbanButtonIconClass,
  type KanbanColumnDef,
  type KanbanLabels,
  type KanbanMove,
  type KanbanMover,
  type KanbanMoveRules,
} from '@refraction-ui/kanban-board'
import { cn } from '@refraction-ui/shared'

export type { KanbanColumnDef, KanbanLabels, KanbanMove }

/** Hands an accent to the classes that draw it. */
function accentStyle(
  accent: string | undefined,
  style?: React.CSSProperties,
): React.CSSProperties | undefined {
  return accent ? ({ '--kanban-accent': accent, ...style } as React.CSSProperties) : style
}

function Icon({ path, className, strokeWidth = 2 }: { path: string; className: string; strokeWidth?: number }) {
  return (
    <svg
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth={strokeWidth}
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
      className={className}
    >
      <path d={path} />
    </svg>
  )
}

/** Whether a press on a card opens it. The cards of such a board answer to the pointer without being told. */
const CardsOpenContext = React.createContext(false)

// ---------------------------------------------------------------------------
// KanbanCard
// ---------------------------------------------------------------------------

export interface KanbanCardProps
  extends Omit<React.HTMLAttributes<HTMLDivElement>, 'color' | 'content'> {
  /** Optional accent color for a top border treatment (CSS color value). */
  accent?: string
  /** Whether the card should show hover/click affordance. On by default in a board with `onCardClick`. */
  clickable?: boolean
}

/**
 * KanbanCard — the card surface inside a column.
 *
 * Children define the card content. A `clickable` card with an `onClick` is a
 * button, for the keyboard and for a screen reader too. Give it a `role` of
 * your own when it has links or buttons inside.
 */
export const KanbanCard = React.forwardRef<HTMLDivElement, KanbanCardProps>(
  function KanbanCard(
    { accent, clickable: isClickable, className, style, onKeyDown, children, ...props },
    ref,
  ) {
    const cardsOpen = React.useContext(CardsOpenContext)
    const clickable = isClickable ?? cardsOpen
    const isButton = clickable && props.onClick !== undefined && props.role === undefined

    const handleKeyDown = (event: React.KeyboardEvent<HTMLDivElement>) => {
      onKeyDown?.(event)
      // A key pressed on something inside the card is not for the card.
      if (event.defaultPrevented || event.target !== event.currentTarget) return
      if (event.key === 'Enter' || event.key === ' ') {
        event.preventDefault()
        event.currentTarget.click()
      }
    }

    return (
      <div
        ref={ref}
        role={isButton ? 'button' : undefined}
        tabIndex={isButton ? 0 : undefined}
        onKeyDown={isButton ? handleKeyDown : onKeyDown}
        className={cn(
          kanbanCardVariants({
            clickable: clickable ? 'true' : 'false',
            accent: accent ? 'true' : 'false',
          }),
          className,
        )}
        style={accentStyle(accent, style)}
        data-rfr-kanban-card=""
        {...props}
      >
        {children}
      </div>
    )
  },
)

// ---------------------------------------------------------------------------
// KanbanColumn
// ---------------------------------------------------------------------------

/** What a column and a board both let you choose about a column. */
interface ColumnOptions {
  /** Heading level of a column title, 1–6. Defaults to 3. */
  headingLevel?: number
  /** Lets the cards of a column scroll under its title, once the board has a height. */
  scrollCards?: boolean
  /** Your own words, for a language other than English. */
  labels?: Partial<KanbanLabels>
}

export interface KanbanColumnProps
  extends Omit<React.HTMLAttributes<HTMLDivElement>, 'color' | 'content'>,
    ColumnOptions {
  /** Column definition (id, title, accent, note, limit). */
  def: KanbanColumnDef
  /** Card count shown in the header badge. If omitted, derived from children. */
  count?: number
  /** A header of your own instead of the title and the number of cards. */
  header?: React.ReactNode
  /** What stands below the cards, and stays when they scroll. It takes the place of the button of `onAddCard`. */
  footer?: React.ReactNode
  /** Shows a button below the cards that adds one. */
  onAddCard?: () => void
}

/**
 * KanbanColumn — a single stage column with a header and optional note bar.
 *
 * Place `<KanbanCard>` elements as children. The count badge is derived from
 * `React.Children.count(children)` when `count` is not provided.
 */
export const KanbanColumn = React.forwardRef<HTMLDivElement, KanbanColumnProps>(
  function KanbanColumn(
    { def, count, header, footer, headingLevel, scrollCards = false, labels, onAddCard, className, children, style, ...props },
    ref,
  ) {
    const derivedCount =
      count !== undefined ? count : React.Children.count(children)
    const words = { ...DEFAULT_KANBAN_LABELS, ...labels }

    return (
      <div
        ref={ref}
        className={cn(kanbanColumnVariants({ scroll: scrollCards ? 'true' : 'false' }), className)}
        style={accentStyle(def.accent, style)}
        {...props}
      >
        <ColumnParts
          def={def}
          count={derivedCount}
          header={header}
          headingLevel={headingLevel}
          scrolls={scrollCards}
          labels={words}
          footer={footer ?? (onAddCard && <AddButton def={def} labels={words} onClick={onAddCard} />)}
        >
          {children}
        </ColumnParts>
      </div>
    )
  },
)

/** What stands in a column: its header, accent bar, note, cards and footer. */
function ColumnParts({
  def,
  count,
  header,
  headingLevel,
  scrolls,
  hasButtons = false,
  labels,
  footer,
  children,
}: {
  def: KanbanColumnDef
  count: number
  header?: React.ReactNode
  headingLevel?: number
  scrolls: boolean
  /** Whether each card has a button, which brings the keyboard to all of a list that scrolls. */
  hasButtons?: boolean
  labels: KanbanLabels
  footer?: React.ReactNode
  children?: React.ReactNode
}) {
  const Heading = kanbanHeadingTag(headingLevel)
  return (
    <>
      {header ?? (
        <div className={kanbanColumnHeaderClass}>
          <Heading className={kanbanColumnTitleClass}>{def.title}</Heading>
          <Count count={count} limit={def.limit} labels={labels} />
        </div>
      )}
      <div className={kanbanAccentBarClass} aria-hidden="true" />
      {def.note && <p className={kanbanNoteBarClass}>{def.note}</p>}
      <div
        className={scrolls ? `${kanbanColumnBodyClass} ${kanbanColumnScrollClass}` : kanbanColumnBodyClass}
        data-rfr-kanban-body=""
        {...(scrolls && !hasButtons && { role: 'group', 'aria-label': def.title, tabIndex: 0 })}
      >
        {children}
      </div>
      {footer}
    </>
  )
}

function Count({ count, limit, labels }: { count: number; limit?: number; labels: KanbanLabels }) {
  if (limit === undefined) return <span className={kanbanColumnCountClass}>{count}</span>
  const isOver = isKanbanColumnOver(count, limit)
  return (
    <span className={isOver ? kanbanColumnCountOverClass : kanbanColumnCountClass}>
      {isOver && <Icon path={KANBAN_OVER_ICON} className={kanbanColumnCountIconClass} />}
      <span aria-hidden="true">{`${count}/${limit}`}</span>
      <span className="sr-only">{kanbanCountLabel(count, limit, labels)}</span>
    </span>
  )
}

function AddButton({ def, labels, onClick }: { def: KanbanColumnDef; labels: KanbanLabels; onClick: () => void }) {
  return (
    <button
      type="button"
      className={kanbanAddButtonClass}
      aria-label={fillKanbanLabel(labels.addCardTo, { column: def.title })}
      onClick={onClick}
    >
      <Icon path={KANBAN_ADD_ICON} className={kanbanButtonIconClass} />
      {labels.addCard}
    </button>
  )
}

// ---------------------------------------------------------------------------
// KanbanItem
// ---------------------------------------------------------------------------

/**
 * A card that opens or moves. Its buttons lie over the card and not in it: a
 * button holds nothing else that can be pressed, and a card may have links.
 */
function KanbanItem({
  cardId,
  label,
  movable,
  labels,
  onOpen,
  children,
}: {
  cardId: string
  label?: string
  movable: boolean
  labels: KanbanLabels
  onOpen?: () => void
  children: React.ReactNode
}) {
  const textId = React.useId()
  const shortcuts = movable ? KANBAN_MOVE_KEYS : undefined

  return (
    <div
      className={kanbanItemVariants({ movable: movable ? 'true' : 'false' })}
      data-rfr-kanban-item={cardId}
      data-rfr-kanban-name={label}
      data-rfr-kanban-movable={movable ? '' : undefined}
      onClick={
        onOpen &&
        ((event) => {
          if (isKanbanCardPress(event.target as Element, event.currentTarget)) onOpen()
        })
      }
    >
      <div id={textId}>{children}</div>
      {onOpen && (
        <button
          type="button"
          className={kanbanOpenButtonClass}
          aria-label={label}
          aria-labelledby={label === undefined ? textId : undefined}
          aria-keyshortcuts={shortcuts}
          data-rfr-kanban-open=""
        />
      )}
      {movable && (
        <button
          type="button"
          className={kanbanMoveButtonClass}
          aria-label={fillKanbanLabel(labels.move, { card: label ?? labels.card })}
          aria-describedby={label === undefined ? textId : undefined}
          aria-haspopup="menu"
          aria-expanded={false}
          aria-keyshortcuts={shortcuts}
          data-rfr-kanban-move=""
        >
          <Icon path={KANBAN_MOVE_ICON} className={kanbanButtonIconClass} strokeWidth={3} />
        </button>
      )}
    </div>
  )
}

// ---------------------------------------------------------------------------
// KanbanBoard
// ---------------------------------------------------------------------------

export interface KanbanBoardProps<T>
  extends Omit<React.HTMLAttributes<HTMLDivElement>, 'color' | 'content' | 'onSelect' | 'results'>,
    ColumnOptions {
  /** Column definitions (order determines left-to-right render order). */
  columns: KanbanColumnDef[]
  /** All cards to distribute into columns. */
  cards: T[]
  /** Selector returning the column id for a card. */
  getCardColumnId: (card: T) => string
  /** Selector returning a unique React key for a card. */
  getCardKey: (card: T) => string
  /** The name of a card, for its buttons and for what is said when it moves. */
  getCardLabel?: (card: T) => string
  /** Render a single card inside a column. */
  renderCard: (card: T, columnDef: KanbanColumnDef) => React.ReactNode
  /** Max visible cards per column before showing "+N more". Defaults to 5. */
  cardCap?: number
  /** Called when a card is pressed, and not when a link or a button on it is. Each card is a button then. */
  onCardClick?: (card: T) => void
  /**
   * Lets people move the cards: by dragging, with the button on each card, and
   * with Shift and the arrow keys. It is told of each move. The cards are yours:
   * change them, and the board follows. `applyKanbanMove` does that for a list.
   */
  onCardMove?: (move: KanbanMove) => void
  /** Refuses a move by answering `false`. A card that can go nowhere has no button to move it. */
  canMoveCard?: (move: KanbanMove) => boolean
  /** Override the column header render. Receives the def and card count. */
  columnHeader?: (def: KanbanColumnDef, count: number) => React.ReactNode
  /** What stands below the cards of a column, such as a form for a new one. It takes the place of the button of `onAddCard`; return nothing to keep that. */
  columnFooter?: (def: KanbanColumnDef, count: number) => React.ReactNode
  /** Shows a button below the cards of each column that adds one. */
  onAddCard?: (columnId: string) => void
  /** Called when the user taps "+N more" for a column. */
  onShowMore?: (columnId: string) => void
}

/**
 * KanbanBoard — a generic multi-column stage board.
 *
 * Distributes `cards` into columns defined by `columns` using `getCardColumnId`.
 * Each column caps at `cardCap` (default 5) visible cards and shows a
 * "+N more" button for the overflow.
 *
 * @example
 * ```tsx
 * <KanbanBoard
 *   columns={stages}
 *   cards={candidates}
 *   getCardColumnId={(c) => c.stageId}
 *   getCardKey={(c) => c.id}
 *   getCardLabel={(c) => c.name}
 *   renderCard={(c) => <KanbanCard>{c.name}</KanbanCard>}
 *   onCardClick={(c) => open(c)}
 *   onCardMove={(move) => setCandidates((all) => applyKanbanMove(all, move, access))}
 * />
 * ```
 */
export function KanbanBoard<T>({
  columns,
  cards,
  getCardColumnId,
  getCardKey,
  getCardLabel,
  renderCard,
  cardCap = 5,
  onCardClick,
  onCardMove,
  canMoveCard,
  columnHeader,
  columnFooter,
  onAddCard,
  onShowMore,
  headingLevel,
  scrollCards = false,
  labels,
  className,
  ...props
}: KanbanBoardProps<T>): React.ReactElement {
  const { ariaProps, dataAttributes } = createKanbanBoard()
  const buckets = cardsByColumn(cards, getCardColumnId, columns)
  const words = { ...DEFAULT_KANBAN_LABELS, ...labels }
  const isMovable = onCardMove !== undefined
  const opens = onCardClick !== undefined

  const rootRef = React.useRef<HTMLDivElement | null>(null)
  const moverRef = React.useRef<KanbanMover | null>(null)
  const latest = React.useRef({ onCardMove, canMoveCard, cardCap, words })
  React.useEffect(() => {
    latest.current = { onCardMove, canMoveCard, cardCap, words }
  })
  React.useEffect(() => {
    if (!isMovable || !rootRef.current) return
    const mover = mountKanbanMover(rootRef.current, () => ({
      onMove: (move) => {
        latest.current.onCardMove?.(move)
      },
      canMove: latest.current.canMoveCard,
      cardCap: latest.current.cardCap,
      labels: latest.current.words,
    }))
    moverRef.current = mover
    return () => {
      mover.destroy()
      moverRef.current = null
    }
  }, [isMovable])
  // The cards may stand where one was moved to since the last time.
  React.useEffect(() => moverRef.current?.settle())

  const rules: KanbanMoveRules = {
    columns: columns.map(({ id }) => ({
      id,
      cardIds: visibleAndOverflow(buckets.get(id) ?? [], cardCap).visible.map(getCardKey),
    })),
    cardCap,
    canMove: canMoveCard,
  }

  // React 19 hands on a `ref` with the other props.
  const { ref, ...rest } = props as typeof props & { ref?: React.Ref<HTMLDivElement> }
  const setRoot = React.useCallback(
    (node: HTMLDivElement | null) => {
      rootRef.current = node
      if (typeof ref === 'function') return ref(node)
      if (ref) ref.current = node
    },
    [ref],
  )

  return (
    <div
      ref={setRoot}
      className={cn(kanbanBoardVariants({ movable: isMovable ? 'true' : 'false' }), className)}
      {...ariaProps}
      {...dataAttributes}
      {...rest}
    >
      <CardsOpenContext.Provider value={opens}>
        {columns.map((def) => {
          const colCards = buckets.get(def.id) ?? []
          const { visible, overflow } = visibleAndOverflow(colCards, cardCap)
          const count = colCards.length

          return (
            <div
              key={def.id}
              className={kanbanColumnVariants({
                scroll: scrollCards ? 'true' : 'false',
                movable: isMovable ? 'true' : 'false',
              })}
              style={accentStyle(def.accent)}
              data-rfr-kanban-column={def.id}
              data-rfr-kanban-name={def.title}
              data-rfr-kanban-count={count}
              data-rfr-kanban-full={isKanbanColumnOver(count, def.limit) ? '' : undefined}
            >
              <ColumnParts
                def={def}
                count={count}
                header={columnHeader?.(def, count)}
                headingLevel={headingLevel}
                scrolls={scrollCards}
                hasButtons={opens || isMovable}
                labels={words}
                footer={
                  columnFooter?.(def, count) ??
                  (onAddCard && <AddButton def={def} labels={words} onClick={() => onAddCard(def.id)} />)
                }
              >
                {visible.map((card) => {
                  const cardId = getCardKey(card)
                  const content = renderCard(card, def)
                  if (!isMovable && !onCardClick) return <React.Fragment key={cardId}>{content}</React.Fragment>
                  return (
                    <KanbanItem
                      key={cardId}
                      cardId={cardId}
                      label={getCardLabel?.(card)}
                      movable={isMovable && isKanbanCardMovable(rules, cardId)}
                      labels={words}
                      onOpen={onCardClick && (() => onCardClick(card))}
                    >
                      {content}
                    </KanbanItem>
                  )
                })}

                {overflow > 0 && (
                  <button
                    type="button"
                    className={kanbanOverflowButtonClass}
                    onClick={() => onShowMore?.(def.id)}
                  >
                    {fillKanbanLabel(words.more, { count: overflow })}
                  </button>
                )}
              </ColumnParts>
            </div>
          )
        })}
      </CardsOpenContext.Provider>
    </div>
  )
}
