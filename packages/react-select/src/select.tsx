import * as React from 'react'
import {
  createSelect,
  selectTriggerVariants,
  selectContentVariants,
  selectIconClass,
  selectItemCheckClass,
  selectItemVariants,
  selectRootClass,
  selectValueClass,
  type SelectOption,
} from '@refraction-ui/select'
import { cn, devWarn, openList } from '@refraction-ui/shared'

/** Layout can only be read in a browser; on the server the effect does nothing. */
const useIsomorphicLayoutEffect = typeof window !== 'undefined' ? React.useLayoutEffect : React.useEffect

/* ─── Context ──────────────────────────────────────────────────── */
interface SelectContextValue {
  value: string | undefined
  onValueChange: (value: string) => void
  open: boolean
  setOpen: (open: boolean) => void
  options: SelectOption[]
  disabled: boolean
  placeholder: string
  triggerId: string
  contentId: string
  /** The trigger, which the list is placed by and gives the focus back to. */
  triggerRef: React.MutableRefObject<HTMLButtonElement | null>
  /** Whether the list was opened from its end, with the up arrow. */
  fromEndRef: React.MutableRefObject<boolean>
  /** Label of each item by value, for `SelectValue`. */
  labels: ReadonlyMap<string, React.ReactNode>
  /** Mounted items report their label so `SelectValue` can show it. */
  registerLabel: (value: string, label: React.ReactNode) => void
  /**
   * Internal marker: `true` only on the context *default* (i.e. no `<Select>`
   * provider above this part). `<Select>` always supplies a value without
   * this flag. Used purely to detect the silent-default footgun — never read
   * for rendering.
   *
   * @internal
   */
  __isDefault?: boolean
}

const SelectContext = React.createContext<SelectContextValue>({
  __isDefault: true,
  value: undefined,
  onValueChange: () => {},
  open: false,
  setOpen: () => {},
  options: [],
  disabled: false,
  placeholder: 'Select an option',
  triggerId: '',
  contentId: '',
  triggerRef: { current: null },
  fromEndRef: { current: false },
  labels: new Map(),
  registerLabel: () => {},
})

/**
 * Read the select context for a compound part (`SelectTrigger`,
 * `SelectContent`, `SelectItem`).
 *
 * Footgun seam (epic #254 / #256, policy: `silent-default-context`): when a
 * part is rendered without a `<Select>` ancestor it silently reads inert
 * context defaults (no-op handlers, empty ids, never-open) and renders a dead
 * control with no error. There is no throw today and adding one would be a
 * breaking change, so per `docs/instrumentation/policy.md` a dev-only
 * `devWarn` is the *only* signal. Stripped in production, warn-once.
 *
 * Behaviour is unchanged: the default context value is still returned.
 */
function useSelectContext(part: string): SelectContextValue {
  const ctx = React.useContext(SelectContext)
  if (ctx.__isDefault) {
    devWarn(
      'react-select/no-select-provider',
      `<${part}> was rendered without a <Select> ancestor. It is silently ` +
        'reading inert context defaults (clicks/keyboard do nothing, it never ' +
        'opens). Wrap it in <Select>…</Select>.',
    )
  }
  return ctx
}

/* ─── Select (root) ────────────────────────────────────────────── */
export interface SelectProps {
  /** Selected value (controlled). */
  value?: string
  /** Initially selected value (uncontrolled). */
  defaultValue?: string
  onValueChange?: (value: string) => void
  disabled?: boolean
  children?: React.ReactNode
  /** Shown by `SelectValue` while nothing is selected. */
  placeholder?: string
  /** Class for the positioning wrapper the select renders around its parts. */
  className?: string
}

/**
 * Collect `value → label` for every `SelectItem` in the element tree, so the
 * trigger can show the selected label while the list is closed (items only
 * mount while open). Items nested inside custom components are not visible
 * here; those register their label when they first mount.
 */
function collectItemLabels(
  node: React.ReactNode,
  into: Map<string, React.ReactNode>,
): Map<string, React.ReactNode> {
  React.Children.forEach(node, (child) => {
    if (!React.isValidElement<{ value?: unknown; children?: React.ReactNode }>(child)) return
    if (child.type === SelectItem && typeof child.props.value === 'string') {
      into.set(child.props.value, child.props.children)
      return
    }
    collectItemLabels(child.props.children, into)
  })
  return into
}

/**
 * Select -- dropdown select with accessible keyboard and ARIA support.
 * Compound component: Select > SelectTrigger (> SelectValue) + SelectContent > SelectItem.
 * Renders a `relative` wrapper so the listbox floats under the trigger, and
 * closes on a pointer press outside it.
 */
