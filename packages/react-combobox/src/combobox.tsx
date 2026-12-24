import * as React from 'react'
import { createPortal } from 'react-dom'
import { HighlightText, type HighlightTextProps } from '@refraction-ui/react-highlight-text'
import { cn, cva, devWarn, FOCUSABLE_SELECTOR } from '@refraction-ui/shared'
import {
  DEFAULT_SIDE_OFFSET,
  scrollOptionIntoList,
  useComboboxPlacement,
  useIsomorphicLayoutEffect,
  type ComboboxAlign,
} from './placement.js'

/* ─── Types ────────────────────────────────────────────────────── */

export interface ComboboxOption {
  value: string
  label: string
  disabled?: boolean
}

export type ComboboxFilter = (option: ComboboxOption, query: string) => boolean

const defaultFilter: ComboboxFilter = (option, query) => {
  if (!query) return true
  return option.label.toLowerCase().includes(query.toLowerCase())
}

/* ─── Variants ─────────────────────────────────────────────────── */

const fieldSizes = {
  sm: 'h-8 text-xs',
  default: 'h-9 text-sm',
  lg: 'h-10 text-base',
}

export const comboboxTriggerVariants = cva({
  base: 'flex w-full items-center justify-between rounded-md border border-input bg-transparent px-3 py-2 text-sm shadow-sm ring-offset-background placeholder:text-muted-foreground focus:outline-none focus:ring-1 focus:ring-ring disabled:cursor-not-allowed disabled:opacity-50',
  variants: {
    size: fieldSizes,
  },
  defaultVariants: {
    size: 'default',
  },
})

export const comboboxFieldVariants = cva({
  base: 'flex w-full items-center gap-2 rounded-md border border-input bg-transparent px-3 shadow-sm focus-within:ring-1 focus-within:ring-ring',
  variants: {
    size: fieldSizes,
    disabled: {
      true: 'cursor-not-allowed opacity-50',
      false: 'cursor-text',
    },
  },
  defaultVariants: {
    size: 'default',
    disabled: 'false',
  },
})

/** The field draws the focus ring, so its input draws none. */
const fieldInputClass =
  'min-w-0 flex-1 text-ellipsis bg-transparent outline-none placeholder:text-muted-foreground focus-visible:ring-0 focus-visible:ring-offset-0 disabled:cursor-not-allowed'

export const comboboxContentVariants = cva({
  base: 'relative z-50 flex max-h-[min(24rem,var(--combobox-available-height,24rem))] min-w-[8rem] flex-col overflow-hidden rounded-md border bg-popover text-popover-foreground shadow-md animate-in fade-in-0 zoom-in-95',
})

export const comboboxInputVariants = cva({
  base: 'flex h-9 w-full shrink-0 rounded-md border-0 border-b bg-transparent px-3 py-2 text-sm outline-none placeholder:text-muted-foreground disabled:cursor-not-allowed disabled:opacity-50',
})

export const comboboxListVariants = cva({
  base: 'max-h-[300px] overflow-y-auto overflow-x-hidden p-1',
})

export const comboboxItemVariants = cva({
  base: 'relative flex w-full cursor-default select-none items-center rounded-sm px-2 py-1.5 text-sm outline-none data-[highlighted]:bg-accent data-[highlighted]:text-accent-foreground data-[disabled]:pointer-events-none data-[disabled]:opacity-50',
  variants: {
    selected: {
      true: 'bg-accent/50 font-medium',
      false: '',
    },
  },
  defaultVariants: {
    selected: 'false',
  },
})

export const comboboxEmptyVariants = cva({
  base: 'py-6 text-center text-sm text-muted-foreground',
})

/* ─── Context ──────────────────────────────────────────────────── */

interface RegisteredItem {
  id: string
  value: string
  disabled: boolean
  label: string
}

