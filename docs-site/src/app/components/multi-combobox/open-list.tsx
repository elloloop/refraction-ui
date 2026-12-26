import type * as React from 'react'
import { Avatar, AvatarFallback, getInitials } from '@refraction-ui/react-avatar'
import {
  multiComboboxCheckClass,
  multiComboboxListboxClass,
  multiComboboxOptionLabelClass,
  multiComboboxOptionVariants,
  multiComboboxPopoverClass,
} from '@refraction-ui/react-multi-combobox'

/** In the flow of the page, where the real popup floats over it. */
const inFlow: React.CSSProperties = { position: 'static', marginTop: 0 }

export interface OpenListProps {
  label: string
  options: Array<string | { label: string; disabled?: boolean }>
  chosen: string[]
  highlighted?: string
  avatars?: boolean
  maxHeight?: string
}

/** A MultiCombobox's open popup drawn in place: for pages that show it without opening it. */
export function OpenList({ label, options, chosen, highlighted, avatars = false, maxHeight }: OpenListProps) {
  return (
    <div className={multiComboboxPopoverClass} style={{ ...inFlow, maxHeight }}>
      <ul role="listbox" aria-label={label} aria-multiselectable className={multiComboboxListboxClass}>
        {options.map((option) => {
          const { label: text, disabled = false } = typeof option === 'string' ? { label: option } : option
          return (
            <li
              key={text}
              role="option"
              aria-selected={chosen.includes(text)}
              aria-disabled={disabled || undefined}
              data-active={text === highlighted ? '' : undefined}
              className={multiComboboxOptionVariants({
                active: text === highlighted ? 'true' : 'false',
                disabled: disabled ? 'true' : 'false',
              })}
            >
              {avatars && (
                <Avatar size="xs">
                  <AvatarFallback>{getInitials(text)}</AvatarFallback>
                </Avatar>
              )}
              <span className={multiComboboxOptionLabelClass}>{text}</span>
              {chosen.includes(text) && (
                <svg className={multiComboboxCheckClass} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                  <path d="M20 6L9 17l-5-5" />
                </svg>
              )}
            </li>
          )
        })}
      </ul>
    </div>
  )
}
