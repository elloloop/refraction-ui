import * as React from 'react'
import * as ReactDOM from 'react-dom'
import {
  dropdownMenuIndicatorClass,
  dropdownMenuItemVariants,
  menuContentVariants,
  menuInsetClass,
  menuLabelClass,
  menuSeparatorClass,
  type DropdownMenuProps as CoreDropdownMenuProps,
  type DropdownMenuItemVariant,
  type MenuItemProps as CoreMenuItemProps,
} from '@refraction-ui/dropdown-menu'
import {
  ContextMenuCheckboxItem,
  ContextMenuGroup,
  ContextMenuRadioGroup,
  ContextMenuRadioItem,
  ContextMenuShortcut,
  ContextMenuSub,
  ContextMenuSubContent,
  ContextMenuSubTrigger,
  focusByPointer,
  takeDirection,
  useMenuHost,
} from '@refraction-ui/react-context-menu'
import { cn, devWarn, directionOf, placeBeside, returnMenuFocus, type Direction } from '@refraction-ui/shared'

// ---------------------------------------------------------------------------
// Context
// ---------------------------------------------------------------------------

interface DropdownMenuContextValue {
  open: boolean
  onOpenChange: (open: boolean) => void
  contentId: string
  /** The trigger element, so the portalled content can anchor to it. */
  triggerRef: React.MutableRefObject<HTMLElement | null>
  /** Whether a pointer opened it, which then has no row highlighted yet. */
  byPointerRef: React.MutableRefObject<boolean>
}

const DropdownMenuContext = React.createContext<DropdownMenuContextValue | null>(null)

function useDropdownMenuContext(): DropdownMenuContextValue {
  const ctx = React.useContext(DropdownMenuContext)
  if (!ctx) {
    devWarn(
      'react-dropdown-menu/context-outside-provider',
      'DropdownMenu compound components (DropdownMenuTrigger/DropdownMenuContent/DropdownMenuItem/etc.) must be rendered inside a <DropdownMenu>. The missing DropdownMenuContext makes this throw.',
    )
    throw new Error('DropdownMenu compound components must be used within <DropdownMenu>')
  }
  return ctx
}

// ---------------------------------------------------------------------------
// DropdownMenu (root provider)
// ---------------------------------------------------------------------------

export interface DropdownMenuProps {
  open?: boolean
  defaultOpen?: boolean
  onOpenChange?: (open: boolean) => void
  children?: React.ReactNode
}

export function DropdownMenu({
  open: controlledOpen,
  defaultOpen = false,
  onOpenChange,
  children,
}: DropdownMenuProps) {
  const [uncontrolledOpen, setUncontrolledOpen] = React.useState(defaultOpen)
  const isControlled = controlledOpen !== undefined
  const open = isControlled ? controlledOpen : uncontrolledOpen

  const handleOpenChange = React.useCallback(
    (next: boolean) => {
      if (!isControlled) {
        setUncontrolledOpen(next)
      }
      onOpenChange?.(next)
    },
    [isControlled, onOpenChange],
  )

  // React IDs agree across SSR and hydration, unlike the core's process counter.
  const contentId = `rfr-dropdown-menu-${React.useId()}`

  const triggerRef = React.useRef<HTMLElement | null>(null)
  const byPointerRef = React.useRef(false)

  const ctx = React.useMemo<DropdownMenuContextValue>(
    () => ({
      open,
      onOpenChange: handleOpenChange,
      contentId,
      triggerRef,
      byPointerRef,
    }),
    [open, handleOpenChange, contentId],
  )

  return React.createElement(DropdownMenuContext.Provider, { value: ctx }, children)
}

// ---------------------------------------------------------------------------
// DropdownMenuTrigger
// ---------------------------------------------------------------------------

export interface DropdownMenuTriggerProps extends React.ButtonHTMLAttributes<HTMLButtonElement> {
  /** Merge the trigger's props/behavior onto the child element instead of
   * rendering a `<button>` around it (Radix-style `asChild`). Use it with
   * styled triggers like `<Button>` — otherwise you'd nest a button in a
   * button (invalid HTML and a hydration error). */
  asChild?: boolean
}

