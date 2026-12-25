'use client'

import { useEffect, useState, type CSSProperties, type ReactNode } from 'react'
import { menuContentVariants, menuItemVariants, menuLabelClass } from '@refraction-ui/react-dropdown-menu'

export interface Suggestion {
  /** What goes into the text. */
  word: string
  label: string
  icon?: ReactNode
}

/**
 * What fits the word at the caret, on the surface every menu has. The caret
 * stays in the text, so while it is open the list takes the arrow keys and
 * Enter from the page. Without `onPick` it is a picture of itself.
 */
export function Suggestions({
  heading,
  options,
  highlighted,
  className = '',
  style,
  onPick,
}: {
  heading: string
  options: Suggestion[]
  highlighted?: string
  className?: string
  style?: CSSProperties
  onPick?: (word: string) => void
}) {
  const [chosen, setChosen] = useState(highlighted)
  const active = options.find(({ word }) => word === chosen) ?? (onPick ? options[0] : undefined)

  useEffect(() => {
    if (!onPick || !active) return
    const onKeyDown = (event: KeyboardEvent) => {
      if (event.isComposing) return
      const step = event.key === 'ArrowDown' ? 1 : event.key === 'ArrowUp' ? -1 : 0
      if (step) setChosen(options.at((options.indexOf(active) + step) % options.length)?.word)
      else if (event.key === 'Enter') onPick(active.word)
      else return
      event.preventDefault()
      event.stopPropagation()
    }
    document.addEventListener('keydown', onKeyDown, true)
    return () => document.removeEventListener('keydown', onKeyDown, true)
  })

  return (
    <div
      className={`${menuContentVariants()} ${className}`}
      style={style}
      // A press must not take the caret out of the text.
      onMouseDown={(event) => event.preventDefault()}
    >
      <div className={menuLabelClass}>{heading}</div>
      <div role="listbox" aria-label={heading}>
        {options.map((option) => (
          <div
            key={option.word}
            role="option"
            aria-selected={option === active}
            data-highlighted={option === active ? '' : undefined}
            className={menuItemVariants()}
            onMouseEnter={() => setChosen(option.word)}
            onClick={() => onPick?.(option.word)}
          >
            {option.icon}
            {option.label}
          </div>
        ))}
      </div>
      {onPick && (
        <span role="status" className="sr-only">
          {active?.label}
        </span>
      )}
    </div>
  )
}
