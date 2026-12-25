import type * as React from 'react'
import {
  comboboxCheckClass,
  comboboxContentVariants,
  comboboxEmptyVariants,
  comboboxInputVariants,
  comboboxItemVariants,
  comboboxListVariants,
} from '@refraction-ui/react-combobox'

/** Only the chosen row has it. */
const Check = ({ className }: { className: string }) => (
  <svg className={className} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
    <path d="M20 6L9 17l-5-5" />
  </svg>
)

export interface OpenListProps {
  label: string
  options: Array<string | { label: string; disabled?: boolean; end?: React.ReactNode }>
  /** What stands in the search box; without it the panel has none. */
  search?: { placeholder: string; text?: string }
  chosen?: string
  highlighted?: string
  /** Shown when there is no option. */
  empty?: string
  className?: string
  style?: React.CSSProperties
}

/** A Combobox's open panel drawn in place: for pages that show it without opening it. */
export function OpenList({ label, options, search, chosen, highlighted, empty, className = '', style }: OpenListProps) {
  return (
    <div className={`${comboboxContentVariants()} ${className}`} style={style}>
      {search && (
        <input
          readOnly
          tabIndex={-1}
          aria-label={search.placeholder}
          placeholder={search.placeholder}
          value={search.text ?? ''}
          className={comboboxInputVariants()}
        />
      )}
      <div role="listbox" aria-label={label} className={comboboxListVariants()}>
        {options.map((option) => {
          const { label: text, disabled = false, end = undefined } = typeof option === 'string' ? { label: option } : option
          return (
            <div
              key={text}
              role="option"
              aria-selected={text === chosen}
              aria-disabled={disabled || undefined}
              data-disabled={disabled ? '' : undefined}
              data-highlighted={text === highlighted ? '' : undefined}
              className={comboboxItemVariants({ selected: text === chosen ? 'true' : 'false' })}
            >
              <span className="min-w-0 flex-1">{text}</span>
              {end}
              <Check className={comboboxCheckClass} />
            </div>
          )
        })}
      </div>
      {empty && <div className={comboboxEmptyVariants()}>{empty}</div>}
    </div>
  )
}