export const DropdownMenuTrigger = React.forwardRef<HTMLButtonElement, DropdownMenuTriggerProps>(
  function DropdownMenuTrigger({ asChild = false, onClick, children, ...props }, ref) {
    const { open, onOpenChange, contentId, triggerRef, byPointerRef } = useDropdownMenuContext()
    const setRefs = (node: HTMLButtonElement | null) => {
      triggerRef.current = node
      if (typeof ref === 'function') ref(node)
      else if (ref) ref.current = node
    }

    const handleClick = (e: React.MouseEvent<HTMLButtonElement>) => {
      // A click with the keyboard counts no presses.
      byPointerRef.current = e.detail > 0
      onOpenChange(!open)
      onClick?.(e)
    }

    const triggerProps = {
      type: 'button' as const,
      'aria-expanded': open,
      'aria-controls': contentId,
      'aria-haspopup': 'menu' as const,
      onClick: handleClick,
      ...props,
    }

    if (asChild) {
      if (!React.isValidElement(children)) {
        devWarn(
          'dropdown-menu-trigger-asChild-child',
          'DropdownMenuTrigger: `asChild` expects a single React element child; rendering nothing.',
        )
        return null
      }
      const child = children as React.ReactElement<
        Record<string, unknown>
      > & { ref?: React.Ref<HTMLButtonElement> }
      const childOnClick = child.props.onClick as
        | ((e: React.MouseEvent<HTMLButtonElement>) => void)
        | undefined
      const childRef = child.ref
      const mergedProps = {
        ...triggerProps,
        onClick: (e: React.MouseEvent<HTMLButtonElement>) => {
          childOnClick?.(e)
          if (!e.defaultPrevented) handleClick(e)
        },
        ref: (node: HTMLButtonElement | null) => {
          setRefs(node)
          if (typeof childRef === 'function') childRef(node)
          else if (childRef) childRef.current = node
        },
      }
      // eslint-disable-next-line @typescript-eslint/no-explicit-any
      return React.cloneElement(child, mergedProps as any)
    }

    return React.createElement('button', { ref: setRefs, ...triggerProps }, children)
  },
)

// ---------------------------------------------------------------------------
// Positioning
// ---------------------------------------------------------------------------

export type DropdownMenuAlign = 'start' | 'center' | 'end'

const DEFAULT_SIDE_OFFSET = 4

/**
 * Style for the pass that measures the portalled menu before it is placed.
 * Fixed positioning makes the box shrink to its content, as it will be once
 * placed; left in normal flow it would be as wide as <body>, and `end` or
 * `center` alignment would push it off the start edge. It is never painted:
 * the layout effect places the menu before the browser paints. It stays
 * visible so the first item can take focus in the meantime.
 */
const MEASURING_STYLE: React.CSSProperties = { position: 'fixed', top: 0, left: 0 }

const useIsomorphicLayoutEffect = typeof window !== 'undefined' ? React.useLayoutEffect : React.useEffect

/** What decides whether a menu opens above its trigger and how tall it may be. */
export interface DropdownMenuRoom {
  contentHeight: number
  viewportWidth: number
  viewportHeight: number
  /** Which way the text runs: `start` is the trigger's right edge in `rtl`. Defaults to `ltr`. */
  direction?: Direction
}

/**
 * Fixed-position coordinates that place a menu under its trigger, aligned to
 * the trigger's start, centre or end edge. With `room` it also stays inside
 * the window: it opens above when only there is space, and scrolls when there
 * is not enough on either side. Pure, so it is unit-testable.
 */
export function computeMenuPosition(
  trigger: { top: number; bottom: number; left: number; right: number; width: number },
  contentWidth: number,
  align: DropdownMenuAlign,
  sideOffset: number,
  room?: DropdownMenuRoom,
): React.CSSProperties & { top: number; left: number } {
  if (!room) {
    const left = {
      start: trigger.left,
      center: trigger.left + trigger.width / 2 - contentWidth / 2,
      end: trigger.right - contentWidth,
    }[align]
    return { position: 'fixed', top: trigger.bottom + sideOffset, left: Math.max(0, left), minWidth: trigger.width }
  }
  const { top, left, transformOrigin, maxHeight } = placeBeside({
    trigger,
    content: { width: contentWidth, height: room.contentHeight },
    viewport: { width: room.viewportWidth, height: room.viewportHeight },
    side: 'bottom',
    align,
    direction: room.direction,
    offset: sideOffset,
  })
  return {
    position: 'fixed',
    top,
    left,
    minWidth: trigger.width,
    transformOrigin,
    ...(maxHeight === undefined ? {} : { maxHeight }),
  }
}

/** The height a menu has when nothing holds it to less than its own styles do. */
function wantedHeight(content: HTMLElement): number {
  const held = content.style.maxHeight
  content.style.maxHeight = ''
  const height = content.offsetHeight
  content.style.maxHeight = held
  return height
}

// ---------------------------------------------------------------------------
// DropdownMenuContent
// ---------------------------------------------------------------------------

const FIRST_ROW = ['menuitem', 'menuitemcheckbox', 'menuitemradio']
  .map((role) => `[role="${role}"]:not([aria-disabled="true"])`)
  .join(',')

export interface DropdownMenuContentProps extends React.HTMLAttributes<HTMLDivElement> {
  /** Horizontal alignment to the trigger. Defaults to `start`. */
  align?: DropdownMenuAlign
  /** Gap between trigger and menu in px. Defaults to 4. */
  sideOffset?: number
}

