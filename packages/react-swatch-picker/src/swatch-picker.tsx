import * as React from 'react'
import {
  chosenSwatch,
  swatchOptionClass,
  swatchPickerVariants,
  swatchTickClass,
  swatchTickEdgeClass,
  swatchTickMarkClass,
  swatchVariants,
  type SwatchOption,
} from '@refraction-ui/swatch-picker'
import { cn, nextChoice } from '@refraction-ui/shared'

export interface SwatchPickerProps<V extends string = string> extends Omit<React.HTMLAttributes<HTMLDivElement>, 'onChange'> {
  /** The group's accessible name, such as "Colour". */
  label: string
  /** The colours on offer. */
  options: readonly SwatchOption<V>[]
  /** The chosen colour. When no option has it, the first is shown as chosen. */
  value: V
  /** Called with the colour a person chose. */
  onChange: (value: V) => void
  /** The name the radios share. One is made when left out. */
  name?: string
  /** Offers nothing to choose. */
  disabled?: boolean
}

/**
 * SwatchPicker — one colour from a few, as round swatches.
 *
 * A radio group of native radios: a screen reader says the name of each, and a
 * form sends the chosen one. The arrow keys, Home and End move between them. The
 * chosen one is ringed and ticked.
 */
export function SwatchPicker<V extends string = string>({ label, options, value, onChange, name, disabled = false, className, onKeyDown, ...props }: SwatchPickerProps<V>) {
  const made = React.useId()
  const group = name ?? made
  const chosen = chosenSwatch(options, value)?.value

  const move = (event: React.KeyboardEvent<HTMLDivElement>) => {
    onKeyDown?.(event)
    if (event.defaultPrevented || event.ctrlKey || event.metaKey || event.altKey) return
    const radios = [...event.currentTarget.querySelectorAll('input')]
    const from = radios.indexOf(event.target as HTMLInputElement)
    const rtl = getComputedStyle(event.currentTarget).direction === 'rtl'
    const to = nextChoice(event.key, from, radios.length, { rtl })
    if (from === -1 || to === undefined) return
    event.preventDefault()
    radios[to].focus()
    if (options[to].value !== value) onChange(options[to].value)
  }

  return (
    <div role="radiogroup" aria-label={label} className={cn(swatchPickerVariants(), className)} onKeyDown={move} {...props}>
      {options.map((option) => {
        const isChosen = option.value === chosen
        return (
          <label key={option.value} title={option.label} className={swatchOptionClass}>
            <input
              type="radio"
              name={group}
              value={option.value}
              checked={isChosen}
              onChange={() => onChange(option.value)}
              // The first is shown as chosen while the value is none of them, and choosing it then changes nothing for the browser.
              onClick={isChosen && option.value !== value ? () => onChange(option.value) : undefined}
              disabled={disabled}
              aria-label={option.label}
              className="peer sr-only"
            />
            <span className={cn(swatchVariants({ chosen: isChosen ? 'true' : 'false' }), option.swatchClassName)} style={option.color ? { backgroundColor: option.color } : undefined} aria-hidden="true">
              {isChosen && (
                <svg viewBox="0 0 24 24" fill="none" strokeLinecap="round" strokeLinejoin="round" className={swatchTickClass}>
                  <path d="M20 6 9 17l-5-5" strokeWidth="5.5" className={swatchTickEdgeClass} />
                  <path d="M20 6 9 17l-5-5" strokeWidth="3" className={swatchTickMarkClass} />
                </svg>
              )}
            </span>
          </label>
        )
      })}
    </div>
  )
}