interface ComboboxContextValue {
  value: string | undefined
  /** Take a value, close the list and give focus back. */
  choose: (value: string) => void
  open: boolean
  setOpen: (open: boolean) => void
  query: string
  setQuery: (query: string) => void
  highlightedValue: string | undefined
  setHighlightedValue: (value: string | undefined) => void
  /** Set when the pointer moved the highlight: that option is already in view. */
  highlightedByPointerRef: React.MutableRefObject<boolean>
  /** Where the pointer was last seen over an option of the open list. */
  pointerPositionRef: React.MutableRefObject<{ x: number; y: number } | null>
  registerItem: (item: RegisteredItem) => void
  unregisterItem: (id: string) => void
  matches: (option: { value: string; label: string; disabled?: boolean }) => boolean
  itemMatchesQuery: (label: string, value: string, disabled: boolean) => boolean
  visibleCount: number
  setVisibleCount: (count: number) => void
  ids: {
    trigger: string
    content: string
    list: string
    input: string
    item: (value: string) => string
  }
  disabled: boolean
  options: ComboboxOption[]
  hasOptions: boolean
  filter: ComboboxFilter
  selectedLabel: string | undefined
  /** Id of the ComboboxField, when there is one in place of a trigger. */
  fieldId: string | undefined
  setFieldId: (id: string | undefined) => void
  returnFocus: () => void
  /** Focus is coming back by `returnFocus`, which must not open the list. */
  returningFocusRef: React.MutableRefObject<boolean>
  /** The trigger, or the field's input: what focus returns to. */
  triggerRef: React.MutableRefObject<HTMLElement | null>
  /** The trigger, or the box around the field: what the list hangs from. */
  anchorRef: React.MutableRefObject<HTMLElement | null>
  contentRef: React.MutableRefObject<HTMLDivElement | null>
  inputRef: React.MutableRefObject<HTMLInputElement | null>
}

const ComboboxContext = React.createContext<ComboboxContextValue | null>(null)

function useComboboxContext(): ComboboxContextValue {
  const ctx = React.useContext(ComboboxContext)
  if (!ctx) {
    devWarn(
      'react-combobox/context-outside-provider',
      'Combobox compound components (ComboboxInput/ComboboxContent/ComboboxItem/etc.) must be rendered inside a <Combobox>. The missing ComboboxContext makes this throw.',
    )
    throw new Error('Combobox compound components must be used within <Combobox>')
  }
  return ctx
}

/* ─── Combobox (root) ──────────────────────────────────────────── */

export interface ComboboxProps {
  value?: string
  defaultValue?: string
  onValueChange?: (value: string) => void
  open?: boolean
  defaultOpen?: boolean
  onOpenChange?: (open: boolean) => void
  options?: ComboboxOption[]
  filter?: ComboboxFilter
  disabled?: boolean
  children?: React.ReactNode
}

/**
 * Combobox -- searchable select with text-based filtering.
 *
 * Compound component:
 *   Combobox > ComboboxTrigger + ComboboxContent
 *   ComboboxContent > ComboboxInput + ComboboxList(ComboboxItem...) + ComboboxEmpty
 *
 * Or, to type in the box itself:
 *   Combobox > ComboboxField + ComboboxContent
 *   ComboboxContent > ComboboxList(ComboboxItem...) + ComboboxEmpty
 *
 * Supports both controlled (value/onValueChange) and uncontrolled (defaultValue) modes.
 * Options can be supplied via the `options` prop (auto-renders items) or by composing
 * <ComboboxItem> children inside <ComboboxList> for full control. With both, the
 * children are shown and `options` names the selected value before the first opening.
 */
