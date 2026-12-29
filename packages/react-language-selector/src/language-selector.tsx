import * as React from 'react'
import {
  createLanguageSelector,
  selectorVariants,
  optionVariants,
  languageSelectorRootClass,
  languageSelectorValueClass,
  languageSelectorIconClass,
  languageSelectorListClass,
  languageSelectorGroupClass,
  languageSelectorCheckClass,
  type LanguageSelectorAPI,
  type LanguageOption,
} from '@refraction-ui/language-selector'
import { cn, devWarn, openList } from '@refraction-ui/shared'

/* ------------------------------------------------------------------ */
/*  Context                                                            */
/* ------------------------------------------------------------------ */

interface LanguageSelectorContextValue {
  api: LanguageSelectorAPI
  isOpen: boolean
  setOpen: (value: boolean) => void
  toggle: (value: string) => void
  options: LanguageOption[]
  multiple: boolean
}

const LanguageSelectorContext = React.createContext<LanguageSelectorContextValue | null>(null)

function useLanguageSelectorContext(): LanguageSelectorContextValue {
  const ctx = React.useContext(LanguageSelectorContext)
  if (!ctx) {
    devWarn(
      'react-language-selector/compound-outside-provider',
      'A LanguageSelector compound component was rendered outside of <LanguageSelector>. Wrap it in <LanguageSelector>.',
    )
    throw new Error('LanguageSelector compound components must be used within <LanguageSelector>')
  }
  return ctx
}

/** Layout can only be read in a browser; on the server the effect does nothing. */
const useIsomorphicLayoutEffect = typeof window !== 'undefined' ? React.useLayoutEffect : React.useEffect

/** What the chevron and the check have in common. */
const ICON = {
  xmlns: 'http://www.w3.org/2000/svg',
  viewBox: '0 0 24 24',
  fill: 'none',
  stroke: 'currentColor',
  strokeWidth: 2,
  strokeLinecap: 'round',
  strokeLinejoin: 'round',
  'aria-hidden': 'true',
} as const

/* ------------------------------------------------------------------ */
/*  LanguageSelector (root component)                                  */
/* ------------------------------------------------------------------ */

export interface LanguageSelectorProps {
  /** The language chosen, or a list of them with `multiple`. A new one replaces the choice made in the field. */
  value?: string | string[]
  /** The one chosen at first, for a field that keeps the choice itself. */
  defaultValue?: string | string[]
  onValueChange?: (value: string | string[]) => void
  options: LanguageOption[]
  multiple?: boolean
  placeholder?: string
  /** The height and the text. Defaults to `default`, which is as high as an Input. */
  size?: 'sm' | 'default' | 'lg'
  /** Dims the field and keeps its list closed. */
  disabled?: boolean
  className?: string
  /** Names the field and its list for assistive technology. Defaults to `Language`. */
  'aria-label'?: string
  /** The id of a visible label that names them instead. */
  'aria-labelledby'?: string
  /** The id of a hint or an error message of the field. */
  'aria-describedby'?: string
  /** Shows that the choice is wrong or missing, and tells assistive technology. */
  'aria-invalid'?: React.AriaAttributes['aria-invalid']
}

const toList = (value: string | string[] = []): string[] => (Array.isArray(value) ? value : value ? [value] : [])

