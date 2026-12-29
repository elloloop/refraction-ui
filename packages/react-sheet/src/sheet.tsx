import * as React from 'react'
import * as ReactDOM from 'react-dom'
import { Slot } from '@refraction-ui/react-slot'
import { cn, createFocusTrap, devWarn, keepInVisibleArea, lockScroll } from '@refraction-ui/shared'
import {
  dragToClose,
  sheetBodyStyles,
  sheetContentVariants,
  sheetDescriptionStyles,
  sheetFooterStyles,
  sheetHandleBarStyles,
  sheetHandleVariants,
  sheetHeaderStyles,
  sheetOverlayStyles,
  sheetTitleStyles,
  type SheetSide,
} from '@refraction-ui/sheet'

// ---------------------------------------------------------------------------
// Context
// ---------------------------------------------------------------------------

interface SheetContextValue {
  open: boolean
  onOpenChange: (open: boolean) => void
  modal: boolean
  closeOnPressOutside: boolean
  closeOnEscape: boolean
  side: SheetSide
  contentId: string
  titleId: string
  descriptionId: string
  /** Whether a SheetTitle / SheetDescription is mounted — only then is it referenced. */
  hasTitle: boolean
  hasDescription: boolean
  setHasTitle: (present: boolean) => void
  setHasDescription: (present: boolean) => void
  triggerRef: React.MutableRefObject<HTMLElement | null>
}

const SheetContext = React.createContext<SheetContextValue | null>(null)

function useSheetContext(): SheetContextValue {
  const ctx = React.useContext(SheetContext)
  if (!ctx) {
    devWarn(
      'react-sheet/sheet-compound-outside-provider',
      'A Sheet compound component was rendered outside of <Sheet>. Wrap it in <Sheet>.',
    )
    throw new Error('Sheet compound components must be used within <Sheet>')
  }
  return ctx
}

// ---------------------------------------------------------------------------
// Sheet (root provider)
// ---------------------------------------------------------------------------

export interface SheetProps {
  open?: boolean
  defaultOpen?: boolean
  onOpenChange?: (open: boolean) => void
  modal?: boolean
  /** Whether a press on the shade over the page closes it. */
  closeOnPressOutside?: boolean
  /** Whether Escape closes it. Without either way out, give it a `SheetClose`. */
  closeOnEscape?: boolean
  side?: SheetSide
  children?: React.ReactNode
}

export function Sheet({
  open: controlledOpen,
  defaultOpen = false,
  onOpenChange,
  modal = true,
  closeOnPressOutside = true,
  closeOnEscape = true,
  side = 'right',
  children,
}: SheetProps) {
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

  // React's tree-derived ids are the same on the server and in the browser.
  const id = `rfr-sheet-${React.useId()}`

  const [hasTitle, setHasTitle] = React.useState(false)
  const [hasDescription, setHasDescription] = React.useState(false)
  const triggerRef = React.useRef<HTMLElement | null>(null)

  const ctx = React.useMemo<SheetContextValue>(
    () => ({
      open,
      onOpenChange: handleOpenChange,
      modal,
      closeOnPressOutside,
      closeOnEscape,
      side,
      contentId: id,
      titleId: `${id}-title`,
      descriptionId: `${id}-description`,
      hasTitle,
      hasDescription,
      setHasTitle,
      setHasDescription,
      triggerRef,
    }),
    [open, handleOpenChange, modal, closeOnPressOutside, closeOnEscape, side, id, hasTitle, hasDescription],
  )

  return React.createElement(SheetContext.Provider, { value: ctx }, children)
}

// ---------------------------------------------------------------------------
// SheetTrigger
// ---------------------------------------------------------------------------

export interface SheetTriggerProps extends React.ButtonHTMLAttributes<HTMLButtonElement> {
  /** Makes the one element inside the trigger, such as a `Button`, in place of a button around it. */
  asChild?: boolean
}