export function Combobox({
  value: valueProp,
  defaultValue,
  onValueChange,
  open: openProp,
  defaultOpen = false,
  onOpenChange,
  options,
  filter = defaultFilter,
  disabled = false,
  children,
}: ComboboxProps) {
  const isValueControlled = valueProp !== undefined
  const [internalValue, setInternalValue] = React.useState<string | undefined>(defaultValue)
  const value = isValueControlled ? valueProp : internalValue

  const isOpenControlled = openProp !== undefined
  const [internalOpen, setInternalOpen] = React.useState(defaultOpen)
  const open = isOpenControlled ? openProp : internalOpen

  const [query, setQuery] = React.useState('')
  const [highlightedValue, setHighlightedValue] = React.useState<string | undefined>(undefined)
  const [registry, setRegistry] = React.useState<RegisteredItem[]>([])
  const [visibleCount, setVisibleCount] = React.useState(0)
  const [fieldId, setFieldId] = React.useState<string>()

  const idBase = React.useId()

  // Items leave the registry when the list closes; the selected label must not.
  const labelsRef = React.useRef(new Map<string, string>())
  const highlightedByPointerRef = React.useRef(false)
  const pointerPositionRef = React.useRef<{ x: number; y: number } | null>(null)
  const returningFocusRef = React.useRef(false)
  const triggerRef = React.useRef<HTMLElement | null>(null)
  const anchorRef = React.useRef<HTMLElement | null>(null)
  const contentRef = React.useRef<HTMLDivElement | null>(null)
  const inputRef = React.useRef<HTMLInputElement | null>(null)

  const handleValueChange = React.useCallback(
    (next: string) => {
      if (!isValueControlled) setInternalValue(next)
      onValueChange?.(next)
    },
    [isValueControlled, onValueChange],
  )

  const handleOpenChange = React.useCallback(
    (next: boolean) => {
      if (disabled && next) return
      if (!isOpenControlled) setInternalOpen(next)
      onOpenChange?.(next)
      if (!next) {
        // Reset query when closing
        setQuery('')
        setHighlightedValue(undefined)
      }
    },
    [disabled, isOpenControlled, onOpenChange],
  )

  const returnFocus = React.useCallback(() => {
    setTimeout(() => {
      returningFocusRef.current = true
      triggerRef.current?.focus()
      returningFocusRef.current = false
    }, 0)
  }, [])

  const choose = React.useCallback(
    (next: string) => {
      handleValueChange(next)
      handleOpenChange(false)
      returnFocus()
    },
    [handleValueChange, handleOpenChange, returnFocus],
  )

  const registerItem = React.useCallback((item: RegisteredItem) => {
    labelsRef.current.set(item.value, item.label)
    setRegistry((prev) => {
      const existing = prev.findIndex((i) => i.id === item.id)
      if (existing >= 0) {
        const next = prev.slice()
        next[existing] = item
        return next
      }
      return [...prev, item]
    })
  }, [])

  const unregisterItem = React.useCallback((id: string) => {
    setRegistry((prev) => prev.filter((i) => i.id !== id))
  }, [])

  const itemMatchesQuery = React.useCallback(
    (label: string, itemValue: string, itemDisabled: boolean) => {
      return filter({ value: itemValue, label, disabled: itemDisabled }, query)
    },
    [filter, query],
  )

  const matches = React.useCallback(
    (option: { value: string; label: string; disabled?: boolean }) => {
      return filter(
        { value: option.value, label: option.label, disabled: option.disabled },
        query,
      )
    },
    [filter, query],
  )

  const selectedLabel = React.useMemo(() => {
    if (value === undefined) return undefined
    if (options) {
      const opt = options.find((o) => o.value === value)
      if (opt) return opt.label
    }
    const reg = registry.find((r) => r.value === value)
    return reg?.label ?? labelsRef.current.get(value)
  }, [value, options, registry])

  const ids = React.useMemo(
    () => ({
      trigger: `${idBase}-trigger`,
      content: `${idBase}-content`,
      list: `${idBase}-list`,
      input: `${idBase}-input`,
      // An id cannot hold a space, or nothing can refer to it.
      item: (v: string) => `${idBase}-item-${v.replace(/[\s%]/g, encodeURIComponent)}`,
    }),
    [idBase],
  )

  // Click-outside to close
  React.useEffect(() => {
    if (!open) return
    if (typeof document === 'undefined') return
    const handler = (e: MouseEvent) => {
      const target = e.target as Node | null
      if (!target) return
      if (contentRef.current?.contains(target)) return
      if (anchorRef.current?.contains(target)) return
      handleOpenChange(false)
    }
    document.addEventListener('mousedown', handler)
    return () => document.removeEventListener('mousedown', handler)
  }, [open, handleOpenChange])

  // Keep the highlight on an option that can be chosen: on opening the selected
  // one, and while typing the first match.
  React.useEffect(() => {
    if (!open) return
    const candidates = registry.filter(
      (r) => !r.disabled && itemMatchesQuery(r.label, r.value, r.disabled),
    )
    if (candidates.some((c) => c.value === highlightedValue)) return
    const selected = query ? undefined : candidates.find((c) => c.value === value)
    setHighlightedValue((selected ?? candidates[0])?.value)
  }, [query, value, open, registry, itemMatchesQuery, highlightedValue])

  const ctx = React.useMemo<ComboboxContextValue>(
    () => ({
      value,
      choose,
      open,
      setOpen: handleOpenChange,
      query,
      setQuery,
      highlightedValue,
      setHighlightedValue,
      highlightedByPointerRef,
      pointerPositionRef,
      registerItem,
      unregisterItem,
      matches,
      itemMatchesQuery,
      visibleCount,
      setVisibleCount,
      ids,
      disabled,
      options: options ?? [],
      hasOptions: !!options,
      filter,
      selectedLabel,
      fieldId,
      setFieldId,
      returnFocus,
      returningFocusRef,
      triggerRef,
      anchorRef,
      contentRef,
      inputRef,
    }),
    [
      value,
      choose,
      open,
      handleOpenChange,
      query,
      highlightedValue,
      registerItem,
      unregisterItem,
      matches,
      itemMatchesQuery,
      visibleCount,
      ids,
      disabled,
      options,
      filter,
      selectedLabel,
      fieldId,
      returnFocus,
    ],
  )

  return (
    <ComboboxContext.Provider value={ctx}>{children}</ComboboxContext.Provider>
  )
}

