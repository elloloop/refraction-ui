import * as React from 'react'
import {
  CONTEXT_MENU_ITEM_ROLES,
  CONTEXT_MENU_TYPEAHEAD_INITIAL,
  appendContextMenuTypeahead,
  findContextMenuTypeaheadIndex,
  getNextContextMenuIndex,
  isContextMenuTypeaheadKey,
  isContextSubmenuCloseKey,
  type ContextMenuTypeaheadState,
} from '@refraction-ui/context-menu'
import { devWarn, directionOf } from '@refraction-ui/shared'

// What the rows and submenus of a menu need from the menu they are in, whether
// it is a ContextMenu or, through useMenuHost, another one.

/** Every surface of one menu carries this attribute, so a press outside can be told apart from one in any of its (portalled) submenus. */
export const MENU_GROUP_ATTR = 'data-rfr-context-menu'
const ITEM_SELECTOR = CONTEXT_MENU_ITEM_ROLES.map((role) => `[role="${role}"]`).join(',')
const FIELD_SELECTOR = 'input,textarea,select,[contenteditable]:not([contenteditable="false"])'
export const NO_SCROLL: FocusOptions = { preventScroll: true }

/**
 * The focus the pointer brings to a row: it fills the row, and shows no ring,
 * which is for the keyboard. The mark stays until the focus leaves the row.
 */
export function focusByPointer(row: HTMLElement): void {
  if (document.activeElement === row) return
  row.dataset.pointer = ''
  row.addEventListener('blur', () => delete row.dataset.pointer, { once: true })
  row.focus(NO_SCROLL)
}

/**
 * A menu in <body> no longer takes the direction of the text it was opened from,
 * so it is told. Before it is measured, as its submenus open toward that side.
 */
export function takeDirection(menu: HTMLElement, from: Element | null | undefined): void {
  if (from && !menu.hasAttribute('dir') && directionOf(from) === 'rtl') menu.setAttribute('dir', 'rtl')
}

function isDisabledItem(el: Element): boolean {
  return el.getAttribute('aria-disabled') === 'true'
}

/** Rows that belong to this menu level, not to a nested submenu. */
function menuItems(menu: HTMLElement): HTMLElement[] {
  return Array.from(menu.querySelectorAll<HTMLElement>(ITEM_SELECTOR)).filter(
    (el) => el.closest('[role="menu"]') === menu,
  )
}

function itemLabel(el: HTMLElement): string {
  return el.dataset.textValue ?? el.textContent ?? ''
}

export function focusFirstItem(menu: HTMLElement | null): void {
  if (!menu) return
  const first = menuItems(menu).find((el) => !isDisabledItem(el))
  first?.focus(NO_SCROLL)
}

// ---------------------------------------------------------------------------
// The menu that rows and submenus are in
// ---------------------------------------------------------------------------

interface MenuRoot {
  open: boolean
  groupId: string
  /** The check or the dot of a chosen row. */
  indicatorClass: string
  /** Closes the whole menu and gives the focus back. */
  close(): void
}

export const MenuRootContext = React.createContext<MenuRoot | null>(null)

export function failOutsideMenu(part: string): never {
  devWarn(
    'react-context-menu/context-outside-provider',
    `${part} must be rendered inside a <ContextMenu>. The missing ContextMenuContext makes this throw.`,
  )
  throw new Error(`${part} must be used within <ContextMenu>`)
}

export function useMenuRoot(part: string): MenuRoot {
  return React.useContext(MenuRootContext) ?? failOutsideMenu(part)
}

// ---------------------------------------------------------------------------
// One level: the menu itself or a submenu
// ---------------------------------------------------------------------------

interface MenuLevel {
  /** Tell open submenus at this level that keyboard focus moved to `el`. */
  notifyFocusMove(el: HTMLElement): void
  subscribe(listener: (el: HTMLElement) => void): () => void
}

export const MenuLevelContext = React.createContext<MenuLevel | null>(null)

