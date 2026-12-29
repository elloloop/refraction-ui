import * as React from 'react'
import {
  createSearchBar,
  highlightSearchResult,
  pressSearchResultsKey,
  searchBarClearVariants,
  searchBarIconVariants,
  searchBarInputVariants,
  searchBarRecentLabelClass,
  searchBarVariants,
  searchResultItemVariants,
  searchResultVariants,
  type SearchBarAPI,
} from '@refraction-ui/search-bar'
import { cn, devWarn } from '@refraction-ui/shared'

/* ------------------------------------------------------------------ */
/*  Context                                                            */
/* ------------------------------------------------------------------ */

interface SearchBarContextValue {
  api: SearchBarAPI
  value: string
  isSearching: boolean
  setValue: (value: string) => void
  clear: () => void
  /** Tells the field that it has a list of results; returns how to take it back. */
  addResults: () => () => void
}

const SearchBarContext = React.createContext<SearchBarContextValue | null>(null)

function useSearchBarContext(): SearchBarContextValue {
  const ctx = React.useContext(SearchBarContext)
  if (!ctx) {
    devWarn(
      'react-search-bar/compound-outside-provider',
      'A SearchBar compound component was rendered outside of <SearchBar>. Wrap it in <SearchBar>.',
    )
    throw new Error('SearchBar compound components must be used within <SearchBar>')
  }
  return ctx
}

/* ------------------------------------------------------------------ */
/*  Icons                                                              */
/* ------------------------------------------------------------------ */

const iconProps = {
  viewBox: '0 0 24 24',
  fill: 'none',
  stroke: 'currentColor',
  strokeWidth: 2,
  strokeLinecap: 'round',
  strokeLinejoin: 'round',
  'aria-hidden': true,
} as const

const SearchIcon = (
  <svg {...iconProps}>
    <circle cx="11" cy="11" r="8" />
    <path d="m21 21-4.35-4.35" />
  </svg>
)

const ClearIcon = (
  <svg {...iconProps}>
    <path d="M18 6 6 18" />
    <path d="m6 6 12 12" />
  </svg>
)

const RecentIcon = (
  <svg {...iconProps}>
    <circle cx="12" cy="12" r="9" />
    <path d="M12 7v5l3 2" />
  </svg>
)

const SpinnerIcon = (
  <svg {...iconProps} className="animate-spin motion-reduce:animate-none">
    <circle cx="12" cy="12" r="9" className="opacity-25" />
    <path d="M21 12a9 9 0 0 0-9-9" />
  </svg>
)

/* ------------------------------------------------------------------ */
/*  SearchBar (root provider + input)                                  */
/* ------------------------------------------------------------------ */

export interface SearchBarProps extends Omit<React.InputHTMLAttributes<HTMLInputElement>, 'value' | 'onChange' | 'size'> {
  /** The height and the text size, as those of an `Input`. The results have its text size. */
  size?: 'sm' | 'default' | 'lg'
  value?: string
  defaultValue?: string
  onValueChange?: (value: string) => void
  onSearch?: (value: string) => void
  debounceMs?: number
  loading?: boolean
  /** What a screen reader says of the spinner. */
  loadingLabel?: string
  /** The name of the button that empties the bar. */
  clearLabel?: string
  /**
   * What was searched for before, the newest first. They open below the bar
   * while the focus is in it and it is empty; choosing one searches for it.
   */
  recentSearches?: readonly string[]
  /** The words above the recent searches. */
  recentLabel?: string
  children?: React.ReactNode
}