/* ─── Chevron ──────────────────────────────────────────────────── */

function Chevron() {
  return (
    <svg
      className="h-4 w-4 opacity-50 shrink-0"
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
  )
}

/* ─── ComboboxTrigger ──────────────────────────────────────────── */

export interface ComboboxTriggerProps
  extends React.ButtonHTMLAttributes<HTMLButtonElement> {
  size?: 'sm' | 'default' | 'lg'
  placeholder?: string
}

export const ComboboxTrigger = React.forwardRef<
  HTMLButtonElement,
  ComboboxTriggerProps
>(function ComboboxTrigger({ className, children, size = 'default', placeholder = 'Select…', ...props }, forwardedRef) {
  const ctx = useComboboxContext()
  const { open, setOpen, disabled, ids, selectedLabel, triggerRef, anchorRef } = ctx

  const ref = React.useCallback(
    (node: HTMLButtonElement | null) => {
      triggerRef.current = node
      anchorRef.current = node
      if (typeof forwardedRef === 'function') forwardedRef(node)
      else if (forwardedRef) forwardedRef.current = node
    },
    [forwardedRef, triggerRef, anchorRef],
  )

  const handleClick = (e: React.MouseEvent<HTMLButtonElement>) => {
    if (disabled) return
    setOpen(!open)
    props.onClick?.(e)
  }

  const handleKeyDown = (e: React.KeyboardEvent<HTMLButtonElement>) => {
    if (disabled) return
    if (e.key === 'Enter' || e.key === ' ') {
      e.preventDefault()
      setOpen(!open)
    } else if (e.key === 'Escape') {
      if (open) {
        e.preventDefault()
        setOpen(false)
      }
    } else if ((e.key === 'ArrowDown' || e.key === 'ArrowUp') && !open) {
      e.preventDefault()
      setOpen(true)
    }
    props.onKeyDown?.(e)
  }

  const label = children ?? selectedLabel ?? placeholder
  const isPlaceholder = !children && selectedLabel === undefined

  return (
    <button
      {...props}
      ref={ref}
      type="button"
      id={ids.trigger}
      role="combobox"
      aria-expanded={open}
      aria-controls={ids.content}
      aria-haspopup="listbox"
      aria-disabled={disabled || undefined}
      data-state={open ? 'open' : 'closed'}
      data-placeholder={isPlaceholder ? '' : undefined}
      disabled={disabled}
      className={cn(comboboxTriggerVariants({ size }), className)}
      onClick={handleClick}
      onKeyDown={handleKeyDown}
    >
      <span className={cn('truncate', isPlaceholder && 'text-muted-foreground')}>
        {label}
      </span>
      <Chevron />
    </button>
  )
})

/* ─── ComboboxField ────────────────────────────────────────────── */

export interface ComboboxFieldProps
  extends Omit<
    React.InputHTMLAttributes<HTMLInputElement>,
    'size' | 'type' | 'role' | 'value' | 'defaultValue'
  > {
  size?: 'sm' | 'default' | 'lg'
}

/**
 * The combobox as one field to type in, instead of a trigger that opens a list
 * with its own search box. It shows the selected label, and empties for typing
 * while the list is open. Closing without a choice brings the label back.
 *
 * `className` goes to the box; the ref and every other prop go to its input.
 * Name it with a `<label htmlFor>` or `aria-label`.
 */
