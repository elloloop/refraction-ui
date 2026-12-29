import * as React from 'react'
import { createPortal } from 'react-dom'
import {
  computePopoverPosition,
  createPopover,
  isPopoverSheet,
  popoverButtonClass,
  popoverContentVariants,
  type PopoverAPI,
  type PopoverPosition,
} from '@refraction-ui/popover'
import type { Align, Side } from '@refraction-ui/shared'
import { cn, devWarn, directionOf, getFocusableElements, keepInVisibleArea } from '@refraction-ui/shared'

/* ------------------------------------------------------------------ */
/*  Context                                                            */
/* ------------------------------------------------------------------ */

interface PopoverContextValue {
  api: PopoverAPI
  open: boolean
  setOpen: (value: boolean) => void
  /** The trigger element, so the portalled content can sit beside it. */
  triggerRef: React.MutableRefObject<HTMLButtonElement | null>
  contentRef: React.MutableRefObject<HTMLDivElement | null>
  /** The last press in the content, or in a portal opened from it. */
  pressInsideRef: React.MutableRefObject<Event | null>
  /** Whether the focus is in the content, or in a portal opened from it. */
  hasFocusRef: React.MutableRefObject<boolean>
}

const PopoverContext = React.createContext<PopoverContextValue | null>(null)

function usePopoverContext(): PopoverContextValue {
  const ctx = React.useContext(PopoverContext)
  if (!ctx) {
    devWarn(
      'react-popover/context-outside-provider',
      'Popover compound components (PopoverTrigger/PopoverContent/etc.) must be rendered inside a <Popover>. The missing PopoverContext makes this throw.',
    )
    throw new Error('Popover compound components must be used within <Popover>')
  }
  return ctx
}

/* ------------------------------------------------------------------ */
/*  Popover (root provider)                                            */
/* ------------------------------------------------------------------ */

export interface PopoverProps {
  open?: boolean
  defaultOpen?: boolean
  onOpenChange?: (open: boolean) => void
  placement?: Side
  /** Whether a press outside closes it. Defaults to `true`. */
  closeOnPressOutside?: boolean
  /** Whether opening moves the focus to the first control in it, or to the popover itself. Defaults to `true`. */
  focusOnOpen?: boolean
  /** Whether closing gives the focus back to the trigger. Defaults to `true`. */
  returnFocus?: boolean
  children: React.ReactNode
}

export function Popover({
  open: controlledOpen,
  defaultOpen = false,
  onOpenChange,
  placement,
  closeOnPressOutside = true,
  focusOnOpen = true,
  returnFocus = true,
  children,
}: PopoverProps) {
  const [internalOpen, setInternalOpen] = React.useState(controlledOpen ?? defaultOpen)
  const isControlled = controlledOpen !== undefined
  const isOpen = isControlled ? controlledOpen : internalOpen

  const handleOpenChange = React.useCallback(
    (value: boolean) => {
      if (!isControlled) {
        setInternalOpen(value)
      }
      onOpenChange?.(value)
    },
    [isControlled, onOpenChange],
  )

  const idPrefix = `rfr-popover-${React.useId()}`
  const api = React.useMemo(
    () => createPopover({ open: isOpen, onOpenChange: handleOpenChange, placement, idPrefix }),
    [isOpen, handleOpenChange, placement, idPrefix],
  )

  const triggerRef = React.useRef<HTMLButtonElement | null>(null)
  const contentRef = React.useRef<HTMLDivElement | null>(null)
  const pressInsideRef = React.useRef<Event | null>(null)
  const hasFocusRef = React.useRef(false)

  // A finger closes when it lifts: it may be starting to scroll.
  React.useEffect(() => {
    if (!isOpen || !closeOnPressOutside) return
    let isTouchOutside = false
    const onPointerDown = (event: PointerEvent) => {
      const isOnTrigger = event.composedPath().includes(triggerRef.current as EventTarget)
      const isOutside = !isOnTrigger && event !== pressInsideRef.current
      isTouchOutside = isOutside && event.pointerType === 'touch'
      if (isOutside && !isTouchOutside) handleOpenChange(false)
    }
    const onPointerUp = () => {
      if (isTouchOutside) handleOpenChange(false)
      isTouchOutside = false
    }
    document.addEventListener('pointerdown', onPointerDown)
    document.addEventListener('pointerup', onPointerUp)
    return () => {
      document.removeEventListener('pointerdown', onPointerDown)
      document.removeEventListener('pointerup', onPointerUp)
    }
  }, [isOpen, closeOnPressOutside, handleOpenChange])

  React.useEffect(() => {
    if (isOpen) {
      const content = contentRef.current
      if (!focusOnOpen || !content || content.contains(document.activeElement)) return
      const [first = content] = getFocusableElements(content) as HTMLElement[]
      first.focus({ preventScroll: true })
      return
    }
    // The focus was in what is now gone. After a press outside the browser moves it on to what was pressed.
    if (hasFocusRef.current && returnFocus) triggerRef.current?.focus({ preventScroll: true })
    hasFocusRef.current = false
  }, [isOpen, focusOnOpen, returnFocus])

  const ctx = React.useMemo<PopoverContextValue>(
    () => ({ api, open: isOpen, setOpen: handleOpenChange, triggerRef, contentRef, pressInsideRef, hasFocusRef }),
    [api, isOpen, handleOpenChange],
  )

  return React.createElement(PopoverContext.Provider, { value: ctx }, children)
}

