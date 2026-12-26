import * as React from 'react'
import {
  createCommand,
  isCommandFieldKey,
  commandVariants,
  commandInputRowClass,
  commandInputIconClass,
  commandInputVariants,
  commandListClass,
  commandEmptyClass,
  commandItemVariants,
  commandGroupVariants,
  commandHeadingClass,
  commandSeparatorClass,
  commandShortcutClass,
  type CommandItemData,
} from '@refraction-ui/command'
import { cn, createKeyboardHandler, createLiveRegion, Keys, devWarn, type LiveRegion } from '@refraction-ui/shared'

// ---------------------------------------------------------------------------
// Context
// ---------------------------------------------------------------------------

/** What a mounted CommandItem tells the root about itself. */
interface RegisteredItem {
  domId: string
  disabled: boolean
  select: () => void
}

interface CommandContextValue {
  search: string
  onSearch: (query: string) => void
  /** Index of the highlighted item in `filteredItems`; -1 when none can be. */
  selectedIndex: number
  onSelect: (index: number) => void
  items: CommandItemData[]
  filteredItems: CommandItemData[]
  /** Whether a value passes the current search. */
  matches: (value: string) => boolean
  registerItem: (value: string, item: RegisteredItem) => void
  unregisterItem: (value: string) => void
  /** DOM id of the highlighted item, for aria-activedescendant. */
  activeDescendant: string | undefined
  listId: string
  inputId: string
}

const CommandContext = React.createContext<CommandContextValue | null>(null)

function useCommandContext(): CommandContextValue {
  const ctx = React.useContext(CommandContext)
  if (!ctx) {
    devWarn(
      'react-command/context-outside-provider',
      'Command compound components (CommandInput/CommandList/CommandItem/CommandGroup/etc.) must be rendered inside a <Command>. The missing CommandContext makes this throw.',
    )
    throw new Error('Command compound components must be used within <Command>')
  }
  return ctx
}

/** An item's searchable value: its `value` prop, else its text children. */
function itemValueOf(value: string | undefined, children: React.ReactNode): string {
  if (value !== undefined) return value
  if (typeof children === 'string' || typeof children === 'number') return String(children)
  return ''
}

/**
 * Collect the CommandItems present in the element tree, in order, so the
 * root knows its items on the first (and server) render. Items inside custom
 * components are not visible here; they are added when they mount.
 */
function collectItems(node: React.ReactNode, into: CommandItemData[]): CommandItemData[] {
  React.Children.forEach(node, (child) => {
    if (!React.isValidElement<{ value?: string; disabled?: boolean; children?: React.ReactNode }>(child)) return
    if (child.type === CommandItem) {
      const value = itemValueOf(child.props.value, child.props.children)
      into.push({ id: value, value, label: value, disabled: child.props.disabled })
      return
    }
    collectItems(child.props.children, into)
  })
  return into
}

/** The next enabled item `step` places from `from`, around the ends; -1 when there is none. */
function nextEnabled(items: readonly CommandItemData[], from: number, step: 1 | -1): number {
  for (let i = 1; i <= items.length; i++) {
    const index = (from + step * i + items.length * i) % items.length
    if (!items[index].disabled) return index
  }
  return -1
}

/** The highlighted item: the chosen one, or the first enabled one when that cannot be chosen. */
function highlightedIndex(items: readonly CommandItemData[], index: number): number {
  return items[index] && !items[index].disabled ? index : nextEnabled(items, -1, 1)
}

const defaultFilter = (value: string, search: string) =>
  value.toLowerCase().includes(search.toLowerCase())

// ---------------------------------------------------------------------------
// Command (root provider)
// ---------------------------------------------------------------------------

export interface CommandProps {
  /** What a screen reader is told about the list. The palette is always drawn. */
  open?: boolean
  /** Called with `false` on Escape. Without it Escape is for what the palette stands in, such as a dialog. */
  onOpenChange?: (open: boolean) => void
  /** Custom filter — receives an item value and the search, returns true to keep it. */
  filter?: (value: string, search: string) => boolean
  className?: string
  children?: React.ReactNode
}