export const ComboboxField = React.forwardRef<HTMLInputElement, ComboboxFieldProps>(
  function ComboboxField(
    {
      className,
      size = 'default',
      placeholder = 'Search…',
      disabled: fieldDisabled = false,
      id: idProp,
      onChange,
      onKeyDown,
      onFocus,
      onBlur,
      onClick,
      ...props
    },
    forwardedRef,
  ) {
    const {
      open,
      setOpen,
      disabled: comboboxDisabled,
      query,
      setQuery,
      highlightedValue,
      selectedLabel,
      ids,
      setFieldId,
      returningFocusRef,
      triggerRef,
      anchorRef,
      contentRef,
    } = useComboboxContext()
    const handleOptionKey = useOptionKeys()
    const disabled = comboboxDisabled || fieldDisabled
    const id = idProp ?? ids.trigger
    const inputRef = React.useRef<HTMLInputElement | null>(null)
    const leftWithWindowRef = React.useRef(false)

    const ref = React.useCallback(
      (node: HTMLInputElement | null) => {
        inputRef.current = node
        triggerRef.current = node
        if (typeof forwardedRef === 'function') forwardedRef(node)
        else if (forwardedRef) forwardedRef.current = node
      },
      [forwardedRef, triggerRef],
    )

    useIsomorphicLayoutEffect(() => {
      setFieldId(id)
      return () => setFieldId(undefined)
    }, [id, setFieldId])

    // Closing with the focus still here: select the label, so that typing
    // replaces it and starts a new search.
    useIsomorphicLayoutEffect(() => {
      const input = inputRef.current
      if (!open && input && input === input.ownerDocument.activeElement) input.select()
    }, [open])

    const handleChange = (e: React.ChangeEvent<HTMLInputElement>) => {
      setQuery(e.target.value)
      if (!open) setOpen(true)
      onChange?.(e)
    }

    const handleFocus = (e: React.FocusEvent<HTMLInputElement>) => {
      const cameBack = returningFocusRef.current || leftWithWindowRef.current
      leftWithWindowRef.current = false
      if (!open && !cameBack) setOpen(true)
      onFocus?.(e)
    }

    const handleBlur = (e: React.FocusEvent<HTMLInputElement>) => {
      // Still the active element: the whole window lost the focus, not the field.
      leftWithWindowRef.current = e.target === e.target.ownerDocument.activeElement
      const stays = leftWithWindowRef.current || contentRef.current?.contains(e.relatedTarget)
      if (open && !stays) setOpen(false)
      onBlur?.(e)
    }

    const handleClick = (e: React.MouseEvent<HTMLInputElement>) => {
      if (!open) setOpen(true)
      onClick?.(e)
    }

    const handleKeyDown = (e: React.KeyboardEvent<HTMLInputElement>) => {
      handleOptionKey(e)
      onKeyDown?.(e)
    }

    // The chevron and the padding around the input act as part of the field.
    const handleBoxMouseDown = (e: React.MouseEvent<HTMLDivElement>) => {
      const input = inputRef.current
      if (!input || e.target === input) return
      e.preventDefault()
      if (disabled) return
      if (input === input.ownerDocument.activeElement) setOpen(!open)
      else input.focus()
    }

    return (
      <div
        ref={anchorRef as React.RefObject<HTMLDivElement>}
        data-state={open ? 'open' : 'closed'}
        data-disabled={disabled ? '' : undefined}
        className={cn(
          comboboxFieldVariants({ size, disabled: disabled ? 'true' : 'false' }),
          className,
        )}
        onMouseDown={handleBoxMouseDown}
      >
        <input
          autoComplete="off"
          spellCheck={false}
          {...props}
          ref={ref}
          id={id}
          type="text"
          role="combobox"
          aria-autocomplete="list"
          aria-expanded={open}
          aria-controls={open ? ids.list : undefined}
          aria-activedescendant={
            open && highlightedValue !== undefined ? ids.item(highlightedValue) : undefined
          }
          disabled={disabled}
          value={open ? query : (selectedLabel ?? '')}
          placeholder={placeholder}
          onChange={handleChange}
          onFocus={handleFocus}
          onBlur={handleBlur}
          onClick={handleClick}
          onKeyDown={handleKeyDown}
          className={fieldInputClass}
        />
        <Chevron />
      </div>
    )
  },
)

/* ─── ComboboxContent ──────────────────────────────────────────── */

export interface ComboboxContentProps extends React.HTMLAttributes<HTMLDivElement> {
  /** Render content inside a portal (defaults true). */
  portal?: boolean
  /** Horizontal alignment to the trigger or field. Defaults to `start`. */
  align?: ComboboxAlign
  /** Gap between the trigger or field and the list in px. Defaults to 4. */
  sideOffset?: number
}

export const ComboboxContent = React.forwardRef<HTMLDivElement, ComboboxContentProps>(
  function ComboboxContent(props, ref) {
    return useComboboxContext().open ? <ComboboxPopup {...props} ref={ref} /> : null
  },
)