function useMergedRef<T>(own: React.MutableRefObject<T | null>, forwarded: React.ForwardedRef<T>, ofChild?: React.Ref<T>) {
  return React.useCallback(
    (node: T | null) => {
      own.current = node
      for (const ref of [forwarded, ofChild]) {
        if (typeof ref === 'function') ref(node)
        else if (ref) ref.current = node
      }
    },
    [own, forwarded, ofChild],
  )
}

/* ------------------------------------------------------------------ */
/*  PopoverTrigger                                                     */
/* ------------------------------------------------------------------ */

export interface PopoverTriggerProps extends React.ButtonHTMLAttributes<HTMLButtonElement> {
  /** Make the one element inside the trigger, such as a `Button`, in place of a button around it. */
  asChild?: boolean
}

type TriggerChild = React.ReactElement<React.ComponentPropsWithRef<'button'>> & { ref?: React.Ref<HTMLButtonElement> }

export const PopoverTrigger = React.forwardRef<HTMLButtonElement, PopoverTriggerProps>(
  function PopoverTrigger({ asChild = false, onClick, className, children, ...props }, forwardedRef) {
    const { api, setOpen, open, triggerRef } = usePopoverContext()
    const child = asChild && React.isValidElement(children) ? (children as TriggerChild) : null
    // React 19 moved ref into props; reading element.ref there emits a warning.
    const ref = useMergedRef(triggerRef, forwardedRef, React.version.startsWith('18.') ? child?.ref : child?.props.ref)

    const handleClick = (e: React.MouseEvent<HTMLButtonElement>) => {
      setOpen(!open)
      onClick?.(e)
    }
    const triggerProps = {
      ref,
      type: 'button' as const,
      'aria-expanded': api.triggerProps['aria-expanded'],
      'aria-controls': api.triggerProps['aria-controls'],
      'aria-haspopup': api.triggerProps['aria-haspopup'],
      onClick: handleClick,
      ...props,
    }

    if (child) {
      return React.cloneElement(child, {
        ...triggerProps,
        className: cn(popoverButtonClass, className, child.props.className),
        onClick: (e: React.MouseEvent<HTMLButtonElement>) => {
          child.props.onClick?.(e)
          if (!e.defaultPrevented) handleClick(e)
        },
      })
    }
    if (asChild) {
      devWarn('popover-trigger-asChild-child', 'PopoverTrigger: `asChild` expects a single React element child; rendering nothing.')
      return null
    }

    return (
      <button {...triggerProps} className={cn(popoverButtonClass, className)}>
        {children}
      </button>
    )
  },
)

/* ------------------------------------------------------------------ */
/*  Placement                                                          */
/* ------------------------------------------------------------------ */

const useIsomorphicLayoutEffect = typeof window !== 'undefined' ? React.useLayoutEffect : React.useEffect

/** For the pass that measures the content; the layout effect places it before the browser paints. */
const MEASURING_STYLE: React.CSSProperties = { position: 'fixed', top: 0, left: 0 }

/** The size the content has when nothing holds it to less than its own styles do. */
function wantedSize(content: HTMLElement) {
  const held = content.style.maxHeight
  content.style.maxHeight = ''
  const size = { width: content.offsetWidth, height: content.offsetHeight }
  content.style.maxHeight = held
  return size
}

/**
 * The content is portalled to <body>, so it is held beside its trigger with
 * fixed coordinates that follow scrolling, resizing and its own growth.
 * Without a trigger it stays where the caller's own styles put it, and as a
 * sheet on a phone where its classes do.
 */
