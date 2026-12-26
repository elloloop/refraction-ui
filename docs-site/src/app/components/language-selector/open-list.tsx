import type * as React from 'react'
import {
  languageSelectorCheckClass,
  languageSelectorGroupClass,
  languageSelectorListClass,
  optionVariants,
} from '@refraction-ui/react-language-selector'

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
  /** Languages under a heading; under `''` they have none. */
  groups: Record<string, string[]>
  chosen: string[]
  highlighted?: string
  className?: string
}

/** A LanguageSelector's open list drawn in place: for pages that show it without opening it. */
export function OpenList({ label, groups, chosen, highlighted, className = '' }: OpenListProps) {
  return (
    <div
      role="listbox"
      aria-label={label}
      aria-multiselectable={chosen.length > 1 || undefined}
      className={`${languageSelectorListClass} ${className}`}
      style={inFlow}
    >
      {Object.entries(groups).map(([group, languages]) => (
        <div key={group} role="group" aria-label={group || label}>
          {group && <div aria-hidden="true" className={languageSelectorGroupClass}>{group}</div>}
          {languages.map((language) => (
            <div
              key={language}
              role="option"
              aria-selected={chosen.includes(language)}
              data-highlighted={language === highlighted ? '' : undefined}
              className={optionVariants({ selected: chosen.includes(language) ? 'true' : 'false' })}
            >
              <span className="min-w-0 break-words">{language}</span>
              <Check className={languageSelectorCheckClass} />
            </div>
          ))}
        </div>
      ))}
    </div>
  )
}