const subscribeToNothing = () => () => {}

/** False on the server and while hydrating its markup, true from then on. */
function useIsHydrated(): boolean {
  return React.useSyncExternalStore(
    subscribeToNothing,
    () => true,
    () => false,
  )
}

/** Mounted only while the list is open, so that every opening is placed afresh. */
const ComboboxPopup = React.forwardRef<HTMLDivElement, ComboboxContentProps>(
  function ComboboxPopup(
    {
      className,
      children,
      portal = true,
      align = 'start',
      sideOffset = DEFAULT_SIDE_OFFSET,
      style,
      onMouseDown,
      ...props
    },
    forwardedRef,
  ) {
    const {
      ids,
      query,
      highlightedValue,
      highlightedByPointerRef,
      pointerPositionRef,
      fieldId,
      anchorRef,
      contentRef,
      inputRef,
    } = useComboboxContext()
    const hydrated = useIsHydrated()
    const frameRef = React.useRef<HTMLDivElement | null>(null)
    const placement = useComboboxPlacement({
      enabled: hydrated,
      anchorRef,
      contentRef,
      frameRef,
      align,
      sideOffset,
    })

    const ref = React.useCallback(
      (node: HTMLDivElement | null) => {
        contentRef.current = node
        if (typeof forwardedRef === 'function') forwardedRef(node)
        else if (forwardedRef) forwardedRef.current = node
      },
      [forwardedRef, contentRef],
    )

    useIsomorphicLayoutEffect(() => {
      // The pointer may have moved since the list was last open.
      pointerPositionRef.current = null
    }, [pointerPositionRef])

    React.useEffect(() => {
      // Auto-focus the input when opening
      const t = setTimeout(() => inputRef.current?.focus({ preventScroll: true }), 0)
      return () => clearTimeout(t)
    }, [inputRef])

    useIsomorphicLayoutEffect(() => {
      const byPointer = highlightedByPointerRef.current
      highlightedByPointerRef.current = false
      if (byPointer) return
      const option = contentRef.current?.querySelector<HTMLElement>(
        '[role="option"][data-highlighted]',
      )
      const list = option?.closest<HTMLElement>('[role="listbox"]')
      if (option && list) scrollOptionIntoList(option, list)
      // The room changes too: an on-screen keyboard opens over the page.
    }, [highlightedValue, query, placement.room, contentRef, highlightedByPointerRef])

    const handleMouseDown = (e: React.MouseEvent<HTMLDivElement>) => {
      onMouseDown?.(e)
      // Pressing an option leaves the focus where the person types.
      const focusable = (e.target as Element).closest(FOCUSABLE_SELECTOR)
      if (!focusable || !e.currentTarget.contains(focusable)) e.preventDefault()
    }

    const content = (
      <>
        {hydrated && <div ref={frameRef} aria-hidden="true" style={FRAME_STYLE} />}
        <div
          {...props}
          ref={ref}
          id={ids.content}
          data-state="open"
          data-side={placement.side}
          className={cn(comboboxContentVariants(), className)}
          style={{ ...placement.style, ...style }}
          onMouseDown={handleMouseDown}
        >
          {children ?? (
            <>
              {fieldId === undefined && <ComboboxInput />}
              <ComboboxList />
              <ComboboxEmpty>No results.</ComboboxEmpty>
            </>
          )}
        </div>
      </>
    )

    return portal && hydrated ? createPortal(content, document.body) : content
  },
)

/** Covers what `position: fixed` counts from, to measure it. */
const FRAME_STYLE: React.CSSProperties = {
  position: 'fixed',
  inset: 0,
  margin: 0,
  visibility: 'hidden',
  pointerEvents: 'none',
}

/* ─── Keyboard ─────────────────────────────────────────────────── */

