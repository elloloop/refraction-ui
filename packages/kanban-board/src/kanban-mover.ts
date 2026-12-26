import { createLiveRegion, generateId, placeBeside, returnMenuFocus } from '@refraction-ui/shared'
import { fillKanbanLabel, type KanbanLabels } from './kanban-board.js'
import {
  kanbanDropIndex,
  kanbanEdgeScroll,
  kanbanMoveChoices,
  planKanbanMove,
  planKanbanMoveForKey,
  type KanbanMove,
  type KanbanMoveRules,
} from './kanban-moves.js'
import {
  kanbanDragClass,
  kanbanDropLineClass,
  kanbanMenuClass,
  kanbanMenuItemClass,
  kanbanMenuLabelClass,
  kanbanMenuSeparatorClass,
} from './kanban-board.styles.js'

/*
 * What an adapter writes on the parts of a board, for the mover to find them:
 *
 *   data-rfr-kanban-column="<id>"   a column, with `data-rfr-kanban-name`,
 *                                   `-count` and, when it is over its limit, `-full`
 *   data-rfr-kanban-body            what holds its cards
 *   data-rfr-kanban-item="<id>"     a card, with `data-rfr-kanban-name`, and
 *                                   `data-rfr-kanban-movable` unless it stays
 *   data-rfr-kanban-open            the button that opens it
 *   data-rfr-kanban-move            the button that moves it
 */
const COLUMN = '[data-rfr-kanban-column]'
const BODY = '[data-rfr-kanban-body]'
const ITEM = '[data-rfr-kanban-item]'
const MOVABLE = '[data-rfr-kanban-movable]'
const OPEN = '[data-rfr-kanban-open]'
const MOVE = '[data-rfr-kanban-move]'

/** What is pressed for its own sake. A press on it is not one on the card. */
const CONTROL =
  'a[href],button,input,select,textarea,summary,label,[role="button"],[role="link"],[role="menuitem"],[contenteditable]:not([contenteditable="false"])'
/** Where Shift and an arrow select text. */
const TEXT_FIELD = 'input,select,textarea,[contenteditable]:not([contenteditable="false"])'

/** How far a press goes before it is a drag, in px. */
const DRAG_DISTANCE = 5
/** How long a finger rests on a card before it lifts it, in ms. One that moves sooner scrolls. */
const HOLD_MS = 250
/** How far a resting finger may stray, in px. */
const HOLD_DISTANCE = 8
/** How far outside the board a card can still be dropped, in px. */
const DROP_REACH = 32
/** Between a card and the line above or below it at the end of a column, in px. */
const LINE_OFFSET = 4
/** Between a button and its menu, in px. */
const MENU_OFFSET = 4

export interface KanbanMoverOptions {
  /** Told of each move. Whoever owns the cards then changes them. `false` says that the card stays where it is. */
  onMove: (move: KanbanMove) => boolean | void
  /** Refuses a move by answering `false`. */
  canMove?: (move: KanbanMove) => boolean
  /** Most cards a column shows. */
  cardCap?: number
  labels: KanbanLabels
}

export interface KanbanMover {
  /**
   * Call it whenever the board has been drawn again. Once the card that was
   * asked to move stands somewhere else, it says so to a screen reader and
   * gives the card the focus back.
   */
  settle(): void
  destroy(): void
}

/** Whether a press on `target` is one on the card in `item`, and not on something in it that is pressed for its own sake. */
export function isKanbanCardPress(target: Element, item: Element): boolean {
  if (!item.contains(target)) return false
  const control = target.closest(CONTROL)
  return control === null || !item.contains(control) || control.matches(OPEN)
}

/**
 * Lets people move the cards of a board: with a mouse, with a finger, with
 * Shift and the arrow keys, and with the menu of the button on each card. It
 * reports a move and changes nothing itself. `options` is read anew each time.
 */
