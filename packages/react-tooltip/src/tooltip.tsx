import * as React from 'react'
import { createPortal } from 'react-dom'
import {
  computeTooltipPosition,
  createTooltip,
  tooltipContentVariants,
  type TooltipAPI,
  type TooltipPosition,
} from '@refraction-ui/tooltip'
import type { Side } from '@refraction-ui/shared'
import { cn, devWarn } from '@refraction-ui/shared'

/* ------------------------------------------------------------------ */
/*  Context                                                            */
/* ------------------------------------------------------------------ */

interface TooltipContextValue {
  api: TooltipAPI
  open: boolean
  /** The pointer or the focus arrived. */
  enter: () => void
  /** It left. */
  leave: () => void
  /** Keeps it closed until the pointer or the focus leaves. */
  dismiss: () => void
  closeOnEscape: boolean
  /** The trigger element, so the portalled content can sit beside it. */
  triggerRef: React.MutableRefObject<HTMLSpanElement | null>
}

const TooltipContext = React.createContext<TooltipContextValue | null>(null)

function useTooltipContext(): TooltipContextValue {
  const ctx = React.useContext(TooltipContext)
  if (!ctx) {
    devWarn(
      'react-tooltip/context-outside-provider',
      'Tooltip compound components (TooltipTrigger/TooltipContent/etc.) must be rendered inside a <Tooltip>. The missing TooltipContext makes this throw.',
    )
    throw new Error('Tooltip compound components must be used within <Tooltip>')
  }
  return ctx
}

/* ------------------------------------------------------------------ */
/*  Tooltip (root provider)                                            */
/* ------------------------------------------------------------------ */

export interface TooltipProps {
  open?: boolean
  defaultOpen?: boolean
  onOpenChange?: (open: boolean) => void
  placement?: Side
  delayDuration?: number
  /** Whether Escape hides it, for a reader whose view it covers. Defaults to `true`. */
  closeOnEscape?: boolean
  children: React.ReactNode
}

export function Tooltip({
  open: controlledOpen,
  defaultOpen = false,
  onOpenChange,
  placement,
  delayDuration = 300,
  closeOnEscape = true,
  children,
}: TooltipProps) {
  const [internalOpen, setInternalOpen] = React.useState(controlledOpen ?? defaultOpen)
  const isControlled = controlledOpen !== undefined
  const isOpen = isControlled ? controlledOpen : internalOpen
  const timerRef = React.useRef<ReturnType<typeof setTimeout> | null>(null)
  const dismissedRef = React.useRef(false)

  const handleOpenChange = React.useCallback(
    (value: boolean) => {
      if (!isControlled) {
        setInternalOpen(value)
      }
      onOpenChange?.(value)
    },
    [isControlled, onOpenChange],
  )

  const idPrefix = `rfr-tooltip-${React.useId()}`
  const api = React.useMemo(
    () => createTooltip({ open: isOpen, onOpenChange: handleOpenChange, placement, delayDuration, idPrefix }),
    [isOpen, handleOpenChange, placement, delayDuration, idPrefix],
  )

  const cancelDelay = React.useCallback(() => {
    if (timerRef.current !== null) {
      clearTimeout(timerRef.current)
      timerRef.current = null
    }
  }, [])

  const enter = React.useCallback(() => {
    cancelDelay()
    if (dismissedRef.current) return
    if (delayDuration <= 0) {
      handleOpenChange(true)
      return
    }
    timerRef.current = setTimeout(() => {
      handleOpenChange(true)
      timerRef.current = null
    }, delayDuration)
  }, [cancelDelay, delayDuration, handleOpenChange])

  const leave = React.useCallback(() => {
    cancelDelay()
    dismissedRef.current = false
    handleOpenChange(false)
  }, [cancelDelay, handleOpenChange])

  const dismiss = React.useCallback(() => {
    cancelDelay()
    dismissedRef.current = true
  }, [cancelDelay])

  // Clean up timer on unmount
  React.useEffect(() => {
    return () => {
      if (timerRef.current !== null) {
        clearTimeout(timerRef.current)
      }
    }
  }, [])

  // On the document, as the focus may be anywhere while the pointer holds it open. The key goes on to
  // others: a dialog must close at one press, though a button in it that has the focus shows its name.
  React.useEffect(() => {
    if (!isOpen || !closeOnEscape) return
    const onKeyDown = (event: KeyboardEvent) => {
      if (event.key !== 'Escape') return
      dismiss()
      handleOpenChange(false)
    }
    document.addEventListener('keydown', onKeyDown, true)
    return () => document.removeEventListener('keydown', onKeyDown, true)
  }, [isOpen, closeOnEscape, dismiss, handleOpenChange])

  const triggerRef = React.useRef<HTMLSpanElement | null>(null)

  const ctx = React.useMemo<TooltipContextValue>(
    () => ({ api, open: isOpen, enter, leave, dismiss, closeOnEscape, triggerRef }),
    [api, isOpen, enter, leave, dismiss, closeOnEscape],
  )

  return React.createElement(TooltipContext.Provider, { value: ctx }, children)
}

function useMergedRef<T>(own: React.MutableRefObject<T | null>, forwarded: React.ForwardedRef<T>) {
  return React.useCallback(
    (node: T | null) => {
      own.current = node
      if (typeof forwarded === 'function') forwarded(node)
      else if (forwarded) forwarded.current = node
    },
    [own, forwarded],
  )
}

/* ------------------------------------------------------------------ */
/*  TooltipTrigger                                                     */
/* ------------------------------------------------------------------ */

