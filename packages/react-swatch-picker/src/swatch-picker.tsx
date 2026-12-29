import * as React from 'react'
import {
  chosenSwatch,
  swatchNameBubbleClass,
  swatchNameClass,
  swatchNameDelayMs,
  swatchNameMargin,
  swatchNameSideClass,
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
 * chosen one is ringed and ticked. The name of a colour shows above its swatch
 * while the pointer rests on it, or the keyboard is on it.
 */
export function SwatchPicker<V extends string = string>({ label, options, value, onChange, name, disabled = false, className, onKeyDown, ...props }: SwatchPickerProps<V>) {
  const made = React.useId()
  const group = name ?? made
  const chosen = chosenSwatch(options, value)?.value

  // In a Field, the field's label names the group, over its own `label`. The
  // Field leaves a group with a name alone, so the group takes it up itself.
  const { id, 'aria-labelledby': labelledBy } = props
  React.useEffect(() => {
    if (id === undefined || labelledBy !== undefined) return
    const picker = document.getElementById(id)
    const field = [...document.querySelectorAll('label')].find((each) => each.htmlFor === id)
    if (!picker || !field?.id) return
    picker.setAttribute('aria-labelledby', field.id)
    return () => picker.removeAttribute('aria-labelledby')
  })

  // The colour whose name shows.
  const [named, setNamed] = React.useState<V | null>(null)
  const waiting = React.useRef<ReturnType<typeof setTimeout> | undefined>(undefined)
  const hideName = () => {
    clearTimeout(waiting.current)
    setNamed(null)
  }
  const nameAfterRest = (option: V) => {
    hideName()
    waiting.current = setTimeout(() => setNamed(option), swatchNameDelayMs)
  }
  React.useEffect(() => () => clearTimeout(waiting.current), [])

  // The name stays inside the window.
  const bubble = React.useRef<HTMLSpanElement>(null)
  React.useLayoutEffect(() => {
    const shown = bubble.current
    const place = shown?.parentElement
    if (!shown || !place) return
    const { top, left, right, height } = shown.getBoundingClientRect()
    if (height > 0 && top < swatchNameMargin) place.className = cn(swatchNameClass, swatchNameSideClass.below)
    const width = document.documentElement.clientWidth
    const shift = left < swatchNameMargin ? swatchNameMargin - left : Math.min(0, width - swatchNameMargin - right)
    if (shift !== 0) shown.style.position = 'relative'
    if (shift !== 0) shown.style.left = `${shift}px`
  }, [named])

  const move = (event: React.KeyboardEvent<HTMLDivElement>) => {
    onKeyDown?.(event)
    if (event.key === 'Escape') hideName()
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
          <label
            key={option.value}
            className={swatchOptionClass}
            onPointerEnter={() => nameAfterRest(option.value)}
            onPointerLeave={hideName}
            // A press does what there is to see. A finger that holds still is shown the name.
            onPointerDown={(event) => (event.pointerType === 'touch' ? nameAfterRest(option.value) : hideName())}
            onPointerUp={(event) => event.pointerType === 'touch' && hideName()}
          >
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
              // Only the keyboard's focus shows the name, as it shows the ring.
              onFocus={(event) => event.currentTarget.matches(':focus-visible') && setNamed(option.value)}
              onBlur={hideName}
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
            {named === option.value && (
              // The radio has the name already.
              <span className={cn(swatchNameClass, swatchNameSideClass.above)} aria-hidden="true">
                <span ref={bubble} className={swatchNameBubbleClass}>
                  {option.label}
                </span>
              </span>
            )}
          </label>
        )
      })}
    </div>
  )
}