export const SheetTrigger = React.forwardRef<HTMLButtonElement, SheetTriggerProps>(
  function SheetTrigger({ asChild = false, onClick, children, ...props }, ref) {
    const { open, onOpenChange, contentId, triggerRef } = useSheetContext()

    const setRefs = React.useCallback(
      (node: HTMLButtonElement | null) => {
        triggerRef.current = node
        if (typeof ref === 'function') {
          ref(node)
        } else if (ref) {
          (ref as React.MutableRefObject<HTMLButtonElement | null>).current = node
        }
      },
      [ref, triggerRef],
    )

    const handleClick = (e: React.MouseEvent<HTMLButtonElement>) => {
      onClick?.(e)
      if (!e.defaultPrevented) onOpenChange(!open)
    }

    const triggerProps = {
      type: 'button' as const,
      'aria-expanded': open,
      'aria-controls': contentId,
      'aria-haspopup': 'dialog' as const,
      ...props,
      onClick: handleClick,
    }
    if (asChild)
      return (
        <Slot ref={setRefs as React.Ref<HTMLElement>} {...(triggerProps as React.HTMLAttributes<HTMLElement>)}>
          {children}
        </Slot>
      )
    return (
      <button ref={setRefs} {...triggerProps}>
        {children}
      </button>
    )
  },
)

// ---------------------------------------------------------------------------
// SheetOverlay
// ---------------------------------------------------------------------------

export interface SheetOverlayProps extends React.HTMLAttributes<HTMLDivElement> {}

export const SheetOverlay = React.forwardRef<HTMLDivElement, SheetOverlayProps>(
  function SheetOverlay({ className, onClick, ...props }, ref) {
    const { open, onOpenChange, closeOnPressOutside } = useSheetContext()

    if (!open) return null

    const handleClick = (e: React.MouseEvent<HTMLDivElement>) => {
      if (closeOnPressOutside && e.target === e.currentTarget) {
        onOpenChange(false)
      }
      onClick?.(e)
    }

    return React.createElement('div', {
      ref,
      className: cn(sheetOverlayStyles, className),
      'data-state': open ? 'open' : 'closed',
      onClick: handleClick,
      ...props,
    })
  },
)

// ---------------------------------------------------------------------------
// SheetContent
// ---------------------------------------------------------------------------

export interface SheetContentProps extends React.HTMLAttributes<HTMLDivElement> {
  /**
   * Side of the screen the sheet slides in from.
   * Overrides the `side` prop on the parent <Sheet> if provided.
   */
  side?: SheetSide
  /** Whether the shade over the page is drawn along with it (default: true). */
  withOverlay?: boolean
  /** Whether it has a handle, by which a finger or a mouse drags it back to its edge. */
  showDragHandle?: boolean
}

/**
 * Whether `type` appears in the element tree — covers the first and server
 * render, before a mounted SheetTitle/SheetDescription has registered.
 * Parts nested inside custom components are found once they mount.
 */
function containsElement(node: React.ReactNode, type: React.ElementType): boolean {
  let found = false
  React.Children.forEach(node, (child) => {
    if (found || !React.isValidElement<{ children?: React.ReactNode }>(child)) return
    found = child.type === type || containsElement(child.props.children, type)
  })
  return found
}

