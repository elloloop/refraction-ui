import * as React from 'react'
import {
  createVersionSelector,
  versionSelectorVariants,
  optionVariants,
  latestBadgeVariants,
  versionSelectorRootClass,
  versionSelectorValueClass,
  versionSelectorIconClass,
  versionSelectorListClass,
  versionSelectorCheckClass,
  type VersionSelectorAPI,
  type VersionOption,
} from '@refraction-ui/version-selector'
import { cn, devWarn, openList } from '@refraction-ui/shared'

/* ------------------------------------------------------------------ */
/*  Context                                                            */
/* ------------------------------------------------------------------ */

interface VersionSelectorContextValue {
  api: VersionSelectorAPI
  isOpen: boolean
  setOpen: (value: boolean) => void
  select: (value: string) => void
  versions: VersionOption[]
}

const VersionSelectorContext = React.createContext<VersionSelectorContextValue | null>(null)

function useVersionSelectorContext(): VersionSelectorContextValue {
  const ctx = React.useContext(VersionSelectorContext)
  if (!ctx) {
    devWarn(
      'react-version-selector/compound-outside-provider',
      'A VersionSelector compound component was rendered outside of <VersionSelector>. Wrap it in <VersionSelector>.',
    )
    throw new Error('VersionSelector compound components must be used within <VersionSelector>')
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
/*  VersionSelector (root component)                                   */
/* ------------------------------------------------------------------ */

export interface VersionSelectorProps {
  /** The version chosen. A new one replaces the choice made in the field. */
  value?: string
  /** The one chosen at first, for a field that keeps the choice itself. */
  defaultValue?: string
  onValueChange?: (value: string) => void
  versions: VersionOption[]
  placeholder?: string
  /** What the badge of the newest version says. Defaults to `Latest`. */
  latestLabel?: string
  /** The height and the text. Defaults to `default`, which is as high as an Input. */
  size?: 'sm' | 'default' | 'lg'
  /** Dims the field and keeps its list closed. */
  disabled?: boolean
  className?: string
  /** Names the field and its list for assistive technology. Defaults to `Version`. */
  'aria-label'?: string
  /** The id of a visible label that names them instead. */
  'aria-labelledby'?: string
  /** The id of a hint or an error message of the field. */
  'aria-describedby'?: string
  /** Shows that the choice is wrong or missing, and tells assistive technology. */
  'aria-invalid'?: React.AriaAttributes['aria-invalid']
}

export const VersionSelector = React.forwardRef<HTMLDivElement, VersionSelectorProps>(
  function VersionSelector(
    {
      value: controlledValue,
      defaultValue,
      onValueChange,
      versions,
      placeholder = 'Select version...',
      latestLabel = 'Latest',
      size = 'default',
      disabled = false,
      className,
      'aria-label': ariaLabel = 'Version',
      'aria-labelledby': labelledBy,
      'aria-describedby': describedBy,
      'aria-invalid': invalid,
    }: VersionSelectorProps,
    ref,
  ) {
  // A given `value` is the choice. Without one the field keeps its own, which
  // starts empty when the value is taken away.
  const isControlled = controlledValue !== undefined
  const [ownVersion, setSelectedVersion] = React.useState(defaultValue ?? '')
  const [wasControlled, setWasControlled] = React.useState(isControlled)
  if (isControlled !== wasControlled) {
    setWasControlled(isControlled)
    setSelectedVersion('')
  }
  const selectedVersion = controlledValue ?? ownVersion
  const [isOpen, setIsOpen] = React.useState(false)
  if (disabled && isOpen) setIsOpen(false)
  const fromEndRef = React.useRef(false)
  const containerRef = React.useRef<HTMLDivElement | null>(null)
  const triggerRef = React.useRef<HTMLButtonElement>(null)
  const listRef = React.useRef<HTMLUListElement>(null)
  // The same on the server and after every render, unlike the core's counter.
  const listId = `rfr-ver-sel-${React.useId()}`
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
    (val: string) => {
      setSelectedVersion(val)
      onValueChange?.(val)
    },
    [onValueChange],
  )

  const api = React.useMemo(
    () =>
      createVersionSelector({
        value: selectedVersion,
        onValueChange: handleValueChange,
        versions,
      }),
    [selectedVersion, handleValueChange, versions],
  )

  const handleSelect = React.useCallback(
    (val: string) => {
      setSelectedVersion(val)
      onValueChange?.(val)
      setIsOpen(false)
      triggerRef.current?.focus()
    },
    [onValueChange],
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

  const ctx = React.useMemo<VersionSelectorContextValue>(
    () => ({
      api,
      isOpen,
      setOpen: setIsOpen,
      select: handleSelect,
      versions,
    }),
    [api, isOpen, handleSelect, versions],
  )

  const selectedOpt = versions.find((v) => v.value === selectedVersion)
  const displayLabel = selectedOpt ? selectedOpt.label : placeholder

  return React.createElement(
    VersionSelectorContext.Provider,
    { value: ctx },
    React.createElement(
      'div',
      { ref: mergedRef, className: cn('rfr-version-selector', versionSelectorRootClass, className) },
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
          className: versionSelectorVariants({ size }),
          onClick: handleTriggerClick,
          onKeyDown: handleKeyDown,
        },
        React.createElement(
          'span',
          { className: versionSelectorValueClass, 'data-placeholder': selectedOpt ? undefined : '' },
          displayLabel,
        ),
        selectedOpt?.isLatest &&
          React.createElement(
            'span',
            { className: latestBadgeVariants() },
            latestLabel,
          ),
        React.createElement(
          'svg',
          { ...ICON, className: versionSelectorIconClass },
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
            className: versionSelectorListClass,
          },
          ...versions.map((ver) => {
            const isSelected = selectedVersion === ver.value
            return React.createElement(
              'li',
              {
                key: ver.value,
                ...api.getOptionProps(ver.value),
                tabIndex: 0,
                className: optionVariants({ selected: isSelected ? 'true' : 'false' }),
                onClick: () => handleSelect(ver.value),
                onKeyDown: (e: React.KeyboardEvent) => {
                  if (e.key !== 'Enter' && e.key !== ' ') return
                  e.preventDefault()
                  // The key that opened the list is often still down.
                  if (!e.repeat) handleSelect(ver.value)
                },
              },
              React.createElement('span', { className: 'min-w-0 break-words' }, ver.label),
              ver.isLatest && React.createElement('span', { className: latestBadgeVariants() }, latestLabel),
              isSelected &&
                React.createElement(
                  'svg',
                  { ...ICON, className: versionSelectorCheckClass },
                  React.createElement('path', { d: 'M20 6L9 17l-5-5' }),
                ),
            )
          }),
        ),
    ),
  )
  },
)