/** The keys of one level: arrows, Home, End, typeahead, Escape and Tab. */
export function useMenuLevel(
  menuRef: React.RefObject<HTMLElement | null>,
  close: () => void,
  /** Handles the arrow back to the parent in a submenu; a root menu passes nothing. */
  onCloseLevel?: () => void,
) {
  const typeaheadRef = React.useRef<ContextMenuTypeaheadState>(CONTEXT_MENU_TYPEAHEAD_INITIAL)
  const listenersRef = React.useRef(new Set<(el: HTMLElement) => void>())

  const level = React.useMemo<MenuLevel>(
    () => ({
      notifyFocusMove: (el) => listenersRef.current.forEach((listener) => listener(el)),
      subscribe: (listener) => {
        listenersRef.current.add(listener)
        return () => listenersRef.current.delete(listener)
      },
    }),
    [],
  )

  const moveFocus = (items: HTMLElement[], index: number) => {
    const target = items[index]
    if (!target) return
    target.focus(NO_SCROLL)
    // Into view in a menu that scrolls; the page stays where it is.
    target.scrollIntoView?.({ block: 'nearest' })
    level.notifyFocusMove(target)
  }

  const onKeyDown = (event: React.KeyboardEvent<HTMLElement>) => {
    const menu = menuRef.current
    const target = event.target as Element
    // Keys from a portalled submenu bubble through React; only handle our own level.
    if (!menu || target.closest('[role="menu"]') !== menu) return
    if (event.key === 'Escape') {
      event.preventDefault()
      close()
      return
    }
    if (event.key === 'Tab') {
      // Let Tab continue from where the focus was, as if the menu had never opened.
      close()
      return
    }
    // In a field these keys are for its text.
    const isTyping = target.closest(FIELD_SELECTOR) !== null
    if (isTyping && !['ArrowDown', 'ArrowUp'].includes(event.key)) return
    if (onCloseLevel && isContextSubmenuCloseKey(event.key, directionOf(menu))) {
      event.preventDefault()
      onCloseLevel()
      return
    }
    const items = menuItems(menu)
    const current = items.indexOf(document.activeElement as HTMLElement)
    if (isContextMenuTypeaheadKey(event)) {
      typeaheadRef.current = appendContextMenuTypeahead(typeaheadRef.current, event.key, event.timeStamp)
      const labels = items.map((el) => ({ label: itemLabel(el), disabled: isDisabledItem(el) }))
      moveFocus(items, findContextMenuTypeaheadIndex(labels, typeaheadRef.current.query, current))
      return
    }
    const next = getNextContextMenuIndex(items.map(isDisabledItem), current, event.key)
    if (next === current) return
    event.preventDefault()
    moveFocus(items, next)
  }

  return { level, onKeyDown }
}

// ---------------------------------------------------------------------------
// Another menu with the same rows
// ---------------------------------------------------------------------------

export interface MenuHostOptions {
  open: boolean
  /** The element with `role="menu"`. */
  menuRef: React.RefObject<HTMLElement | null>
  /** Closes the menu and gives the focus back. */
  close(): void
  /** Classes of the check and the dot of a chosen row. */
  indicatorClass: string
}

export interface MenuHost {
  /** For the element with `role="menu"`: arrows, Home, End, typeahead, Escape and Tab. */
  onKeyDown(event: React.KeyboardEvent<HTMLElement>): void
  /** Whether `target` is in the menu or in one of its submenus. The same function on every render. */
  contains(target: EventTarget | null): boolean
  /** Wraps the rows. */
  provide(rows: React.ReactNode): React.ReactElement
}

/**
 * Makes a menu of your own take the rows of a ContextMenu: checkbox and radio
 * rows, submenus and shortcuts. DropdownMenu is built with it.
 */
export function useMenuHost({ open, menuRef, close, indicatorClass }: MenuHostOptions): MenuHost {
  const groupId = React.useId()
  const { level, onKeyDown } = useMenuLevel(menuRef, close)
  const root = React.useMemo<MenuRoot>(
    () => ({ open, groupId, indicatorClass, close }),
    [open, groupId, indicatorClass, close],
  )
  const contains = React.useCallback(
    (target: EventTarget | null) =>
      menuRef.current?.contains(target as Node | null) === true ||
      (target instanceof Element && target.closest(`[${MENU_GROUP_ATTR}="${groupId}"]`) !== null),
    [groupId, menuRef],
  )
  return {
    onKeyDown,
    contains,
    provide: (rows) => (
      <MenuRootContext.Provider value={root}>
        <MenuLevelContext.Provider value={level}>{rows}</MenuLevelContext.Provider>
      </MenuRootContext.Provider>
    ),
  }
}