export const SearchBar = React.forwardRef<HTMLInputElement, SearchBarProps>(
  function SearchBar({ size, value: controlledValue, defaultValue = '', onValueChange, onSearch, debounceMs = 300, loading = false, loadingLabel = 'Loading', clearLabel = 'Clear search', recentSearches = [], recentLabel = 'Recent searches', placeholder = 'Search...', className, children, onKeyDown, onFocus, onBlur, onClick, ...inputProps }, ref) {
  const [internalValue, setInternalValue] = React.useState(controlledValue ?? defaultValue)
  const isControlled = controlledValue !== undefined
  const currentValue = isControlled ? controlledValue : internalValue

  const debounceRef = React.useRef<ReturnType<typeof setTimeout> | undefined>(undefined)

  React.useEffect(() => () => {
    if (debounceRef.current !== undefined) {
      clearTimeout(debounceRef.current)
    }
  }, [])

  const handleValueChange = React.useCallback(
    (val: string) => {
      if (!isControlled) {
        setInternalValue(val)
      }
      onValueChange?.(val)
    },
    [isControlled, onValueChange],
  )

  const [isWaiting, setIsSearching] = React.useState(false)
  const isSearching = isWaiting || loading

  const handleSearch = React.useCallback(
    (val: string) => {
      if (debounceRef.current !== undefined) {
        clearTimeout(debounceRef.current)
      }
      // A field that only filters as it is typed in has nothing to wait for.
      if (val.length > 0 && onSearch) {
        setIsSearching(true)
        debounceRef.current = setTimeout(() => {
          onSearch(val)
          setIsSearching(false)
        }, debounceMs)
      } else {
        setIsSearching(false)
      }
    },
    [onSearch, debounceMs],
  )

  // A field with a list is a combobox, one without is not. A list deeper down says so itself.
  const [resultLists, setResultLists] = React.useState(0)
  const addResults = React.useCallback(() => {
    setResultLists((count) => count + 1)
    return () => setResultLists((count) => count - 1)
  }, [])
  const hasResults =
    resultLists > 0 ||
    React.Children.toArray(children).some((child) => React.isValidElement(child) && child.type === SearchResults)

  // Asked for by a press, the focus or an arrow key, until the focus goes or Escape.
  const [asksForRecent, setAsksForRecent] = React.useState(false)
  const { disabled = false, readOnly = false } = inputProps
  const offersRecent = recentSearches.length > 0 && !disabled && !readOnly
  const hasRecent = offersRecent && currentValue.length === 0
  const showsRecent = hasRecent && asksForRecent

  const handleChange = React.useCallback(
    (e: React.ChangeEvent<HTMLInputElement>) => {
      const val = e.target.value
      setAsksForRecent(true)
      // Other results are on their way.
      highlightSearchResult(e.target)
      handleValueChange(val)
      handleSearch(val)
    },
    [handleValueChange, handleSearch],
  )

  const clear = React.useCallback(() => {
    if (debounceRef.current !== undefined) {
      clearTimeout(debounceRef.current)
    }
    handleValueChange('')
    setIsSearching(false)
  }, [handleValueChange])

  const idPrefix = `rfr-search-${React.useId()}`
  const api = React.useMemo(
    () =>
      createSearchBar({
        idPrefix,
        value: currentValue,
        onValueChange: handleValueChange,
        onSearch,
        debounceMs,
        placeholder,
        loading,
      }),
    [idPrefix, currentValue, handleValueChange, onSearch, debounceMs, placeholder, loading],
  )

  const handleKeyDown = React.useCallback(
    (e: React.KeyboardEvent<HTMLInputElement>) => {
      onKeyDown?.(e)
      if (e.defaultPrevented) return
      if (pressSearchResultsKey(e.currentTarget, e.nativeEvent)) {
        e.preventDefault()
      } else if (e.key === 'ArrowDown' && hasRecent && !e.nativeEvent.isComposing) {
        e.preventDefault()
        setAsksForRecent(true)
      } else if (e.key === 'Escape') {
        highlightSearchResult(e.currentTarget)
        setAsksForRecent(false)
        if (!readOnly) clear()
      } else if (e.key === 'Enter') {
        if (debounceRef.current !== undefined) {
          clearTimeout(debounceRef.current)
        }
        onSearch?.(currentValue)
        setIsSearching(false)
      }
    },
    [clear, onKeyDown, onSearch, currentValue, hasRecent, readOnly],
  )

  const searchAgain = (text: string) => {
    if (debounceRef.current !== undefined) {
      clearTimeout(debounceRef.current)
    }
    handleValueChange(text)
    setIsSearching(false)
    onSearch?.(text)
  }
  const recentId = `${api.listProps.id}-recent`
  const listProps =
    hasResults || offersRecent
      ? {
          role: api.inputProps.role,
          'aria-expanded': showsRecent || (hasResults && api.inputProps['aria-expanded']),
          'aria-controls': showsRecent ? recentId : hasResults ? api.inputProps['aria-controls'] : undefined,
          'aria-autocomplete': api.inputProps['aria-autocomplete'],
        }
      : undefined

  const ctx = React.useMemo<SearchBarContextValue>(
    () => ({ api, value: currentValue, isSearching, setValue: handleValueChange, clear, addResults }),
    [api, currentValue, isSearching, handleValueChange, clear, addResults],
  )

  return React.createElement(
    SearchBarContext.Provider,
    { value: ctx },
    React.createElement(
      'div',
      { className: cn(searchBarVariants({ size }), className), 'data-readonly': readOnly ? '' : undefined },
      React.createElement('span', { className: cn('rfr-search-icon', searchBarIconVariants()), 'aria-hidden': 'true' }, SearchIcon),
      React.createElement('input', {
        ref,
        role: 'searchbox',
        ...inputProps,
        ...listProps,
        'data-readonly': readOnly ? '' : undefined,
        value: currentValue,
        placeholder,
        onChange: handleChange,
        onKeyDown: handleKeyDown,
        onFocus: (e: React.FocusEvent<HTMLInputElement>) => {
          onFocus?.(e)
          setAsksForRecent(true)
        },
        onClick: (e: React.MouseEvent<HTMLInputElement>) => {
          onClick?.(e)
          setAsksForRecent(true)
        },
        onBlur: (e: React.FocusEvent<HTMLInputElement>) => {
          onBlur?.(e)
          if (showsRecent) highlightSearchResult(e.currentTarget)
          setAsksForRecent(false)
        },
        className: cn('rfr-search-input', searchBarInputVariants()),
      }),
      isSearching &&
        React.createElement('span', { className: cn('rfr-search-spinner', searchBarIconVariants()), role: 'status', 'aria-label': loadingLabel }, SpinnerIcon),
      currentValue.length > 0 &&
        !isSearching &&
        !disabled &&
        !readOnly &&
        React.createElement(
          'button',
          {
            type: 'button',
            className: cn('rfr-search-clear', searchBarClearVariants()),
            onClick: (e: React.MouseEvent<HTMLButtonElement>) => {
              // The button goes away with the text, so the focus moves to the input first.
              const input = e.currentTarget.parentElement?.querySelector('input')
              if (input) {
                input.focus()
                highlightSearchResult(input)
              }
              clear()
            },
            'aria-label': clearLabel,
          },
          ClearIcon,
        ),
      // In the bar, so that the results open right below it.
      children,
      showsRecent && (
        <ul
          role="listbox"
          id={recentId}
          aria-label={recentLabel}
          data-slot="search-recent"
          className={searchResultVariants()}
          // The focus stays in the field, whose list this is.
          onMouseDown={(e) => e.preventDefault()}
        >
          <li aria-hidden="true" className={searchBarRecentLabelClass}>
            {recentLabel}
          </li>
          {recentSearches.map((text, index) => (
            <li
              key={index}
              role="option"
              className={searchResultItemVariants()}
              onClick={() => searchAgain(text)}
            >
              <span className={searchBarIconVariants()}>{RecentIcon}</span>
              <span className="min-w-0 truncate">{text}</span>
            </li>
          ))}
        </ul>
      ),
    ),
  )
  },
)

