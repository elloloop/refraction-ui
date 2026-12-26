import * as React from 'react'
import {
  createRadioGroup,
  radioGroupVariants,
  radioItemVariants,
  radioCircleVariants,
  radioAloneClass,
  radioDescriptionClass,
  radioDotClass,
  type RadioGroupProps as CoreRadioGroupProps,
} from '@refraction-ui/radio'
import { cn, devWarn, nextChoice } from '@refraction-ui/shared'

interface RadioContextValue {
  value: string | undefined
  onValueChange: (value: string) => void
  name?: string
  disabled: boolean
  /** The option Tab stops at while none that can be chosen is. */
  tabStop: string | undefined
}

const RadioContext = React.createContext<RadioContextValue | null>(null)

/** The options of this group a person can choose, in their order on the page. */
function enabledRadios(group: HTMLElement): HTMLButtonElement[] {
  return Array.from(group.querySelectorAll<HTMLButtonElement>('button[role="radio"]')).filter(
    (radio) => !radio.disabled && radio.closest('[role="radiogroup"]') === group,
  )
}

/**
 * Every attribute of a `div` reaches the group. `aria-labelledby` names it after the question above
 * it, `aria-describedby` adds a hint or an error, and `aria-invalid` outlines its circles. A `Field`
 * around it gives it all three.
 */
export interface RadioGroupProps
  extends CoreRadioGroupProps,
    Omit<React.HTMLAttributes<HTMLDivElement>, 'defaultValue'> {
  children: React.ReactNode
  className?: string
}

export const RadioGroup = React.forwardRef<HTMLDivElement, RadioGroupProps>(
  function RadioGroup({ children, className, value: controlledValue, defaultValue, onValueChange, name, disabled = false, orientation = 'vertical', onKeyDown, ...props }: RadioGroupProps, ref) {
  const [internalValue, setInternalValue] = React.useState(defaultValue)
  const isControlled = controlledValue !== undefined
  const currentValue = isControlled ? controlledValue : internalValue

  const api = createRadioGroup({ value: currentValue, name, disabled, orientation })

  const handleChange = React.useCallback(
    (val: string) => {
      if (!isControlled) setInternalValue(val)
      onValueChange?.(val)
    },
    [isControlled, onValueChange],
  )

  const groupRef = React.useRef<HTMLDivElement | null>(null)
  const setRef = React.useCallback(
    (node: HTMLDivElement | null) => {
      groupRef.current = node
      if (typeof ref === 'function') ref(node)
      else if (ref) ref.current = node
    },
    [ref],
  )

  // Tab stops at the chosen option. With none chosen it needs another, or the
  // group cannot be reached from the keyboard.
  const [tabStop, setTabStop] = React.useState<string>()
  React.useEffect(() => {
    const radios = groupRef.current ? enabledRadios(groupRef.current) : []
    setTabStop(radios.some((radio) => radio.value === currentValue) ? undefined : radios[0]?.value)
  })

  const handleKeyDown = (event: React.KeyboardEvent<HTMLDivElement>) => {
    onKeyDown?.(event)
    if (event.defaultPrevented || event.ctrlKey || event.metaKey || event.altKey) return
    const radios = enabledRadios(event.currentTarget)
    const from = radios.indexOf(event.target as HTMLButtonElement)
    if (from === -1) return
    const rtl = getComputedStyle(event.currentTarget).direction === 'rtl'
    const to = nextChoice(event.key, from, radios.length, { rtl })
    if (to === undefined) return
    event.preventDefault()
    if (to === from) return
    radios[to].focus()
    handleChange(radios[to].value)
  }

  const ctx = React.useMemo<RadioContextValue>(
    () => ({ value: currentValue, onValueChange: handleChange, name, disabled, tabStop }),
    [currentValue, handleChange, name, disabled, tabStop],
  )

  return React.createElement(
    RadioContext.Provider,
    { value: ctx },
    React.createElement(
      'div',
      { ref: setRef, ...api.groupProps, ...props, className: cn(radioGroupVariants({ orientation }), className), onKeyDown: handleKeyDown },
      children,
      // A form sends the choice under this name; like native radios, nothing while none is made.
      name && React.createElement('input', { type: 'hidden', name, value: currentValue ?? '', disabled: disabled || !currentValue }),
    ),
  )
  },
)

export interface RadioItemProps {
  value: string
  /** The text beside the circle. */
  children?: React.ReactNode
  /** Muted words below the text. */
  description?: React.ReactNode
  disabled?: boolean
  className?: string
}

export const RadioItem = React.forwardRef<HTMLLabelElement, RadioItemProps>(
  function RadioItem({ value, children, description, disabled = false, className }, ref) {
  const ctx = React.useContext(RadioContext)
  if (!ctx) {
    devWarn(
      'react-radio/radio-item-outside-group',
      'RadioItem was rendered outside of <RadioGroup>. Wrap it in <RadioGroup>.',
    )
    throw new Error('RadioItem must be used within RadioGroup')
  }

  const isChecked = ctx.value === value
  const isDisabled = ctx.disabled || disabled
  const hasWords = Boolean(children || description)

  return React.createElement(
    'label',
    {
      ref,
      className: cn(radioItemVariants({ disabled: isDisabled ? 'true' : 'false' }), className),
      'data-state': isChecked ? 'checked' : 'unchecked',
      'data-disabled': isDisabled || undefined,
    },
    React.createElement(
      'button',
      {
        type: 'button',
        role: 'radio',
        value,
        'aria-checked': isChecked,
        'aria-disabled': isDisabled || undefined,
        tabIndex: isChecked || ctx.tabStop === value ? 0 : -1,
        disabled: isDisabled,
        className: cn(radioCircleVariants({ checked: isChecked ? 'true' : 'false' }), !hasWords && radioAloneClass),
        onClick: () => !isDisabled && ctx.onValueChange(value),
      },
      isChecked && React.createElement('span', { className: radioDotClass }),
    ),
    hasWords &&
      React.createElement(
        'span',
        { className: 'min-w-0' },
        children,
        description && React.createElement('span', { className: radioDescriptionClass }, description),
      ),
  )
  },
)