/** The keys of a field that keeps the focus while they move through the list. */
function useOptionKeys(): (e: React.KeyboardEvent<HTMLInputElement>) => void {
  const { open, setOpen, choose, returnFocus, highlightedValue, setHighlightedValue, contentRef } =
    useComboboxContext()

  // Read from the DOM, which has the options in the order they are shown.
  const getCandidates = (): string[] =>
    Array.from(
      contentRef.current?.querySelectorAll(
        '[role="option"]:not([data-disabled]):not([data-hidden])',
      ) ?? [],
      (option) => option.getAttribute('data-value') ?? '',
    )

  const moveHighlight = (delta: 1 | -1) => {
    const candidates = getCandidates()
    const index = highlightedValue === undefined ? -1 : candidates.indexOf(highlightedValue)
    const next = index === -1 && delta === -1 ? candidates.length - 1 : index + delta
    setHighlightedValue(candidates[(next + candidates.length) % candidates.length])
  }

  return (e) => {
    // Keys pressed while an input method composes a word belong to it.
    if (e.nativeEvent.isComposing) return

    if (!open) {
      if (e.key === 'ArrowDown' || e.key === 'ArrowUp') {
        e.preventDefault()
        setOpen(true)
      }
      return
    }

    switch (e.key) {
      case 'ArrowDown':
        e.preventDefault()
        moveHighlight(1)
        break
      case 'ArrowUp':
        e.preventDefault()
        moveHighlight(-1)
        break
      case 'Home':
        e.preventDefault()
        setHighlightedValue(getCandidates().at(0))
        break
      case 'End':
        e.preventDefault()
        setHighlightedValue(getCandidates().at(-1))
        break
      case 'Enter':
        // Also with nothing to choose: an open list must not submit a form.
        e.preventDefault()
        if (highlightedValue !== undefined) choose(highlightedValue)
        break
      case 'Escape':
        e.preventDefault()
        setOpen(false)
        returnFocus()
        break
      case 'Tab':
        setOpen(false)
        break
    }
  }
}

/* ─── ComboboxInput ────────────────────────────────────────────── */

export interface ComboboxInputProps extends React.InputHTMLAttributes<HTMLInputElement> {}

export const ComboboxInput = React.forwardRef<HTMLInputElement, ComboboxInputProps>(
  function ComboboxInput({ className, onChange, onKeyDown, placeholder = 'Search…', ...props }, forwardedRef) {
    const { query, setQuery, ids, open, highlightedValue, inputRef } = useComboboxContext()
    const handleOptionKey = useOptionKeys()

    const ref = React.useCallback(
      (node: HTMLInputElement | null) => {
        inputRef.current = node
        if (typeof forwardedRef === 'function') forwardedRef(node)
        else if (forwardedRef) forwardedRef.current = node
      },
      [forwardedRef, inputRef],
    )

    const handleChange = (e: React.ChangeEvent<HTMLInputElement>) => {
      setQuery(e.target.value)
      onChange?.(e)
    }

    const handleKeyDown = (e: React.KeyboardEvent<HTMLInputElement>) => {
      handleOptionKey(e)
      onKeyDown?.(e)
    }

    return (
      <input
        {...props}
        ref={ref}
        id={ids.input}
        type="text"
        role="combobox"
        autoComplete="off"
        spellCheck={false}
        aria-autocomplete="list"
        aria-expanded={open}
        aria-controls={ids.list}
        aria-activedescendant={highlightedValue ? ids.item(highlightedValue) : undefined}
        value={query}
        placeholder={placeholder}
        onChange={handleChange}
        onKeyDown={handleKeyDown}
        className={cn(comboboxInputVariants(), className)}
      />
    )
  },
)

/* ─── ComboboxList ─────────────────────────────────────────────── */

export interface ComboboxListProps extends React.HTMLAttributes<HTMLDivElement> {
  /** The items. Without any, the `options` given to `Combobox` are listed. */
  children?: React.ReactNode
}

export const ComboboxList = React.forwardRef<HTMLDivElement, ComboboxListProps>(
  function ComboboxList({ className, children, ...props }, ref) {
    const { ids, fieldId, options } = useComboboxContext()
    return (
      <div
        aria-labelledby={props['aria-label'] ? undefined : (fieldId ?? ids.trigger)}
        {...props}
        ref={ref}
        id={ids.list}
        role="listbox"
        className={cn(comboboxListVariants(), className)}
      >
        {children ??
          options.map((option) => (
            <ComboboxItem key={option.value} value={option.value} disabled={option.disabled}>
              {option.label}
            </ComboboxItem>
          ))}
      </div>
    )
  },
)

/* ─── ComboboxItem ─────────────────────────────────────────────── */

export interface ComboboxItemProps extends React.HTMLAttributes<HTMLDivElement> {
  value: string
  disabled?: boolean
  /** Override the label used for filtering (defaults to children text). */
  label?: string
}

