import * as React from 'react'
import * as ReactDOM from 'react-dom'
import {
  dropdownMenuItemVariants,
  menuContentVariants,
  menuLabelClass,
  menuSeparatorClass,
  type DropdownMenuProps as CoreDropdownMenuProps,
  type DropdownMenuItemVariant,
  type MenuItemProps as CoreMenuItemProps,
} from '@refraction-ui/dropdown-menu'
import { cn, devWarn, placeBeside, returnMenuFocus } from '@refraction-ui/shared'

// ---------------------------------------------------------------------------
// Context
// ---------------------------------------------------------------------------

interface DropdownMenuContextValue {
  open: boolean
  onOpenChange: (open: boolean) => void
  contentId: string
  /** The trigger element, so the portalled content can anchor to it. */
  triggerRef: React.MutableRefObject<HTMLElement | null>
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

  const ctx = React.useMemo<DropdownMenuContextValue>(
    () => ({
      open,
      onOpenChange: handleOpenChange,
      contentId,
      triggerRef,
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
    const { open, onOpenChange, contentId, triggerRef } = useDropdownMenuContext()
    const setRefs = (node: HTMLButtonElement | null) => {
      triggerRef.current = node
      if (typeof ref === 'function') ref(node)
      else if (ref) ref.current = node
    }

    const handleClick = (e: React.MouseEvent<HTMLButtonElement>) => {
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
    const { open, onOpenChange, contentId, triggerRef } = useDropdownMenuContext()
    const contentRef = React.useRef<HTMLDivElement | null>(null)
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
        const place = computeMenuPosition(trigger.getBoundingClientRect(), content?.offsetWidth ?? 0, align, sideOffset, {
          contentHeight: content ? wantedHeight(content) : 0,
          viewportWidth: window.innerWidth,
          viewportHeight: window.innerHeight,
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

    // Close on a pointer press outside the menu and its trigger.
    React.useEffect(() => {
      if (!open) return
      const onPointerDown = (event: PointerEvent) => {
        const target = event.target as Node
        if (contentRef.current?.contains(target) || triggerRef.current?.contains(target)) return
        onOpenChange(false)
      }
      document.addEventListener('pointerdown', onPointerDown)
      return () => document.removeEventListener('pointerdown', onPointerDown)
    }, [open, onOpenChange, triggerRef])

    React.useEffect(() => {
      if (!open) return
      // The initial portal layout can still be below the viewport when effects run.
      // Move keyboard focus without scrolling the document away from the trigger.
      contentRef.current?.querySelector<HTMLElement>('[role="menuitem"]:not([aria-disabled="true"])')?.focus({ preventScroll: true })
    }, [open])

    const handleKeyDown = (e: React.KeyboardEvent<HTMLDivElement>) => {
      onKeyDown?.(e)
      if (e.defaultPrevented) return
      if (e.key === 'Escape') {
        e.preventDefault()
        onOpenChange(false)
        triggerRef.current?.focus()
        return
      }
      if (e.key === 'Tab') {
        // Native traversal must start from the trigger, before the portal unmounts.
        triggerRef.current?.focus()
        onOpenChange(false)
        return
      }
      if (!['ArrowDown', 'ArrowUp', 'Home', 'End'].includes(e.key)) return
      const items = Array.from(contentRef.current?.querySelectorAll<HTMLElement>(
        '[role="menuitem"]:not([aria-disabled="true"])',
      ) ?? [])
      if (items.length === 0) return
      e.preventDefault()
      const current = items.indexOf(document.activeElement as HTMLElement)
      const index = e.key === 'Home' ? 0
        : e.key === 'End' ? items.length - 1
        : e.key === 'ArrowDown' ? (current + 1) % items.length
        : (current - 1 + items.length) % items.length
      items[index].focus()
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
      children,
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
  onSelect?: () => void
}

export const DropdownMenuItem = React.forwardRef<HTMLDivElement, DropdownMenuItemProps>(
  function DropdownMenuItem({ className, disabled, variant = 'default', onSelect, onClick, onPointerMove, children, ...props }, ref) {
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
      e.currentTarget.focus({ preventScroll: true })
    }

    return React.createElement(
      'div',
      {
        ref,
        role: 'menuitem',
        tabIndex: disabled ? -1 : 0,
        'data-variant': variant,
        'data-disabled': disabled ? '' : undefined,
        'aria-disabled': disabled || undefined,
        className: cn(dropdownMenuItemVariants({ variant }), className),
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

export interface DropdownMenuLabelProps extends React.HTMLAttributes<HTMLDivElement> {}

export const DropdownMenuLabel = React.forwardRef<HTMLDivElement, DropdownMenuLabelProps>(
  function DropdownMenuLabel({ className, ...props }, ref) {
    return React.createElement('div', {
      ref,
      className: cn(menuLabelClass, className),
      ...props,
    })
  },
)