export const DropdownMenuContent = React.forwardRef<HTMLDivElement, DropdownMenuContentProps>(
  function DropdownMenuContent(
    { className, children, onKeyDown, align = 'start', sideOffset = DEFAULT_SIDE_OFFSET, style, ...props },
    forwardedRef,
  ) {
    const { open, onOpenChange, contentId, triggerRef, byPointerRef } = useDropdownMenuContext()
    const contentRef = React.useRef<HTMLDivElement | null>(null)
    const close = React.useCallback(() => {
      onOpenChange(false)
      returnMenuFocus(triggerRef.current)
    }, [onOpenChange, triggerRef])
    const menu = useMenuHost({ open, menuRef: contentRef, close, indicatorClass: dropdownMenuIndicatorClass })
    const { contains } = menu
    const ref = React.useCallback(
      (node: HTMLDivElement | null) => {
        contentRef.current = node
        if (typeof forwardedRef === 'function') forwardedRef(node)
        else if (forwardedRef) forwardedRef.current = node
      },
      [forwardedRef],
    )
    const [position, setPosition] = React.useState<React.CSSProperties | null>(null)

    // The content is portalled to <body>, so anchor it to the trigger with
    // fixed coordinates, and follow the trigger on scroll / resize.
    useIsomorphicLayoutEffect(() => {
      if (!open) return
      const update = () => {
        const trigger = triggerRef.current
        const content = contentRef.current
        if (!trigger) return
        if (content) takeDirection(content, trigger)
        const place = computeMenuPosition(trigger.getBoundingClientRect(), content?.offsetWidth ?? 0, align, sideOffset, {
          contentHeight: content ? wantedHeight(content) : 0,
          viewportWidth: window.innerWidth,
          viewportHeight: window.innerHeight,
          direction: directionOf(trigger),
        })
        // As wide as the trigger, but never less than a menu is.
        setPosition({ ...place, minWidth: `max(${place.minWidth}px,var(--rfr-menu-width,10rem))` })
      }
      update()
      window.addEventListener('resize', update)
      window.addEventListener('scroll', update, true)
      return () => {
        window.removeEventListener('resize', update)
        window.removeEventListener('scroll', update, true)
      }
    }, [open, align, sideOffset, triggerRef])

    // Close on a pointer press outside the menu, its submenus and its trigger.
    React.useEffect(() => {
      if (!open) return
      const onPointerDown = (event: PointerEvent) => {
        const target = event.target as Node
        if (contains(target) || triggerRef.current?.contains(target)) return
        onOpenChange(false)
      }
      document.addEventListener('pointerdown', onPointerDown)
      return () => document.removeEventListener('pointerdown', onPointerDown)
    }, [open, onOpenChange, triggerRef, contains])

    React.useEffect(() => {
      if (!open) return
      // The initial portal layout can still be below the viewport when effects run.
      // Move keyboard focus without scrolling the document away from the trigger.
      // The first row is for the keyboard; a pointer has not chosen one yet.
      const content = contentRef.current
      const first = byPointerRef.current ? null : content?.querySelector<HTMLElement>(FIRST_ROW)
      byPointerRef.current = false
      ;(first ?? content)?.focus({ preventScroll: true })
    }, [open, byPointerRef])

    const handleKeyDown = (e: React.KeyboardEvent<HTMLDivElement>) => {
      onKeyDown?.(e)
      if (!e.defaultPrevented) menu.onKeyDown(e)
    }

    if (!open) return null

    // On the server there is no trigger to measure: render inline, unplaced.
    const isClient = typeof document !== 'undefined'
    const content = React.createElement(
      'div',
      {
        ref,
        role: 'menu',
        id: contentId,
        'data-state': open ? 'open' : 'closed',
        className: cn(menuContentVariants(), className),
        style: { ...(position ?? (isClient ? MEASURING_STYLE : undefined)), ...style },
        'data-align': align,
        onKeyDown: handleKeyDown,
        tabIndex: -1,
        ...props,
      },
      menu.provide(children),
    )

    // Render via portal if document is available (client-side)
    if (isClient) {
      return ReactDOM.createPortal(content, document.body)
    }

    // SSR fallback: render inline
    return content
  },
)

// ---------------------------------------------------------------------------
// DropdownMenuItem
// ---------------------------------------------------------------------------

export interface DropdownMenuItemProps extends Omit<React.HTMLAttributes<HTMLDivElement>, 'onSelect'> {
  disabled?: boolean
  /** Tone. `destructive` is for an action that cannot be undone; say so in the label too. */
  variant?: DropdownMenuItemVariant
  /** Indent the text to line up with rows that have an icon or a check. */
  inset?: boolean
  /** Text used for typeahead when the children are not plain text. */
  textValue?: string
  onSelect?: () => void
}