export interface TooltipTriggerProps extends React.HTMLAttributes<HTMLSpanElement> {}

export const TooltipTrigger = React.forwardRef<HTMLSpanElement, TooltipTriggerProps>(
  function TooltipTrigger({ onMouseEnter, onMouseLeave, onFocus, onBlur, onKeyDown, children, ...props }, forwardedRef) {
    const { api, enter, leave, dismiss, closeOnEscape, triggerRef } = useTooltipContext()
    const ref = useMergedRef(triggerRef, forwardedRef)

    const handleMouseEnter = (e: React.MouseEvent<HTMLSpanElement>) => {
      enter()
      onMouseEnter?.(e)
    }

    const handleMouseLeave = (e: React.MouseEvent<HTMLSpanElement>) => {
      leave()
      onMouseLeave?.(e)
    }

    const handleFocus = (e: React.FocusEvent<HTMLSpanElement>) => {
      enter()
      onFocus?.(e)
    }

    const handleBlur = (e: React.FocusEvent<HTMLSpanElement>) => {
      leave()
      onBlur?.(e)
    }

    // One that is about to open: an open one listens on the document.
    const handleKeyDown = (e: React.KeyboardEvent<HTMLSpanElement>) => {
      if (closeOnEscape && e.key === 'Escape') dismiss()
      onKeyDown?.(e)
    }

    return (
      <span
        ref={ref}
        aria-describedby={api.triggerProps['aria-describedby']}
        onMouseEnter={handleMouseEnter}
        onMouseLeave={handleMouseLeave}
        onFocus={handleFocus}
        onBlur={handleBlur}
        onKeyDown={handleKeyDown}
        {...props}
      >
        {children}
      </span>
    )
  },
)

/* ------------------------------------------------------------------ */
/*  Placement                                                          */
/* ------------------------------------------------------------------ */

const useIsomorphicLayoutEffect = typeof window !== 'undefined' ? React.useLayoutEffect : React.useEffect

/** For the pass that measures the content; the layout effect places it before the browser paints. */
const MEASURING_STYLE: React.CSSProperties = { position: 'fixed', top: 0, left: 0 }

/**
 * The box of the trigger with what it holds. The span alone is only as tall as
 * a line of text, less than the button in it, or has no box (`contents`).
 */
function triggerBox(trigger: HTMLElement) {
  const boxes = [trigger, ...Array.from(trigger.children)]
    .map((el) => el.getBoundingClientRect())
    .filter((box) => box.width > 0 || box.height > 0)
  if (boxes.length === 0) return trigger.getBoundingClientRect()
  return {
    top: Math.min(...boxes.map((box) => box.top)),
    right: Math.max(...boxes.map((box) => box.right)),
    bottom: Math.max(...boxes.map((box) => box.bottom)),
    left: Math.min(...boxes.map((box) => box.left)),
  }
}

/**
 * The content is portalled to <body>, so it is held beside its trigger with
 * fixed coordinates that follow scrolling and resizing. Without a trigger it
 * stays where the caller's own styles put it.
 */
function usePlacement(
  open: boolean,
  side: Side,
  sideOffset: number,
  triggerRef: React.RefObject<HTMLElement | null>,
  contentRef: React.RefObject<HTMLElement | null>,
): { side: Side; style: React.CSSProperties } {
  const [placed, setPlaced] = React.useState<TooltipPosition | 'free' | null>(null)

  useIsomorphicLayoutEffect(() => {
    if (!open) return
    const update = () => {
      const trigger = triggerRef.current
      const content = contentRef.current
      if (!trigger || !content) return setPlaced('free')
      setPlaced(computeTooltipPosition({
        trigger: triggerBox(trigger),
        content: { width: content.offsetWidth, height: content.offsetHeight },
        viewport: { width: window.innerWidth, height: window.innerHeight },
        side,
        offset: sideOffset,
      }))
    }
    update()
    window.addEventListener('resize', update)
    window.addEventListener('scroll', update, true)
    return () => {
      window.removeEventListener('resize', update)
      window.removeEventListener('scroll', update, true)
    }
  }, [open, side, sideOffset, triggerRef, contentRef])

  if (typeof document === 'undefined' || placed === 'free') return { side, style: {} }
  if (!placed) return { side, style: MEASURING_STYLE }
  return { side: placed.side, style: { position: 'fixed', top: placed.top, left: placed.left } }
}

/* ------------------------------------------------------------------ */
/*  TooltipContent                                                     */
/* ------------------------------------------------------------------ */

export interface TooltipContentProps extends React.HTMLAttributes<HTMLDivElement> {
  side?: Side
  /** Gap to the trigger, in px. Defaults to 6. */
  sideOffset?: number
}

export const TooltipContent = React.forwardRef<HTMLDivElement, TooltipContentProps>(
  function TooltipContent({ side, sideOffset = 6, className, style, children, ...props }, forwardedRef) {
    const { api, open, triggerRef } = useTooltipContext()
    const contentRef = React.useRef<HTMLDivElement | null>(null)
    const ref = useMergedRef(contentRef, forwardedRef)
    const placement = usePlacement(open, side ?? api.placement, sideOffset, triggerRef, contentRef)

    if (!open) return null

    const content = (
      <div
        ref={ref}
        role={api.contentProps.role}
        id={api.contentProps.id}
        data-side={placement.side}
        className={cn(tooltipContentVariants({ side: placement.side }), className)}
        style={{ ...placement.style, ...style }}
        {...props}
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
