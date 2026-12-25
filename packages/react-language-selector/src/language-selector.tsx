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
  value?: string | string[]
  onValueChange?: (value: string | string[]) => void
  options: LanguageOption[]
  multiple?: boolean
  placeholder?: string
  className?: string
  /** Names the field and its list for assistive technology. Defaults to `Language`. */
  'aria-label'?: string
  /** The id of a visible label that names them instead. */
  'aria-labelledby'?: string
}

export const LanguageSelector = React.forwardRef<HTMLDivElement, LanguageSelectorProps>(
  function LanguageSelector({ value: controlledValue, onValueChange, options, multiple = false, placeholder = 'Select language...', className, 'aria-label': ariaLabel = 'Language', 'aria-labelledby': labelledBy }: LanguageSelectorProps, ref) {
  const initialValues = Array.isArray(controlledValue)
    ? controlledValue
    : controlledValue
      ? [controlledValue]
      : []

  const [selectedValues, setSelectedValues] = React.useState<string[]>(initialValues)
  // A new `value` from outside replaces the choice made here.
  const givenValue = JSON.stringify(initialValues)
  const [lastGivenValue, setLastGivenValue] = React.useState(givenValue)
  if (givenValue !== lastGivenValue) {
    setLastGivenValue(givenValue)
    setSelectedValues(initialValues)
  }
  const [isOpen, setIsOpen] = React.useState(false)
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
    setIsOpen((prev) => !prev)
  }, [])

  const handleKeyDown = React.useCallback(
    (e: React.KeyboardEvent) => {
      if (e.key === 'Escape') {
        setIsOpen(false)
      } else if (e.key === 'Enter' || e.key === ' ') {
        e.preventDefault()
        setIsOpen((prev) => !prev)
      } else if (e.key === 'ArrowDown' || e.key === 'ArrowUp') {
        if (!isOpen) {
          e.preventDefault()
          setIsOpen(true)
        }
      }
    },
    [isOpen],
  )

  useIsomorphicLayoutEffect(() => {
    if (!isOpen || !listRef.current) return
    return openList(listRef.current, triggerRef.current, () => setIsOpen(false))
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
          handleToggle(opt.value)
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
          className: selectorVariants(),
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