export const ComboboxItem = React.forwardRef<HTMLDivElement, ComboboxItemProps>(
  function ComboboxItem(
    { className, children, value: itemValue, disabled: itemDisabled = false, label, ...props },
    ref,
  ) {
    const ctx = useComboboxContext()
    const {
      value,
      choose,
      highlightedValue,
      setHighlightedValue,
      highlightedByPointerRef,
      pointerPositionRef,
      registerItem,
      unregisterItem,
      itemMatchesQuery,
      ids,
    } = ctx

    const isSelected = value === itemValue
    const itemId = ids.item(itemValue)
    const labelText =
      label ?? (typeof children === 'string' ? children : itemValue)

    React.useEffect(() => {
      registerItem({ id: itemId, value: itemValue, disabled: itemDisabled, label: labelText })
      return () => unregisterItem(itemId)
    }, [itemId, itemValue, itemDisabled, labelText, registerItem, unregisterItem])

    const matches = itemMatchesQuery(labelText, itemValue, itemDisabled)
    const isHighlighted = highlightedValue === itemValue && matches && !itemDisabled

    const handleClick = () => {
      if (itemDisabled) return
      choose(itemValue)
    }

    const handlePointerMove = (e: React.PointerEvent<HTMLDivElement>) => {
      // Safari also sends this event for a pointer at rest, when the list opens or
      // scrolls under it. Only one seen in two places has moved.
      const last = pointerPositionRef.current
      pointerPositionRef.current = { x: e.clientX, y: e.clientY }
      if (!last || (last.x === e.clientX && last.y === e.clientY)) return
      if (itemDisabled || highlightedValue === itemValue) return
      highlightedByPointerRef.current = true
      setHighlightedValue(itemValue)
    }

    if (!matches) {
      // Render a hidden placeholder so DOM still contains the option for stable IDs but
      // it is excluded from listbox navigation/queries.
      return (
        <div
          ref={ref}
          id={itemId}
          data-value={itemValue}
          data-hidden=""
          hidden
          aria-hidden="true"
        />
      )
    }

    return (
      <div
        {...props}
        ref={ref}
        id={itemId}
        role="option"
        aria-selected={isSelected}
        aria-disabled={itemDisabled || undefined}
        data-value={itemValue}
        data-state={isSelected ? 'checked' : undefined}
        data-highlighted={isHighlighted ? '' : undefined}
        data-disabled={itemDisabled ? '' : undefined}
        className={cn(
          comboboxItemVariants({ selected: isSelected ? 'true' : 'false' }),
          className,
        )}
        onClick={handleClick}
        onPointerMove={handlePointerMove}
      >
        {children}
      </div>
    )
  },
)

/* ─── ComboboxMatch ────────────────────────────────────────────── */

/** What is typed in the enclosing combobox now; empty while its list is closed. */
export function useComboboxQuery(): string {
  return useComboboxContext().query
}

export interface ComboboxMatchProps extends Omit<HighlightTextProps, 'query'> {}

/** An option's text, with the letters that match what is typed marked. */
export const ComboboxMatch = React.forwardRef<HTMLSpanElement, ComboboxMatchProps>(
  function ComboboxMatch(props, ref) {
    return <HighlightText {...props} ref={ref} query={useComboboxQuery()} />
  },
)

/* ─── ComboboxEmpty ────────────────────────────────────────────── */

export interface ComboboxEmptyProps extends React.HTMLAttributes<HTMLDivElement> {}

export const ComboboxEmpty = React.forwardRef<HTMLDivElement, ComboboxEmptyProps>(
  function ComboboxEmpty({ className, children, ...props }, ref) {
    const ctx = useComboboxContext()
    const { contentRef, query, options, hasOptions, filter } = ctx

    // Determine whether any option matches.
    // For options-prop mode: filter the prop array.
    // For compound mode: read the DOM in a layout effect.
    const [hasVisible, setHasVisible] = React.useState(true)

    React.useEffect(() => {
      if (hasOptions) {
        const visible = options.some((o) =>
          filter({ value: o.value, label: o.label, disabled: o.disabled }, query),
        )
        setHasVisible(visible)
        return
      }
      const root = contentRef.current
      if (!root) {
        setHasVisible(true)
        return
      }
      const els = root.querySelectorAll('[role="option"]:not([data-hidden])')
      setHasVisible(els.length > 0)
    })

    if (hasVisible) return null

    return (
      <div
        {...props}
        ref={ref}
        role="presentation"
        className={cn(comboboxEmptyVariants(), className)}
      >
        {children ?? 'No results.'}
      </div>
    )
  },
)