export function Command({
  open,
  onOpenChange,
  filter = defaultFilter,
  className,
  children,
}: CommandProps) {
  const [registered, setRegistered] = React.useState<ReadonlyMap<string, RegisteredItem>>(() => new Map())
  const [search, setSearch] = React.useState('')
  const [chosenIndex, setChosenIndex] = React.useState(0)
  /** Set when the keyboard moved the highlight: only then does the list follow it. */
  const follow = React.useRef(false)
  const rootRef = React.useRef<HTMLDivElement>(null)
  /** The values as they stand on the page; read only when the element tree does not tell. */
  const [shownOrder, setShownOrder] = React.useState<readonly string[]>([])

  // Stable across renders and SSR-safe; keeps the rfr-cmd-* prefixes.
  const uid = React.useId().replace(/:/g, '')
  const listId = `rfr-cmd-list-${uid}`
  const inputId = `rfr-cmd-input-${uid}`
  const api = React.useMemo(() => createCommand({ open, onOpenChange, filter, idPrefix: `rfr-cmd-${uid}` }), [open, onOpenChange, filter, uid])

  const collected = React.useMemo(() => collectItems(children, []), [children])
  const items = React.useMemo(() => {
    const all = [...collected]
    const known = new Set(all.map((i) => i.value))
    for (const [value, item] of registered) {
      if (!known.has(value)) all.push({ id: value, value, label: value, disabled: item.disabled })
    }
    return all
  }, [collected, registered])
  const itemsInComponents = items.length > collected.length

  const matches = React.useCallback((value: string) => !search || filter(value, search), [filter, search])
  const filteredItems = React.useMemo(() => {
    const kept = items.filter((i) => matches(i.value))
    if (!itemsInComponents) return kept
    const place = new Map(shownOrder.map((value, index) => [value, index]))
    const placeOf = (item: CommandItemData) => place.get(item.value) ?? shownOrder.length
    return kept.sort((a, b) => placeOf(a) - placeOf(b))
  }, [items, matches, itemsInComponents, shownOrder])
  const selectedIndex = highlightedIndex(filteredItems, chosenIndex)
  const highlighted = filteredItems[selectedIndex]
  const activeDescendant = highlighted ? registered.get(highlighted.value)?.domId : undefined

  const handleSearch = React.useCallback((query: string) => {
    setSearch(query)
    setChosenIndex(0)
    follow.current = true
  }, [])

  const handleSelect = React.useCallback((index: number) => {
    setChosenIndex(index)
  }, [])

  const move = (step: 1 | -1) => {
    follow.current = true
    setChosenIndex((prev) => nextEnabled(filteredItems, highlightedIndex(filteredItems, prev), step))
  }

  React.useEffect(() => {
    if (!follow.current || !activeDescendant) return
    follow.current = false
    const row = document.getElementById(activeDescendant)
    row?.scrollIntoView?.({ block: 'nearest' })
    // The first row brings the heading above it along.
    const list = row?.closest('[role="listbox"]')
    if (list && selectedIndex === 0) list.scrollTop = 0
  }, [activeDescendant, search, selectedIndex])

  // Items inside components report themselves as they mount, which says nothing of where they stand.
  React.useEffect(() => {
    if (!itemsInComponents || !rootRef.current) return
    const order = Array.from(rootRef.current.querySelectorAll<HTMLElement>('[role="option"]'), (row) => row.dataset.value ?? '')
    setShownOrder((prev) =>
      prev.length === order.length && prev.every((value, index) => value === order[index]) ? prev : order,
    )
  })

  const registerItem = React.useCallback((value: string, item: RegisteredItem) => {
    setRegistered((prev) => {
      const current = prev.get(value)
      if (current && current.domId === item.domId && current.disabled === item.disabled) return prev
      const next = new Map(prev)
      next.set(value, item)
      return next
    })
  }, [])

  const unregisterItem = React.useCallback((value: string) => {
    setRegistered((prev) => {
      if (!prev.has(value)) return prev
      const next = new Map(prev)
      next.delete(value)
      return next
    })
  }, [])

  const handleKeyDown = (e: React.KeyboardEvent) => {
    const handler = createKeyboardHandler({
      [Keys.ArrowDown]: (ev) => {
        if (isCommandFieldKey(ev)) return
        ev.preventDefault()
        move(1)
      },
      [Keys.ArrowUp]: (ev) => {
        if (isCommandFieldKey(ev)) return
        ev.preventDefault()
        move(-1)
      },
      [Keys.Enter]: (ev) => {
        if (isCommandFieldKey(ev)) return
        ev.preventDefault()
        if (highlighted && !highlighted.disabled) registered.get(highlighted.value)?.select()
      },
      [Keys.Escape]: (ev) => {
        if (ev.isComposing || !onOpenChange) return
        ev.preventDefault()
        onOpenChange(false)
      },
    })
    handler(e.nativeEvent)
  }

  const ctx: CommandContextValue = {
    search,
    onSearch: handleSearch,
    selectedIndex,
    onSelect: handleSelect,
    items,
    filteredItems,
    matches,
    registerItem,
    unregisterItem,
    activeDescendant,
    listId,
    inputId,
  }

  return React.createElement(
    CommandContext.Provider,
    { value: ctx },
    React.createElement(
      'div',
      {
        ref: rootRef,
        className: cn(commandVariants(), className),
        ...api.ariaProps,
        'aria-owns': listId,
        id: `rfr-cmd-${uid}`,
        'data-searching': search ? '' : undefined,
        onKeyDown: handleKeyDown,
      },
      children,
    ),
  )
}