export function mountKanbanMover(root: HTMLElement, options: () => KanbanMoverOptions): KanbanMover {
  const region = createLiveRegion()
  // A region has to be on the page before it is given something to say.
  region.announce('')

  const columns = () => Array.from(root.querySelectorAll<HTMLElement>(COLUMN))
  const items = (column: Element) => Array.from(column.querySelectorAll<HTMLElement>(`${ITEM}:not([hidden])`))
  const cardIdOf = (item: HTMLElement) => item.dataset.rfrKanbanItem ?? ''
  const nameOf = (item: HTMLElement | undefined) => item?.dataset.rfrKanbanName || options().labels.card
  const itemOf = (cardId: string) =>
    columns()
      .flatMap(items)
      .find((item) => cardIdOf(item) === cardId)
  const isRtl = () => getComputedStyle(root).direction === 'rtl'
  const rules = (): KanbanMoveRules => ({
    columns: columns().map((column) => ({
      id: column.dataset.rfrKanbanColumn ?? '',
      cardIds: items(column).map(cardIdOf),
    })),
    cardCap: options().cardCap,
    canMove: options().canMove,
  })

  // ------------------------------------------------------------- Asking

  let asked: { move: KanbanMove; index: number; focus?: string } | undefined

  function ask(move: KanbanMove) {
    const { canMove, onMove, labels } = options()
    const item = itemOf(move.cardId)
    const active = document.activeElement
    const index = rules().columns.find(({ id }) => id === move.from)?.cardIds.indexOf(move.cardId) ?? -1
    // In another column the card is drawn anew, and what had the focus is gone.
    asked = { move, index, focus: item?.contains(active) ? (active?.matches(OPEN) ? OPEN : MOVE) : undefined }
    if ((canMove?.(move) ?? true) && onMove(move) !== false) return
    asked = undefined
    region.announce(fillKanbanLabel(labels.refused, { card: nameOf(item) }))
  }

  function settle() {
    if (!asked) return
    const { move, index: before, focus } = asked
    const item = itemOf(move.cardId)
    const column = item?.closest<HTMLElement>(COLUMN)
    if (!item || !column) return
    const index = items(column).indexOf(item)
    const { rfrKanbanColumn: id, rfrKanbanName: name = '', rfrKanbanCount: count = '' } = column.dataset
    if (id !== move.to || (id === move.from && index === before)) return
    asked = undefined
    const active = document.activeElement
    if (focus && (!active || active === document.body)) item.querySelector<HTMLElement>(focus)?.focus()
    const { labels } = options()
    const said = fillKanbanLabel(labels.moved, { card: nameOf(item), column: name, position: index + 1, count })
    region.announce(column.dataset.rfrKanbanFull === undefined ? said : `${said}, ${labels.overLimit}`)
  }

  // ------------------------------------------------------------- Dragging

  interface Press {
    pointerId: number
    item: HTMLElement
    x: number
    y: number
    /** A finger on the card itself: it may be about to scroll. */
    waits: boolean
    timer?: ReturnType<typeof setTimeout>
  }
  interface Drag {
    item: HTMLElement
    /** The copy under the pointer, and where in it the pointer holds it. */
    copy: HTMLElement
    grip: { x: number; y: number }
    line: HTMLElement
    over?: HTMLElement
    move?: KanbanMove
    frame: number
  }
  let press: Press | undefined
  let drag: Drag | undefined

  /** Shows an element over everything, a dialog around the board included. It stays in the board, for its properties. */
  function putOnTop(element: HTMLElement) {
    Object.assign(element.style, { position: 'fixed', inset: '0 auto auto 0', margin: '0' })
    root.append(element)
    if (typeof element.showPopover !== 'function') return
    element.setAttribute('popover', 'manual')
    element.showPopover()
  }

  function lift() {
    // The board may have been drawn anew since the press.
    if (!press?.item.isConnected) return stopDrag()
    clearTimeout(press.timer)
    closeMenu()
    const { item } = press
    const box = item.getBoundingClientRect()
    const copy = item.cloneNode(true) as HTMLElement
    for (const element of [copy, ...copy.querySelectorAll('*')]) {
      // An id is there once, and a second radio button of a name takes the choice from the first.
      for (const name of ['id', 'name', 'data-rfr-kanban-item', 'data-rfr-kanban-movable']) element.removeAttribute(name)
    }
    copy.classList.add(...kanbanDragClass.split(' '))
    copy.setAttribute('aria-hidden', 'true')
    copy.setAttribute('inert', '')
    Object.assign(copy.style, {
      width: `${box.width}px`,
      height: `${box.height}px`,
      // What the browser gives a popover of its own.
      padding: '0',
      border: '0',
      background: 'none',
      color: 'inherit',
      overflow: 'visible',
    })
    const line = document.createElement('div')
    line.className = kanbanDropLineClass
    line.setAttribute('aria-hidden', 'true')
    line.style.visibility = 'hidden'
    putOnTop(line)
    putOnTop(copy)
    item.dataset.rfrKanbanDragged = ''
    root.dataset.rfrKanbanDragging = ''
    const grip = { x: press.x - box.left, y: press.y - box.top }
    drag = { item, copy, line, grip, frame: requestAnimationFrame(follow) }
    aim()
  }

  /** Brings the card to the pointer, and shows where it would land. */
  function aim() {
    if (!drag || !press) return
    const { item, copy, line, grip } = drag
    // Somebody else took the card away.
    if (!item.isConnected) return stopDrag()
    const { x, y } = press
    copy.style.transform = `translate(${x - grip.x}px, ${y - grip.y}px)`

    const board = root.getBoundingClientRect()
    const isNear =
      x > board.left - DROP_REACH && x < board.right + DROP_REACH && y > board.top - DROP_REACH && y < board.bottom + DROP_REACH
    const away = (column: Element) => {
      const { left, right } = column.getBoundingClientRect()
      return Math.max(left - x, x - right, 0)
    }
    const column = isNear ? columns().sort((a, b) => away(a) - away(b))[0] : undefined
    const others = column ? items(column).filter((other) => other !== item) : []
    const boxes = others.map((other) => other.getBoundingClientRect())
    const asks =
      column && planKanbanMove(rules(), cardIdOf(item), column.dataset.rfrKanbanColumn ?? '', kanbanDropIndex(y, boxes))
    drag.move = asks && (options().canMove?.(asks) ?? true) ? asks : undefined

    const over = drag.move && column
    if (over !== drag.over) {
      delete drag.over?.dataset.rfrKanbanOver
      if (over) over.dataset.rfrKanbanOver = ''
      drag.over = over
    }
    const body = over?.querySelector(BODY)?.getBoundingClientRect()
    line.style.visibility = body ? 'visible' : 'hidden'
    if (!body || !drag.move) return
    const above: DOMRect | undefined = boxes[drag.move.index - 1]
    const below: DOMRect | undefined = boxes[drag.move.index]
    const { left, width } = above ?? below ?? body
    let at = body.top
    if (above && below) at = (above.bottom + below.top) / 2
    else if (above) at = above.bottom + LINE_OFFSET
    else if (below) at = below.top - LINE_OFFSET
    // Beside a card that is scrolled out of sight the line stays at the edge.
    at = Math.max(body.top - LINE_OFFSET, Math.min(at, body.bottom + LINE_OFFSET)) - line.offsetHeight / 2
    line.style.width = `${width}px`
    line.style.transform = `translate(${left}px, ${at}px)`
  }

  /** Scrolls while the card is held near an edge, frame by frame. */
  function follow() {
    if (!drag || !press) return
    drag.frame = requestAnimationFrame(follow)
    if (scrollAtEdges(drag, press)) aim()
  }

  function scrollAtEdges({ over, item }: Drag, { x, y }: Press): boolean {
    const board = root.getBoundingClientRect()
    if (y < board.top - DROP_REACH || y > board.bottom + DROP_REACH) return false
    const { scrollLeft } = root
    root.scrollLeft += kanbanEdgeScroll(x, Math.max(0, board.left), Math.min(window.innerWidth, board.right))
    let hasScrolled = root.scrollLeft !== scrollLeft
    // The cards of the column first, then whatever they are in.
    let scroller: Element | null = (over ?? item.closest(COLUMN))?.querySelector(BODY) ?? null
    for (; scroller; scroller = scroller.parentElement) {
      const isPage = scroller === document.scrollingElement
      if (!isPage && !/auto|scroll/.test(getComputedStyle(scroller).overflowY)) continue
      const box = isPage ? { top: 0, bottom: window.innerHeight } : scroller.getBoundingClientRect()
      const { scrollTop } = scroller
      scroller.scrollTop += kanbanEdgeScroll(y, Math.max(0, box.top), Math.min(window.innerHeight, box.bottom))
      if (scroller.scrollTop === scrollTop) continue
      hasScrolled = true
      break
    }
    return hasScrolled
  }

  function stopDrag() {
    if (press) clearTimeout(press.timer)
    press = undefined
    for (const [type, listener] of dragListeners) window.removeEventListener(type, listener, true)
    if (!drag) return
    cancelAnimationFrame(drag.frame)
    drag.copy.remove()
    drag.line.remove()
    delete drag.item.dataset.rfrKanbanDragged
    delete drag.over?.dataset.rfrKanbanOver
    delete root.dataset.rfrKanbanDragging
    drag = undefined
  }

  function onPointerDown(event: PointerEvent) {
    // The end of the last press was never told.
    if (press?.pointerId === event.pointerId) stopDrag()
    if (press || event.button !== 0 || event.isPrimary === false) return
    const target = event.target as Element
    const item = target.closest<HTMLElement>(MOVABLE)
    if (!item || !root.contains(item)) return
    const isOnButton = target.closest(MOVE) !== null
    // A card that is a button itself is still a card to drag.
    const control = target.closest(CONTROL)
    if (!isOnButton && control && item.contains(control) && !control.matches('[data-rfr-kanban-card]')) return
    press = {
      pointerId: event.pointerId,
      item,
      x: event.clientX,
      y: event.clientY,
      waits: event.pointerType === 'touch' && !isOnButton,
    }
    if (press.waits) press.timer = setTimeout(lift, HOLD_MS)
    for (const [type, listener] of dragListeners) window.addEventListener(type, listener, true)
  }

  function onPointerMove(event: PointerEvent) {
    if (!press || event.pointerId !== press.pointerId) return
    // Let go where the page could not see it, in a menu of the system for one.
    if (event.buttons === 0) return stopDrag()
    const { clientX: x, clientY: y } = event
    if (!drag) {
      const distance = Math.hypot(x - press.x, y - press.y)
      if (press.waits) {
        if (distance > HOLD_DISTANCE) stopDrag()
        return
      }
      if (distance < DRAG_DISTANCE) return
      lift()
      if (!drag) return
    }
    // `lift` measures from where the press began, so that the card does not jump.
    press.x = x
    press.y = y
    aim()
  }

  function onPointerUp(event: PointerEvent) {
    if (!press || event.pointerId !== press.pointerId) return
    if (!drag) return stopDrag()
    press.x = event.clientX
    press.y = event.clientY
    aim()
    const move = drag?.move
    stopDrag()
    // The click that ends a drag opens neither the card nor its menu.
    const swallow = (click: Event) => {
      click.preventDefault()
      click.stopPropagation()
    }
    window.addEventListener('click', swallow, { capture: true, once: true })
    setTimeout(() => window.removeEventListener('click', swallow, true))
    if (move) ask(move)
  }

  function onBlur(event: Event) {
    if (event.target === window) stopDrag()
  }

  function onEscape(event: KeyboardEvent) {
    if (!drag || event.key !== 'Escape') return
    event.preventDefault()
    // A dialog around the board stays open.
    event.stopPropagation()
    stopDrag()
  }

  const dragListeners: [string, EventListener][] = [
    ['pointermove', onPointerMove as EventListener],
    ['pointerup', onPointerUp as EventListener],
    ['pointercancel', stopDrag],
    ['blur', onBlur],
    ['keydown', onEscape as EventListener],
  ]

  /** While a card is held: no text is chosen, no image dragged, no page scrolled and no menu of the system opened. */
  function onHeld(event: Event) {
    const isHeld = event.type === 'touchmove' || event.type === 'contextmenu' ? drag : press
    if (isHeld && event.cancelable) event.preventDefault()
  }

  // ------------------------------------------------------------- Keys

  function onKeyDown(event: KeyboardEvent) {
    if (event.defaultPrevented || !event.shiftKey || event.altKey || event.ctrlKey || event.metaKey) return
    if (!event.key.startsWith('Arrow')) return
    const target = event.target as Element
    const item = target.closest<HTMLElement>(MOVABLE)
    if (!item || !root.contains(item) || target.closest(TEXT_FIELD)) return
    event.preventDefault()
    const move = planKanbanMoveForKey(rules(), cardIdOf(item), event.key, isRtl())
    if (move) ask(move)
  }

  // ------------------------------------------------------------- Menu

  let menu: { element: HTMLElement; button: HTMLElement } | undefined

  function part(role: string | undefined, className: string, text?: string) {
    const element = document.createElement('div')
    if (role) element.setAttribute('role', role)
    element.className = className
    if (text !== undefined) element.textContent = text
    return element
  }

  function openMenu(button: HTMLElement) {
    closeMenu()
    const item = button.closest<HTMLElement>(ITEM)
    if (!item) return
    const { labels } = options()
    const names = new Map(columns().map(({ dataset }) => [dataset.rfrKanbanColumn, dataset.rfrKanbanName ?? '']))
    const choices = kanbanMoveChoices(rules(), cardIdOf(item))
    const row = ({ kind, move, enabled }: (typeof choices)[number]) => {
      const text = kind === 'up' ? labels.moveUp : kind === 'down' ? labels.moveDown : (names.get(move?.to) ?? '')
      const element = part('menuitem', kanbanMenuItemClass, text)
      element.tabIndex = -1
      if (enabled && move) {
        element.addEventListener('click', () => {
          closeMenu(true)
          ask(move)
        })
      } else {
        element.setAttribute('aria-disabled', 'true')
        element.setAttribute('data-disabled', '')
      }
      return element
    }
    const element = part('menu', kanbanMenuClass)
    element.id = generateId('rfr-kanban-menu')
    element.tabIndex = -1
    element.setAttribute('aria-label', fillKanbanLabel(labels.move, { card: nameOf(item) }))
    const toColumns = choices.filter(({ kind }) => kind === 'column')
    if (toColumns.length > 0) {
      const group = part('group', '')
      group.setAttribute('aria-label', labels.moveTo)
      const heading = part(undefined, kanbanMenuLabelClass, labels.moveTo)
      heading.setAttribute('aria-hidden', 'true')
      group.append(heading, ...toColumns.map(row))
      element.append(group, part('separator', kanbanMenuSeparatorClass))
    }
    element.append(...choices.filter(({ kind }) => kind !== 'column').map(row))
    element.addEventListener('keydown', onMenuKeyDown)
    element.addEventListener('pointermove', (event) => {
      const row = (event.target as Element).closest<HTMLElement>('[role="menuitem"]:not([aria-disabled])')
      if (row && row !== document.activeElement) row.focus({ preventScroll: true })
    })
    putOnTop(element)
    button.setAttribute('aria-expanded', 'true')
    button.setAttribute('aria-controls', element.id)
    menu = { element, button }
    placeMenu()
    window.addEventListener('resize', placeMenu)
    window.addEventListener('scroll', placeMenu, true)
    document.addEventListener('pointerdown', onPressOutside, true)
    const [first = element] = menuRows()
    first.focus({ preventScroll: true })
  }

  const menuRows = () =>
    Array.from(menu?.element.querySelectorAll<HTMLElement>('[role="menuitem"]:not([aria-disabled])') ?? [])

  function placeMenu(event?: Event) {
    if (!menu || event?.target === menu.element) return
    const { element, button } = menu
    // The card has been drawn anew, or has gone.
    if (!button.isConnected) return closeMenu()
    element.style.maxHeight = ''
    const { top, left, maxHeight } = placeBeside({
      trigger: button.getBoundingClientRect(),
      content: { width: element.offsetWidth, height: element.offsetHeight },
      viewport: { width: window.innerWidth, height: window.innerHeight },
      side: 'bottom',
      align: isRtl() ? 'start' : 'end',
      offset: MENU_OFFSET,
    })
    element.style.top = `${top}px`
    element.style.left = `${left}px`
    if (maxHeight !== undefined) element.style.maxHeight = `${maxHeight}px`
  }

  function closeMenu(giveFocusBack = false) {
    if (!menu) return
    const { element, button } = menu
    if (giveFocusBack) returnMenuFocus(button, { preventScroll: true })
    menu = undefined
    element.remove()
    button.setAttribute('aria-expanded', 'false')
    button.removeAttribute('aria-controls')
    window.removeEventListener('resize', placeMenu)
    window.removeEventListener('scroll', placeMenu, true)
    document.removeEventListener('pointerdown', onPressOutside, true)
  }

  function onPressOutside(event: Event) {
    const target = event.target as Node
    if (!menu?.element.contains(target) && !menu?.button.contains(target)) closeMenu()
  }

  function onMenuKeyDown(event: KeyboardEvent) {
    const rows = menuRows()
    const current = rows.indexOf(document.activeElement as HTMLElement)
    const next = {
      Home: 0,
      End: rows.length - 1,
      ArrowDown: (current + 1) % rows.length,
      ArrowUp: (current <= 0 ? rows.length : current) - 1,
    }[event.key]
    if (event.key === 'Tab') {
      // The browser goes on from the button, before the menu is gone.
      closeMenu(true)
    } else if (event.key === 'Escape') {
      event.preventDefault()
      // A dialog around the board stays open.
      event.stopPropagation()
      closeMenu(true)
    } else if (event.key === 'Enter' || event.key === ' ') {
      event.preventDefault()
      rows[current]?.click()
    } else if (next !== undefined) {
      event.preventDefault()
      rows[next]?.focus()
    }
  }

  function onClick(event: MouseEvent) {
    const button = (event.target as Element).closest<HTMLElement>(MOVE)
    if (!button || !root.contains(button)) return
    if (menu?.button === button) closeMenu(true)
    else openMenu(button)
  }

  root.addEventListener('pointerdown', onPointerDown)
  root.addEventListener('keydown', onKeyDown)
  root.addEventListener('click', onClick)
  // A listener that may stop the page from scrolling has to say so.
  root.addEventListener('touchmove', onHeld, { passive: false })
  for (const type of ['contextmenu', 'dragstart', 'selectstart']) root.addEventListener(type, onHeld)

  return {
    settle,
    destroy() {
      stopDrag()
      closeMenu()
      region.destroy()
      root.removeEventListener('pointerdown', onPointerDown)
      root.removeEventListener('keydown', onKeyDown)
      root.removeEventListener('click', onClick)
      for (const type of ['touchmove', 'contextmenu', 'dragstart', 'selectstart']) root.removeEventListener(type, onHeld)
    },
  }
}
