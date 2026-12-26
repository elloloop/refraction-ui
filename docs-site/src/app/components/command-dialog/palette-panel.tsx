import type { ReactNode } from 'react'
import { Command, CommandInput, CommandItem } from '@refraction-ui/react-command'
import {
  commandDialogFilterChipVariants,
  commandDialogFiltersClass,
  commandDialogInputRowClass,
  commandDialogItemDescriptionClass,
  commandDialogItemIconClass,
  commandDialogItemTextClass,
  commandDialogLoadingClass,
  commandDialogSpinnerClass,
} from '@refraction-ui/react-command-dialog'
import { dialogContentVariants } from '@refraction-ui/react-dialog'
import { HighlightText } from '@refraction-ui/react-highlight-text'

const panelClass = dialogContentVariants({
  className:
    'static! w-full! translate-none! overflow-hidden [--rfr-dialog-gap:0px] [--rfr-dialog-padding-x:0px] [--rfr-dialog-padding-y:0px]',
})

const everything = () => true
const noChange = () => {}

/** The dialog's panel drawn in place from the same parts, so an open one can stand on a page. */
export function PalettePanel({
  query = '',
  placeholder,
  filters = [],
  loading = false,
  className = '',
  children,
}: {
  query?: string
  placeholder?: string
  /** The first one is chosen. */
  filters?: string[]
  loading?: boolean
  className?: string
  children: ReactNode
}) {
  return (
    <div className={className}>
      <div className={panelClass}>
        <Command filter={everything}>
          <div className={commandDialogInputRowClass}>
            <CommandInput value={query} onChange={noChange} placeholder={placeholder} aria-label="Search" />
            {loading && (
              <div className={commandDialogLoadingClass}>
                <span className={commandDialogSpinnerClass} />
                Searching…
              </div>
            )}
          </div>
          {filters.length > 0 && (
            <div role="radiogroup" aria-label="Filter results" className={commandDialogFiltersClass}>
              {filters.map((filter, index) => (
                <button
                  key={filter}
                  type="button"
                  role="radio"
                  aria-checked={index === 0}
                  className={commandDialogFilterChipVariants({ selected: index === 0 ? 'true' : 'false' })}
                >
                  {index === 0 && (
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth={3} strokeLinecap="round" strokeLinejoin="round" aria-hidden="true" className="size-3 shrink-0">
                      <path d="m5 12 5 5L20 7" />
                    </svg>
                  )}
                  {filter}
                </button>
              ))}
            </div>
          )}
          {children}
        </Command>
      </div>
    </div>
  )
}

/** One result, as the dialog draws it. */
export function PaletteResult({
  label,
  description,
  icon,
  query = '',
  disabled,
}: {
  label: string
  description?: string
  icon?: ReactNode
  query?: string
  disabled?: boolean
}) {
  return (
    <CommandItem value={label} disabled={disabled}>
      {icon && <span className={commandDialogItemIconClass}>{icon}</span>}
      <span className={commandDialogItemTextClass}>
        <HighlightText text={label} query={query} />
        {description && <HighlightText text={description} query={query} className={commandDialogItemDescriptionClass} />}
      </span>
    </CommandItem>
  )
}