// ---------------------------------------------------------------------------
// CommandInput
// ---------------------------------------------------------------------------

function SearchIcon() {
  return (
    <svg
      aria-hidden="true"
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="2"
      strokeLinecap="round"
      strokeLinejoin="round"
      className={commandInputIconClass}
    >
      <circle cx="11" cy="11" r="7" />
      <path d="m20 20-3.5-3.5" />
    </svg>
  )
}

/** The search field with its icon. Props, `className` and `ref` go to the `<input>`. */
export interface CommandInputProps extends React.InputHTMLAttributes<HTMLInputElement> {}

export const CommandInput = React.forwardRef<HTMLInputElement, CommandInputProps>(
  function CommandInput({ className, placeholder = 'Type a command or search...', onChange, ...props }, ref) {
    const { search, onSearch, inputId, listId, activeDescendant } = useCommandContext()

    const handleChange = (e: React.ChangeEvent<HTMLInputElement>) => {
      onSearch(e.target.value)
      onChange?.(e)
    }

    return (
      <div className={commandInputRowClass}>
        <SearchIcon />
        <input
          ref={ref}
          id={inputId}
          type="text"
          role="searchbox"
          aria-autocomplete="list"
          aria-controls={listId}
          aria-activedescendant={activeDescendant}
          autoComplete="off"
          spellCheck={false}
          placeholder={placeholder}
          value={search}
          onChange={handleChange}
          className={cn(commandInputVariants(), className)}
          {...props}
        />
      </div>
    )
  },
)

// ---------------------------------------------------------------------------
// CommandList
// ---------------------------------------------------------------------------

export interface CommandListProps extends React.HTMLAttributes<HTMLDivElement> {}

export const CommandList = React.forwardRef<HTMLDivElement, CommandListProps>(
  function CommandList({ className, children, ...props }, ref) {
    const { listId } = useCommandContext()

    return React.createElement(
      'div',
      {
        ref,
        id: listId,
        role: 'listbox',
        'aria-label': 'Command suggestions',
        className: cn(commandListClass, className),
        ...props,
      },
      children,
    )
  },
)

// ---------------------------------------------------------------------------
// CommandEmpty
// ---------------------------------------------------------------------------

/**
 * The line shown when nothing matches. A screen reader hears it once a search
 * finds nothing; `aria-live="off"` keeps it silent where the page says so itself.
 */
export interface CommandEmptyProps extends React.HTMLAttributes<HTMLDivElement> {}

export const CommandEmpty = React.forwardRef<HTMLDivElement, CommandEmptyProps>(
  function CommandEmpty({ className, children, ...props }, ref) {
    const { filteredItems, search } = useCommandContext()
    const line = React.useRef<HTMLDivElement>(null)
    const region = React.useRef<LiveRegion | null>(null)
    React.useImperativeHandle(ref, () => line.current as HTMLDivElement)

    // There before it has something to say, or a screen reader may miss it.
    const silent = props['aria-live'] === 'off'
    React.useEffect(() => {
      if (silent) return
      const own = createLiveRegion()
      own.announce('')
      region.current = own
      return () => {
        own.destroy()
        region.current = null
      }
    }, [silent])

    const isEmpty = filteredItems.length === 0
    const foundNothing = isEmpty && search !== ''
    React.useEffect(() => {
      if (foundNothing) region.current?.announce(line.current?.textContent ?? '')
      else region.current?.clear()
    }, [foundNothing])

    if (!isEmpty) return null

    return React.createElement(
      'div',
      {
        ref: line,
        className: cn(commandEmptyClass, className),
        role: 'presentation',
        ...props,
      },
      children,
    )
  },
)