/* ------------------------------------------------------------------ */
/*  SearchResults (dropdown list)                                      */
/* ------------------------------------------------------------------ */

export interface SearchResultsProps extends React.HTMLAttributes<HTMLUListElement> {}

export const SearchResults = React.forwardRef<HTMLUListElement, SearchResultsProps>(
  function SearchResults({ className, children, ...props }, ref) {
    const { api, value, addResults } = useSearchBarContext()
    React.useEffect(addResults, [addResults])

    if (value.length === 0) return null

    return React.createElement(
      'ul',
      {
        ref,
        role: api.listProps.role,
        id: api.listProps.id,
        className: cn(searchResultVariants(), className),
        ...props,
      },
      children,
    )
  },
)

/* ------------------------------------------------------------------ */
/*  SearchResultItem                                                   */
/* ------------------------------------------------------------------ */

export interface SearchResultItemProps extends React.LiHTMLAttributes<HTMLLIElement> {}

export const SearchResultItem = React.forwardRef<HTMLLIElement, SearchResultItemProps>(
  function SearchResultItem({ className, children, ...props }, ref) {
    return React.createElement(
      'li',
      {
        ref,
        role: 'option',
        className: cn(searchResultItemVariants(), className),
        ...props,
      },
      children,
    )
  },
)