export const LanguageSelector = React.forwardRef<HTMLDivElement, LanguageSelectorProps>(
  function LanguageSelector(
    {
      value: controlledValue,
      defaultValue,
      onValueChange,
      options,
      multiple = false,
      placeholder = 'Select language...',
      size = 'default',
      disabled = false,
      className,
      'aria-label': ariaLabel = 'Language',
      'aria-labelledby': labelledBy,
      'aria-describedby': describedBy,
      'aria-invalid': invalid,
    }: LanguageSelectorProps,
    ref,
  ) {
  // A given `value` is the choice. Without one the field keeps its own, which
  // starts empty when the value is taken away.
  const isControlled = controlledValue !== undefined
  const [ownValues, setSelectedValues] = React.useState(() => toList(defaultValue))
  const [wasControlled, setWasControlled] = React.useState(isControlled)
  if (isControlled !== wasControlled) {
    setWasControlled(isControlled)
    setSelectedValues([])
  }
  const selectedValues = isControlled ? toList(controlledValue) : ownValues
  const [isOpen, setIsOpen] = React.useState(false)
  if (disabled && isOpen) setIsOpen(false)
  const fromEndRef = React.useRef(false)
  const containerRef = React.useRef<HTMLDivElement | null>(null)
  const triggerRef = React.useRef<HTMLButtonElement>(null)
  const listRef = React.useRef<HTMLUListElement>(null)
  // The same on the server and after every render, unlike the core's counter.
  const listId = `rfr-lang-sel-${React.useId()}`
  const name = labelledBy ? { 'aria-labelledby': labelledBy } : { 'aria-label': ariaLabel }
  const mergedRef = React.useCallback(
    (node: HTMLDivElement | null) => {
      containerRef.current = node
      if (typeof ref === 'function') ref(node)
      else if (ref) ref.current = node
    },
    [ref],
  )

  const handleValueChange = React.useCallback(
    (val: string | string[]) => {
      const arr = Array.isArray(val) ? val : [val]
      setSelectedValues(arr)
      onValueChange?.(val)
    },
    [onValueChange],
  )

  const api = React.useMemo(
    () =>
      createLanguageSelector({
        value: multiple ? selectedValues : selectedValues[0],
        onValueChange: handleValueChange,
        options,
        multiple,
      }),
    [selectedValues, handleValueChange, options, multiple],
  )

  const handleToggle = React.useCallback(
    (val: string) => {
      if (multiple) {
        const index = selectedValues.indexOf(val)
        const next = index >= 0
          ? selectedValues.filter((v) => v !== val)
          : [...selectedValues, val]
        setSelectedValues(next)
        onValueChange?.(next)
      } else {
        setSelectedValues([val])
        onValueChange?.(val)
        setIsOpen(false)
        triggerRef.current?.focus()
      }
    },
    [multiple, selectedValues, onValueChange],
  )

  const handleTriggerClick = React.useCallback(() => {
    fromEndRef.current = false
    setIsOpen((prev) => !prev)
  }, [])

  const handleKeyDown = React.useCallback(
    (e: React.KeyboardEvent) => {
      if (e.key === 'Escape') {
        setIsOpen(false)
      } else if (e.key === 'Enter' || e.key === ' ') {
        e.preventDefault()
        // Not again and again while the key is held.
        if (e.repeat) return
        fromEndRef.current = false
        setIsOpen((prev) => !prev)
      } else if (e.key === 'ArrowDown' || e.key === 'ArrowUp') {
        if (!isOpen) {
          e.preventDefault()
          fromEndRef.current = e.key === 'ArrowUp'
          setIsOpen(true)
        }
      }
    },
    [isOpen],
  )

  useIsomorphicLayoutEffect(() => {
    if (!isOpen || !listRef.current) return
    return openList(listRef.current, triggerRef.current, () => setIsOpen(false), { fromEnd: fromEndRef.current })
  }, [isOpen])

  // Click outside to close
  React.useEffect(() => {
    if (!isOpen) return
    function handleClickOutside(e: MouseEvent) {
      if (containerRef.current && !containerRef.current.contains(e.target as Node)) {
        setIsOpen(false)
      }
    }
    document.addEventListener('mousedown', handleClickOutside)
    return () => document.removeEventListener('mousedown', handleClickOutside)
  }, [isOpen])

  const ctx = React.useMemo<LanguageSelectorContextValue>(
    () => ({
      api,
      isOpen,
      setOpen: setIsOpen,
      toggle: handleToggle,
      options,
      multiple,
    }),
    [api, isOpen, handleToggle, options, multiple],
  )

  // Group options
  const grouped = React.useMemo(() => {
    const groups = new Map<string, LanguageOption[]>()
    const ungrouped: LanguageOption[] = []
    for (const opt of options) {
      if (opt.group) {
        const list = groups.get(opt.group) ?? []
        list.push(opt)
        groups.set(opt.group, list)
      } else {
        ungrouped.push(opt)
      }
    }
    return { groups, ungrouped }
  }, [options])

  const selectedLabels = options.filter((o) => selectedValues.includes(o.value)).map((o) => o.label)

  const renderOption = (opt: LanguageOption) => {
    const isSelected = selectedValues.includes(opt.value)
    return React.createElement(
      'li',
      {
        key: opt.value,
        ...api.getOptionProps(opt.value),
        tabIndex: 0,
        className: optionVariants({ selected: isSelected ? 'true' : 'false' }),
        onClick: () => handleToggle(opt.value),
        onKeyDown: (e: React.KeyboardEvent) => {
          if (e.key !== 'Enter' && e.key !== ' ') return
          e.preventDefault()
          // The key that opened the list is often still down.
          if (!e.repeat) handleToggle(opt.value)
        },
      },
      React.createElement('span', { className: 'min-w-0 break-words' }, opt.label),
      isSelected &&
        React.createElement(
          'svg',
          { ...ICON, className: languageSelectorCheckClass },
          React.createElement('path', { d: 'M20 6L9 17l-5-5' }),
        ),
    )
  }

  return React.createElement(
    LanguageSelectorContext.Provider,
    { value: ctx },
    React.createElement(
      'div',
      { ref: mergedRef, className: cn('rfr-language-selector', languageSelectorRootClass, className) },
      // Trigger
      React.createElement(
        'button',
        {
          ref: triggerRef,
          type: 'button',
          'data-state': isOpen ? 'open' : 'closed',
          role: api.triggerProps.role,
          ...name,
          'aria-expanded': isOpen,
          'aria-controls': listId,
          'aria-haspopup': api.triggerProps['aria-haspopup'],
          'aria-describedby': describedBy,
          'aria-invalid': invalid,
          disabled,
          className: selectorVariants({ size }),
          onClick: handleTriggerClick,
          onKeyDown: handleKeyDown,
        },
        React.createElement(
          'span',
          {
            className: languageSelectorValueClass,
            'data-placeholder': selectedLabels.length > 0 ? undefined : '',
          },
          selectedLabels.length > 0 ? selectedLabels.join(', ') : placeholder,
        ),
        React.createElement(
          'svg',
          { ...ICON, className: languageSelectorIconClass },
          React.createElement('path', { d: 'm6 9 6 6 6-6' }),
        ),
      ),
      // Dropdown
      isOpen &&
        React.createElement(
          'ul',
          {
            role: api.contentProps.role,
            ...name,
            ref: listRef,
            id: listId,
            ...(multiple ? { 'aria-multiselectable': true } : {}),
            className: languageSelectorListClass,
          },
          // Render grouped options
          ...[...grouped.groups.entries()].map(([group, opts]) =>
            React.createElement(
              'li',
              { key: group, role: 'presentation' },
              React.createElement('div', { className: languageSelectorGroupClass, 'aria-hidden': 'true' }, group),
              React.createElement('ul', { role: 'group', 'aria-label': group }, ...opts.map(renderOption)),
            ),
          ),
          // Ungrouped options
          ...grouped.ungrouped.map(renderOption),
        ),
    ),
  )
  },
)
