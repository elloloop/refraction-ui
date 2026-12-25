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
  value?: string
  onValueChange?: (value: string) => void
  versions: VersionOption[]
  placeholder?: string
  className?: string
  /** Names the field and its list for assistive technology. Defaults to `Version`. */
  'aria-label'?: string
  /** The id of a visible label that names them instead. */
  'aria-labelledby'?: string
}

export const VersionSelector = React.forwardRef<HTMLDivElement, VersionSelectorProps>(
  function VersionSelector({ value: controlledValue, onValueChange, versions, placeholder = 'Select version...', className, 'aria-label': ariaLabel = 'Version', 'aria-labelledby': labelledBy }: VersionSelectorProps, ref) {
  const [selectedVersion, setSelectedVersion] = React.useState(controlledValue ?? '')
  const [isOpen, setIsOpen] = React.useState(false)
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
          className: versionSelectorVariants(),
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
            'Latest',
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
                  handleSelect(ver.value)
                },
              },
              React.createElement('span', { className: 'min-w-0 break-words' }, ver.label),
              ver.isLatest && React.createElement('span', { className: latestBadgeVariants() }, 'Latest'),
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
