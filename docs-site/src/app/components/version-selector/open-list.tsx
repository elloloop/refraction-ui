import type * as React from 'react'
import {
  latestBadgeVariants,
  optionVariants,
  versionSelectorCheckClass,
  versionSelectorListClass,
  type VersionOption,
} from '@refraction-ui/react-version-selector'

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
  versions: VersionOption[]
  chosen?: string
  highlighted?: string
  className?: string
}

/** A VersionSelector's open list drawn in place: for pages that show it without opening it. */
export function OpenList({ label, versions, chosen, highlighted, className = '' }: OpenListProps) {
  return (
    <div role="listbox" aria-label={label} className={`${versionSelectorListClass} ${className}`} style={inFlow}>
      {versions.map((version) => (
        <div
          key={version.value}
          role="option"
          aria-selected={version.value === chosen}
          data-highlighted={version.value === highlighted ? '' : undefined}
          className={optionVariants({ selected: version.value === chosen ? 'true' : 'false' })}
        >
          <span className="min-w-0 break-words">{version.label}</span>
          {version.isLatest && <span className={latestBadgeVariants()}>Latest</span>}
          <Check className={versionSelectorCheckClass} />
        </div>
      ))}
    </div>
  )
}