export const SheetContent = React.forwardRef<HTMLDivElement, SheetContentProps>(
  function SheetContent(
    {
      className,
      children,
      onKeyDown,
      onFocusCapture,
      side: sideProp,
      withOverlay = true,
      showDragHandle = false,
      ...props
    },
    ref,
  ) {
    const {
      open,
      onOpenChange,
      modal,
      closeOnEscape,
      side: ctxSide,
      contentId,
      titleId,
      descriptionId,
      hasTitle,
      hasDescription,
      triggerRef,
    } = useSheetContext()

    const side = sideProp ?? ctxSide

    const contentRef = React.useRef<HTMLDivElement | null>(null)
    const setRefs = React.useCallback(
      (node: HTMLDivElement | null) => {
        contentRef.current = node
        if (typeof ref === 'function') {
          ref(node)
        } else if (ref) {
          (ref as React.MutableRefObject<HTMLDivElement | null>).current = node
        }
      },
      [ref],
    )

    /** What had the focus in here, menus and lists drawn elsewhere on the page included. */
    const ownedFocus = React.useRef(new WeakSet<EventTarget>())
    const wasOpenRef = React.useRef(false)
    React.useEffect(() => {
      const content = contentRef.current
      if (open && content) {
        wasOpenRef.current = true
        // For keyboards and screen readers, unless something in it already has the focus.
        const focusContent = () => {
          if (!content.contains(document.activeElement)) content.focus({ preventScroll: true })
          return document.activeElement
        }
        if (!modal) {
          focusContent()
          return
        }
        // The page behind a modal sheet cannot be used, so Tab stays in the sheet.
        ownedFocus.current = new WeakSet()
        const trap = createFocusTrap({
          container: content,
          initialFocus: focusContent,
          containsFocus: (target) => target !== null && ownedFocus.current.has(target),
        })
        trap.activate()
        return () => trap.deactivate()
      }
      if (!open && wasOpenRef.current) {
        wasOpenRef.current = false
        // Safari does not focus a button on a click, so the trap may not know about it.
        triggerRef.current?.focus({ preventScroll: true })
      }
    }, [open, modal, triggerRef])

    React.useEffect(() => (open && modal ? lockScroll() : undefined), [open, modal])

    // An on-screen keyboard would cover a sheet from the bottom, and the end of one from a side.
    React.useEffect(() => (open && contentRef.current ? keepInVisibleArea(contentRef.current) : undefined), [open, side])

    const handleRef = React.useRef<HTMLDivElement | null>(null)
    // A page that draws itself again while the sheet is dragged does not make it let go.
    const closeRef = React.useRef(() => {})
    React.useEffect(() => {
      closeRef.current = () => onOpenChange(false)
    }, [onOpenChange])
    React.useEffect(
      () =>
        open && showDragHandle && handleRef.current && contentRef.current
          ? dragToClose(handleRef.current, contentRef.current, side, () => closeRef.current())
          : undefined,
      [open, showDragHandle, side],
    )

    const handleKeyDown = (e: React.KeyboardEvent<HTMLDivElement>) => {
      onKeyDown?.(e)
      if (e.key !== 'Escape' || e.defaultPrevented || e.nativeEvent.defaultPrevented) return
      // One press closes one thing: not also what is around this sheet, and nothing where this one stays.
      e.stopPropagation()
      if (!closeOnEscape) return
      e.preventDefault()
      onOpenChange(false)
    }

    if (!open) return null

    // Escape and a SheetClose do the same for a keyboard and a screen reader.
    const handle = showDragHandle && (
      <div ref={handleRef} aria-hidden="true" className={sheetHandleVariants({ side })}>
        <span className={sheetHandleBarStyles} />
      </div>
    )

    const contentEl = React.createElement(
      'div',
      {
        ref: setRefs,
        role: 'dialog',
        'aria-modal': modal,
        // Reference only parts that exist: an id pointing at nothing leaves the
        // sheet unnamed while looking labelled.
        'aria-labelledby': hasTitle || containsElement(children, SheetTitle) ? titleId : undefined,
        'aria-describedby': hasDescription || containsElement(children, SheetDescription) ? descriptionId : undefined,
        id: contentId,
        'data-state': open ? 'open' : 'closed',
        'data-side': side,
        className: cn(sheetContentVariants({ side }), className),
        onKeyDown: handleKeyDown,
        onFocusCapture: (e: React.FocusEvent<HTMLDivElement>) => {
          // React's events follow the components, so they come from their portals too.
          ownedFocus.current.add(e.target)
          onFocusCapture?.(e)
        },
        tabIndex: -1,
        ...props,
      },
      // The handle is on the free edge.
      side !== 'top' && handle,
      children,
      side === 'top' && handle,
    )

    const tree = withOverlay ? (
      <>
        <SheetOverlay />
        {contentEl}
      </>
    ) : (
      contentEl
    )

    if (typeof document !== 'undefined') {
      return ReactDOM.createPortal(tree, document.body)
    }

    return tree
  },
)