// ---------------------------------------------------------------------------
// CommandGroup
// ---------------------------------------------------------------------------

export interface CommandGroupProps extends React.HTMLAttributes<HTMLDivElement> {
  heading?: string
}

export const CommandGroup = React.forwardRef<HTMLDivElement, CommandGroupProps>(
  function CommandGroup({ className, heading, children, ...props }, ref) {
    return React.createElement(
      'div',
      {
        ref,
        className: cn(commandGroupVariants(), className),
        role: 'group',
        'aria-label': heading,
        ...props,
      },
      heading
        ? React.createElement(
            'div',
            { className: commandHeadingClass, 'data-slot': 'command-heading' },
            heading,
          )
        : null,
      children,
    )
  },
)

// ---------------------------------------------------------------------------
// CommandItem
// ---------------------------------------------------------------------------

export interface CommandItemProps extends Omit<React.HTMLAttributes<HTMLDivElement>, 'onSelect'> {
  value?: string
  disabled?: boolean
  onSelect?: () => void
}

export const CommandItem = React.forwardRef<HTMLDivElement, CommandItemProps>(
  function CommandItem(
    { className, value, disabled = false, onSelect: onItemSelect, onClick, onMouseMove, children, ...props },
    ref,
  ) {
    const { matches, filteredItems, selectedIndex, onSelect, registerItem, unregisterItem } =
      useCommandContext()
    const itemValue = itemValueOf(value, children)
    const domId = `rfr-cmd-item-${React.useId().replace(/:/g, '')}`

    // Latest onSelect without re-registering on every render.
    const onSelectRef = React.useRef(onItemSelect)
    onSelectRef.current = onItemSelect

    React.useEffect(() => {
      registerItem(itemValue, { domId, disabled, select: () => onSelectRef.current?.() })
    }, [registerItem, itemValue, domId, disabled])
    React.useEffect(() => () => unregisterItem(itemValue), [unregisterItem, itemValue])

    if (!matches(itemValue)) return null

    const index = filteredItems.findIndex((i) => i.value === itemValue)
    const isSelected = index !== -1 && index === selectedIndex
    const state = disabled ? 'disabled' : isSelected ? 'selected' : 'default'

    return React.createElement(
      'div',
      {
        ref,
        id: domId,
        role: 'option',
        'aria-selected': isSelected,
        'aria-disabled': disabled,
        'data-value': itemValue,
        'data-selected': isSelected ? '' : undefined,
        className: cn(commandItemVariants({ state }), className),
        onClick: (e: React.MouseEvent<HTMLDivElement>) => {
          onClick?.(e)
          if (!disabled && !e.defaultPrevented) onItemSelect?.()
        },
        onMouseMove: (e: React.MouseEvent<HTMLDivElement>) => {
          onMouseMove?.(e)
          // A list that scrolls under a still pointer also reports a move, by nothing.
          if (e.nativeEvent.movementX === 0 && e.nativeEvent.movementY === 0) return
          if (index !== -1 && index !== selectedIndex) onSelect(index)
        },
        ...props,
      },
      children,
    )
  },
)

// ---------------------------------------------------------------------------
// CommandSeparator
// ---------------------------------------------------------------------------

export interface CommandSeparatorProps extends React.HTMLAttributes<HTMLDivElement> {}

export const CommandSeparator = React.forwardRef<HTMLDivElement, CommandSeparatorProps>(
  function CommandSeparator({ className, ...props }, ref) {
    return React.createElement('div', {
      ref,
      role: 'separator',
      className: cn(commandSeparatorClass, className),
      ...props,
    })
  },
)

// ---------------------------------------------------------------------------
// CommandShortcut
// ---------------------------------------------------------------------------

export interface CommandShortcutProps extends React.HTMLAttributes<HTMLSpanElement> {}

/** The keys that do the same as a CommandItem, at the end of it. */
export const CommandShortcut = React.forwardRef<HTMLSpanElement, CommandShortcutProps>(
  function CommandShortcut({ className, ...props }, ref) {
    return <span ref={ref} className={cn(commandShortcutClass, className)} {...props} />
  },
)
