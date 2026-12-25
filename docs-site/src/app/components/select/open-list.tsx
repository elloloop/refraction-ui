import type * as React from 'react'
import { selectContentVariants, selectItemCheckClass, selectItemVariants } from '@refraction-ui/react-select'

/** Only the chosen row has it. */
const Check = ({ className }: { className: string }) => (
  <svg className={className} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
    <path d="M20 6L9 17l-5-5" />
  </svg>
)

/** In the flow of the page, where the real list floats over it. */
const inFlow: React.CSSProperties = { position: 'static', marginTop: 0 }

export interface OpenListProps {
  label: string
  options: Array<string | { label: string; disabled?: boolean }>
  chosen?: string
  highlighted?: string
  className?: string
}

/** A Select's open list drawn in place: for pages that show it without opening it. */
export function OpenList({ label, options, chosen, highlighted, className = '' }: OpenListProps) {
  return (
    <div role="listbox" aria-label={label} className={`${selectContentVariants()} ${className}`} style={inFlow}>
      {options.map((option) => {
        const { label: text, disabled = false } = typeof option === 'string' ? { label: option } : option
        return (
          <div
            key={text}
            role="option"
            aria-selected={text === chosen}
            aria-disabled={disabled || undefined}
            data-disabled={disabled ? '' : undefined}
            data-highlighted={text === highlighted ? '' : undefined}
            className={selectItemVariants({ selected: text === chosen ? 'true' : 'false' })}
          >
            {text}
            <Check className={selectItemCheckClass} />
          </div>
        )
      })}
    </div>
  )
}