function usePlacement(
  open: boolean,
  { side, align, sideOffset }: { side: Side; align: Align; sideOffset: number },
  sheetOnPhone: boolean,
  triggerRef: React.RefObject<HTMLElement | null>,
  contentRef: React.RefObject<HTMLElement | null>,
): { side: Side; style: React.CSSProperties } {
  const [placed, setPlaced] = React.useState<PopoverPosition | 'free' | 'sheet' | null>(null)

  useIsomorphicLayoutEffect(() => {
    if (!open) return
    const update = () => {
      const trigger = triggerRef.current
      const content = contentRef.current
      if (sheetOnPhone && isPopoverSheet()) return setPlaced('sheet')
      if (!trigger || !content) return setPlaced('free')
      setPlaced(computePopoverPosition({
        trigger: trigger.getBoundingClientRect(),
        content: wantedSize(content),
        viewport: { width: window.innerWidth, height: window.innerHeight },
        side,
        align,
        direction: directionOf(trigger),
        offset: sideOffset,
      }))
    }
    update()
    window.addEventListener('resize', update)
    window.addEventListener('scroll', update, true)
    const growth = typeof ResizeObserver === 'undefined' ? null : new ResizeObserver(update)
    if (contentRef.current) growth?.observe(contentRef.current)
    return () => {
      window.removeEventListener('resize', update)
      window.removeEventListener('scroll', update, true)
      growth?.disconnect()
    }
  }, [open, side, align, sideOffset, sheetOnPhone, triggerRef, contentRef])

  // The field in it may bring up the keyboard, which would cover the sheet.
  const isSheet = open && placed === 'sheet'
  React.useEffect(() => (isSheet && contentRef.current ? keepInVisibleArea(contentRef.current) : undefined), [isSheet, contentRef])

  if (typeof document === 'undefined' || placed === 'free' || placed === 'sheet') return { side, style: {} }
  if (!placed) return { side, style: MEASURING_STYLE }
  const { top, left, maxHeight, transformOrigin } = placed
  return {
    side: placed.side,
    style: { position: 'fixed', top, left, transformOrigin, ...(maxHeight === undefined ? {} : { maxHeight, overflowY: 'auto' }) },
  }
}

/* ------------------------------------------------------------------ */
/*  PopoverContent                                                     */
/* ------------------------------------------------------------------ */

export interface PopoverContentProps extends React.HTMLAttributes<HTMLDivElement> {
  side?: Side
  /** Which edges line up with the trigger. Defaults to `center`. */
  align?: Align
  /** Gap to the trigger, in px. Defaults to 8. */
  sideOffset?: number
  /** On a phone, show it as a sheet at the bottom of the screen in place of beside the trigger. */
  sheetOnPhone?: boolean
}

export const PopoverContent = React.forwardRef<HTMLDivElement, PopoverContentProps>(
  function PopoverContent({ side, align = 'center', sideOffset = 8, sheetOnPhone = false, className, style, children, onKeyDown, ...props }, forwardedRef) {
    const { api, open, setOpen, triggerRef, contentRef, pressInsideRef, hasFocusRef } = usePopoverContext()
    const ref = useMergedRef(contentRef, forwardedRef)
    const placement = usePlacement(
      open,
      { side: side ?? api.placement, align, sideOffset },
      sheetOnPhone,
      triggerRef,
      contentRef,
    )

    // In <body> the content no longer takes the direction of the text around its trigger.
    const [dir, setDir] = React.useState<'rtl'>()
    useIsomorphicLayoutEffect(() => {
      const trigger = triggerRef.current
      setDir(open && trigger && directionOf(trigger) === 'rtl' ? 'rtl' : undefined)
    }, [open, triggerRef])

    const handleKeyDown = (e: React.KeyboardEvent<HTMLDivElement>) => {
      onKeyDown?.(e)
      if (e.key !== 'Escape' || e.defaultPrevented) return
      // One press closes one thing: not also the dialog this stands in.
      e.preventDefault()
      setOpen(false)
    }

    if (!open) return null

    const content = (
      <div
        ref={ref}
        role={api.contentProps.role}
        id={api.contentProps.id}
        data-side={placement.side}
        data-align={align}
        className={cn(popoverContentVariants({ side: placement.side, sheetOnPhone: sheetOnPhone ? 'true' : 'false' }), className)}
        style={{ ...placement.style, ...style }}
        tabIndex={-1}
        dir={dir}
        onKeyDown={handleKeyDown}
        {...props}
        // React's events also come from portals opened in here, such as a menu's.
        onPointerDownCapture={(e) => {
          pressInsideRef.current = e.nativeEvent
          props.onPointerDownCapture?.(e)
        }}
        onFocusCapture={(e) => {
          hasFocusRef.current = true
          props.onFocusCapture?.(e)
        }}
        onBlurCapture={(e) => {
          hasFocusRef.current = false
          props.onBlurCapture?.(e)
        }}
      >
        {children}
      </div>
    )

    if (typeof document !== 'undefined') {
      return createPortal(content, document.body)
    }

    return content
  },
)

/* ------------------------------------------------------------------ */
/*  PopoverClose                                                       */
/* ------------------------------------------------------------------ */

export interface PopoverCloseProps extends React.ButtonHTMLAttributes<HTMLButtonElement> {}

export const PopoverClose = React.forwardRef<HTMLButtonElement, PopoverCloseProps>(
  function PopoverClose({ onClick, className, children, ...props }, ref) {
    const { setOpen } = usePopoverContext()

    const handleClick = (e: React.MouseEvent<HTMLButtonElement>) => {
      setOpen(false)
      onClick?.(e)
    }

    return (
      <button ref={ref} type="button" className={cn(popoverButtonClass, className)} onClick={handleClick} {...props}>
        {children}
      </button>
    )
  },
)
