import * as React from 'react'
import {
  createCollapsible,
  collapsibleContentVariants,
  collapsibleTriggerVariants,
  type CollapsibleProps as CoreCollapsibleProps,
} from '@refraction-ui/collapsible'
import { cn, devWarn } from '@refraction-ui/shared'

// ---------------------------------------------------------------------------
// Context
// ---------------------------------------------------------------------------

interface CollapsibleContextValue {
  open: boolean
  onOpenChange: (open: boolean) => void
  disabled: boolean
  contentId: string
  /** Whether it has opened or closed since it came on the page. */
  moved: boolean
}

const CollapsibleContext = React.createContext<CollapsibleContextValue | null>(null)

function useCollapsibleContext(): CollapsibleContextValue {
  const ctx = React.useContext(CollapsibleContext)
  if (!ctx) {
    devWarn(
      'react-collapsible/context-outside-provider',
      'Collapsible compound components (CollapsibleTrigger/CollapsibleContent) must be rendered inside a <Collapsible>. The missing CollapsibleContext makes this throw.',
    )
    throw new Error(
      'Collapsible compound components must be used within <Collapsible>',
    )
  }
  return ctx
}

// ---------------------------------------------------------------------------
// Collapsible (root provider)
// ---------------------------------------------------------------------------

export interface CollapsibleProps {
  open?: boolean
  defaultOpen?: boolean
  onOpenChange?: (open: boolean) => void
  disabled?: boolean
  children?: React.ReactNode
  className?: string
}

export function Collapsible({
  open: controlledOpen,
  defaultOpen = false,
  onOpenChange,
  disabled = false,
  children,
  className,
}: CollapsibleProps) {
  const [uncontrolledOpen, setUncontrolledOpen] = React.useState(defaultOpen)
  const isControlled = controlledOpen !== undefined
  const open = isControlled ? controlledOpen : uncontrolledOpen
  const [initiallyOpen] = React.useState(open)
  const [moved, setMoved] = React.useState(false)
  if (!moved && open !== initiallyOpen) setMoved(true)

  const handleOpenChange = React.useCallback(
    (next: boolean) => {
      if (!isControlled) {
        setUncontrolledOpen(next)
      }
      onOpenChange?.(next)
    },
    [isControlled, onOpenChange],
  )

  // Use the headless core to get a stable content ID
  const idPrefix = `rfr-collapsible-${React.useId()}`
  const apiRef = React.useRef<ReturnType<typeof createCollapsible> | null>(null)
  if (apiRef.current === null) {
    apiRef.current = createCollapsible({ open, defaultOpen, disabled, idPrefix })
  }
  const contentId = apiRef.current.contentProps.id

  const ctx = React.useMemo<CollapsibleContextValue>(
    () => ({
      open,
      onOpenChange: handleOpenChange,
      disabled,
      contentId,
      moved,
    }),
    [open, handleOpenChange, disabled, contentId, moved],
  )

  return React.createElement(
    CollapsibleContext.Provider,
    { value: ctx },
    React.createElement(
      'div',
      {
        'data-state': open ? 'open' : 'closed',
        'data-disabled': disabled ? '' : undefined,
        className,
      },
      children,
    ),
  )
}

// ---------------------------------------------------------------------------
// CollapsibleTrigger
// ---------------------------------------------------------------------------

export interface CollapsibleTriggerProps
  extends React.ButtonHTMLAttributes<HTMLButtonElement> {}

export const CollapsibleTrigger = React.forwardRef<
  HTMLButtonElement,
  CollapsibleTriggerProps
>(function CollapsibleTrigger({ onClick, disabled: disabledProp, className, children, ...props }, ref) {
  const { open, onOpenChange, disabled: ctxDisabled, contentId } =
    useCollapsibleContext()
  const disabled = disabledProp ?? ctxDisabled

  const handleClick = (e: React.MouseEvent<HTMLButtonElement>) => {
    onClick?.(e)
    if (!e.defaultPrevented && !disabled) onOpenChange(!open)
  }

  return React.createElement(
    'button',
    {
      ref,
      type: 'button',
      'aria-expanded': open,
      'aria-controls': contentId,
      'data-state': open ? 'open' : 'closed',
      'data-disabled': disabled ? '' : undefined,
      disabled: disabled || undefined,
      className: cn(collapsibleTriggerVariants(), className),
      onClick: handleClick,
      ...props,
    },
    children,
  )
})

// ---------------------------------------------------------------------------
// CollapsibleContent
// ---------------------------------------------------------------------------

export interface CollapsibleContentProps
  extends React.HTMLAttributes<HTMLDivElement> {}

export const CollapsibleContent = React.forwardRef<
  HTMLDivElement,
  CollapsibleContentProps
>(function CollapsibleContent({ className, children, ...props }, ref) {
  const { open, contentId, moved } = useCollapsibleContext()
  const dataState = open ? 'open' : 'closed'
  // Closed content stays on the page, hidden: it keeps what was done in it,
  // and the trigger's `aria-controls` has something to name.
  return React.createElement(
    'div',
    {
      ref,
      id: contentId,
      role: 'region',
      'data-state': dataState,
      'data-moved': moved,
      hidden: !open,
      className: cn(collapsibleContentVariants({ state: dataState }), className),
      ...props,
    },
    children,
  )
})