// ---------------------------------------------------------------------------
// SheetHeader
// ---------------------------------------------------------------------------

export interface SheetHeaderProps extends React.HTMLAttributes<HTMLDivElement> {}

export const SheetHeader = React.forwardRef<HTMLDivElement, SheetHeaderProps>(
  function SheetHeader({ className, ...props }, ref) {
    return React.createElement('div', {
      ref,
      className: cn(sheetHeaderStyles, className),
      ...props,
    })
  },
)

// ---------------------------------------------------------------------------
// SheetBody
// ---------------------------------------------------------------------------

export interface SheetBodyProps extends React.HTMLAttributes<HTMLDivElement> {}

/**
 * What the sheet holds between its header and its footer, as a direct child of
 * the content: where there is more of it than room, it scrolls and they stay.
 */
export const SheetBody = React.forwardRef<HTMLDivElement, SheetBodyProps>(
  function SheetBody({ className, ...props }, ref) {
    return React.createElement('div', {
      ref,
      'data-slot': 'sheet-body',
      className: cn(sheetBodyStyles, className),
      ...props,
    })
  },
)

// ---------------------------------------------------------------------------
// SheetFooter
// ---------------------------------------------------------------------------

export interface SheetFooterProps extends React.HTMLAttributes<HTMLDivElement> {}

export const SheetFooter = React.forwardRef<HTMLDivElement, SheetFooterProps>(
  function SheetFooter({ className, ...props }, ref) {
    return React.createElement('div', {
      ref,
      className: cn(sheetFooterStyles, className),
      ...props,
    })
  },
)

// ---------------------------------------------------------------------------
// SheetTitle
// ---------------------------------------------------------------------------

export interface SheetTitleProps extends React.HTMLAttributes<HTMLHeadingElement> {}

export const SheetTitle = React.forwardRef<HTMLHeadingElement, SheetTitleProps>(
  function SheetTitle({ className, ...props }, ref) {
    const { titleId, setHasTitle } = useSheetContext()
    React.useEffect(() => {
      setHasTitle(true)
      return () => setHasTitle(false)
    }, [setHasTitle])

    return React.createElement('h2', {
      ref,
      id: titleId,
      className: cn(sheetTitleStyles, className),
      ...props,
    })
  },
)

// ---------------------------------------------------------------------------
// SheetDescription
// ---------------------------------------------------------------------------

export interface SheetDescriptionProps
  extends React.HTMLAttributes<HTMLParagraphElement> {}

export const SheetDescription = React.forwardRef<
  HTMLParagraphElement,
  SheetDescriptionProps
>(function SheetDescription({ className, ...props }, ref) {
  const { descriptionId, setHasDescription } = useSheetContext()
  React.useEffect(() => {
    setHasDescription(true)
    return () => setHasDescription(false)
  }, [setHasDescription])

  return React.createElement('p', {
    ref,
    id: descriptionId,
    className: cn(sheetDescriptionStyles, className),
    ...props,
  })
})

// ---------------------------------------------------------------------------
// SheetClose
// ---------------------------------------------------------------------------

export interface SheetCloseProps extends React.ButtonHTMLAttributes<HTMLButtonElement> {}

export const SheetClose = React.forwardRef<HTMLButtonElement, SheetCloseProps>(
  function SheetClose({ onClick, children, ...props }, ref) {
    const { onOpenChange } = useSheetContext()

    const handleClick = (e: React.MouseEvent<HTMLButtonElement>) => {
      onOpenChange(false)
      onClick?.(e)
    }

    return React.createElement(
      'button',
      {
        ref,
        type: 'button',
        onClick: handleClick,
        ...props,
      },
      children,
    )
  },
)
