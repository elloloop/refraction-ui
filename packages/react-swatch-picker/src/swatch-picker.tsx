import * as React from 'react'
import {
  chosenSwatch,
  swatchPickerVariants,
  swatchTickClass,
  swatchTickEdgeClass,
  swatchTickMarkClass,
  swatchVariants,
  type SwatchOption,
} from '@refraction-ui/swatch-picker'
import { cn } from '@refraction-ui/shared'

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
 * A radio group of native radios, so the arrow keys move between the colours
 * and a screen reader says each one's name. The chosen one is ringed and ticked.
 */
export function SwatchPicker<V extends string = string>({ label, options, value, onChange, name, disabled = false, className, ...props }: SwatchPickerProps<V>) {
  const made = React.useId()
  const group = name ?? made
  const chosen = chosenSwatch(options, value)?.value
  return (
    <div role="radiogroup" aria-label={label} className={cn(swatchPickerVariants(), className)} {...props}>
      {options.map((option) => {
        const isChosen = option.value === chosen
        return (
          <label key={option.value} title={option.label} className={cn('relative', disabled ? 'cursor-not-allowed' : 'cursor-pointer')}>
            <input
              type="radio"
              name={group}
              value={option.value}
              checked={isChosen}
              onChange={() => onChange(option.value)}
              disabled={disabled}
              aria-label={option.label}
              className="peer sr-only"
            />
            <span className={cn(swatchVariants({ chosen: isChosen ? 'true' : 'false' }), option.swatchClassName)} aria-hidden="true">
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