export function Select({
  value: controlledValue,
  defaultValue,
  onValueChange,
  disabled = false,
  children,
  placeholder = 'Select an option',
  className,
}: SelectProps) {
  const [open, setOpen] = React.useState(false)
  const [uncontrolledValue, setUncontrolledValue] = React.useState(defaultValue)
  const isControlled = controlledValue !== undefined
  const value = isControlled ? controlledValue : uncontrolledValue
  const rootRef = React.useRef<HTMLDivElement>(null)
  const triggerRef = React.useRef<HTMLButtonElement | null>(null)
  const fromEndRef = React.useRef(false)

  // Stable across renders and SSR-safe (the core's generateId is per-call).
  const baseId = React.useId()
  const triggerId = `${baseId}-trigger`
  const contentId = `${baseId}-content`

  const [registered, setRegistered] = React.useState<ReadonlyMap<string, React.ReactNode>>(
    () => new Map(),
  )
  const registerLabel = React.useCallback((itemValue: string, label: React.ReactNode) => {
    setRegistered((prev) => {
      if (prev.get(itemValue) === label) return prev
      const next = new Map(prev)
      next.set(itemValue, label)
      return next
    })
  }, [])
  const labels = React.useMemo(
    () => collectItemLabels(children, new Map(registered)),
    [children, registered],
  )

  React.useEffect(() => {
    if (!open) return
    const onPointerDown = (event: PointerEvent) => {
      if (rootRef.current && !rootRef.current.contains(event.target as Node)) setOpen(false)
    }
    document.addEventListener('pointerdown', onPointerDown)
    return () => document.removeEventListener('pointerdown', onPointerDown)
  }, [open])

  const handleValueChange = React.useCallback(
    (next: string) => {
      if (!isControlled) setUncontrolledValue(next)
      onValueChange?.(next)
    },
    [isControlled, onValueChange],
  )

  return (
    <SelectContext.Provider
      value={{
        value,
        onValueChange: handleValueChange,
        open,
        setOpen: (v) => {
          if (!disabled) setOpen(v)
        },
        options: [],
        disabled,
        placeholder,
        triggerId,
        contentId,
        triggerRef,
        fromEndRef,
        labels,
        registerLabel,
      }}
    >
      <div ref={rootRef} className={cn(selectRootClass, className)} data-slot="select">
        {children}
      </div>
    </SelectContext.Provider>
  )
}

/* ─── SelectTrigger ────────────────────────────────────────────── */
export interface SelectTriggerProps extends React.ButtonHTMLAttributes<HTMLButtonElement> {
  size?: 'sm' | 'default' | 'lg'
}

export const SelectTrigger = React.forwardRef<HTMLButtonElement, SelectTriggerProps>(
  function SelectTrigger({ className, children, size = 'default', onClick, onKeyDown, ...props }, forwardedRef) {
    const { open, setOpen, disabled, triggerId, contentId, triggerRef, fromEndRef } = useSelectContext('SelectTrigger')
    const ref = React.useCallback(
      (node: HTMLButtonElement | null) => {
        triggerRef.current = node
        if (typeof forwardedRef === 'function') forwardedRef(node)
        else if (forwardedRef) forwardedRef.current = node
      },
      [forwardedRef, triggerRef],
    )

    const api = createSelect({ disabled, open, ids: { trigger: triggerId, content: contentId } })

    const show = (next: boolean, fromEnd = false) => {
      if (disabled) return
      fromEndRef.current = fromEnd
      setOpen(next)
    }

    const handleClick = (e: React.MouseEvent<HTMLButtonElement>) => {
      onClick?.(e)
      if (!e.defaultPrevented) show(!open)
    }

    const handleKeyDown = (e: React.KeyboardEvent<HTMLButtonElement>) => {
      onKeyDown?.(e)
      if (e.defaultPrevented) return
      if (e.key === 'Enter' || e.key === ' ') {
        e.preventDefault()
        // Not again and again while the key is held.
        if (!e.repeat) show(!open)
      }
      if (e.key === 'Escape') {
        setOpen(false)
      }
      if ((e.key === 'ArrowDown' || e.key === 'ArrowUp') && !open) {
        e.preventDefault()
        show(true, e.key === 'ArrowUp')
      }
    }

    return (
      <button
        ref={ref}
        type="button"
        id={triggerId}
        className={cn(selectTriggerVariants({ size }), className)}
        onClick={handleClick}
        onKeyDown={handleKeyDown}
        disabled={disabled}
        {...api.triggerProps.ariaProps}
        {...api.triggerProps.dataAttributes}
        {...props}
      >
        {/* Plain text ends in an ellipsis; an element, like SelectValue, sees to itself. */}
        {React.Children.toArray(children).every((child) => typeof child === 'string' || typeof child === 'number') ? (
          <span className={selectValueClass}>{children}</span>
        ) : (
          children
        )}
        <svg
          className={selectIconClass}
          xmlns="http://www.w3.org/2000/svg"
          viewBox="0 0 24 24"
          fill="none"
          stroke="currentColor"
          strokeWidth="2"
          strokeLinecap="round"
          strokeLinejoin="round"
          aria-hidden="true"
        >
          <path d="m6 9 6 6 6-6" />
        </svg>
      </button>
    )
  },
)