export const DropdownMenuItem = React.forwardRef<HTMLDivElement, DropdownMenuItemProps>(
  function DropdownMenuItem({ className, disabled, variant = 'default', inset = false, textValue, onSelect, onClick, onPointerMove, children, ...props }, ref) {
    const { onOpenChange, triggerRef } = useDropdownMenuContext()

    const handleClick = (e: React.MouseEvent<HTMLDivElement>) => {
      if (disabled) return
      onSelect?.()
      onOpenChange(false)
      onClick?.(e)
      returnMenuFocus(triggerRef.current)
    }

    const handleKeyDown = (e: React.KeyboardEvent<HTMLDivElement>) => {
      if (disabled) return
      if (e.key === 'Enter' || e.key === ' ') {
        e.preventDefault()
        onSelect?.()
        onOpenChange(false)
        returnMenuFocus(triggerRef.current)
      }
    }

    // Pointer and keyboard move one highlight, the focus. A menu that opens
    // under a resting pointer keeps its first row, as only a move counts.
    const handlePointerMove = (e: React.PointerEvent<HTMLDivElement>) => {
      onPointerMove?.(e)
      if (e.defaultPrevented || disabled || document.activeElement === e.currentTarget) return
      focusByPointer(e.currentTarget)
    }

    return React.createElement(
      'div',
      {
        ref,
        role: 'menuitem',
        tabIndex: disabled ? -1 : 0,
        'data-variant': variant,
        'data-text-value': textValue,
        'data-disabled': disabled ? '' : undefined,
        'aria-disabled': disabled || undefined,
        className: cn(dropdownMenuItemVariants({ variant, inset: inset ? 'true' : 'false' }), className),
        onClick: handleClick,
        onKeyDown: handleKeyDown,
        onPointerMove: handlePointerMove,
        ...props,
      },
      children,
    )
  },
)

// ---------------------------------------------------------------------------
// DropdownMenuSeparator
// ---------------------------------------------------------------------------

export interface DropdownMenuSeparatorProps extends React.HTMLAttributes<HTMLDivElement> {}

export const DropdownMenuSeparator = React.forwardRef<HTMLDivElement, DropdownMenuSeparatorProps>(
  function DropdownMenuSeparator({ className, ...props }, ref) {
    return React.createElement('div', {
      ref,
      role: 'separator',
      className: cn(menuSeparatorClass, className),
      ...props,
    })
  },
)

// ---------------------------------------------------------------------------
// DropdownMenuLabel
// ---------------------------------------------------------------------------

export interface DropdownMenuLabelProps extends React.HTMLAttributes<HTMLDivElement> {
  /** Indent the text to line up with rows that have an icon or a check. */
  inset?: boolean
}

export const DropdownMenuLabel = React.forwardRef<HTMLDivElement, DropdownMenuLabelProps>(
  function DropdownMenuLabel({ inset = false, className, ...props }, ref) {
    return React.createElement('div', {
      ref,
      className: cn(menuLabelClass, inset && menuInsetClass, className),
      ...props,
    })
  },
)

// ---------------------------------------------------------------------------
// Parts it has in common with ContextMenu
// ---------------------------------------------------------------------------

/** Rows that belong together. */
export const DropdownMenuGroup = ContextMenuGroup
export type DropdownMenuGroupProps = React.ComponentProps<typeof ContextMenuGroup>

/** The keys that do the same as a row, at its end. */
export const DropdownMenuShortcut = ContextMenuShortcut
export type DropdownMenuShortcutProps = React.ComponentProps<typeof ContextMenuShortcut>

/** A row that is on or off. */
export const DropdownMenuCheckboxItem = ContextMenuCheckboxItem
export type DropdownMenuCheckboxItemProps = React.ComponentProps<typeof ContextMenuCheckboxItem>

/** A set of rows of which one is chosen. */
export const DropdownMenuRadioGroup = ContextMenuRadioGroup
export type DropdownMenuRadioGroupProps = React.ComponentProps<typeof ContextMenuRadioGroup>

/** One choice of a DropdownMenuRadioGroup. */
export const DropdownMenuRadioItem = ContextMenuRadioItem
export type DropdownMenuRadioItemProps = React.ComponentProps<typeof ContextMenuRadioItem>

/** A menu that opens beside a row of this one. */
export const DropdownMenuSub = ContextMenuSub
export type DropdownMenuSubProps = React.ComponentProps<typeof ContextMenuSub>

/** The row that opens it. */
export const DropdownMenuSubTrigger = ContextMenuSubTrigger
export type DropdownMenuSubTriggerProps = React.ComponentProps<typeof ContextMenuSubTrigger>

/** Its rows. */
export const DropdownMenuSubContent = ContextMenuSubContent
export type DropdownMenuSubContentProps = React.ComponentProps<typeof ContextMenuSubContent>