/* ─── SelectContent ────────────────────────────────────────────── */
export interface SelectContentProps extends React.HTMLAttributes<HTMLDivElement> {}

export const SelectContent = React.forwardRef<HTMLDivElement, SelectContentProps>(
  function SelectContent({ className, children, ...props }, forwardedRef) {
    const { open, contentId, triggerId, triggerRef, fromEndRef, setOpen } = useSelectContext('SelectContent')
    const containerRef = React.useRef<HTMLDivElement | null>(null)

    // Merge refs
    const ref = React.useCallback(
      (node: HTMLDivElement | null) => {
        containerRef.current = node
        if (typeof forwardedRef === 'function') forwardedRef(node)
        else if (forwardedRef) forwardedRef.current = node
      },
      [forwardedRef]
    )

    // Read when it closes, so a new callback does not open the list anew.
    const setOpenRef = React.useRef(setOpen)
    React.useEffect(() => {
      setOpenRef.current = setOpen
    })

    useIsomorphicLayoutEffect(() => {
      if (!open || !containerRef.current) return
      return openList(containerRef.current, triggerRef.current, () => setOpenRef.current(false), {
        fromEnd: fromEndRef.current,
      })
    }, [open, triggerRef, fromEndRef])

    if (!open) return null

    return (
      <div
        ref={ref}
        id={contentId}
        className={cn(selectContentVariants(), className)}
        role="listbox"
        aria-labelledby={triggerRef.current?.id || triggerId}
        data-state={open ? 'open' : 'closed'}
        tabIndex={-1}
        {...props}
      >
        {children}
      </div>
    )
  },
)

/* ─── SelectItem ───────────────────────────────────────────────── */
export interface SelectItemProps extends React.HTMLAttributes<HTMLDivElement> {
  value: string
  disabled?: boolean
}

export const SelectItem = React.forwardRef<HTMLDivElement, SelectItemProps>(
  function SelectItem(
    { className, children, value: itemValue, disabled: itemDisabled = false, onClick, onKeyDown, ...props },
    ref,
  ) {
    const { value, onValueChange, setOpen, triggerRef, registerLabel } = useSelectContext('SelectItem')
    const isSelected = value === itemValue

    React.useEffect(() => {
      registerLabel(itemValue, children)
    }, [registerLabel, itemValue, children])

    const choose = () => {
      if (itemDisabled) return
      onValueChange(itemValue)
      setOpen(false)
      triggerRef.current?.focus()
    }

    const handleClick = (e: React.MouseEvent<HTMLDivElement>) => {
      onClick?.(e)
      if (!e.defaultPrevented) choose()
    }

    const handleKeyDown = (e: React.KeyboardEvent<HTMLDivElement>) => {
      onKeyDown?.(e)
      if (e.defaultPrevented) return
      if ((e.key === 'Enter' || e.key === ' ') && !itemDisabled) {
        e.preventDefault()
        // The key that opened the list is often still down.
        if (!e.repeat) choose()
      }
    }

    return (
      <div
        ref={ref}
        className={cn(selectItemVariants({ selected: isSelected ? 'true' : 'false' }), className)}
        role="option"
        aria-selected={isSelected}
        aria-disabled={itemDisabled || undefined}
        data-state={isSelected ? 'checked' : undefined}
        data-disabled={itemDisabled ? '' : undefined}
        tabIndex={itemDisabled ? undefined : 0}
        onClick={handleClick}
        onKeyDown={handleKeyDown}
        {...props}
      >
        {children}
        {isSelected && (
          <svg
            className={selectItemCheckClass}
            xmlns="http://www.w3.org/2000/svg"
            viewBox="0 0 24 24"
            fill="none"
            stroke="currentColor"
            strokeWidth="2"
            strokeLinecap="round"
            strokeLinejoin="round"
            aria-hidden="true"
          >
            <path d="M20 6L9 17l-5-5" />
          </svg>
        )}
      </div>
    )
  },
)

/* ─── SelectValue ──────────────────────────────────────────────── */
export interface SelectValueProps extends React.HTMLAttributes<HTMLSpanElement> {
  /** Shown while nothing is selected. Defaults to the `Select` placeholder. */
  placeholder?: React.ReactNode
}

/**
 * SelectValue -- place inside `SelectTrigger` to show the selected item's
 * label (its `SelectItem` children), or the placeholder when nothing is
 * selected. Pass `children` to render the value yourself.
 */
export const SelectValue = React.forwardRef<HTMLSpanElement, SelectValueProps>(
  function SelectValue({ placeholder, className, children, ...props }, ref) {
    const ctx = useSelectContext('SelectValue')
    const label = ctx.value !== undefined ? ctx.labels.get(ctx.value) : undefined
    const showPlaceholder = children == null && label === undefined
    return (
      <span
        ref={ref}
        className={cn(selectValueClass, className)}
        data-placeholder={showPlaceholder ? '' : undefined}
        {...props}
      >
        {children ?? (showPlaceholder ? (placeholder ?? ctx.placeholder) : label)}
      </span>
    )
  },
)
